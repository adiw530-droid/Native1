// Runtime config, read from the same files the C# servers use so both backends agree:
//   server/runtime/Config/Settings.ini   (ConfigLoader: [Database], [Server] Test/ConnectionThrottleSeconds/ConfigId,
//                                         [Essentials] MinUserSize/MaxUserSize, [Internal] UpdateIntervalPlayersServer)
//   server/runtime/Data/ServerConfig.json (ServerConfigJSON: ClientVersion, AccessUFL, Enable*, ChannelOnlyGM)
//   server/runtime/Data/Events/Play.json  (EventPlaytimeXML: running event -> LOGIN_ACK features bit 0x100)
//   server/.env.local                     (PB_DB_*, PB_ADVERTISE_HOST), overridden by process.env
import { readFileSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const SERVER_DIR = path.resolve(fileURLToPath(new URL("..", import.meta.url)));

function readEnvFile(file: string): Record<string, string> {
  if (!existsSync(file)) return {};
  const out: Record<string, string> = {};
  for (const line of readFileSync(file, "utf8").split(/\r?\n/)) {
    const m = /^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/.exec(line);
    if (m && !line.trimStart().startsWith("#")) out[m[1]] = m[2];
  }
  return out;
}

/** Tiny INI reader: section -> key -> value (C# ConfigEngine semantics: `Key = Value`, `;` comments). */
export function parseIni(text: string): Record<string, Record<string, string>> {
  const out: Record<string, Record<string, string>> = {};
  let sec = "";
  for (const raw of text.split(/\r?\n/)) {
    const line = raw.trim();
    if (!line || line.startsWith(";") || line.startsWith("#")) continue;
    const s = /^\[(.+)\]$/.exec(line);
    if (s) { sec = s[1]; out[sec] ??= {}; continue; }
    const eq = line.indexOf("=");
    if (eq > 0) (out[sec] ??= {})[line.slice(0, eq).trim()] = line.slice(eq + 1).trim();
  }
  return out;
}

const fileEnv = readEnvFile(path.join(SERVER_DIR, ".env.local"));
const env = (k: string, d = ""): string => process.env[k] ?? fileEnv[k] ?? d;
// The C# servers run in Docker (TZ=UTC): DateTime.Now there is UTC. Same local clock here (PB_TZ overrides).
process.env.TZ = env("PB_TZ", "UTC");
const resolveServerPath = (p: string) => (path.isAbsolute(p) ? p : path.resolve(SERVER_DIR, p));

const CONFIG_DIR = resolveServerPath(env("PB_CONFIG_DIR", "./runtime/Config"));
const DATA_DIR = resolveServerPath(env("PB_DATA_DIR", "./runtime/Data"));
const ini = parseIni(readFileSync(path.join(CONFIG_DIR, "Settings.ini"), "utf8"));
const iniGet = (sec: string, k: string, d: string) => ini[sec]?.[k] ?? d;
const iniBool = (sec: string, k: string, d: boolean) => iniGet(sec, k, String(d)).toLowerCase() === "true";
const iniInt = (sec: string, k: string, d: number) => Number.parseInt(iniGet(sec, k, String(d)), 10);

export interface ServerConfigJson {
  ConfigId: number;
  ClientVersion: string;
  AccessUFL: boolean;
  UserFileList: string;
  ChannelOnlyGM: boolean;
  EnableClan: boolean;
  EnableTicket: boolean;
  EnableTags: boolean;
  EnablePlaytime: boolean;
  EnableMissions: boolean;
}

function loadServerConfig(configId: number): ServerConfigJson {
  const doc = JSON.parse(readFileSync(path.join(DATA_DIR, "ServerConfig.json"), "utf8")) as { Server: Record<string, string>[] };
  const row = doc.Server.find((s) => Number(s.ConfigId) === configId);
  if (!row) throw new Error(`ServerConfig.json: no ConfigId ${configId}`);
  const b = (k: string) => String(row[k]).toLowerCase() === "true";
  return {
    ConfigId: configId, ClientVersion: row.ClientVersion, AccessUFL: b("AccessUFL"), UserFileList: row.UserFileList,
    ChannelOnlyGM: b("ChannelOnlyGM"), EnableClan: b("EnableClan"), EnableTicket: b("EnableTicket"),
    EnableTags: b("EnableTags"), EnablePlaytime: b("EnablePlaytime"), EnableMissions: row.EnableMissions === undefined ? true : b("EnableMissions"),
  };
}

export interface PlaytimeEvent { id: number; begin: number; ended: number; priority: boolean; period: boolean }

function loadPlaytimeEvents(): PlaytimeEvent[] {
  const file = path.join(DATA_DIR, "Events", "Play.json");
  if (!existsSync(file)) return [];
  const doc = JSON.parse(readFileSync(file, "utf8")) as { List?: { Event?: { Id: number; Begin: number; Ended: number; Priority?: boolean; Period?: boolean }[] } };
  return (doc.List?.Event ?? []).map((e) => ({ id: e.Id, begin: e.Begin, ended: e.Ended, priority: !!e.Priority, period: !!e.Period }));
}

const configId = iniInt("Server", "ConfigId", 1);

export const config = {
  serverDir: SERVER_DIR,
  configDir: CONFIG_DIR,
  intervalEnterRoomAfterKickSeconds: iniInt("Internal", "IntervalEnterRoomAfterKickSeconds", 30),
  dataDir: DATA_DIR,
  /** PB_DB_URL (postgres://user:pass@host:port/db, e.g. the Supabase pooler) replaces host/port/name/user/pass below. */
  dbUrl: env("PB_DB_URL", ""),
  /** PB_DB_SSL=1: TLS to Postgres (Supabase, public Cloud SQL); PB_DB_SSL_STRICT=1 also verifies the certificate chain. */
  dbSsl: env("PB_DB_SSL", "") === "1",
  dbSslStrict: env("PB_DB_SSL_STRICT", "") === "1",
  db: {
    host: env("PB_DB_HOST", iniGet("Database", "Host", "127.0.0.1").replace(/^localhost$/, "127.0.0.1")),
    port: Number(env("PB_DB_PORT", iniGet("Database", "Port", "5433"))),
    database: env("PB_DB_NAME", iniGet("Database", "Name", "pb")),
    user: env("PB_DB_USER", iniGet("Database", "User", "postgres")),
    password: env("PB_DB_PASS", iniGet("Database", "Pass", "postgres")),
  },
  /** TS Auth listener. 39190 is the .NET Auth (Docker); the TS one runs beside it until F6. */
  authHost: env("PB_TS_AUTH_HOST", "0.0.0.0"),
  authPort: Number(env("PB_TS_AUTH_PORT", "39290")),
  /** TS Game listeners, one per system_servers game row id 1..3 (.NET uses 39191-39193). */
  gameHost: env("PB_TS_GAME_HOST", "0.0.0.0"),
  gamePortBase: Number(env("PB_TS_GAME_PORT_BASE", "39290")),
  /** HTTP/WebSocket front for the browser (web/webServer.ts): /tcp, /signal, /api. */
  webHost: env("PB_WEB_HOST", "0.0.0.0"),
  webPort: Number(env("PB_WEB_PORT", env("PORT", "8090"))), // PORT: injected by Cloud Run
  /** extra exact origins allowed by CORS (/api) and the WS upgrade, comma list (prod front, e.g. https://<project>.web.app) */
  webOrigins: env("PB_WEB_ORIGINS", "").split(",").map((s) => s.trim()).filter(Boolean),
  /** PB_TRUST_PROXY=1: client IP = last X-Forwarded-For entry (appended by the Cloud Run front end), not the socket peer */
  trustProxy: env("PB_TRUST_PROXY", "") === "1",
  /** PB_NO_TCP=1: no raw TCP listeners for Auth/Game (39290-39293); the browser still reaches them over WS /tcp */
  noTcp: env("PB_NO_TCP", "") === "1",
  /** PB_IDLE_KICK_MIN=N: drop a session with no player input for N min (keep-alive and room-list polling do not count),
   * never during a battle. 0 = off: only the 10 min no-packet timeout of TcpSession. */
  idleKickMin: Number(env("PB_IDLE_KICK_MIN", "0")) || 0,
  /** per-WebSocket message bucket (burst, sustained/s) and concurrent WebSockets per non-loopback IP */
  webMsgBurst: Number(env("PB_WEB_MSG_BURST", "300")),
  webMsgPerSec: Number(env("PB_WEB_MSG_PER_SEC", "150")),
  webMaxConnPerIp: Number(env("PB_WEB_MAX_CONN_PER_IP", "32")),
  /** per-session PB packet bucket of TcpSession (burst, sustained/s), counted before the decrypt: one WS message can carry thousands of frames
   * [RECRIADO: the web client sends a few per second, 17 at most at once (3666 per slot)] */
  pktBurst: Number(env("PB_PKT_BURST", "60")),
  pktPerSec: Number(env("PB_PKT_PER_SEC", "30")),
  /** PB_LOG_QUIET=1: hide the lines that repeat on every login (attendance / login-gift goods missing from the catalog): each
   *  distinct one is shown once per process, then silent (src/logFilter.ts). Default off, so dev keeps the full log. */
  logQuiet: env("PB_LOG_QUIET", "") === "1",
  /** PB_LOG_HIDE=<regex>: with PB_LOG_QUIET=1, also hide every line that matches this regex (use a|b for several). */
  logHide: env("PB_LOG_HIDE", ""),
  /** SChannelXML.Apply: PB_ADVERTISE_HOST replaces system_servers.host. */
  advertiseHost: env("PB_ADVERTISE_HOST", ""),
  /** PB_TICKET_SECRET=<hex or text>: HMAC secret of the enter/signal tickets (web/signalTicket.ts). One Postgres shared
   *  by several VPSes means the Auth that mints the login ticket and the Game that checks it are different processes,
   *  so every node must run the same value. Empty = a random per-process secret (single node, unchanged). */
  ticketSecret: env("PB_TICKET_SECRET", ""),
  /** PB_GAME_SERVER_IDS=1,4,5: the system_servers rows THIS process hosts (an add-on VPS sets only its own ids; the
   *  entry VPS keeps the listeners it already has). Empty = fall back to PB_NODE_GATEWAY, then to the rows that carry
   *  no gateway (the entry node, and every row of a single-node deployment). */
  gameServerIds: env("PB_GAME_SERVER_IDS", "").split(",").map((s) => Number.parseInt(s.trim(), 10)).filter((n) => Number.isInteger(n) && n >= 1),
  /** PB_NODE_GATEWAY=ws://<this VPS>:<web port>: host the rows whose system_servers.gateway says this address. The
   *  alternative to PB_GAME_SERVER_IDS when the placement lives entirely in the shared config. */
  nodeGateway: env("PB_NODE_GATEWAY", "").replace(/\/+$/, ""),
  /** PB_NODE_ID=addon-1: label of this process in the logs (cosmetic). */
  nodeId: env("PB_NODE_ID", ""),
  testMode: iniBool("Server", "Test", false),
  throttleSeconds: iniInt("Server", "ConnectionThrottleSeconds", 0),
  minUserSize: iniInt("Essentials", "MinUserSize", 4),
  maxUserSize: iniInt("Essentials", "MaxUserSize", 16),
  minPassSize: iniInt("Essentials", "MinPassSize", 4),
  updateIntervalPlayersServer: iniInt("Internal", "UpdateIntervalPlayersServer", 2),
  server: loadServerConfig(configId),
  /** [Others] UdpType (PRESTART), Match UDP port advertised in 5130 */
  udpType: iniInt("Others", "UdpType", 3),
  matchPort: Number(env("PB_MATCH_PORT", "40009")),
  maxExpReward: iniInt("Internal", "MaxExpReward", 1000),
  maxGoldReward: iniInt("Internal", "MaxGoldReward", 1000),
  maxCashReward: iniInt("Internal", "MaxCashReward", 1000),
  winCashPerBattle: iniBool("Internal", "WinCashPerBattle", false),
  showCashReceiveWarn: iniBool("Internal", "ShowCashReceiveWarn", false),
  maxLatency: iniInt("Internal", "MaxLatency", 0),
  maxRepeatLatency: iniInt("Internal", "MaxRepeatLatency", 0),
  maxBuyItemDays: iniInt("Internal", "MaxBuyItemDays", 0),
  maxBuyItemUnits: iniInt("Internal", "MaxBuyItemUnits", 0),
  minCreateRank: iniInt("Internal", "MinCreateRank", 0),
  minCreateGold: iniInt("Internal", "MinCreateGold", 0),
  maxActiveClans: iniInt("Internal", "MaxActiveClans", 0),
  playtimeEvents: loadPlaytimeEvents(),
  /** chat / report / vote rules of [RECRIADO: the originals are rank 7 (report) and ConfigLoader.MinRankVote]. */
  reportMinRank: Number(env("PB_REPORT_MIN_RANK", "3")),
  reportTickets: Number(env("PB_REPORT_TICKETS", "3")),
  voteMinRank: Number(env("PB_VOTE_MIN_RANK", "5")),
};

const WEAK_SECRETS = new Set(["", "changeme", "change-me", "secret", "default", "password", "postgres", "test", "example", "dev"]);

export function isProductionEnv(source: Record<string, string | undefined> = process.env): boolean {
  return source.NODE_ENV === "production" || source.PB_ENV === "production";
}

function isValidHttpsOrigin(origin: string): boolean {
  if (!origin || origin.includes("*") || origin.endsWith("/")) return false;
  try {
    const u = new URL(origin);
    return u.protocol === "https:" && u.pathname === "/" && !u.search && !u.hash && u.origin === origin;
  } catch {
    return false;
  }
}

/** Validates mandatory production security settings. Returns safe violation messages without secret values. */
export function validateProductionConfig(source: Record<string, string | undefined> = process.env): string[] {
  if (!isProductionEnv(source)) return [];
  const errors: string[] = [];

  const origins = (source.PB_WEB_ORIGINS ?? "").split(",").map((s) => s.trim()).filter(Boolean);
  if (origins.length === 0) {
    errors.push("PB_WEB_ORIGINS is required in production (dev allowlist fallback disabled)");
  } else if (origins.some((o) => !isValidHttpsOrigin(o))) {
    errors.push("PB_WEB_ORIGINS entries must be exact https:// origins without wildcards or paths");
  }

  const secret = (source.PB_TICKET_SECRET ?? "").trim();
  const isHex = /^[0-9a-fA-F]+$/.test(secret) && secret.length % 2 === 0;
  const secretBytes = isHex ? secret.length / 2 : Buffer.byteLength(secret, "utf8");
  if (!secret || WEAK_SECRETS.has(secret.toLowerCase()) || secretBytes < 32) {
    errors.push("PB_TICKET_SECRET must be set to a strong non-default secret (>= 32 bytes) in production");
  }

  const dbUrl = (source.PB_DB_URL ?? "").trim();
  const dbPass = (source.PB_DB_PASS ?? "").trim();
  if (!dbUrl && (!dbPass || WEAK_SECRETS.has(dbPass.toLowerCase()))) {
    errors.push("PB_DB_URL or a non-default PB_DB_PASS is required in production");
  }

  const turnUrls = (source.TURN_URLS ?? "").trim();
  const turnUser = (source.TURN_USERNAME ?? "").trim();
  const turnCred = (source.TURN_CREDENTIAL ?? "").trim();
  if (turnUrls) {
    if (!turnUser || !turnCred || WEAK_SECRETS.has(turnCred.toLowerCase()) || turnCred.length < 12) {
      errors.push("TURN_USERNAME and a strong non-default TURN_CREDENTIAL are required when TURN_URLS is set in production");
    }
  }
  const cfKey = (source.CF_TURN_KEY_ID ?? "").trim();
  const cfTok = (source.CF_TURN_API_TOKEN ?? "").trim();
  if ((cfKey && !cfTok) || (!cfKey && cfTok)) {
    errors.push("CF_TURN_KEY_ID and CF_TURN_API_TOKEN must both be configured together");
  }
  if (source.PB_ALLOW_LEGACY_HANDOFF === "1") {
    errors.push("PB_ALLOW_LEGACY_HANDOFF is forbidden in production");
  }

  return errors;
}

export function assertProductionConfig(source: Record<string, string | undefined> = process.env): void {
  const errors = validateProductionConfig(source);
  if (errors.length > 0) {
    throw new Error(`Production config invalid:\n- ${errors.join("\n- ")}`);
  }
}

/** DateTimeUtil.Now + "0000" as uint, local time like the C# server. */
export function yyMMdd0000(d = new Date()): number {
  const p = (n: number) => String(n).padStart(2, "0");
  return Number(`${p(d.getFullYear() % 100)}${p(d.getMonth() + 1)}${p(d.getDate())}0000`);
}

/** EventPlaytimeXML.GetRunningEvent (priority event wins). */
export function runningPlaytimeEvent(now = new Date()): PlaytimeEvent | null {
  const date = yyMMdd0000(now);
  let active: PlaytimeEvent | null = null;
  for (const e of config.playtimeEvents) {
    const b = Math.floor(e.begin / 10000) * 10000, en = Math.floor(e.ended / 10000) * 10000;
    if (b <= date && date < en && (!active || (e.priority && !active.priority))) {
      active = e;
      if (e.priority) break;
    }
  }
  return active;
}