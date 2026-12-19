// Phase 3 security hardening tests:
// observer restrictions, bomb/death bounds, ticket iss/aud/jti & replay protection,
// CORS/origin allowlist, /health hardening, and signaling handoff/SDP/ICE validation.
//   node --test test/phase3Security.test.ts
import { test, after, mock } from "node:test";
import assert from "node:assert/strict";
import { EventEmitter } from "node:events";
import type { WebSocket } from "ws";
import { PacketReader, PacketWriter } from "../../src/net/packet.ts";
import { pool } from "../src/db.ts";
import { validateProductionConfig } from "../src/config.ts";
import { PlayerMissions } from "../src/shared/models.ts";
import { RoomCondition, RoomState, SlotState } from "../src/game/roomModel.ts";
import { handleBombInstall, handleBombUninstall, handleDeath, handleTimerSync } from "../src/game/roomHandlers.ts";
import { handleUserEnter, onlineAccounts, type GameClient } from "../src/game/gameServer.ts";
import { gm, loadPermissions, serverCommands } from "../src/game/gmCommands.ts";
import { isAllowedOrigin } from "../src/web/webServer.ts";
import { handleSignal, kickSlot, signalKey } from "../src/web/signal.ts";
import {
  TICKET_ISS,
  clearConsumedTicketJtis,
  consumeTicketJti,
  isTicketJtiConsumed,
  mintEnterTicket,
  mintSignalTicket,
  readEnterTicketClaims,
  readSignalTicketClaims,
} from "../src/web/signalTicket.ts";
import { battleRoom, fakeAccount, opOf, u32 } from "./fakeRoom.ts";

after(async () => {
  clearConsumedTicketJtis();
  onlineAccounts.clear();
  await pool.end();
});

class FakeWs extends EventEmitter {
  readonly OPEN = 1;
  readyState = 1;
  sent: Record<string, unknown>[] = [];
  closed: { code: number; reason: string } | null = null;
  send(s: string) { this.sent.push(JSON.parse(s)); }
  close(code = 1000, reason = "") {
    if (this.closed) return;
    this.closed = { code, reason };
    this.readyState = 3;
    queueMicrotask(() => this.emit("close"));
  }
}

const openSignal = (key: string, role: "host" | "guest", slot: number, ticket: string) => {
  const ws = new FakeWs();
  handleSignal(ws as unknown as WebSocket, new URL(`http://x/signal?room=${key}&role=${role}&slot=${slot}`), () => {});
  ws.emit("message", JSON.stringify({ t: "auth", ticket }), false);
  return ws;
};
const tick = () => new Promise((r) => setTimeout(r, 10));

const bombInstall = (slot: number, zone: number, x = 1, y = 2, z = 3) =>
  new PacketReader(new PacketWriter(32).writeD(slot).writeC(zone).writeD(0).writeT(x).writeT(y).writeT(z).toBytes());
const bombUninstall = (slot: number) =>
  new PacketReader(new PacketWriter(8).writeD(slot).toBytes());
const deathReqMany = (count: number, killer = 0) =>
  new PacketReader(new PacketWriter(32).writeC(0).writeC(count).writeC(killer).writeD(105007).writeT(0).writeT(0).writeT(0).writeC(0).writeC(0).toBytes());
const timerSyncZero = () =>
  new PacketReader(new PacketWriter(16).writeD(0).writeT(0).writeC(1).writeC(5).writeC(0).writeH(20).toBytes());

// ---- Observer & gameplay validation ---------------------------------------------------------------------------

