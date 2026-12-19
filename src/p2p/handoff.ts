// Host handoff: the room leader changed on purpose, so the
// old host (its tab still alive) gives the new one the match core's state instead of letting it start a fresh core.
// Carried by the server's /signal route as `handoff` text frames, because that is the one channel the new host has to
// the old one before they share a WebRTC link: the new host opens /signal as a guest of its own slot and listens, the old
// host (on /signal as host) sends. The snapshot is gzip + base64, cut in chunks that fit a signaling message (16 KiB).
import type { MatchSnapshot } from "../host/matchCore.ts";

export const HANDOFF_VERSION = 1;
/** base64 characters per frame (a /signal message is at most 16 KiB, the frame's own fields take < 200 B) */
export const HANDOFF_CHUNK = 12000;
/** a snapshot is not worth more than this once unpacked (a real one is ~50 KB): refuses a hostile or corrupt blob */
const MAX_UNPACKED = 4 * 1024 * 1024;
const MAX_CHUNKS = 16;
const MAX_HANDOFF_TTL_MS = 60_000;

/** what the old host hands over: the core's snapshot and what the new host's bridge needs (src/host/bridge.ts exportState) */
export interface HandoffEnvelope {
  v: number;
  /** the old host's slot */
  from: number;
  /** monotonic host generation (required when strict=true, the production default) */
  hostEpoch?: number;
  /** deadline unix ms after which this snapshot is rejected (required when strict=true) */
  expiresAt?: number;
  core: MatchSnapshot;
  bridge: { spawned: number[] };
}

/** one `handoff` frame, as the old host sends it (`to` = the new leader's slot) and as the new one reads it (server adds `from`) */
export interface HandoffFrame {
  /** transfer id: [A-Za-z0-9_-]{8,64}, one per snapshot (a repeated send keeps it) */
  x: string;
  /** chunk index / chunk count */
  i: number;
  n: number;
  blob: string;
  epoch?: number;
  expiresAt?: number;
}
export type HandoffIn = HandoffFrame & { from?: number };

export interface HandoffOptions {
  /** Reject snapshots missing hostEpoch or expiresAt, or where frame and payload disagree. Defaults to true (fail closed). */
  strict?: boolean;
  /** Reject snapshots with hostEpoch lower than minEpoch */
  minEpoch?: number;
  /** Reject snapshots whose envelope `from` does not match the expected old host slot */
  expectedFrom?: number;
  /** Reject snapshots whose hostEpoch has already been accepted */
  seenEpochs?: Set<number>;
  /** Reject snapshots whose transfer id `x` has already been accepted (replay defense) */
  seenXids?: Set<string>;
  /** Clock override for testing */
  now?: number;
}

export interface HandoffSender { handoff(to: number, f: HandoffFrame): void }
export interface HandoffReceiver { onHandoff: ((f: HandoffIn) => void) | null; /** re-deliver frames that came before the handler */ flush?(): void }

const XID_RE = /^[A-Za-z0-9_-]{8,64}$/;
const B64_RE = /^[A-Za-z0-9+/=]+$/;
const isValidSlot = (v: unknown): v is number => typeof v === "number" && Number.isInteger(v) && v >= 0 && v <= 17;
const isValidEpoch = (v: unknown): v is number => typeof v === "number" && Number.isSafeInteger(v) && v >= 1;
const isValidDeadline = (v: unknown, now: number): v is number =>
  typeof v === "number" && Number.isFinite(v) && v >= now && v <= now + MAX_HANDOFF_TTL_MS;

const b64 = (b: Uint8Array): string => {
  let s = "";
  for (let i = 0; i < b.length; i += 0x8000) s += String.fromCharCode(...b.subarray(i, i + 0x8000));
  return btoa(s);
};
const unb64 = (s: string): Uint8Array => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));

