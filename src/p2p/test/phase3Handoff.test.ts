// Phase 3 P2P host handoff hardening tests:
// hostEpoch ordering, duplicate epoch rejection, deadline expiry, expectedFrom check, and malformed snapshots.
//   node --test src/p2p/test/phase3Handoff.test.ts
import { test } from "node:test";
import assert from "node:assert/strict";
import type { MatchSnapshot } from "../../host/matchCore.ts";
import { HANDOFF_VERSION, HandoffAssembler, encodeHandoff, receiveHandoff, type HandoffEnvelope, type HandoffIn } from "../handoff.ts";

const baseCore: MatchSnapshot = { v: 1, now: 10, rooms: [], assists: [], pendingRespawn: [] } as unknown as MatchSnapshot;

const mkEnv = (overrides: Partial<HandoffEnvelope> = {}): HandoffEnvelope => ({
  v: HANDOFF_VERSION,
  from: 0,
  hostEpoch: 2,
  expiresAt: 100_000,
  core: baseCore,
  bridge: { spawned: [0, 1] },
  ...overrides,
});

const feedAll = async (env: HandoffEnvelope, opts: ConstructorParameters<typeof HandoffAssembler>[0]) => {
  const frames = await encodeHandoff(env);
  const asm = new HandoffAssembler(opts);
  let out: HandoffEnvelope | null = null;
  for (const f of frames) out = (await asm.add({ ...f, from: env.from })) ?? out;
  return out;
};

test("valid handoff with hostEpoch and unexpired deadline is accepted once", async () => {
  const seen = new Set<number>();
  const seenXids = new Set<string>();
  const got = await feedAll(mkEnv(), { minEpoch: 1, expectedFrom: 0, seenEpochs: seen, seenXids, now: 50_000 });
  assert.ok(got);
  assert.equal(got.hostEpoch, 2);
  assert.equal(seen.has(2), true);
  assert.equal(seenXids.size, 1);

  // Duplicate transfer with same epoch must be rejected
  const dup = await feedAll(mkEnv(), { minEpoch: 1, expectedFrom: 0, seenEpochs: seen, seenXids, now: 50_000 });
  assert.equal(dup, null);
});

test("handoff without hostEpoch or expiresAt is rejected in strict (default) mode", async () => {
  const noEpochEnv = mkEnv();
  delete noEpochEnv.hostEpoch;
  assert.equal(await feedAll(noEpochEnv, { now: 50_000 }), null, "missing hostEpoch rejected");

  const noExpEnv = mkEnv();
  delete noExpEnv.expiresAt;
  assert.equal(await feedAll(noExpEnv, { now: 50_000 }), null, "missing expiresAt rejected");
});

test("legacy handoff without epoch/expiresAt works only when strict=false is explicit", async () => {
  const legacyEnv = mkEnv();
  delete legacyEnv.hostEpoch;
  delete legacyEnv.expiresAt;
  const got = await feedAll(legacyEnv, { strict: false, now: 50_000 });
  assert.ok(got);
});

test("backward epoch, duplicate epoch, and replayed transfer id are rejected", async () => {
  const seen = new Set<number>([3]);
  const seenXids = new Set<string>(["replayed_xid_1"]);
  assert.equal(await feedAll(mkEnv({ hostEpoch: 2 }), { minEpoch: 4, now: 50_000 }), null, "backward epoch rejected");
  assert.equal(await feedAll(mkEnv({ hostEpoch: 3 }), { minEpoch: 1, seenEpochs: seen, now: 50_000 }), null, "duplicate epoch rejected");

  const frames = await encodeHandoff(mkEnv({ hostEpoch: 5 }));
  const asm = new HandoffAssembler({ minEpoch: 1, seenXids, now: 50_000 });
  const replay = await asm.add({ ...frames[0], x: "replayed_xid_1", from: 0 });
  assert.equal(replay, null, "replayed xid rejected");
});

test("expired deadline and excessive future deadline are rejected", async () => {
  assert.equal(await feedAll(mkEnv({ expiresAt: 40_000 }), { minEpoch: 1, expectedFrom: 0, now: 50_000 }), null);
  assert.equal(await feedAll(mkEnv({ expiresAt: 50_000 + 120_000 }), { minEpoch: 1, expectedFrom: 0, now: 50_000 }), null);
});

test("frame vs envelope hostEpoch/expiresAt mismatch is rejected", async () => {
  const env = mkEnv({ hostEpoch: 4, expiresAt: 80_000 });
  const frames = await encodeHandoff(env);
  const asm = new HandoffAssembler({ now: 50_000 });
  await assert.rejects(() => asm.add({ ...frames[0], epoch: 5, from: 0 }), /mismatch/);
});

test("unexpected from slot is rejected", async () => {
  await assert.rejects(() => feedAll(mkEnv({ from: 3 }), { minEpoch: 1, expectedFrom: 0, now: 50_000 }), /unexpected from slot/);
});

test("invalid from slot and malformed bridge.spawned are rejected", async () => {
  const invalidFrom = await feedAll(mkEnv({ from: 18 }), { now: 50_000 });
  assert.equal(invalidFrom, null, "out-of-range from slot dropped at frame check");
  await assert.rejects(() => feedAll(mkEnv({ bridge: { spawned: [0, 99] } }), { now: 50_000 }), /not a snapshot/);
});

test("receiveHandoff returns null when frame x id or blob is malformed", async () => {
  const rx: { onHandoff: ((f: HandoffIn) => void) | null } = { onHandoff: null };
  const p = receiveHandoff(rx, 80, { minEpoch: 1, expectedFrom: 0, now: 50_000 });
  rx.onHandoff!({ x: "bad!", i: 0, n: 1, blob: "AAAA", from: 0, epoch: 1, expiresAt: 80_000 });
  rx.onHandoff!({ x: "validxid99", i: 0, n: 1, blob: "not*b64", from: 0, epoch: 1, expiresAt: 80_000 });
  assert.equal(await p, null);
});