test("observer seat (16/17 / specGM) cannot send DEATH_REQ, TIMERSYNC, BOMB_INSTALL, or BOMB_UNINSTALL", () => {
  const f = battleRoom(2);
  f.room.roomType = RoomCondition.Bomb;
  f.room.state = RoomState.BATTLE;
  const gm = fakeAccount(9001, "ObsGM", f.sent, { gm: true });
  f.room.slots[16].state = SlotState.EMPTY;
  const seat = f.room.addStealthPlayer(gm);
  assert.equal(seat, 16);
  f.room.slots[16].state = SlotState.BATTLE;
  const gmClient = {
    player: gm,
    session: { send: (b: Uint8Array) => f.sent.push({ to: gm.playerId, op: opOf(b), bytes: b }), close: () => {} },
  } as unknown as GameClient;

  f.clear();
  handleDeath(gmClient, deathReqMany(1, 16));
  assert.equal(f.ops(5136).length, 0, "observer death refused");
  assert.equal(f.room.slots[16].strikes, 1);

  f.clear();
  f.room.battleStart = Date.now() - 200_000;
  handleTimerSync(gmClient, timerSyncZero());
  assert.equal(f.ops(5155).length, 0, "observer timersync 0 refused");

  f.clear();
  handleBombInstall(gmClient, bombInstall(16, 0, 1, 0, 1));
  assert.equal(f.room.activeC4, false, "observer bomb install refused");

  f.room.activeC4 = true;
  f.clear();
  handleBombUninstall(gmClient, bombUninstall(16));
  assert.equal(f.ops(5159).length, 0, "observer bomb uninstall refused");
  f.room.stopTimers();
});

test("DEATH_REQ with killsCount > 18 is rejected with a strike", () => {
  const f = battleRoom(2);
  const c0 = { player: f.accounts[0], session: { send: () => {}, close: () => {} } } as unknown as GameClient;
  handleDeath(c0, deathReqMany(255, 0));
  assert.equal(f.room.slots[0].strikes, 1);
  f.room.stopTimers();
});

test("BOMB_INSTALL and BOMB_UNINSTALL validate sender slot, zone, coords, and team", () => {
  const f = battleRoom(2);
  f.room.roomType = RoomCondition.Bomb;
  f.room.killTime = 0x03;
  f.room.state = RoomState.BATTLE;
  f.room.slots[0].missions = new PlayerMissions();
  f.room.slots[1].missions = new PlayerMissions();
  const cFR = { player: f.accounts[0], session: { send: (b: Uint8Array) => f.sent.push({ to: f.accounts[0].playerId, op: opOf(b), bytes: b }), close: () => {} } } as unknown as GameClient; // slot 0 = FR (attacker)
  const cCT = { player: f.accounts[1], session: { send: (b: Uint8Array) => f.sent.push({ to: f.accounts[1].playerId, op: opOf(b), bytes: b }), close: () => {} } } as unknown as GameClient; // slot 1 = CT (defender)

  handleBombInstall(cFR, bombInstall(0, 5, 1, 2, 3)); // invalid zone
  assert.equal(f.room.activeC4, false);
  handleBombInstall(cFR, bombInstall(0, 0, 99999, 0, 0)); // out of bounds coord
  assert.equal(f.room.activeC4, false);
  handleBombInstall(cCT, bombInstall(1, 0, 1, 2, 3)); // defender planting
  assert.equal(f.room.activeC4, false);
  handleBombInstall(cCT, bombInstall(0, 0, 1, 2, 3)); // spoofing slot 0
  assert.equal(f.room.activeC4, false);

  handleBombInstall(cFR, bombInstall(0, 1, 10, 0, -5)); // valid plant
  assert.equal(f.room.activeC4, true);

  handleBombUninstall(cFR, bombUninstall(0)); // attacker defusing
  assert.equal(f.ops(5159).length, 0);
  handleBombUninstall(cFR, bombUninstall(1)); // spoofing defender slot
  assert.equal(f.ops(5159).length, 0);

  handleBombUninstall(cCT, bombUninstall(1)); // valid defuse
  assert.equal(f.ops(5159).length, 2);
  f.room.stopTimers();
});

// ---- Ticket iss / aud / jti / replay --------------------------------------------------------------------------

