// /signal ticket: proof that a /signal socket belongs to the account sitting in that slot of that
// battle. Server.Game mints it at PRESTARTBATTLE and hands it only to that account's own /tcp session (a WebSocket text
// frame, outside the PB stream: game/roomHandlers.ts handlePreStartBattle); the client sends it as the first /signal frame
// ({t:"auth", ticket}). Format: base64url("pblabs.signal.<room key>.<slot>.<playerId>.<expiry unix s>.<jti>") + "." + base64url(HMAC-SHA256).
// The secret is random per process (one Cloud Run instance holds both Game and /signal) and never leaves the server,
// EXCEPT across VPSes: PB_TICKET_SECRET (config.ticketSecret) pins it, so the Auth that mints the enter ticket and the
// Game on another host that checks it agree. Every node of one deployment must carry the same value.
// No dependency besides node:crypto: the P2P tests (src/p2p/test) import it to mint their own tickets.
//
// Enter ticket, same MAC: the Auth mints it on a successful LOGIN and hands it to that /tcp session
// ({t:"enterTicket", pid, ticket} text frame, auth/authServer.ts handleLogin); the client sends it as {t:"enter", ticket} on
// the Game socket before USER_ENTER (web/wsSocket.ts), and the Game only enters the account the ticket names. Body
// "pblabs.enter.<playerId>.<expiry unix s>.<jti>": never parses as a /signal ticket and vice versa.
import { createHmac, randomBytes, timingSafeEqual } from "node:crypto";
import { config } from "../config.ts";

/** PB_TICKET_SECRET as bytes: hex when it is an even-length hex string, its UTF-8 bytes otherwise. Both ends run the
 *  same rule, so the encoding never has to be agreed on separately. */
const fromEnv = (): Buffer | null => {
  const s = config.ticketSecret;
  if (!s) return null;
  const b = /^[0-9a-fA-F]+$/.test(s) && s.length % 2 === 0 ? Buffer.from(s, "hex") : Buffer.from(s, "utf8");
  return b.length ? b : null;
};
let secret = fromEnv() ?? randomBytes(32);
if (config.ticketSecret) console.log(`[web] ticket secret from PB_TICKET_SECRET (${secret.length} B, shared across nodes)`);
/** Only for tools/signal-server.ts (the P2P tests share the secret with it); the game server keeps its random one. */
export function setSignalTicketSecret(s: string | Buffer): void { secret = Buffer.from(s); }

export const TICKET_ISS = "pblabs";
/** 30 min: covers a battle and reconnects while reducing exposure of a leaked ticket */
export const SIGNAL_TICKET_TTL_MS = 30 * 60 * 1000;
/** 1 hour: matches prod WS session cap and limits replay window */
export const ENTER_TICKET_TTL_MS = 60 * 60 * 1000;

const MAX_CONSUMED_JTIS = 50_000;
const consumedJtis = new Map<string, number>();

function pruneConsumedJtis(now: number): void {
  if (consumedJtis.size < 1000) return;
  for (const [jti, exp] of consumedJtis) {
    if (exp <= now) consumedJtis.delete(jti);
  }
  while (consumedJtis.size >= MAX_CONSUMED_JTIS) {
    const oldest = consumedJtis.keys().next().value;
    if (!oldest) break;
    consumedJtis.delete(oldest);
  }
}

/** Marks a ticket jti as used until expMs. Returns false if it was already consumed (replay). */
export function consumeTicketJti(jti: string, expMs: number, now = Date.now()): boolean {
  if (!jti) return false;
  pruneConsumedJtis(now);
  const existing = consumedJtis.get(jti);
  if (existing !== undefined && existing > now) return false;
  consumedJtis.set(jti, expMs);
  return true;
}

export function isTicketJtiConsumed(jti: string, now = Date.now()): boolean {
  const exp = consumedJtis.get(jti);
  if (exp === undefined) return false;
  if (exp <= now) { consumedJtis.delete(jti); return false; }
  return true;
}

