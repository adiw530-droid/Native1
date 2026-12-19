import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { defaultServerUrl, setNativeServerUrl } from "../../net/connection.ts";
import { checkEs2022Features } from "../androidBridge.ts";

test("setNativeServerUrl maps https to wss and rejects insecure non-loopback schemes", () => {
  setNativeServerUrl(null);
  assert.equal(defaultServerUrl(), "ws://127.0.0.1:8090");

  setNativeServerUrl("https://pb.example.org/");
  assert.equal(defaultServerUrl(), "wss://pb.example.org");

  assert.throws(() => setNativeServerUrl("http://pb.example.org"), /Unsupported backend URL/);
  assert.throws(() => setNativeServerUrl("javascript:alert(1)"), /Invalid URL|Unsupported backend URL/);

  setNativeServerUrl(null);
});

test("androidBridge never writes auth tokens to localStorage or sessionStorage", () => {
  const src = readFileSync("src/native/androidBridge.ts", "utf8");
  assert.equal(src.includes("localStorage"), false);
  assert.equal(src.includes("sessionStorage"), false);
  assert.equal(src.includes("saveSession"), false);
  assert.equal(src.includes("tokenBytes.fill(0)"), true);
  assert.match(src, /errorName:\s*"INVALID_TOKEN_OR_URL",\s*message:\s*"Format token atau URL server tidak valid\."/);
  assert.match(src, /errorName:\s*"LOBBY_BOOT_ERROR",\s*message:\s*"Gagal membuka lobby PBLabs\."/);
  assert.match(src, /const nonce = activeNonce;\s*activeNonce = "";/);
});

test("controller and boot zero native token on async failure", () => {
  const controllerSrc = readFileSync("src/lobby/core/controller.ts", "utf8");
  assert.match(
    controllerSrc,
    /try\s*\{\s*res = await auth\.connectAndLogin[\s\S]*?\}\s*finally\s*\{\s*if \(this\.deps\.clearTokenAfterAuth\) this\.deps\.token\.fill\(0\);\s*\}/,
  );
  const bootSrc = readFileSync("src/boot.ts", "utf8");
  assert.match(
    bootSrc,
    /if \(nativeHooks\?\.clearTokenAfterAuth\) session\.token\.fill\(0\);/,
  );
});

test("ES2022 probe checks all six required capabilities and fails individually", () => {
  const baseline = checkEs2022Features();
  assert.equal(baseline.supported, true);
  assert.deepEqual(baseline.missing, []);
  assert.deepEqual(baseline.features, {
    bigInt: true,
    promiseAllSettled: true,
    objectHasOwn: true,
    arrayAt: true,
    privateClassFields: true,
    staticClassFields: true,
  });

  const cases: Array<{ name: string; env: Parameters<typeof checkEs2022Features>[0]; label: string }> = [
    { name: "BigInt missing", env: { bigIntType: undefined }, label: "BigInt" },
    { name: "Promise.allSettled missing", env: { promiseAllSettled: undefined }, label: "Promise.allSettled" },
    { name: "Object.hasOwn missing", env: { objectHasOwn: undefined }, label: "Object.hasOwn" },
    { name: "Array.prototype.at missing", env: { arrayAt: undefined }, label: "Array.prototype.at" },
    { name: "Private class fields failing", env: { testPrivateClassFields: () => false }, label: "Private class fields" },
    { name: "Static class fields failing", env: { testStaticClassFields: () => false }, label: "Static class fields" },
  ];

  for (const c of cases) {
    const res = checkEs2022Features(c.env);
    assert.equal(res.supported, false, c.name);
    assert.deepEqual(res.missing, [c.label], c.name);
  }
});