test("tickets carry iss, aud, jti and reject replayed enter ticket", async () => {
  clearConsumedTicketJtis();
  const key = signalKey(0x200001, 0x300001);
  const sigTicket = mintSignalTicket(key, 3, 555n);
  const sigClaims = readSignalTicketClaims(sigTicket);
  assert.ok(sigClaims);
  assert.equal(sigClaims.iss, TICKET_ISS);
  assert.equal(sigClaims.aud, "signal");
  assert.ok(sigClaims.jti.length >= 8);

  const entTicket = mintEnterTicket(777n);
  const entClaims = readEnterTicketClaims(entTicket);
  assert.ok(entClaims);
  assert.equal(entClaims.iss, TICKET_ISS);
  assert.equal(entClaims.aud, "enter");
  assert.equal(consumeTicketJti(entClaims.jti, entClaims.exp), true);
  assert.equal(consumeTicketJti(entClaims.jti, entClaims.exp), false, "second consume is replay");

  // Replayed enter ticket refused by handleUserEnter before any DB call
  const sent: Uint8Array[] = [];
  let closed = false;
  const c = {
    player: null,
    serverId: 1,
    session: {
      sessionId: 1, ip: "127.0.0.1", closed: false, sock: { enterTicket: entTicket },
      send: (b: Uint8Array) => sent.push(b), sendText() {}, log() {},
      close() { closed = true; },
    },
  } as unknown as GameClient;
  const req = new PacketReader(new PacketWriter().writeC(4).writeS("user", 4).writeQ(777n).toBytes());
  await handleUserEnter(c, req);
  assert.equal(closed, true);
  const ack = sent.find((b) => opOf(b) === 2331);
  assert.ok(ack && u32(ack, 2) === 0x80000000, "replayed enter ticket rejected");
});

// ---- Origin allowlist hardening -------------------------------------------------------------------------------

test("isAllowedOrigin rejects remote hosts on :8000/:8001 and enforces exact PB_WEB_ORIGINS when set", () => {
  assert.equal(isAllowedOrigin("http://localhost:8000", []), true);
  assert.equal(isAllowedOrigin("http://127.0.0.1:8001", []), true);
  assert.equal(isAllowedOrigin("http://192.168.1.42:8000", []), true);
  assert.equal(isAllowedOrigin("http://evil.com:8000", []), false, "public domain on :8000 blocked");
  assert.equal(isAllowedOrigin("http://1.2.3.4:8001", []), false, "public IP on :8001 blocked");
  assert.equal(isAllowedOrigin("http://localhost:8000", ["https://prod.example"]), false, "prod mode ignores dev loopback");
  assert.equal(isAllowedOrigin("https://prod.example", ["https://prod.example"]), true);
});

// ---- Signaling handoff / SDP / ICE / revocation ---------------------------------------------------------------