export function clearConsumedTicketJtis(): void { consumedJtis.clear(); }

const newJti = () => randomBytes(12).toString("base64url");
const mac = (body: string) => createHmac("sha256", secret).update(body).digest();

function mint(claims: string, ttlMs: number, now: number): string {
  const expSec = Math.floor((now + ttlMs) / 1000);
  const body = Buffer.from(`${claims}.${expSec}.${newJti()}`).toString("base64url");
  return `${body}.${mac(body).toString("base64url")}`;
}

/** The decoded body when the MAC is ours, else null (expiry is checked by the caller's pattern). */
function open(ticket: unknown): string | null {
  if (typeof ticket !== "string" || ticket.length > 256) return null;
  const [body, sig, extra] = ticket.split(".");
  if (!body || !sig || extra !== undefined) return null;
  const want = mac(body), got = Buffer.from(sig, "base64url");
  if (got.length !== want.length || !timingSafeEqual(got, want)) return null;
  return Buffer.from(body, "base64url").toString();
}

export function mintSignalTicket(key: string, slot: number, playerId: bigint, ttlMs = SIGNAL_TICKET_TTL_MS, now = Date.now()): string {
  return mint(`${TICKET_ISS}.signal.${key}.${slot}.${playerId}`, ttlMs, now);
}

export interface SignalTicket { key: string; slot: number; playerId: bigint; exp: number }
export interface SignalTicketClaims extends SignalTicket { iss: string; aud: "signal"; jti: string }

/** Full validated claims of a /signal ticket (including iss, aud, jti), or null if invalid/expired. */
export function readSignalTicketClaims(ticket: unknown, now = Date.now()): SignalTicketClaims | null {
  const m = /^([a-z0-9_-]+)\.signal\.([0-9a-f]{1,8}-[0-9a-f]{1,8})\.(\d{1,2})\.(\d{1,20})\.(\d{1,12})\.([A-Za-z0-9_-]{8,32})$/.exec(open(ticket) ?? "");
  if (!m || m[1] !== TICKET_ISS) return null;
  const slot = Number(m[3]);
  if (!Number.isInteger(slot) || slot < 0 || slot > 17) return null;
  const exp = Number(m[5]) * 1000;
  if (exp <= now) return null;
  return { iss: m[1], aud: "signal", key: m[2], slot, playerId: BigInt(m[4]), exp, jti: m[6] };
}

/** The ticket's core claims when its MAC is ours and it has not expired, else null. */
export function readSignalTicket(ticket: unknown, now = Date.now()): SignalTicket | null {
  const c = readSignalTicketClaims(ticket, now);
  return c ? { key: c.key, slot: c.slot, playerId: c.playerId, exp: c.exp } : null;
}

export function mintEnterTicket(playerId: bigint, ttlMs = ENTER_TICKET_TTL_MS, now = Date.now()): string {
  return mint(`${TICKET_ISS}.enter.${playerId}`, ttlMs, now);
}

export interface EnterTicketClaims { iss: string; aud: "enter"; playerId: bigint; exp: number; jti: string }

/** Full validated claims of an enter ticket (including iss, aud, jti), or null if invalid/expired. */
export function readEnterTicketClaims(ticket: unknown, now = Date.now()): EnterTicketClaims | null {
  const m = /^([a-z0-9_-]+)\.enter\.(\d{1,20})\.(\d{1,12})\.([A-Za-z0-9_-]{8,32})$/.exec(open(ticket) ?? "");
  if (!m || m[1] !== TICKET_ISS) return null;
  const exp = Number(m[3]) * 1000;
  if (exp <= now) return null;
  return { iss: m[1], aud: "enter", playerId: BigInt(m[2]), exp, jti: m[4] };
}

/** The playerId an unexpired enter ticket of ours names, else null. */
export function readEnterTicket(ticket: unknown, now = Date.now()): bigint | null {
  return readEnterTicketClaims(ticket, now)?.playerId ?? null;
}
