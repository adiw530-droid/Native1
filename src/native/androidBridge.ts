// Android Native WebView bridge adapter: runtime WebGL2/WASM/ES2022 probe, one-shot token handoff,
// and Android lifecycle audio pause/resume integration without altering original PBLabs gameplay or lobby UI.
import { setNativeServerUrl } from "../net/connection.ts";
import type { LoginResult } from "../net/authClient.ts";

export interface NativeBridgeChannel {
  postMessage(message: string): void;
  onmessage: ((event: { data: unknown }) => void) | null;
}

export interface NativeHandoffSession {
  token: Uint8Array;
  username: string;
}

export interface NativeLobbyHooks {
  clearTokenAfterAuth: boolean;
  onAuthAck(res: LoginResult): void;
  onExit(): void;
  registerBgmController(ctrl: { pause: () => void; resume: () => void }): void;
}

export interface RuntimeProbeReport {
  webgl2Supported: boolean;
  wasmSupported: boolean;
  es2022Supported: boolean;
  frontendResourcesReady: boolean;
  rendererInfo: string;
  error: string | null;
}

interface IncomingHandoffMessage {
  type: "AUTH_HANDOFF";
  handoffNonce: string;
  username: string;
  tokenBase64: string;
  wsBaseUrl: string;
}

interface IncomingLifecycleMessage {
  type: "LIFECYCLE";
  action: "pause" | "resume" | "mute" | "unmute";
}

function getBridge(): NativeBridgeChannel | null {
  if (typeof window === "undefined") return null;
  const candidate = (window as unknown as { __pblabsBridge?: unknown }).__pblabsBridge;
  if (!candidate || typeof candidate !== "object") return null;
  const ch = candidate as Partial<NativeBridgeChannel>;
  return typeof ch.postMessage === "function" ? (ch as NativeBridgeChannel) : null;
}

export function isNativeAndroidShell(): boolean {
  return getBridge() !== null;
}

function base64ToBytes(b64: string): Uint8Array {
  const normalized = b64.replace(/-/g, "+").replace(/_/g, "/");
  const padLen = (4 - (normalized.length % 4)) % 4;
  const padded = normalized + "=".repeat(padLen);
  const bin = atob(padded);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

export interface Es2022ProbeEnv {
  bigIntType?: unknown;
  promiseAllSettled?: unknown;
  objectHasOwn?: unknown;
  arrayAt?: unknown;
  testPrivateClassFields?: () => boolean;
  testStaticClassFields?: () => boolean;
}

export interface Es2022ProbeDetail {
  supported: boolean;
  features: {
    bigInt: boolean;
    promiseAllSettled: boolean;
    objectHasOwn: boolean;
    arrayAt: boolean;
    privateClassFields: boolean;
    staticClassFields: boolean;
  };
  missing: string[];
}

function evalPrivateClassField(): boolean {
  try {
    class ProbePrivate {
      #value = 1;
      read(): number {
        return this.#value;
      }
    }
    return new ProbePrivate().read() === 1;
  } catch {
    return false;
  }
}

function evalStaticClassField(): boolean {
  try {
    class ProbeStatic {
      static version = 2022;
    }
    return ProbeStatic.version === 2022;
  } catch {
    return false;
  }
}

export function checkEs2022Features(env: Es2022ProbeEnv = {}): Es2022ProbeDetail {
  const bigInt =
    typeof ("bigIntType" in env ? env.bigIntType : (typeof BigInt !== "undefined" ? BigInt : undefined)) === "function";
  const promiseAllSettled =
    typeof ("promiseAllSettled" in env ? env.promiseAllSettled : Promise?.allSettled) === "function";
  const objectHasOwn =
    typeof ("objectHasOwn" in env ? env.objectHasOwn : Object?.hasOwn) === "function";
  const arrayAt =
    typeof ("arrayAt" in env ? env.arrayAt : Array?.prototype?.at) === "function";
  const privateClassFields = (env.testPrivateClassFields ?? evalPrivateClassField)();
  const staticClassFields = (env.testStaticClassFields ?? evalStaticClassField)();

  const features = {
    bigInt,
    promiseAllSettled,
    objectHasOwn,
    arrayAt,
    privateClassFields,
    staticClassFields,
  };
  const missing: string[] = [];
  if (!bigInt) missing.push("BigInt");
  if (!promiseAllSettled) missing.push("Promise.allSettled");
  if (!objectHasOwn) missing.push("Object.hasOwn");
  if (!arrayAt) missing.push("Array.prototype.at");
  if (!privateClassFields) missing.push("Private class fields");
  if (!staticClassFields) missing.push("Static class fields");

  return { supported: missing.length === 0, features, missing };
}

function checkEs2022Support(): boolean {
  return checkEs2022Features().supported;
}

async function checkWasmSupport(): Promise<boolean> {
  try {
    if (typeof WebAssembly !== "object" || typeof WebAssembly.instantiate !== "function") return false;
    // Minimal valid WASM module exporting f(): i32 returning 42
    const bytes = new Uint8Array([
      0x00, 0x61, 0x73, 0x6d, 0x01, 0x00, 0x00, 0x00,
      0x01, 0x04, 0x01, 0x60, 0x00, 0x00,
      0x03, 0x02, 0x01, 0x00,
      0x07, 0x05, 0x01, 0x01, 0x66, 0x00, 0x00,
      0x0a, 0x06, 0x01, 0x04, 0x00, 0x41, 0x2a, 0x0b,
    ]);
    const inst = await WebAssembly.instantiate(bytes);
    const fn = inst.instance.exports.f as (() => number) | undefined;
    return typeof fn === "function" && fn() === 42;
  } catch {
    return false;
  }
}

function checkWebGl2Support(): { ok: boolean; renderer: string; error: string | null } {
  try {
    const canvas = document.createElement("canvas");
    canvas.width = 16;
    canvas.height = 16;
    const gl = canvas.getContext("webgl2", { failIfMajorPerformanceCaveat: false });
    if (!gl) {
      return { ok: false, renderer: "", error: "Konteks WebGL2 tidak tersedia pada perangkat/WebView ini." };
    }
    const maxTex = gl.getParameter(gl.MAX_TEXTURE_SIZE) as number;
    const dbg = gl.getExtension("WEBGL_debug_renderer_info");
    const renderer = dbg
      ? String(gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) || gl.getParameter(gl.RENDERER) || "WebGL2")
      : String(gl.getParameter(gl.RENDERER) || "WebGL2");
    const ok = typeof maxTex === "number" && maxTex >= 2048;
    const lose = gl.getExtension("WEBGL_lose_context");
    lose?.loseContext();
    return {
      ok,
      renderer,
      error: ok ? null : `WebGL2 MAX_TEXTURE_SIZE terlalu kecil (${String(maxTex)}).`,
    };
  } catch (e) {
    return { ok: false, renderer: "", error: e instanceof Error ? e.message : "Inisialisasi WebGL2 gagal." };
  }
}