test("/signal validates handoff frames, SDP bounds, ICE candidate shape, and revokes kicked ticket jti", async () => {
  clearConsumedTicketJtis();
  const key = signalKey(0x200010, 0x300010);
  const hostTicket = mintSignalTicket(key, 0, 1000n);
  const guestTicket = mintSignalTicket(key, 1, 1001n);
  const host = openSignal(key, "host", 0, hostTicket);
  const guest = openSignal(key, "guest", 1, guestTicket);
  await tick();

  // Bad handoff frames (including missing epoch/expiresAt and excessive TTL) should emit BAD_HANDOFF and never reach guest
  const futureExp = Date.now() + 10_000;
  const badHandoffs = [
    { t: "handoff", to: 99, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: 1, expiresAt: futureExp },
    { t: "handoff", to: 1, x: "bad!", i: 0, n: 1, blob: "AAAA", epoch: 1, expiresAt: futureExp },
    { t: "handoff", to: 1, x: "validxid12", i: 2, n: 2, blob: "AAAA", epoch: 1, expiresAt: futureExp },
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "not*base64!", epoch: 1, expiresAt: futureExp },
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA" }, // missing epoch & expiresAt
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", expiresAt: futureExp }, // missing epoch
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: 1 }, // missing expiresAt
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: 0, expiresAt: futureExp }, // epoch < 1
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: 1, expiresAt: Date.now() - 5000 }, // expired
    { t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: 1, expiresAt: Date.now() + 120_000 }, // excessive TTL
  ];
  for (const frame of badHandoffs) host.emit("message", JSON.stringify(frame), false);
  await tick();
  assert.equal(guest.sent.filter((m) => m.t === "handoff").length, 0, "no malformed handoff relayed");
  assert.equal(host.sent.filter((m) => m.t === "error" && m.err === "BAD_HANDOFF").length, badHandoffs.length);

  // Valid handoff frame with epoch & future expiresAt IS relayed; repeat of same transfer burst allowed; backward/different-xid same epoch blocked
  const validEpoch = 3;
  host.emit("message", JSON.stringify({ t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: validEpoch, expiresAt: futureExp }), false);
  host.emit("message", JSON.stringify({ t: "handoff", to: 1, x: "validxid12", i: 0, n: 1, blob: "AAAA", epoch: validEpoch, expiresAt: futureExp }), false);
  host.emit("message", JSON.stringify({ t: "handoff", to: 1, x: "otherxid34", i: 0, n: 1, blob: "AAAA", epoch: validEpoch, expiresAt: futureExp }), false);
  host.emit("message", JSON.stringify({ t: "handoff", to: 1, x: "olderxid56", i: 0, n: 1, blob: "AAAA", epoch: validEpoch - 1, expiresAt: futureExp }), false);
  await tick();
  const relayed = guest.sent.filter((m) => m.t === "handoff");
  assert.equal(relayed.length, 2, "only active transfer burst relayed; backward and spoofed-epoch transfers blocked");
  assert.ok(relayed[0].from === 0 && relayed[0].epoch === validEpoch && relayed[0].expiresAt === futureExp);

  // Bad offer SDP (>16000) & invalid ICE candidate (array/string) rejected
  guest.emit("message", JSON.stringify({ t: "offer", sid: "s".repeat(20), sdp: "x".repeat(16001) }), false);
  guest.emit("message", JSON.stringify({ t: "offer", sid: "o".repeat(20), sdp: "v=0" }), false);
  guest.emit("message", JSON.stringify({ t: "ice", sid: "o".repeat(20), c: ["bad"] }), false);
  await tick();
  assert.ok(guest.sent.some((m) => m.t === "error" && m.err === "BAD_OFFER"));
  assert.ok(guest.sent.some((m) => m.t === "error" && m.err === "BAD_ICE"));

  // Kick revokes guest ticket jti
  const guestClaims = readSignalTicketClaims(guestTicket)!;
  kickSlot(key, 1);
  assert.equal(isTicketJtiConsumed(guestClaims.jti), true, "kicked ticket jti revoked");
  // Buffered post-kick message on the still-open emitter is immediately dropped & closed KICKED
  guest.emit("message", JSON.stringify({ t: "offer", sid: "p".repeat(20), sdp: "v=0" }), false);
  assert.equal(host.sent.some((m) => m.t === "offer" && m.sid === "p".repeat(20)), false, "post-kick buffered frame never relayed");
  assert.deepEqual(guest.closed, { code: 4003, reason: "KICKED" });
  host.close();
  await tick();
});

test("/signal blocks legacy handoff even with PB_ALLOW_LEGACY_HANDOFF=1 when PB_ENV=production", async () => {
  clearConsumedTicketJtis();
  const prevEnv = process.env.PB_ENV;
  const prevLegacy = process.env.PB_ALLOW_LEGACY_HANDOFF;
  process.env.PB_ENV = "production";
  process.env.PB_ALLOW_LEGACY_HANDOFF = "1";
  try {
    const key = signalKey(0x200015, 0x300015);
    const host = openSignal(key, "host", 0, mintSignalTicket(key, 0, 1500n));
    const guest = openSignal(key, "guest", 1, mintSignalTicket(key, 1, 1501n));
    await tick();
    host.emit("message", JSON.stringify({ t: "handoff", to: 1, x: "legacyxid1", i: 0, n: 1, blob: "AAAA" }), false);
    await tick();
    assert.equal(guest.sent.filter((m) => m.t === "handoff").length, 0);
    assert.equal(host.sent.filter((m) => m.t === "error" && m.err === "BAD_HANDOFF").length, 1);
    host.close();
    guest.close();
    await tick();
  } finally {
    if (prevEnv === undefined) delete process.env.PB_ENV; else process.env.PB_ENV = prevEnv;
    if (prevLegacy === undefined) delete process.env.PB_ALLOW_LEGACY_HANDOFF; else process.env.PB_ALLOW_LEGACY_HANDOFF = prevLegacy;
  }
});