async function pipe(data: Uint8Array, t: CompressionStream | DecompressionStream, limit = Infinity): Promise<Uint8Array> {
  const w = t.writable.getWriter();
  void w.write(data as Uint8Array<ArrayBuffer>).then(() => w.close()).catch(() => {});
  const parts: Uint8Array[] = [];
  let n = 0;
  const r = t.readable.getReader();
  for (;;) {
    const { value, done } = await r.read();
    if (done) break;
    n += value.length;
    if (n > limit) { void r.cancel(); throw new Error("handoff: snapshot too big"); }
    parts.push(value);
  }
  const out = new Uint8Array(n);
  let o = 0;
  for (const p of parts) { out.set(p, o); o += p.length; }
  return out;
}

const newXid = (): string => Array.from(crypto.getRandomValues(new Uint8Array(12)), (b) => b.toString(16).padStart(2, "0")).join("");

/** snapshot -> frames (JSON, gzip, base64, chunks of HANDOFF_CHUNK) */
export async function encodeHandoff(env: HandoffEnvelope): Promise<HandoffFrame[]> {
  const packed = b64(await pipe(new TextEncoder().encode(JSON.stringify(env)), new CompressionStream("gzip")));
  const n = Math.max(1, Math.ceil(packed.length / HANDOFF_CHUNK));
  if (n > MAX_CHUNKS) throw new Error(`handoff: snapshot needs ${n} frames`);
  const x = newXid();
  return Array.from({ length: n }, (_, i) => ({
    x, i, n, blob: packed.slice(i * HANDOFF_CHUNK, (i + 1) * HANDOFF_CHUNK),
    ...(env.hostEpoch !== undefined ? { epoch: env.hostEpoch } : {}),
    ...(env.expiresAt !== undefined ? { expiresAt: env.expiresAt } : {}),
  }));
}

/** Frames of one transfer -> envelope; null while a chunk is missing. Frames of another transfer id restart it (the old
 * host sent a newer snapshot); a repeated chunk is harmless. */
export class HandoffAssembler {
  private x = "";
  private frameEpoch: number | undefined = undefined;
  private frameExpiresAt: number | undefined = undefined;
  private chunks: (string | undefined)[] = [];
  private done = false;
  private readonly opts: HandoffOptions;
  constructor(opts: HandoffOptions = {}) { this.opts = opts; }
  add(f: HandoffIn): Promise<HandoffEnvelope | null> {
    if (this.done) return Promise.resolve(null);
    const strict = this.opts.strict !== false;
    if (typeof f.x !== "string" || !XID_RE.test(f.x)) return Promise.resolve(null);
    if (this.opts.seenXids?.has(f.x)) return Promise.resolve(null);
    if (!Number.isInteger(f.i) || !Number.isInteger(f.n) || f.n < 1 || f.n > MAX_CHUNKS || f.i < 0 || f.i >= f.n) return Promise.resolve(null);
    if (typeof f.blob !== "string" || f.blob.length === 0 || f.blob.length > 16000 || !B64_RE.test(f.blob)) return Promise.resolve(null);
    if (f.from !== undefined && !isValidSlot(f.from)) return Promise.resolve(null);
    const now = this.opts.now ?? Date.now();
    if (strict) {
      if (!isValidEpoch(f.epoch) || !isValidDeadline(f.expiresAt, now)) return Promise.resolve(null);
    } else {
      if (f.expiresAt !== undefined && !isValidDeadline(f.expiresAt, now)) return Promise.resolve(null);
      if (f.epoch !== undefined && !isValidEpoch(f.epoch)) return Promise.resolve(null);
    }
    if (f.epoch !== undefined) {
      if (this.opts.minEpoch !== undefined && f.epoch < this.opts.minEpoch) return Promise.resolve(null);
      if (this.opts.seenEpochs?.has(f.epoch)) return Promise.resolve(null);
    }
    if (f.x !== this.x || this.chunks.length !== f.n) {
      this.x = f.x;
      this.frameEpoch = f.epoch;
      this.frameExpiresAt = f.expiresAt;
      this.chunks = new Array<string | undefined>(f.n).fill(undefined);
    } else if (f.epoch !== this.frameEpoch || f.expiresAt !== this.frameExpiresAt) {
      return Promise.resolve(null);
    }
    this.chunks[f.i] = f.blob;
    if (this.chunks.some((c) => c === undefined)) return Promise.resolve(null);
    this.done = true;
    return decodeHandoff(this.chunks.join(""), this.opts, this.x, this.frameEpoch, this.frameExpiresAt);
  }
}

