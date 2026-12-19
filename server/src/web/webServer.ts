// The one HTTP/WebSocket front of the TS servers (port 8090):
//   ws://HOST:PORT/tcp?target=auth|game<N>          -> 1 WebSocket = 1 PB session, straight into Auth/Game (no TCP hop)
//   ws://HOST:PORT/signal?room=&role=&slot=         -> WebRTC signaling of the leader-hosted match (signal.ts)
//   GET  /health                                    -> JSON with live session counts
//   GET  /api/nodes                                 -> centralized server/channel config + the gateway of each VPS
//   POST /api/kick                                  -> drop one live Game session (cross-VPS duplicate login)
//   POST /api/register, POST /api/login             -> account HTTP API (bcrypt + Postgres, ./accounts)
import http from "node:http";
import type net from "node:net";
import { createHash, timingSafeEqual } from "node:crypto";
import { WebSocketServer } from "ws";
import { config, isProductionEnv } from "../config.ts";
import { pool, systemServers, systemChannels, onlineCounts } from "../db.ts";
import { handleSignal, signalStats, warmTurn } from "./signal.ts";
import { credentialsSchema } from "./accounts/validation.ts";
import { registerAccount, loginAccount, AccountApiError } from "./accounts/accounts.ts";
import { isRateLimited } from "./accounts/rateLimit.ts";
import { WsSocket } from "./wsSocket.ts";
import { IpCap } from "./guard.ts";

/** target name ("auth", "game1".."game3") -> session acceptor of that server */
export type Acceptors = Record<string, (sock: net.Socket) => void>;

const log = (msg: string) => console.log(`${new Date().toISOString()} [web] ${msg}`);
const live = { tcp: 0 };