export async function probeRuntimeCompatibility(): Promise<RuntimeProbeReport> {
  const es2022 = checkEs2022Support();
  const wasm = await checkWasmSupport();
  const gl = checkWebGl2Support();
  const domReady =
    Boolean(document.getElementById("app")) &&
    Boolean(document.getElementById("hud")) &&
    Boolean(document.getElementById("crosshair")) &&
    Boolean(document.getElementById("blocker"));

  const errors: string[] = [];
  if (!es2022) errors.push("ES2022 tidak didukung sepenuhnya.");
  if (!wasm) errors.push("WebAssembly gagal diinstansiasi.");
  if (!gl.ok) errors.push(gl.error ?? "WebGL2 gagal diinisialisasi.");
  if (!domReady) errors.push("Struktur DOM frontend PBLabs tidak lengkap.");

  return {
    webgl2Supported: gl.ok,
    wasmSupported: wasm,
    es2022Supported: es2022,
    frontendResourcesReady: domReady,
    rendererInfo: gl.renderer,
    error: errors.length > 0 ? errors.join(" ") : null,
  };
}

export function startNativeAndroidSession(
  openLobbyFn: (session: NativeHandoffSession, hooks: NativeLobbyHooks) => void,
  onFatal: (err: unknown) => void,
): void {
  const bridge = getBridge();
  if (!bridge) {
    onFatal(new Error("Android WebMessage bridge tidak tersedia."));
    return;
  }

  let handoffConsumed = false;
  let activeNonce = "";
  let pausedByLifecycle = false;
  let bgmCtrl: { pause: () => void; resume: () => void } | null = null;

  const pauseAllMedia = (paused: boolean) => {
    pausedByLifecycle = paused;
    if (paused) bgmCtrl?.pause();
    else bgmCtrl?.resume();
    for (const el of document.querySelectorAll("audio, video")) {
      const media = el as HTMLMediaElement;
      if (paused) {
        if (!media.paused) {
          media.dataset.pbPausedByNative = "1";
          media.pause();
        }
      } else if (media.dataset.pbPausedByNative === "1") {
        delete media.dataset.pbPausedByNative;
        void media.play().catch(() => {});
      }
    }
  };

  bridge.onmessage = (event: { data: unknown }) => {
    if (typeof event.data !== "string") return;
    let parsed: unknown;
    try {
      parsed = JSON.parse(event.data);
    } catch {
      return;
    }
    if (!parsed || typeof parsed !== "object") return;
    const msg = parsed as Record<string, unknown>;

    if (msg.type === "LIFECYCLE") {
      const lc = msg as unknown as IncomingLifecycleMessage;
      if (lc.action === "pause" || lc.action === "mute") pauseAllMedia(true);
      else if (lc.action === "resume" || lc.action === "unmute") pauseAllMedia(false);
      return;
    }

    if (msg.type === "AUTH_HANDOFF") {
      if (handoffConsumed) {
        bridge.postMessage(
          JSON.stringify({
            type: "AUTH_RESULT",
            handoffNonce: String(msg.handoffNonce ?? ""),
            ok: false,
            error: -1,
            errorName: "HANDOFF_ALREADY_CONSUMED",
            message: "Token handoff satu kali sudah digunakan.",
          }),
        );
        return;
      }

      const handoff = msg as Partial<IncomingHandoffMessage>;
      if (
        typeof handoff.handoffNonce !== "string" ||
        !handoff.handoffNonce ||
        typeof handoff.username !== "string" ||
        !handoff.username ||
        typeof handoff.tokenBase64 !== "string" ||
        !handoff.tokenBase64 ||
        typeof handoff.wsBaseUrl !== "string" ||
        !handoff.wsBaseUrl
      ) {
        bridge.postMessage(
          JSON.stringify({
            type: "AUTH_RESULT",
            handoffNonce: String(handoff.handoffNonce ?? ""),
            ok: false,
            error: -2,
            errorName: "INVALID_HANDOFF_PAYLOAD",
            message: "Payload AUTH_HANDOFF tidak valid.",
          }),
        );
        return;
      }

      let tokenBytes: Uint8Array;
      try {
        setNativeServerUrl(handoff.wsBaseUrl);
        tokenBytes = base64ToBytes(handoff.tokenBase64);
      } catch {
        bridge.postMessage(
          JSON.stringify({
            type: "AUTH_RESULT",
            handoffNonce: handoff.handoffNonce,
            ok: false,
            error: -3,
            errorName: "INVALID_TOKEN_OR_URL",
            message: "Format token atau URL server tidak valid.",
          }),
        );
        return;
      }

      handoffConsumed = true;
      activeNonce = handoff.handoffNonce;
      // Putuskan referensi string token sesegera mungkin agar tidak tertahan di objek pesan.
      (msg as { tokenBase64?: string }).tokenBase64 = "";

      const hooks: NativeLobbyHooks = {
        clearTokenAfterAuth: true,
        onAuthAck(res: LoginResult) {
          const nonce = activeNonce;
          activeNonce = "";
          bridge.postMessage(
            JSON.stringify({
              type: "AUTH_RESULT",
              handoffNonce: nonce,
              ok: res.ok,
              error: res.error,
              errorName: res.errorName,
              playerId: res.playerId.toString(),
              username: res.username,
            }),
          );
        },
        onExit() {
          activeNonce = "";
          tokenBytes.fill(0);
          bridge.postMessage(JSON.stringify({ type: "USER_EXIT" }));
        },
        registerBgmController(ctrl) {
          bgmCtrl = ctrl;
          if (pausedByLifecycle) ctrl.pause();
        },
      };

      try {
        openLobbyFn({ token: tokenBytes, username: handoff.username }, hooks);
      } catch (e) {
        const nonce = activeNonce;
        activeNonce = "";
        tokenBytes.fill(0);
        bridge.postMessage(
          JSON.stringify({
            type: "AUTH_RESULT",
            handoffNonce: nonce,
            ok: false,
            error: -4,
            errorName: "LOBBY_BOOT_ERROR",
            message: "Gagal membuka lobby PBLabs.",
          }),
        );
        onFatal(e);
      }
    }
  };

  void probeRuntimeCompatibility()
    .then((report) => {
      bridge.postMessage(JSON.stringify({ type: "PROBE_RESULT", ...report }));
    })
    .catch((err) => {
      bridge.postMessage(
        JSON.stringify({
          type: "PROBE_RESULT",
          webgl2Supported: false,
          wasmSupported: false,
          es2022Supported: false,
          frontendResourcesReady: false,
          rendererInfo: "",
          error: err instanceof Error ? err.message : "Probe runtime WebView gagal.",
        }),
      );
    });
}