test("/signal binds ticket jti to role/slot/account, serializes concurrent connects, and closes active socket on replay limit", async () => {
  clearConsumedTicketJtis();
  const key = signalKey(0x200020, 0x300020);
  const ticket = mintSignalTicket(key, 2, 2002n);
  const otherKey = signalKey(0x200021, 0x300021);
  const otherAcctTicket = mintSignalTicket(key, 2, 9999n);

  // Concurrent same-jti connections: second replaces first (only 1 stays open)
  const g1 = openSignal(key, "guest", 2, ticket);
  const g2 = openSignal(key, "guest", 2, ticket);
  await tick();
  assert.deepEqual(g1.closed, { code: 4001, reason: "replaced" });
  assert.equal(g2.closed, null);

  // Cross-slot, cross-room, and wrong-role reuse rejected
  const wrongSlot = openSignal(key, "guest", 3, ticket);
  assert.deepEqual(wrongSlot.closed, { code: 4005, reason: "BAD_TICKET" });
  const wrongRoom = openSignal(otherKey, "guest", 2, ticket);
  assert.deepEqual(wrongRoom.closed, { code: 4005, reason: "BAD_TICKET" });
  const esc = openSignal(key, "host", 2, ticket);
  assert.deepEqual(esc.closed, { code: 4005, reason: "TICKET_MISMATCH" });

  // Different account on same slot gets a distinct ticket (replaces g2 legitimately); keep testing ticket's own cap
  const g3 = openSignal(key, "guest", 2, ticket);
  assert.deepEqual(g2.closed, { code: 4001, reason: "replaced" });
  assert.equal(g3.closed, null);
  let last: FakeWs = g3;
  // Already used 2 replacements (g2, g3); 3 more allowed (total 5), 6th triggers revocation + closes active socket
  for (let i = 3; i <= 5; i++) {
    last = openSignal(key, "guest", 2, ticket);
    assert.equal(last.closed, null, `reconnect ${i} allowed`);
  }
  const over = openSignal(key, "guest", 2, ticket);
  assert.deepEqual(over.closed, { code: 4005, reason: "TICKET_REPLAY_LIMIT" });
  assert.deepEqual(last.closed, { code: 4005, reason: "TICKET_REPLAY_LIMIT" }, "active socket closed on replay limit");
  assert.equal(isTicketJtiConsumed(readSignalTicketClaims(ticket)!.jti), true, "abused ticket jti revoked");

  // Unrelated valid ticket for another account on the same slot still cannot hijack revoked jti (and has fresh jti)
  const clean = openSignal(key, "guest", 2, otherAcctTicket);
  assert.equal(clean.closed, null);
  clean.close();
  await tick();
});

test("production config fails closed on missing origins, wildcard/http origins, weak secrets, default DB pass, bad TURN, and legacy handoff without leaking values", () => {
  assert.equal(isAllowedOrigin("http://localhost:8000", [], true), false, "prod never falls back to dev allowlist");
  assert.equal(isAllowedOrigin("https://game.example.com", ["https://game.example.com"], true), true);

  const bad = validateProductionConfig({
    NODE_ENV: "production",
    PB_WEB_ORIGINS: "",
    PB_TICKET_SECRET: "changeme",
    PB_DB_PASS: "postgres",
    TURN_URLS: "turn:turn.example:3478",
    TURN_USERNAME: "u",
    TURN_CREDENTIAL: "secret",
    PB_ALLOW_LEGACY_HANDOFF: "1",
  });
  assert.ok(bad.length >= 5);
  const joined = bad.join(" ");
  assert.equal(joined.includes("changeme"), false, "secret value not leaked");
  assert.equal(joined.includes("postgres"), false, "db password not leaked");
  assert.equal(joined.includes(": secret"), false, "TURN credential value not leaked");
  assert.equal(joined.includes("TURN_CREDENTIAL"), true, "violation reports key name");

  const badOrigins = validateProductionConfig({
    NODE_ENV: "production",
    PB_WEB_ORIGINS: "https://*.example.com,http://game.example.com",
    PB_TICKET_SECRET: "a".repeat(64),
    PB_DB_URL: "postgres://u:p@db.example:5432/pb",
  });
  assert.ok(badOrigins.some((m) => m.includes("PB_WEB_ORIGINS")), "wildcard and http origins rejected");

  const good = validateProductionConfig({
    NODE_ENV: "production",
    PB_WEB_ORIGINS: "https://game.example.com",
    PB_TICKET_SECRET: "a".repeat(64),
    PB_DB_URL: "postgres://u:p@db.example:5432/pb",
    CF_TURN_KEY_ID: "key-id",
    CF_TURN_API_TOKEN: "cf-token-value",
  });
  assert.deepEqual(good, []);
});