// Own table, does not touch the server's accounts schema. Holds the real password hash for the web account flow;
// accounts.password stays a throwaway value since the game server only authenticates by token.
export async function ensureAccountSchema(): Promise<void> {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS account_api_credentials (
      username varchar(16) PRIMARY KEY,
      password_hash text NOT NULL,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now()
    )
  `);
}

// Dev callers from loopback or private RFC1918 LAN on Vite ports 8000/8001 are allowed ONLY outside production when PB_WEB_ORIGINS is empty.
// In production, empty PB_WEB_ORIGINS fails closed (returns false); configured PB_WEB_ORIGINS requires exact match.
const DEV_LOCAL_ORIGIN_RE = /^https?:\/\/(localhost|127\.0\.0\.1|\[::1\]|10\.\d{1,3}\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}):800[01]$/;
export const isAllowedOrigin = (
  origin: string,
  extra: readonly string[] = config.webOrigins,
  prod = isProductionEnv(),
): boolean => {
  if (extra.length > 0) return extra.includes(origin);
  if (prod) return false;
  return DEV_LOCAL_ORIGIN_RE.test(origin);
};

/** Client IP: the socket peer, or with PB_TRUST_PROXY the last X-Forwarded-For entry (the hop Cloud Run itself saw;
 * earlier entries are whatever the caller sent). Feeds the per-IP cap, the /api rate limit and the Auth throttle. */
export function clientIp(req: http.IncomingMessage, trustProxy = config.trustProxy): string {
  const xff = req.headers["x-forwarded-for"];
  const last = trustProxy ? (Array.isArray(xff) ? xff.join(",") : xff ?? "").split(",").map((x) => x.trim()).filter(Boolean).pop() : undefined;
  return last ?? req.socket.remoteAddress ?? "";
}

function setApiCors(req: http.IncomingMessage, res: http.ServerResponse): void {
  const origin = req.headers.origin;
  if (origin && isAllowedOrigin(origin)) {
    res.setHeader("Access-Control-Allow-Origin", origin);
    res.setHeader("Vary", "Origin");
  }
  res.setHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
}

async function readJsonBody(req: http.IncomingMessage): Promise<unknown> {
  const chunks: Buffer[] = [];
  let size = 0;
  for await (const chunk of req) {
    chunks.push(chunk as Buffer);
    size += (chunk as Buffer).length;
    if (size > 1024) throw new AccountApiError(413, "body too large");
  }
  const raw = Buffer.concat(chunks).toString("utf8") || "{}";
  try {
    return JSON.parse(raw);
  } catch {
    throw new AccountApiError(400, "invalid JSON body");
  }
}

function sendJson(res: http.ServerResponse, status: number, body: unknown): void {
  res.writeHead(status, { "content-type": "application/json" });
  res.end(JSON.stringify(body));
}

/** POST /api/kick: the caller is another node of this deployment (PB_TICKET_SECRET, which all of them share) or, when
 *  no secret is configured, this machine only. */
function isTrustedNode(req: http.IncomingMessage): boolean {
  const secret = config.ticketSecret;
  if (secret) {
    const got = req.headers["x-pb-node"];
    if (typeof got !== "string" || got.length === 0 || got.length > 256) return false;
    const hGot = createHash("sha256").update(got, "utf8").digest();
    const hSecret = createHash("sha256").update(secret, "utf8").digest();
    return timingSafeEqual(hGot, hSecret);
  }
  const ip = clientIp(req);
  return ip === "127.0.0.1" || ip === "::1" || ip === "::ffff:127.0.0.1";
}

async function handleApi(req: http.IncomingMessage, res: http.ServerResponse, pathname: string): Promise<void> {
  const ip = clientIp(req) || "unknown";
  try {
    if (req.method === "POST" && pathname === "/api/register") {
      if (isRateLimited(`register:${ip}`)) throw new AccountApiError(429, "too many requests, slow down");
      const body = credentialsSchema.parse(await readJsonBody(req));
      sendJson(res, 201, await registerAccount(body.username, body.password, body.email));
      return;
    }
    if (req.method === "POST" && pathname === "/api/login") {
      if (isRateLimited(`login:${ip}`)) throw new AccountApiError(429, "too many requests, slow down");
      const body = credentialsSchema.parse(await readJsonBody(req));
      sendJson(res, 200, await loginAccount(body.username, body.password));
      return;
    }
    if (req.method === "GET" && pathname === "/api/nodes") {
      // The centralized config of a multi-VPS deployment, read from the shared Postgres so every node answers the same
      // list: which system_servers row lives where (gateway), and its channels with the live counts. The client uses
      // `gateway` to open /tcp and /signal on the VPS that owns the row (src/net/gateway.ts); empty = this entry node.
      const [servers, channels, counts] = await Promise.all([systemServers(), systemChannels(), onlineCounts()]);
      sendJson(res, 200, {
        ok: true,
        node: config.nodeId || null,
        nodes: servers.map((s) => ({
          serverId: s.id, host: config.advertiseHost || s.host, port: s.port, type: s.type, state: s.state,
          gateway: s.gateway || "", name: s.name || "", category: s.category || "",
          maxPlayers: s.maxPlayers, channelPlayers: s.channelPlayers,
          players: counts.servers.get(s.id) ?? 0,
          channels: channels.filter((c) => c.serverId === s.id).map((c) => ({
            id: c.id, type: c.type, maxRooms: c.maxRooms, players: counts.channels.get(`${c.serverId}:${c.id}`) ?? 0,
          })),
        })),
      });
      return;
    }
    if (req.method === "GET" && pathname === "/api/landing") {
      // Public landing-page data (src/ui/accountScreen.ts hero): live online count, top clans (system_clan),
      // most active players (player_stat_basics joined to accounts.nickname; there is no per-match history
      // table, so "recent matches" reads the aggregate match totals), featured weapon stats
      // (system_item_statistics) and the game modes each map offers (system_map_matches, keyed by mapId).
      const q = async (sql: string, fallback: unknown[] = []) => {
        try { return (await pool.query(sql)).rows; } catch { return fallback; }
      };
      const [onlineRows, clans, players, weapons, mapModes] = await Promise.all([
        q(`SELECT count(*)::int AS n FROM accounts WHERE online`),
        q(`SELECT id, name, rank, point, exp, matches, match_wins, logo FROM system_clan ORDER BY point DESC, exp DESC LIMIT 10`),
        q(`SELECT a.nickname, a.rank, s.total_matches, s.total_kills, s.kills_count, s.deaths_count, s.headshots_count, s.mvp_count
             FROM player_stat_basics s JOIN accounts a ON a.player_id = s.owner_id
             ORDER BY s.total_matches DESC, s.total_kills DESC LIMIT 10`),
        q(`SELECT item_id, name, damage, fire_delay, range, bullet_loaded, bullet_total FROM system_item_statistics
             ORDER BY random() LIMIT 12`),
        q(`SELECT map_id, string_agg(DISTINCT mode_name, ',' ORDER BY mode_name) AS modes FROM system_map_matches GROUP BY map_id`),
      ]);
      sendJson(res, 200, {
        ok: true,
        online: Number(onlineRows[0]?.n ?? 0),
        clans,
        players,
        weapons,
        mapModes: Object.fromEntries(mapModes.map((r: { map_id: number; modes: string }) => [r.map_id, String(r.modes ?? "").split(",").filter(Boolean)])),
        generatedAt: new Date().toISOString(),
      });
      return;
    }
    if (req.method === "POST" && pathname === "/api/kick") {
      // The Auth of the entry node reaches the session that lives on another VPS. Guarded by PB_TICKET_SECRET (the
      // secret every node already shares) and, without one, by loopback only: an open kick endpoint would be a griefing tool.
      if (!isTrustedNode(req)) { sendJson(res, 403, { error: "forbidden" }); return; }
      const body = await readJsonBody(req) as { pid?: unknown };
      if (typeof body.pid !== "string" || !/^\d{1,20}$/.test(body.pid)) throw new AccountApiError(400, "pid required");
      const { kickGameSession } = await import("../game/gameServer.ts");
      sendJson(res, 200, { kicked: kickGameSession(BigInt(body.pid)) });
      return;
    }
    sendJson(res, 404, { error: "not found" });
  } catch (err) {
    if (err instanceof AccountApiError) {
      sendJson(res, err.status, { error: err.message });
      return;
    }
    if (err && typeof err === "object" && "issues" in err) {
      sendJson(res, 400, { error: "validation failed", details: (err as { issues: unknown }).issues });
      return;
    }
    console.error(err);
    sendJson(res, 500, { error: "internal error" });
  }
}

export async function startWebServer(acceptors: Acceptors, host = config.webHost, port = config.webPort): Promise<http.Server> {
  const httpServer = http.createServer((req, res) => {
    const url = new URL(req.url ?? "/", "http://x");
    if (url.pathname === "/health") {
      res.writeHead(200, { "content-type": "application/json", "cache-control": "no-store" });
      res.end(JSON.stringify({ ok: true }));
      return;
    }
    if (url.pathname.startsWith("/api/")) {
      setApiCors(req, res);
      if (req.method === "OPTIONS") { res.writeHead(204); res.end(); return; }
      void handleApi(req, res, url.pathname);
      return;
    }
    res.writeHead(404, { "content-type": "text/plain" });
    res.end("web front: use ws /tcp?target=auth|game<N>, /signal?room=&role=&slot=, GET /api/nodes or POST /api/register|login|kick\n");
  });

  // maxPayload: a PB frame / UDP datagram / signaling message is far below 64 KiB (ws defaults to 100 MiB)
  const wss = new WebSocketServer({ noServer: true, perMessageDeflate: false, maxPayload: 64 * 1024 });
  const ipCap = new IpCap(config.webMaxConnPerIp);
  httpServer.on("upgrade", (req, socket, head) => {
    const url = new URL(req.url ?? "/", "http://x");
    const target = url.searchParams.get("target") ?? "";
    const refuse = (line = "404 Not Found") => { socket.write(`HTTP/1.1 ${line}\r\nConnection: close\r\n\r\n`); socket.destroy(); };
    const ip = clientIp(req);
    const known = url.pathname === "/signal" || (url.pathname === "/tcp" && acceptors[target]);
    if (!known) { refuse(); return; }
    // Reject cross-origin browser WebSocket upgrades not in the allowlist; no Origin header = non-browser client (native/CLI/tests)
    const origin = req.headers.origin;
    if (origin && !isAllowedOrigin(origin)) { log(`ws origin refused: ${origin}`); refuse("403 Forbidden"); return; }
    if (!ipCap.acquire(ip)) { log(`too many connections from ${ip}`); refuse("429 Too Many Requests"); return; }
    socket.once("close", () => ipCap.release(ip));
    if (url.pathname === "/signal") {
      wss.handleUpgrade(req, socket, head, (ws) => handleSignal(ws, url, log));
    } else if (url.pathname === "/tcp" && acceptors[target]) {
      const accept = acceptors[target];
      wss.handleUpgrade(req, socket, head, (ws) => {
        live.tcp++;
        const sock = new WsSocket(ws, ip);
        sock.on("close", () => live.tcp--);
        accept(sock as unknown as net.Socket);
      });
    } else {
      refuse();
    }
  });

  await new Promise<void>((resolve, reject) => {
    httpServer.once("error", reject);
    httpServer.listen(port, host, () => resolve());
  });
  log(`listening on ${host}:${port} (tcp targets: ${Object.keys(acceptors).join(", ")})`);
  warmTurn(log);
  return httpServer;
}