async function decodeHandoff(
  packed: string,
  opts: HandoffOptions = {},
  xid?: string,
  frameEpoch?: number,
  frameExpiresAt?: number,
): Promise<HandoffEnvelope> {
  const strict = opts.strict !== false;
  const env = JSON.parse(new TextDecoder().decode(await pipe(unb64(packed), new DecompressionStream("gzip"), MAX_UNPACKED))) as HandoffEnvelope;
  if (!env || env.v !== HANDOFF_VERSION || !isValidSlot(env.from) || !env.core || !Array.isArray(env.core.rooms) || !Array.isArray(env.bridge?.spawned) || !env.bridge.spawned.every(isValidSlot)) {
    throw new Error("handoff: not a snapshot of this build");
  }
  if (opts.expectedFrom !== undefined && env.from !== opts.expectedFrom) {
    throw new Error(`handoff: unexpected from slot ${env.from} (expected ${opts.expectedFrom})`);
  }
  const now = opts.now ?? Date.now();
  if (strict) {
    if (!isValidEpoch(env.hostEpoch)) throw new Error("handoff: missing or invalid hostEpoch");
    if (!isValidDeadline(env.expiresAt, now)) throw new Error("handoff: missing, expired, or excessive expiresAt");
    if (frameEpoch !== undefined && env.hostEpoch !== frameEpoch) throw new Error("handoff: frame/payload hostEpoch mismatch");
    if (frameExpiresAt !== undefined && env.expiresAt !== frameExpiresAt) throw new Error("handoff: frame/payload expiresAt mismatch");
  } else {
    if (env.expiresAt !== undefined && !isValidDeadline(env.expiresAt, now)) throw new Error("handoff: snapshot expired");
    if (env.hostEpoch !== undefined && !isValidEpoch(env.hostEpoch)) throw new Error("handoff: invalid hostEpoch");
  }
  if (env.hostEpoch !== undefined) {
    if (opts.minEpoch !== undefined && env.hostEpoch < opts.minEpoch) {
      throw new Error(`handoff: stale hostEpoch ${env.hostEpoch} < ${opts.minEpoch}`);
    }
    if (opts.seenEpochs?.has(env.hostEpoch)) {
      throw new Error(`handoff: duplicate hostEpoch ${env.hostEpoch}`);
    }
    opts.seenEpochs?.add(env.hostEpoch);
  }
  if (xid) opts.seenXids?.add(xid);
  return env;
}

/** Old host: send the snapshot to the new leader. The new leader may not be listening yet (it opens its /signal guest
 * socket when it sees the leader change, as the old host does), and a frame to a slot with no socket is dropped, so the
 * whole transfer repeats every `everyMs` for `forMs` (the receiver dedups by transfer id). */
export async function sendHandoff(sig: HandoffSender, to: number, env: HandoffEnvelope, o: { everyMs?: number; forMs?: number } = {}): Promise<void> {
  const frames = await encodeHandoff(env);
  const every = o.everyMs ?? 300, until = Date.now() + (o.forMs ?? 1200);
  const burst = () => { for (const f of frames) sig.handoff(to, f); };
  burst();
  while (Date.now() + every < until) {
    await new Promise((r) => setTimeout(r, every));
    burst();
  }
}

/** New host: the old host's snapshot, or null after `ms` (old host dead / frozen / on a build without handoff, or a corrupt
 * blob): the caller then does the fresh-core takeover (Fase 1). */
export function receiveHandoff(sig: HandoffReceiver, ms = 2000, opts: HandoffOptions = {}): Promise<HandoffEnvelope | null> {
  return new Promise((resolve) => {
    const asm = new HandoffAssembler(opts);
    const end = (e: HandoffEnvelope | null) => { clearTimeout(t); sig.onHandoff = null; resolve(e); };
    const t = setTimeout(() => end(null), ms);
    sig.onHandoff = (f) => {
      asm.add(f).then((e) => { if (e) end(e); }).catch((err: unknown) => { console.warn("[p2p] handoff refused:", (err as Error).message); end(null); });
    };
    sig.flush?.();
  });
}