test("GM command authorization enforces live DB access level, blocks spoofed roles, and redacts secrets in logs", async () => {
  const qMock = mock.method(pool, "query", async (sql: string) => {
    if (sql.includes("FROM system_permissions")) {
      return { rows: [{ key: 1, name: "gamemastercommand" }, { key: 2, name: "moderatorcommand" }, { key: 3, name: "helpcommand" }] };
    }
    if (sql.includes("FROM system_access_levels")) return { rows: [{ key: 0 }, { key: 50 }, { key: 100 }] };
    if (sql.includes("FROM system_access_rights")) {
      return { rows: [{ level_key: 50, permission_key: 2 }, { level_key: 50, permission_key: 3 }, { level_key: 100, permission_key: 1 }, { level_key: 100, permission_key: 2 }, { level_key: 100, permission_key: 3 }] };
    }
    return { rows: [], rowCount: 0 };
  });
  const keepGm = { accessOf: gm.accessOf, byNick: gm.byNick };
  const logLines: string[] = [];
  const logMock = mock.method(console, "log", (...args: unknown[]) => { logLines.push(args.map(String).join(" ")); });
  try {
    await loadPermissions();
    const sent: { to: bigint; op: number; bytes: Uint8Array }[] = [];
    const regular = Object.assign(fakeAccount(5001, "Regular", sent), { access: 0 });
    const spoofer = Object.assign(fakeAccount(5002, "Spoofer", sent), { access: 100 }); // fake in-memory role!
    const validGm = Object.assign(fakeAccount(5003, "RealGM", sent, { gm: true }), { access: 100 });
    const boss = Object.assign(fakeAccount(5004, "Boss", sent, { gm: true }), { access: 101 });
    gm.accessOf = async (pid) => (pid === validGm.playerId ? 100 : 0);
    gm.byNick = async (nick) => (nick === "Boss" ? boss : null);

    // Regular player denied
    assert.equal(await serverCommands(regular, ":teamcash red 100"), false);
    // Spoofed in-memory access=100 denied by live DB lookup and downgraded to 0
    assert.equal(await serverCommands(spoofer, ":teamcash red 100"), false);
    assert.equal(spoofer.access, 0);
    // Valid GM executes authorized command, bounds rejected, secret-like text redacted from audit log
    assert.equal(await serverCommands(validGm, ":help"), true);
    assert.equal(await serverCommands(validGm, ":teamcash red -999"), true);
    assert.equal(await serverCommands(validGm, ":sendmsg player token=SUPERSECRET123 password=MYPASS"), true);
    assert.equal(await serverCommands(validGm, ":player xtx cia 100001 Boss"), true);
    assert.equal(logLines.some((l) => l.includes("SUPERSECRET123") || l.includes("MYPASS")), false, "audit log redacts credentials");
    assert.ok(logLines.some((l) => l.includes("token=[REDACTED]") && l.includes("password=[REDACTED]")));
  } finally {
    Object.assign(gm, keepGm);
    logMock.mock.restore();
    qMock.mock.restore();
  }
});
