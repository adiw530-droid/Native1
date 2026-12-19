import type { Input } from "./input";
import { PB_KEYS } from "./keymap";
import { ICON, RADIO_ICONS, SLOT_ICONS } from "./virtual-icons";

/**
 * Touchscreen controls for the PB web client.
 *
 * Design goals
 * - Mobile gaming layout: fixed joystick (bottom-left) with AIM above it and DUAL / LASER beside it,
 *   look-by-drag on any free spot of the screen (left AND right), big FIRE cluster (bottom-right).
 * - NEVER blocks the game UI under it: the root is pointer-events:none, there is no full-screen
 *   "look area" element. Look / joystick gestures are read from document-level pointer events and
 *   they are ignored whenever the finger lands on a real UI element (button, link, input,
 *   cursor:pointer, [data-vkm-ignore]) outside the controls.
 * - Mobile never gets Pointer Lock, so while playing we switch Input into touch-lock mode
 *   (input.setTouchLock) – the game gates look / fire / chat on `input.locked`.
 * - Menu button opens the game's ESC menu, "LANJUT" closes it.
 * - Custom layout: tombol gear (baris kiri-atas) membuka editor. Pemain menggeser, memperbesar /
 *   memperkecil, atau menyembunyikan tiap tombol (termasuk analog). Hasilnya tersimpan di
 *   localStorage dan dipakai lagi pada sesi berikutnya. Lihat bagian "CUSTOM LAYOUT" di bawah.
 */

export interface VirtualGameHandle {
  isEscMenuOpen?: boolean;
  closeEscMenu?: () => void;
  quickTurn?: () => void;
}

let activeGameHandle: VirtualGameHandle | null = null;

/** Registers the active Game instance for virtual controls without exposing window.__pb. */
export function setActiveGameHandle(game: VirtualGameHandle | null): void {
  activeGameHandle = game;
}

export interface VirtualKeyMappingOptions {
  sensitivityX?: number;
  sensitivityY?: number;
  invertY?: boolean;
  /** Joystick base diameter in px (before scale). */
  joystickSize?: number;
  /** 0..1: stick travel below this is ignored. */
  deadzone?: number;
  /** 0..1: per-axis threshold to press W/A/S/D. */
  directionThreshold?: number;
  /** @deprecated Diabaikan: menu radio (Z/X/C + nomor) selalu tampil. */
  showRadio?: boolean;
  showControls?: boolean;
  /** Button opacity 0.25..1 (default 0.8). */
  opacity?: number;
  /** UI scale 0.7..1.5 (default 1). */
  scale?: number;
  /** Vibrate on button press where supported (default true). */
  haptics?: boolean;
  /**
   * Hide game HUD widgets that sit under the on-screen buttons (default FALSE).
   * Off by default: it also hides the minimap / score when a button covers them.
   * When enabled, add `data-vkm-keep` to an HUD element to never hide it.
   */
  hideHudUnderControls?: boolean;
  /** CSS selector of the game HUD root (default "#pbhud"). */
  hudSelector?: string;
  /** Pemain boleh mengatur tata letak tombol sendiri (default true). */
  customizable?: boolean;
  /** Kunci localStorage untuk menyimpan tata letak pemain (default "pb.vkm.layout.v1"). */
  storageKey?: string;
}

interface ButtonConfig {
  /** aria-label */
  label: string;
  /** Inner HTML (icon + tiny caption). */
  html: string;
  className?: string;
  key?: string;
  mouse?: number;
  /** Keep the key / button down while the finger is down. Default: short tap. */
  hold?: boolean;
  /** Dragging this button also moves the camera (FIRE). */
  look?: boolean;
  /** Works even while paused / collapsed (MENU). */
  always?: boolean;
  onTap?: () => void;
  /** Offset from bottom-right in px (before scale). */
  br?: { x: number; y: number; size: number };
  /** Id unik: kalau diisi, tombol ini bisa diatur pemain (pindah / ukuran / sembunyi). */
  id?: string;
  /** Tombol inti: boleh dipindah / diperbesar tapi tidak boleh disembunyikan. */
  core?: boolean;
}

/** Pengaturan satu tombol oleh pemain. x / y = pecahan lebar / tinggi layar, s = skala ukuran. */
interface ItemLayout {
  x: number;
  y: number;
  s: number;
  hidden: boolean;
}

const DEFAULT_STORAGE_KEY = "pb.vkm.layout.v1";

const clamp = (v: number, min: number, max: number) =>
  Math.max(min, Math.min(max, v));

const TAP_MS = 70;
const ITEM_SCALE_MIN = 0.5;
const ITEM_SCALE_MAX = 2;

/**
 * Cara tombol radio mengirim key ke game:
 *  "event"   = keydown / keyup sungguhan di document (sama seperti menekan keyboard di desktop)
 *  "virtual" = Input.setVirtualKey (sama seperti tombol senjata 1-6)
 * Kalau menu radio tidak terbuka dengan satu mode, coba mode yang lain.
 */
const RADIO_KEY_MODE: "event" | "virtual" = "event";

/** Panel radio di layar menutup sendiri setelah sekian ms tanpa disentuh. */
const RADIO_UI_TIMEOUT_MS = 6000;

/** Nomor pilihan tiap menu radio, urutan sama dengan PB_KEYS.radio (Z, X, C). */
const RADIO_OPTIONS: string[][] = [
  ["1", "2", "3", "4", "5", "6", "7", "8", "0"], // Z
  ["1", "2", "3", "4", "5", "6", "7", "8", "0"], // X
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], // C
];

/** On-screen button sizes in px (before scale): FIRE large, Q medium, everything else normal. */
const BTN = { large: 96, medium: 60, normal: 52 } as const;

type PopoverElement = HTMLElement & {
  showPopover?: () => void;
  hidePopover?: () => void;
};

/** "KeyG" -> "G", "Digit5" -> "5", "NumpadAdd" -> "Add", "Equal" -> "=" */
const keyLabel = (code: string): string => {
  const special: Record<string, string> = { Equal: "=", Minus: "-", Space: "SPC", Backquote: "`", Backslash: "\\", Slash: "/", Period: ".", Comma: ",", Semicolon: ";", Quote: "'", BracketLeft: "[", BracketRight: "]" };
  return special[code] ?? code.replace(/^(Key|Digit|Numpad|Arrow)/, "");
};

/** Elements a finger must never "steal" from the page. */
const INTERACTIVE =
  'button, a, input, select, textarea, label, summary, [role="button"], [contenteditable="true"], [data-vkm-ignore]';

export class VirtualKeyMapping {
  private root: HTMLDivElement | null = null;
  private style: HTMLStyleElement | null = null;
  private hud: HTMLDivElement | null = null;
  private ghost: HTMLDivElement | null = null;
  private joy: HTMLDivElement | null = null;
  private stick: HTMLDivElement | null = null;
  private sendBtn: HTMLButtonElement | null = null;
  private radioRow: HTMLDivElement | null = null;
  private radioNums: HTMLDivElement | null = null;
  /** Satu baris di pojok kiri atas: sistem (Menu, Skor, Chat) · senjata (T, G) · radio. */
  private topBar: HTMLDivElement | null = null;
  private radioTimer = 0;

  private abort: AbortController | null = null;
  private chatTimer = 0;

  // Gesture tracking (document level)
  private joyPointer: number | null = null;
  private joyCenter = { x: 0, y: 0 };
  private lookPointers = new Map<number, { x: number; y: number }>();

  // Anything that must be released on blur / pause / destroy
  private releasers = new Set<() => void>();

  private enabled = false;
  private destroyed = false;
  private playing = false;
  private paused = false;
  private collapsed = false;

  private sensitivityX: number;
  private sensitivityY: number;
  private invertY: boolean;
  private joystickSize: number;
  private deadzone: number;
  private directionThreshold: number;
  private showControls: boolean;
  private opacity: number;
  private uiScale: number;
  private haptics: boolean;
  private hideHudUnderControls: boolean;
  private hudSelector: string;

  // Custom layout (diatur pemain)
  private storageKey: string;
  private customizable: boolean;
  private defaults: { opacity: number; scale: number };
  private layout: Record<string, ItemLayout> = {};
  private editables = new Map<string, { el: HTMLElement; label: string; core: boolean }>();
  private editing = false;
  private selected: string | null = null;
  private snapshot: { items: Record<string, ItemLayout>; opacity: number; scale: number } | null = null;
  private panel: HTMLDivElement | null = null;

  /** Fallback menu state when no game handle is registered. */
  private localMenu = false;

  private hudHidden = new Set<Element>();
  private hudTick = 0;
  private stateSig = "";
  private wasActive = false;
  private joyCaptured = false;
  private origRequestLock: ((...args: unknown[]) => unknown) | null = null;
  /** Until this time the game's menu state may lag behind our own open / close request. */
  private menuIntentUntil = 0;

  private readonly keys = {
    forward: PB_KEYS.forward[0],
    back: PB_KEYS.back[0],
    left: PB_KEYS.left[0],
    right: PB_KEYS.right[0],
    jump: PB_KEYS.jump[0],
    crouch: PB_KEYS.crouch[0],
    walk: PB_KEYS.walk[0],
    reload: PB_KEYS.reload[0],
    lastWeapon: PB_KEYS.lastWeapon[0],
    drop: PB_KEYS.drop[0],
    action: PB_KEYS.action[0],
    extension: PB_KEYS.extension[0],
    extension2: PB_KEYS.extension2[0],
    /** Ganti senjata (T): PB_KEYS.change dari keymap.ts, fallback keyboard T. */
    dualWeapon:
      (PB_KEYS as unknown as Record<string, string[] | undefined>).change?.[0] ??
      (PB_KEYS as unknown as Record<string, string[] | undefined>).dualWeapon?.[0] ??
      "KeyT",
    scoreboard: PB_KEYS.scoreboard[0],
  };

  constructor(
    private readonly input: Input,
    options: VirtualKeyMappingOptions = {},
  ) {
    this.sensitivityX = options.sensitivityX ?? 1.15;
    this.sensitivityY = options.sensitivityY ?? 0.95;
    this.invertY = options.invertY ?? false;

    this.joystickSize = options.joystickSize ?? 135;
    this.deadzone = clamp(options.deadzone ?? 0.16, 0, 0.9);
    this.directionThreshold = clamp(options.directionThreshold ?? 0.3, 0.05, 0.95);

    this.showControls = options.showControls ?? true;

    this.opacity = clamp(options.opacity ?? 0.8, 0.25, 1);
    this.uiScale = clamp(options.scale ?? 1, 0.7, 1.5);
    this.haptics = options.haptics ?? true;
    this.hideHudUnderControls = options.hideHudUnderControls ?? false;
    this.hudSelector = options.hudSelector ?? "#pbhud";

    this.storageKey = options.storageKey ?? DEFAULT_STORAGE_KEY;
    this.customizable = options.customizable ?? true;
    this.defaults = { opacity: this.opacity, scale: this.uiScale };
    if (this.customizable) this.loadLayout();
  }

  // ==========================================================
  // PUBLIC API
  // ==========================================================

  mount(): void {
    if (this.root || this.destroyed) return;

    this.abort = new AbortController();

    this.blockPointerLock();

    this.createStyle();
    this.createUI();
    this.applyVars();
    this.bindGlobalEvents();

    this.enabled = true;

    // Touch has no Pointer Lock: the "Click to Play" blocker is dismissed by our own tap.
    const blocker = document.getElementById("blocker");
    if (!blocker || blocker.classList.contains("hidden")) {
      this.startPlay();
    } else {
      this.syncState();
    }

    this.chatTimer = window.setInterval(() => {
      this.syncState();
      this.syncWithGame();

      this.watchdog();

      // HUD can be rebuilt by the game: rescan about every 640 ms
      if (++this.hudTick % 8 === 0) this.scanHud();
    }, 80);
  }

  destroy(): void {
    if (this.destroyed) return;

    this.destroyed = true;
    this.enabled = false;
    this.playing = false;

    window.clearInterval(this.chatTimer);
    this.abort?.abort();
    this.abort = null;

    this.releaseAll();
    this.input.setTouchLock(false);
    this.clearHud();
    this.restorePointerLock();

    document.documentElement.style.touchAction = "";
    document.documentElement.style.overscrollBehavior = "";

    this.root?.remove();
    this.style?.remove();

    this.root = null;
    this.style = null;
    this.hud = null;
    this.ghost = null;
    this.joy = null;
    this.stick = null;
    this.sendBtn = null;
    this.panel = null;
    this.editing = false;
    this.selected = null;
    this.snapshot = null;
    this.editables.clear();
  }

  setEnabled(enabled: boolean): void {
    this.enabled = enabled;

    if (!enabled) {
      this.releaseAll();
    }

    this.input.setTouchLock(enabled && this.playing && !this.paused && !this.editing);
    this.syncState();
  }

  setSensitivity(x: number, y = x): void {
    this.sensitivityX = clamp(x, 0.1, 4);
    this.sensitivityY = clamp(y, 0.1, 4);
  }

  setInvertY(value: boolean): void {
    this.invertY = value;
  }

  setOpacity(value: number): void {
    this.opacity = clamp(value, 0.25, 1);
    this.applyVars();
  }

  setScale(value: number): void {
    this.uiScale = clamp(value, 0.7, 1.5);
    this.applyVars();
  }

  /** Hide / show every on-screen button (joystick + look keep working). */
  setCollapsed(value: boolean): void {
    this.collapsed = value;
    this.syncState();
  }

  /**
   * MENU button = the Escape key. Closed -> opens the game's ESC menu,
   * open -> closes it. No separate "resume" button.
   */
  toggleMenu(): void {
    if (!this.playing || this.destroyed) return;

    this.hardReset();

    if (this.paused) {
      this.closeMenu();
    } else {
      this.openMenu();
    }
  }

  /** Open the game's ESC menu (touch equivalent of leaving Pointer Lock). */
  pause(): void {
    if (this.playing && !this.paused) this.openMenu();
  }

  /** Close the game's ESC menu. */
  resume(): void {
    if (this.playing && this.paused) this.closeMenu();
  }

  private openMenu(): void {
    this.localMenu = true;
    this.menuIntentUntil = performance.now() + 500;
    this.setMenuOpen(true);

    // game.ts listens to pointerlockchange and opens the ESC menu when the pointer is free
    document.dispatchEvent(new Event("pointerlockchange"));
  }

  private closeMenu(): void {
    this.localMenu = false;
    this.menuIntentUntil = performance.now() + 500;

    // 1) the game's own "locked again while the ESC menu is up -> close it" path
    this.fakePointerLockChange();

    // 2) fallback: the game's Escape handler. Skipped when step 1 already closed the menu,
    //    otherwise a toggle-style Escape handler would re-open it right away.
    const g = this.game();
    if (!g || g.isEscMenuOpen) this.tapKeyEvent("Escape");

    this.setMenuOpen(false);

    // 3) last resort: still open after the events -> close it directly
    window.setTimeout(() => {
      const g = this.game();

      if (this.destroyed || !g?.isEscMenuOpen) return;

      try {
        g.closeEscMenu?.();
      } catch {
        // ignore
      }
    }, 150);
  }

  /** Controls follow the menu: hidden + touch-lock off while it is open. */
  private setMenuOpen(open: boolean): void {
    this.paused = open;

    // Menu game terbuka saat editor aktif: editor dibatalkan supaya tidak saling menimpa
    if (open && this.editing) this.exitEditor(false);

    this.releaseAll();
    this.input.setTouchLock(this.enabled && this.playing && !open && !this.editing);
    this.syncState();

    // The game's menu may live in the top layer too: be the LAST layer so MENU stays reachable
    if (open) {
      window.setTimeout(() => {
        if (!this.destroyed && this.paused) this.attachRoot(true);
      }, 80);
    }
  }

  /**
   * Touch mode never uses the real Pointer Lock. If the game (menu "LANJUT", chat, a click on
   * the canvas...) asks for it anyway, the browser freezes clientX / clientY and shows
   * "... has control of your pointer": the joystick and every button then stop matching the
   * finger. While the controls are enabled, requestPointerLock becomes a harmless no-op.
   */
  private blockPointerLock(): void {
    const proto = Element.prototype as unknown as {
      requestPointerLock?: (...args: unknown[]) => unknown;
    };

    if (typeof proto.requestPointerLock !== "function" || this.origRequestLock) return;

    const orig = proto.requestPointerLock;
    const self = this;

    this.origRequestLock = orig;

    proto.requestPointerLock = function (this: Element, ...args: unknown[]) {
      if (self.enabled && !self.destroyed) return Promise.resolve();
      return orig.apply(this, args);
    };

    // A lock that is already active (taken before mount) is released once, quietly.
    if (document.pointerLockElement) {
      try {
        document.exitPointerLock();
      } catch {
        // ignore
      }
    }
  }

  private restorePointerLock(): void {
    if (!this.origRequestLock) return;

    (Element.prototype as unknown as {
      requestPointerLock?: (...args: unknown[]) => unknown;
    }).requestPointerLock = this.origRequestLock;

    this.origRequestLock = null;
  }

  /** Self-heal: a joystick whose finger is gone (lost pointerup) never stays stuck. */
  private watchdog(): void {
    if (this.joyPointer === null || !this.joyCaptured || !this.ghost) return;

    let held = false;

    try {
      held = this.ghost.hasPointerCapture(this.joyPointer);
    } catch {
      // ignore
    }

    if (!held) this.resetJoystick();
  }

  /** Registered Game instance from main.ts, if any. */
  private game(): VirtualGameHandle | null {
    return activeGameHandle;
  }

  private fakePointerLockChange(): void {
    try {
      Object.defineProperty(document, "pointerLockElement", {
        configurable: true,
        get: () => document.body,
      });

      document.dispatchEvent(new Event("pointerlockchange"));
    } finally {
      // restore the real (prototype) getter
      delete (document as unknown as Record<string, unknown>).pointerLockElement;
    }
  }

  /**
   * Follow the game's REAL menu state, however it changed (MENU button, the menu's own
   * buttons, a keyboard Esc...), so the controls can never disagree with the game.
   */
  private syncWithGame(): void {
    if (!this.playing || !this.enabled) return;

    const g = this.game();
    const open = g ? !!g.isEscMenuOpen : this.localMenu;

    if (open === this.paused) return;

    // Our own open / close request is still travelling through the game: do not let the
    // lagging game state flip us back (that flapping reset the analog over and over).
    if (performance.now() < this.menuIntentUntil) return;

    this.setMenuOpen(open);
  }

  /** Drop every held key / pointer and every visual "pressed" state. */
  private hardReset(): void {
    this.releaseAll();

    this.root
      ?.querySelectorAll(".vkm-on")
      .forEach((el) => el.classList.remove("vkm-on"));

    this.attachRoot();
    this.applyVars();
  }

  // ==========================================================
  // STATE
  // ==========================================================

  private get active(): boolean {
    return (
      this.enabled &&
      this.playing &&
      !this.paused &&
      !this.destroyed &&
      !this.editing &&
      !this.input.chatOpen
    );
  }

  private startPlay(): void {
    if (this.playing) return;

    this.playing = true;
    this.paused = false;

    document.getElementById("blocker")?.classList.add("hidden");

    this.input.setTouchLock(true);
    this.syncState();

    // Tombol inti (gear / menu / analog) yang tersimpan di luar layar (ukuran layar berubah): kembalikan
    window.setTimeout(() => this.rescueCore(), 400);
  }

  /**
   * Chat / menu opened or closed (by our buttons, the game, or the keyboard): every transition
   * starts from a clean slate, so no stale pointer, key or "pressed" look survives into the next
   * state and the analog never follows a dead finger. Also called right before a touch is
   * handled, so a transition the 150 ms timer has not seen yet can never wipe a fresh touch.
   */
  private syncTransition(): void {
    const nowActive = this.active;

    if (nowActive === this.wasActive) return;

    this.wasActive = nowActive;

    this.releaseAll();

    this.root
      ?.querySelectorAll(".vkm-on")
      .forEach((el) => el.classList.remove("vkm-on"));
  }

  private syncState(): void {
    const root = this.root;
    if (!root) return;

    root.classList.toggle("vkm-off", !this.enabled);
    root.classList.toggle("vkm-idle", !this.playing);
    root.classList.toggle("vkm-paused", this.playing && this.paused);
    root.classList.toggle("vkm-collapsed", this.collapsed);
    root.classList.toggle("vkm-chat", this.input.chatOpen);
    root.classList.toggle("vkm-editing", this.editing);

    this.syncTransition();

    if (this.input.chatOpen) this.positionSend();

    // The game may bring "Click to Play" back after the menu closes: it would swallow every touch
    if (this.playing && !this.paused) {
      document.getElementById("blocker")?.classList.add("hidden");
    }

    // Controls shown / hidden -> HUD under them hides / comes back right away
    const sig = [
      this.enabled,
      this.playing,
      this.paused,
      this.collapsed,
      this.input.chatOpen,
      this.editing,
    ].join();

    if (sig !== this.stateSig) {
      this.stateSig = sig;
      this.scanHud();
    }
  }

  // ==========================================================
  // HUD UNDER THE CONTROLS
  // ==========================================================

  private clearHud(): void {
    for (const el of this.hudHidden) el.classList.remove("vkm-under");
    this.hudHidden.clear();
  }

  /**
   * Hide HUD widgets that are (mostly) covered by an on-screen button, so the game HUD
   * does not show through / clutter behind the controls. Big containers are walked into,
   * small widgets are hidden whole when >= 25% of them is covered.
   */
  private scanHud(): void {
    const root = this.root;

    if (!root) return;

    if (!this.hideHudUnderControls) {
      this.clearHud();
      return;
    }

    const hudRoot = document.querySelector(this.hudSelector);
    const showing =
      this.enabled &&
      this.playing &&
      !this.paused &&
      !this.collapsed &&
      !this.editing &&
      !this.input.chatOpen;

    if (!hudRoot || !showing) {
      this.clearHud();
      return;
    }

    const rects: DOMRect[] = [];

    root.querySelectorAll(".vkm-btn").forEach((b) => {
      const r = b.getBoundingClientRect();
      if (r.width > 0 && r.height > 0) rects.push(r);
    });

    const W = window.innerWidth;
    const H = window.innerHeight;
    const pad = 4;
    const next = new Set<Element>();

    const visit = (el: Element, depth: number): void => {
      if (depth > 6 || el.hasAttribute("data-vkm-keep")) return;

      const r = el.getBoundingClientRect();
      const kids = () => {
        for (const c of Array.from(el.children)) visit(c, depth + 1);
      };

      // zero-size wrapper (position:fixed children) or a big layout container: look inside
      if (r.width < 1 || r.height < 1 || r.width >= W * 0.6 || r.height >= H * 0.6) {
        kids();
        return;
      }

      let covered = 0;

      for (const b of rects) {
        const w = Math.min(r.right, b.right + pad) - Math.max(r.left, b.left - pad);
        const h = Math.min(r.bottom, b.bottom + pad) - Math.max(r.top, b.top - pad);
        if (w > 0 && h > 0) covered += w * h;
      }

      if (covered / (r.width * r.height) >= 0.25) {
        next.add(el);
      } else if (covered > 0) {
        kids(); // partly covered container: only hide the child widgets that are covered
      }
    };

    for (const c of Array.from(hudRoot.children)) visit(c, 0);

    for (const el of this.hudHidden) {
      if (!next.has(el)) el.classList.remove("vkm-under");
    }

    for (const el of next) el.classList.add("vkm-under");

    this.hudHidden = next;
  }

  private applyVars(): void {
    if (!this.root) return;

    const size = this.joystickSize * this.uiScale;

    this.root.style.setProperty("--vkm-s", String(this.uiScale));
    this.root.style.setProperty("--vkm-o", String(this.opacity));
    this.root.style.setProperty("--vkm-size", `${size}px`);
  }

  private buzz(): void {
    if (!this.haptics) return;

    try {
      navigator.vibrate?.(8);
    } catch {
      // not supported
    }
  }

  /** KeyboardEvent that also carries keyCode / which (many handlers still read them). */
  private makeKeyEvent(type: string, code: string): KeyboardEvent {
    const letter = /^Key([A-Z])$/.exec(code)?.[1];
    const digit = /^Digit([0-9])$/.exec(code)?.[1];
    const keyCode =
      code === "Escape" ? 27 : code === "Enter" ? 13 : letter ? letter.charCodeAt(0) : digit ? 48 + Number(digit) : 0;

    const ev = new KeyboardEvent(type, {
      code,
      key: letter ? letter.toLowerCase() : digit ?? code,
      bubbles: true,
      cancelable: true,
    });

    for (const prop of ["keyCode", "which", "charCode"] as const) {
      try {
        Object.defineProperty(ev, prop, {
          get: () => (prop === "charCode" && type !== "keypress" ? 0 : keyCode),
        });
      } catch {
        // ignore
      }
    }

    return ev;
  }

  /** Synthetic key for the game's own keydown listeners (Esc, Enter). */
  private tapKeyEvent(code: string, target: EventTarget = document.body, holdMs = 30): void {
    target.dispatchEvent(this.makeKeyEvent("keydown", code));

    if (code === "Enter") {
      target.dispatchEvent(this.makeKeyEvent("keypress", code));
    }

    window.setTimeout(
      () => target.dispatchEvent(this.makeKeyEvent("keyup", code)),
      holdMs,
    );
  }

  // ==========================================================
  // STYLE
  // ==========================================================

  private createStyle(): void {
    this.style = document.createElement("style");

    this.style.textContent = `
      .vkm-root {
        --vkm-s: 1;
        --vkm-o: .8;
        --vkm-size: 135px;
        --vkm-l: max(18px, env(safe-area-inset-left));
        --vkm-r: max(18px, env(safe-area-inset-right));
        --vkm-t: max(10px, env(safe-area-inset-top));
        --vkm-b: max(14px, env(safe-area-inset-bottom));
        --vkm-accent: #22d3ee;
        --vkm-fire: #fb4a3a;

        position: fixed;
        inset: 0;
        z-index: 9999;
        overflow: hidden;
        /* Transparent to touches: everything under the controls keeps working. */
        pointer-events: none;
        user-select: none;
        -webkit-user-select: none;
        -webkit-touch-callout: none;
        font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
        color: #fff;
      }

      /* Popover (top layer) resets: the UA centres / pads / borders popovers */
      .vkm-root[popover] {
        position: fixed;
        inset: 0;
        margin: 0;
        padding: 0;
        border: 0;
        width: 100%;
        height: 100%;
        max-width: none;
        max-height: none;
        background: transparent;
        overflow: hidden;
        color: #fff;
      }

      .vkm-root * {
        box-sizing: border-box;
        -webkit-tap-highlight-color: transparent;
      }

      .vkm-root.vkm-off { display: none; }

      /* Chat open: every control goes away (nothing can steal the keyboard's touches),
         only the Send button stays. The root itself never takes touches. */
      .vkm-root.vkm-chat .vkm-hud,
      .vkm-root.vkm-chat .vkm-ghost,
      .vkm-root.vkm-chat .vkm-joy,
      .vkm-root.vkm-chat .vkm-rotate { display: none; }

      /* Before "Click to Play": nothing but the page itself */
      .vkm-root.vkm-idle .vkm-hud,
      .vkm-root.vkm-idle .vkm-ghost { display: none; }

      /* Game HUD widgets covered by the controls (class added to elements outside the root) */
      .vkm-under {
        opacity: 0 !important;
        pointer-events: none !important;
      }

      /* ---------- Buttons ---------- */
      .vkm-btn {
        position: absolute;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        gap: 1px;
        padding: 0;
        margin: 0;
        color: #e8f7ff;
        font: 800 calc(11px * var(--vkm-s)) / 1 system-ui, sans-serif;
        letter-spacing: .04em;
        background:
          linear-gradient(160deg, rgba(255,255,255,.16), rgba(255,255,255,0) 45%),
          rgba(10, 16, 28, .62);
        border: 1.5px solid rgba(255,255,255,.22);
        border-radius: 16px;
        box-shadow:
          0 6px 18px rgba(0,0,0,.35),
          inset 0 0 0 1px rgba(34,211,238,.10);
        opacity: var(--vkm-o);
        pointer-events: auto;
        touch-action: none;
        cursor: pointer;
        transition: transform .08s ease, background .08s ease,
                    border-color .08s ease, box-shadow .08s ease, opacity .08s ease;
      }

      .vkm-btn:focus { outline: none; }

      .vkm-btn svg {
        width: 56%;
        height: 56%;
        fill: none;
        stroke: currentColor;
        stroke-width: 2.2;
        stroke-linecap: round;
        stroke-linejoin: round;
        pointer-events: none;
      }

      /* icon-only small buttons: bigger glyph + slot number badge */
      .vkm-num svg { width: 58%; height: 58%; stroke-width: 2; }
      .vkm-badge {
        position: absolute;
        left: 4px;
        top: 2px;
        font-size: calc(8px * var(--vkm-s));
        font-weight: 800;
        line-height: 1;
        opacity: .85;
        pointer-events: none;
      }
      .vkm-slotnum { font-size: calc(14px * var(--vkm-s)); }

      .vkm-btn.vkm-on {
        opacity: 1;
        transform: scale(.9);
        border-color: var(--vkm-accent);
        background:
          linear-gradient(160deg, rgba(34,211,238,.55), rgba(34,211,238,.18)),
          rgba(8, 40, 56, .85);
        box-shadow: 0 0 18px rgba(34,211,238,.65), inset 0 0 12px rgba(34,211,238,.35);
      }

      .vkm-round { border-radius: 50%; }

      .vkm-fire {
        color: #fff;
        border-color: rgba(255,255,255,.55);
        background:
          radial-gradient(circle at 35% 30%, rgba(255,160,140,.55), rgba(255,255,255,0) 55%),
          linear-gradient(160deg, #ff6a55, #c4281b);
        box-shadow: 0 8px 26px rgba(251,74,58,.45), inset 0 0 14px rgba(255,255,255,.18);
      }
      .vkm-fire.vkm-on {
        border-color: #fff;
        background: linear-gradient(160deg, #ff8a78, #e0301f);
        box-shadow: 0 0 30px rgba(251,74,58,.9), inset 0 0 16px rgba(255,255,255,.35);
      }

      .vkm-num {
        font-size: calc(13px * var(--vkm-s));
        border-radius: 10px;
      }

      /* ---------- Chat send button ---------- */
      .vkm-send {
        position: absolute;
        left: 0;
        top: 0;
        display: none;
        align-items: center;
        justify-content: center;
        width: 36px;
        height: 36px;
        padding: 0;
        margin: 0;
        color: #fff;
        border: 1.5px solid rgba(255,255,255,.55);
        border-radius: 50%;
        background: linear-gradient(160deg, #35d9f2, #0b8fb0);
        box-shadow: 0 6px 18px rgba(0,0,0,.4), 0 0 14px rgba(34,211,238,.45);
        pointer-events: auto;
        touch-action: none;
        cursor: pointer;
        z-index: 8;
      }
      .vkm-send:focus { outline: none; }
      .vkm-send svg {
        width: 16px;
        height: 16px;
        fill: none;
        stroke: currentColor;
        stroke-width: 2.2;
        stroke-linecap: round;
        stroke-linejoin: round;
        pointer-events: none;
      }
      .vkm-send.vkm-on { transform: scale(.92); filter: brightness(1.15); }
      .vkm-root.vkm-chat .vkm-send { display: flex; }
      .vkm-root.vkm-idle .vkm-send { display: none; }

      /* ---------- Top bar (pojok kiri atas, satu baris) ---------- */

      .vkm-row {
        position: absolute;
        display: flex;
        gap: calc(6px * var(--vkm-s));
        pointer-events: none;
      }
      .vkm-row .vkm-btn {
        position: relative;
        width: calc(36px * var(--vkm-s));
        height: calc(36px * var(--vkm-s));
        border-radius: 10px;
      }
      .vkm-top   { left: var(--vkm-l); top: var(--vkm-t); z-index: 4; }
      /* jarak tambahan antar kelompok: sistem | senjata | radio */
      .vkm-top .vkm-sep { margin-left: calc(8px * var(--vkm-s)); }
      .vkm-weap  { right: var(--vkm-r); top: var(--vkm-t); }
      /* Menu radio: [RADIO] -> Z X C -> nomor pilihan */
      .vkm-radio .vkm-radio-grp { display: none; }
      .vkm-radio.vkm-open .vkm-radio-grp { display: flex; }
      .vkm-radio-menu[aria-pressed="true"] { border-color: var(--vkm-accent); }
      .vkm-radio-nums {
        position: absolute;
        left: var(--vkm-l);
        top: calc(var(--vkm-t) + 42px * var(--vkm-s));
        display: none;
        grid-template-columns: repeat(5, calc(36px * var(--vkm-s)));
        gap: calc(6px * var(--vkm-s));
        pointer-events: none;
      }
      .vkm-radio-nums.vkm-open { display: grid; }
      .vkm-radio-nums .vkm-btn {
        position: relative;
        width: calc(36px * var(--vkm-s));
        height: calc(36px * var(--vkm-s));
        border-radius: 10px;
      }
      /* BIDIK (sedang) tepat di tengah-atas analog */
      .vkm-above-joy {
        left: calc(var(--vkm-l) + var(--vkm-size) / 2 - ${BTN.medium / 2}px * var(--vkm-s));
        bottom: calc(var(--vkm-b) + var(--vkm-size) + 10px * var(--vkm-s));
        align-items: center;
        gap: calc(10px * var(--vkm-s));
      }
      .vkm-above-joy .vkm-btn {
        width: calc(44px * var(--vkm-s));
        height: calc(44px * var(--vkm-s));
        border-radius: 50%;
      }
      /* BIDIK (klik kanan): ukuran sedang, lebih besar dari tombol menu lain */
      .vkm-above-joy .vkm-aim {
        width: calc(${BTN.medium}px * var(--vkm-s));
        height: calc(${BTN.medium}px * var(--vkm-s));
      }
      /* F (Dual) dan B (Laser): di kanan analog, sejajar bagian bawah analog */
      .vkm-beside-joy {
        left: calc(var(--vkm-l) + var(--vkm-size) + 12px * var(--vkm-s));
        bottom: calc(var(--vkm-b) + 6px * var(--vkm-s));
        align-items: center;
        gap: calc(10px * var(--vkm-s));
      }
      .vkm-beside-joy .vkm-btn {
        width: calc(44px * var(--vkm-s));
        height: calc(44px * var(--vkm-s));
        border-radius: 50%;
      }
      .vkm-weap .vkm-btn {
        width: calc(34px * var(--vkm-s));
        height: calc(34px * var(--vkm-s));
      }

      .vkm-k { font-size: calc(13px * var(--vkm-s)); font-weight: 800; pointer-events: none; }

      /* ---------- Joystick ---------- */
      .vkm-ghost,
      .vkm-joy {
        position: absolute;
        width: var(--vkm-size);
        height: var(--vkm-size);
        border-radius: 50%;
        pointer-events: none;
        border: 2px solid rgba(255,255,255,.22);
        background: radial-gradient(circle, rgba(34,211,238,.10), rgba(10,16,28,.40) 72%);
        box-shadow: 0 8px 28px rgba(0,0,0,.35), inset 0 0 22px rgba(34,211,238,.12);
      }
      .vkm-ghost {
        left: var(--vkm-l);
        bottom: var(--vkm-b);
        opacity: var(--vkm-o);
        /* the fixed base owns its touch (like a button): no document-level guessing */
        pointer-events: auto;
        touch-action: none;
      }
      /* larger invisible grab area around the base */
      .vkm-ghost::before {
        content: "";
        position: absolute;
        inset: -20%;
        border-radius: 50%;
      }
      .vkm-ghost.vkm-show {
        border-color: var(--vkm-accent);
        box-shadow: 0 8px 28px rgba(0,0,0,.35), 0 0 18px rgba(34,211,238,.45),
                    inset 0 0 22px rgba(34,211,238,.25);
      }
      .vkm-ghost::after,
      .vkm-joy::after {
        content: "";
        position: absolute;
        inset: 22%;
        border-radius: 50%;
        border: 1px dashed rgba(255,255,255,.20);
      }
      .vkm-joy {
        display: none;
        left: 0;
        top: 0;
        opacity: var(--vkm-o);
        will-change: transform;
      }
      .vkm-joy.vkm-show { display: block; }

      .vkm-stick {
        position: absolute;
        left: 29%;
        top: 29%;
        width: 42%;
        height: 42%;
        border-radius: 50%;
        background:
          radial-gradient(circle at 35% 30%, #fff, rgba(190,235,255,.75) 55%, rgba(34,211,238,.6));
        border: 2px solid rgba(255,255,255,.9);
        box-shadow: 0 0 16px rgba(34,211,238,.55), 0 4px 10px rgba(0,0,0,.4);
        will-change: transform;
      }

      /* ---------- ESC menu open: only the MENU button stays ---------- */
      .vkm-root.vkm-paused .vkm-hud > :not(.vkm-top),
      .vkm-root.vkm-paused .vkm-ghost,
      .vkm-root.vkm-paused .vkm-top .vkm-btn:not(.vkm-menu-btn) { display: none; }
      .vkm-root.vkm-paused .vkm-menu-btn {
        opacity: 1;
        border-color: var(--vkm-accent);
        box-shadow: 0 0 16px rgba(34,211,238,.6);
      }

      /* ---------- Collapsed (setCollapsed API) ---------- */
      .vkm-root.vkm-collapsed .vkm-hud > :not(.vkm-top) { display: none; }
      .vkm-root.vkm-collapsed .vkm-top .vkm-btn:not(.vkm-keep) { display: none; }

      /* ---------- Editor tata letak (diatur pemain) ---------- */
      .vkm-hidden { display: none !important; }
      .vkm-root.vkm-editing .vkm-hidden { display: flex !important; opacity: .3 !important; }
      .vkm-root.vkm-editing .vkm-ed {
        outline: 1.5px dashed rgba(255,255,255,.6);
        outline-offset: 3px;
        cursor: move;
      }
      .vkm-root.vkm-editing .vkm-ed.vkm-sel {
        outline: 2px solid var(--vkm-accent);
        box-shadow: 0 0 16px rgba(34,211,238,.7);
      }

      .vkm-ed-panel {
        position: absolute;
        left: 50%;
        top: 50%;
        transform: translate(-50%, -50%);
        display: none;
        width: clamp(230px, 44vw, 340px);
        max-height: calc(100% - 24px);
        overflow: auto;
        padding: 10px 12px;
        border-radius: 14px;
        background: rgba(10, 16, 28, .93);
        border: 1px solid rgba(34,211,238,.45);
        box-shadow: 0 10px 36px rgba(0,0,0,.55);
        font: 600 12px/1.35 system-ui, sans-serif;
        color: #e8f7ff;
        pointer-events: auto;
        z-index: 20;
      }
      .vkm-root.vkm-editing .vkm-ed-panel { display: block; }
      .vkm-ed-title { font-size: 13px; font-weight: 800; margin-bottom: 2px; }
      .vkm-ed-hint { opacity: .7; font-weight: 500; margin-bottom: 6px; }
      .vkm-ed-sel { margin-bottom: 6px; color: var(--vkm-accent); min-height: 16px; }
      .vkm-ed-row {
        display: grid;
        grid-template-columns: 88px 1fr 40px;
        align-items: center;
        gap: 6px;
        margin: 4px 0;
      }
      .vkm-ed-row input[type="range"] { width: 100%; margin: 0; accent-color: #22d3ee; }
      .vkm-ed-row b { text-align: right; font-weight: 800; }
      .vkm-ed-actions { display: flex; gap: 6px; margin: 6px 0; }
      .vkm-ed-btn {
        flex: 1;
        padding: 8px 6px;
        font: 800 11px system-ui, sans-serif;
        color: #fff;
        background: rgba(255,255,255,.10);
        border: 1px solid rgba(255,255,255,.25);
        border-radius: 9px;
        cursor: pointer;
      }
      .vkm-ed-btn:disabled { opacity: .35; cursor: default; }
      .vkm-ed-primary { background: linear-gradient(160deg, #35d9f2, #0b8fb0); border-color: rgba(255,255,255,.5); }

      /* ---------- Portrait hint (never blocks touches) ---------- */
      .vkm-rotate { display: none; }
      @media (orientation: portrait) {
        .vkm-rotate {
          display: block;
          position: absolute;
          left: 50%;
          top: calc(var(--vkm-t) + 48px);
          transform: translateX(-50%);
          padding: 8px 14px;
          font: 700 12px system-ui, sans-serif;
          text-align: center;
          color: #fff;
          background: rgba(10,16,28,.85);
          border: 1px solid rgba(34,211,238,.5);
          border-radius: 999px;
          pointer-events: none;
          white-space: nowrap;
        }
        .vkm-root.vkm-idle .vkm-rotate { display: none; }
      }
    `;

    document.head.appendChild(this.style);
  }

  // ==========================================================
  // UI
  // ==========================================================

  private createUI(): void {
    const root = document.createElement("div");
    // `pb-virtual-controls`: main.ts ignores clicks coming from this class (no pointer lock request)
    root.className = "vkm-root pb-virtual-controls vkm-idle";
    this.root = root;

    // Joystick ghost (hint) + dynamic base
    this.ghost = document.createElement("div");
    this.ghost.className = "vkm-ghost";
    root.appendChild(this.ghost);

    // Fixed joystick: the base never moves, the stick lives inside it.
    this.joy = this.ghost;
    this.stick = document.createElement("div");
    this.stick.className = "vkm-stick";
    this.ghost.appendChild(this.stick);
    this.makeEditable("joystick", this.ghost, "Analog", true);
    this.bindJoystick(this.ghost);

    // Everything else lives in the HUD group
    this.hud = document.createElement("div");
    this.hud.className = "vkm-hud";
    root.appendChild(this.hud);

    this.createTopBar();

    if (this.showControls) {
      this.createUtilityButtons();
      this.createWeaponButtons();
      this.createActionButtons();
    }

    this.createSendButton();
    this.createEditorPanel();
    this.applyLayout();

    const rotate = document.createElement("div");
    rotate.className = "vkm-rotate";
    rotate.textContent = "Rotate to landscape to play";
    root.appendChild(rotate);

    this.attachRoot();
  }

  /**
   * Keep the controls on top of the page, also in fullscreen.
   *
   * The root always lives in <body> and is shown as a manual popover: that puts it in the
   * browser TOP LAYER, positioned against the viewport, above ANY fullscreen element
   * (<html>, <body>, #app, a canvas...) and unaffected by transforms / overflow / contain of
   * the page. Re-parenting into the fullscreen element (what this used to do) broke the
   * positions and the touch mapping whenever that element was transformed, sized differently
   * from the viewport, or could not hold children (canvas).
   *
   * Browsers without the Popover API fall back to re-parenting, only into containers that
   * can hold children.
   */
  private attachRoot(force = false): void {
    const root = this.root as PopoverElement | null;
    if (!root) return;

    if (root.parentElement !== document.body) {
      document.body.appendChild(root);
    }

    if (typeof root.showPopover === "function") {
      root.setAttribute("popover", "manual");

      // Already on top: leave it alone (hide + show would cancel the touch in progress)
      if (!force && root.matches(":popover-open")) return;

      try {
        // show again so the root is the LAST element of the top layer (above a new fullscreen)
        if (root.matches(":popover-open")) root.hidePopover?.();
        root.showPopover();
        return;
      } catch {
        // fall through to the re-parent fallback
      }
    }

    const fs = document.fullscreenElement;

    if (
      fs instanceof HTMLElement &&
      fs !== document.documentElement &&
      fs !== document.body &&
      !fs.matches("canvas, video, img, iframe, embed, object") &&
      root.parentElement !== fs
    ) {
      fs.appendChild(root);
    }
  }

  private createTopBar(): void {
    const bar = document.createElement("div");
    bar.className = "vkm-row vkm-top";
    this.topBar = bar;

    // Gear: buka editor tata letak (pemain mengatur posisi / ukuran / tampil tombolnya sendiri)
    if (this.customizable && this.showControls) {
      this.makeButton(bar, {
        id: "edit",
        core: true,
        label: "Customize button layout",
        html: ICON.settings,
        always: true,
        onTap: () => this.openEditor(),
      });
    }

    this.makeButton(bar, {
      id: "menu",
      core: true,
      label: "Menu",
      html: ICON.menu,
      className: "vkm-keep vkm-menu-btn",
      always: true,
      onTap: () => this.toggleMenu(),
    });

    this.makeButton(bar, {
      id: "score",
      label: "Scoreboard",
      html: ICON.score,
      key: this.keys.scoreboard,
      hold: true,
    });

    this.makeButton(bar, {
      id: "chat",
      label: "Chat",
      html: ICON.chat,
      onTap: () => this.tapKeyEvent("Enter"),
    });

    this.hud!.appendChild(bar);
  }

  /**
   * Lanjutan baris kiri-atas setelah Menu · Skor · Chat, urut dari yang paling sering dipakai:
   * Ganti senjata (T) · Buang senjata (G) · Radio (+ Z X C yang melebar ke kanan).
   */
  private createUtilityButtons(): void {
    const row = this.topBar;

    if (!row) return;

    // T: ganti senjata. Game membacanya dari event keyboard (sama seperti di desktop),
    // jadi dikirim sebagai keydown + keyup sungguhan, bukan virtual key.
    this.makeButton(row, {
      id: "changeWeapon",
      label: "Switch weapon",
      html: ICON.weaponMenu,
      className: "vkm-num vkm-sep",
      onTap: () => this.tapKeyEvent(this.keys.dualWeapon, document.body, TAP_MS),
    });

    this.makeButton(row, {
      id: "drop",
      label: "Drop weapon",
      html: ICON.drop,
      key: this.keys.drop,
      className: "vkm-num",
    });

    // Radio paling ujung: tombol Z X C muncul ke kanan tanpa menggeser tombol lain
    this.createRadioButtons(row);
  }

  private createWeaponButtons(): void {
    const row = document.createElement("div");
    row.className = "vkm-row vkm-weap";

    PB_KEYS.slots.forEach((code, index) => {
      this.makeButton(row, {
        id: `slot${index + 1}`,
        label: `Weapon ${index + 1}`,
        html: SLOT_ICONS[index]
          ? `${SLOT_ICONS[index]}<span class="vkm-badge">${index + 1}</span>`
          : String(index + 1),
        key: code,
        className: SLOT_ICONS[index] ? "vkm-num" : "vkm-num vkm-slotnum",
      });
    });

    this.hud!.appendChild(row);
  }

  /** Menekan satu key sekali (tap), lewat mode RADIO_KEY_MODE. */
  private pressKey(code: string): void {
    if (RADIO_KEY_MODE === "event") {
      this.tapKeyEvent(code, document.body, TAP_MS);
      return;
    }

    this.input.setVirtualKey(code, true);

    const release = () => {
      window.clearTimeout(timer);
      this.releasers.delete(release);
      this.input.setVirtualKey(code, false);
    };
    const timer = window.setTimeout(release, TAP_MS);
    this.releasers.add(release);
  }

  /**
   * Menu radio (ujung kanan baris kiri-atas): [RADIO] -> tampil Z / X / C -> menu radio game terbuka -> tampil nomor pilihan
   * grup itu (Z: 1-8,0 · X: 1-8,0 · C: 1-9,0) -> pilih nomor -> tutup.
   */
  private createRadioButtons(row: HTMLDivElement): void {
    row.classList.add("vkm-radio");
    this.radioRow = row;

    this.makeButton(row, {
      id: "radio",
      label: "Radio menu",
      html: ICON.radioMenu,
      className: "vkm-num vkm-radio-menu vkm-sep",
      onTap: () => this.toggleRadioUi(),
    });

    PB_KEYS.radio.forEach((code, index) => {
      this.makeButton(row, {
        label: `Radio ${keyLabel(code)}`,
        html: RADIO_ICONS[index] ?? ICON.radioMenu,
        className: "vkm-num vkm-radio-grp",
        onTap: () => this.openRadioGroup(index, code),
      });
    });

    const nums = document.createElement("div");
    nums.className = "vkm-radio-nums";
    this.radioNums = nums;

    this.hud!.appendChild(nums);
  }

  private toggleRadioUi(): void {
    if (this.radioRow?.classList.contains("vkm-open") || this.radioNums?.classList.contains("vkm-open")) {
      this.closeRadioUi();
      return;
    }

    this.radioRow?.classList.add("vkm-open");
    this.radioRow?.querySelector(".vkm-radio-menu")?.setAttribute("aria-pressed", "true");
    this.armRadioTimer();
  }

  private openRadioGroup(index: number, code: string): void {
    const nums = this.radioNums;

    if (!nums) return;

    this.pressKey(code);

    nums.textContent = "";

    for (const n of RADIO_OPTIONS[index] ?? RADIO_OPTIONS[0]) {
      this.makeButton(nums, {
        label: `Radio ${keyLabel(code)} ${n}`,
        html: `<span class="vkm-k">${n}</span>`,
        className: "vkm-num",
        onTap: () => {
          this.pressKey(`Digit${n}`);
          this.closeRadioUi();
        },
      });
    }

    this.radioRow?.classList.remove("vkm-open");
    nums.classList.add("vkm-open");
    this.armRadioTimer();
  }

  private armRadioTimer(): void {
    window.clearTimeout(this.radioTimer);
    this.radioTimer = window.setTimeout(() => this.closeRadioUi(), RADIO_UI_TIMEOUT_MS);
  }

  private closeRadioUi(): void {
    window.clearTimeout(this.radioTimer);

    this.radioRow?.classList.remove("vkm-open");
    this.radioRow?.querySelector(".vkm-radio-menu")?.setAttribute("aria-pressed", "false");
    this.radioNums?.classList.remove("vkm-open");
  }

  private createActionButtons(): void {
    const hud = this.hud!;

    this.makeButton(hud, {
      id: "fire",
      label: "Fire",
      html: ICON.fire,
      className: "vkm-round vkm-fire",
      mouse: 0,
      hold: true,
      look: true,
      br: { x: 0, y: 0, size: BTN.large },
    });

    this.makeButton(hud, {
      id: "jump",
      label: "Jump",
      html: ICON.jump,
      className: "vkm-round",
      key: this.keys.jump,
      br: { x: 14, y: 244, size: BTN.normal },
    });

    this.makeButton(hud, {
      id: "crouch",
      label: "Crouch",
      html: ICON.crouch,
      className: "vkm-round",
      key: this.keys.crouch,
      hold: true,
      br: { x: 14, y: 182, size: BTN.normal },
    });

    // Q (last weapon): bottom of the left column, below CROUCH
    this.makeButton(hud, {
      id: "lastWeapon",
      label: "Last weapon",
      html: ICON.swap,
      className: "vkm-round",
      key: this.keys.lastWeapon,
      br: { x: 14, y: 112, size: BTN.medium },
    });

    this.makeButton(hud, {
      id: "reload",
      label: "Reload",
      html: ICON.reload,
      className: "vkm-round",
      key: this.keys.reload,
      br: { x: 112, y: 18, size: BTN.normal },
    });

    this.makeButton(hud, {
      id: "action",
      label: "Action",
      html: ICON.action,
      className: "vkm-round",
      key: this.keys.action,
      hold: true,
      br: { x: 88, y: 84, size: BTN.normal },
    });

    // BIDIK (klik kanan, ukuran sedang): tepat di atas analog
    const joyKeys = document.createElement("div");
    joyKeys.className = "vkm-row vkm-above-joy";

    this.makeButton(joyKeys, {
      id: "aim",
      label: "Aim",
      html: ICON.aim,
      className: "vkm-round vkm-aim",
      mouse: 2,
      hold: true,
      look: true,
    });

    hud.appendChild(joyKeys);

    // F (extension2 / Dual) dan B (extension / Laser): di kanan analog, sebelah bawah
    const sideKeys = document.createElement("div");
    sideKeys.className = "vkm-row vkm-beside-joy";

    this.makeButton(sideKeys, {
      id: "dual",
      label: "Dual",
      html: ICON.dual,
      className: "vkm-round",
      key: this.keys.extension2,
    });

    this.makeButton(sideKeys, {
      id: "laser",
      label: "Laser",
      html: ICON.laser,
      className: "vkm-round",
      key: this.keys.extension,
    });

    hud.appendChild(sideKeys);

    // Balik badan (quick turn 180 degrees): calls Game.quickTurn() directly, so it never fires the Dual key (F)
    this.makeButton(hud, {
      id: "turn",
      label: "Quick turn",
      html: ICON.turn,
      className: "vkm-round",
      onTap: () => this.game()?.quickTurn?.(),
      br: { x: 152, y: 84, size: BTN.normal },
    });

    this.makeButton(hud, {
      id: "walk",
      label: "Walk",
      html: ICON.walk,
      className: "vkm-round",
      key: this.keys.walk,
      hold: true,
      br: { x: 176, y: 18, size: BTN.normal },
    });
  }

  // ==========================================================
  // BUTTON FACTORY
  // ==========================================================

  private makeButton(
    parent: HTMLElement,
    cfg: ButtonConfig,
  ): HTMLButtonElement {
    const button = document.createElement("button");

    button.type = "button";
    button.className = `vkm-btn ${cfg.className ?? ""}`;
    button.innerHTML = cfg.html;
    button.setAttribute("aria-label", cfg.label);

    if (cfg.br) {
      const { x, y, size } = cfg.br;
      const s = "var(--vkm-s)";

      button.style.right = `calc(var(--vkm-r) + ${x}px * ${s})`;
      button.style.bottom = `calc(var(--vkm-b) + ${y}px * ${s})`;
      button.style.width = `calc(${size}px * ${s})`;
      button.style.height = `calc(${size}px * ${s})`;
    }

    // Didaftarkan SEBELUM listener tombol: saat editor aktif, editor yang menangani sentuhan
    // (tombol sendiri berhenti karena `active` false), dan tap gear tidak ikut menggeser dirinya.
    if (cfg.id) this.makeEditable(cfg.id, button, cfg.label, cfg.core === true);

    let pid: number | null = null;
    let last = { x: 0, y: 0 };
    let timer = 0;
    let downAt = 0;

    const setDown = (down: boolean) => {
      if (cfg.key) this.input.setVirtualKey(cfg.key, down);
      if (cfg.mouse !== undefined) this.input.setVirtualButton(cfg.mouse, down);
    };

    const finish = () => {
      window.clearTimeout(timer);
      this.releasers.delete(finish);

      pid = null;
      setDown(false);
      button.classList.remove("vkm-on");
    };

    button.addEventListener("pointerdown", (e) => {
      if (pid !== null) return;

      this.syncTransition();

      const allowed = cfg.always
        ? this.enabled && this.playing && !this.editing && !this.input.chatOpen
        : this.active;

      if (!allowed) return;

      e.preventDefault();
      e.stopPropagation();

      pid = e.pointerId;
      downAt = performance.now();
      last = { x: e.clientX, y: e.clientY };

      try {
        button.setPointerCapture(e.pointerId);
      } catch {
        // optional
      }

      button.classList.add("vkm-on");
      this.buzz();

      cfg.onTap?.();
      setDown(true);

      if (cfg.hold) {
        this.releasers.add(finish);
      } else {
        // Short tap: key stays down a few ms so both held() and pressed() style reads see it.
        this.releasers.add(finish);
        timer = window.setTimeout(finish, TAP_MS);
      }
    });

    button.addEventListener("pointermove", (e) => {
      if (!cfg.look || e.pointerId !== pid || !this.active) return;

      e.preventDefault();

      this.addLook(e.clientX - last.x, e.clientY - last.y);
      last = { x: e.clientX, y: e.clientY };
    });

    const end = (e: PointerEvent) => {
      if (e.pointerId !== pid || !cfg.hold) return;

      e.preventDefault();

      // a very short tap on a hold button still keeps the key down for TAP_MS
      const rest = TAP_MS - (performance.now() - downAt);
      if (rest > 0) timer = window.setTimeout(finish, rest);
      else finish();
    };

    button.addEventListener("pointerup", end);
    button.addEventListener("pointercancel", end);
    button.addEventListener("lostpointercapture", end);

    parent.appendChild(button);

    return button;
  }

  // ==========================================================
  // GLOBAL (document-level) GESTURES: joystick + look
  // They never cover the page, so nothing underneath is blocked.
  // ==========================================================

  private bindGlobalEvents(): void {
    const signal = this.abort!.signal;

    document.documentElement.style.touchAction = "none";
    document.documentElement.style.overscrollBehavior = "none";

    // Capture: we only observe, never stop the event, so the page still gets its click.
    document.addEventListener("pointerdown", this.onPointerDown, {
      capture: true,
      signal,
    });
    document.addEventListener("pointermove", this.onPointerMove, { signal });
    document.addEventListener("pointerup", this.onPointerEnd, { signal });
    document.addEventListener("pointercancel", this.onPointerEnd, { signal });

    // "Click to Play" on touch: dismiss the blocker, start touch play.
    document.addEventListener(
      "click",
      (e) => {
        if (this.playing) return;

        const target = e.target as Element | null;

        if (target?.closest("#blocker .ov-play, #blocker")) {
          if (target.closest("#pbleave")) return; // Leave Match keeps its own handler
          this.startPlay();
        }
      },
      { signal },
    );

    window.addEventListener("blur", this.handleBlur, { signal });
    document.addEventListener("visibilitychange", this.handleVisibility, {
      signal,
    });
    window.addEventListener("orientationchange", () => this.onFullscreenChange(), {
      signal,
    });

    window.addEventListener(
      "resize",
      () => {
        // The on-screen keyboard / browser bars also fire resize: never cut a held joystick.
        if (this.joyPointer === null) this.resetJoystick();
        window.setTimeout(() => this.scanHud(), 200);
        this.positionSend();
      },
      { signal },
    );

    // Keep the Send button next to the chat field while the keyboard moves the viewport.
    window.visualViewport?.addEventListener("resize", () => this.positionSend(), {
      signal,
    });
    window.visualViewport?.addEventListener("scroll", () => this.positionSend(), {
      signal,
    });
    document.addEventListener("focusin", () => this.positionSend(), { signal });

    // Fullscreen: keep the controls in the top layer, above the fullscreen element.
    document.addEventListener(
      "fullscreenchange",
      () => this.onFullscreenChange(),
      { signal },
    );
  }

  /**
   * Entering / leaving fullscreen (and the rotation that usually comes with it) cancels the
   * touches in progress and resizes the viewport a moment later. Drop everything held, put the
   * controls back on top of the new top layer, then re-check once the new size has settled.
   */
  private onFullscreenChange(): void {
    this.hardReset();
    this.attachRoot(true);

    for (const delay of [120, 400]) {
      window.setTimeout(() => {
        if (this.destroyed) return;

        this.resetJoystick();
        this.attachRoot(true);
        this.applyVars();
        this.scanHud();
      }, delay);
    }
  }

  private isInteractive(start: Element | null): boolean {
    let el: Element | null = start;

    for (let depth = 0; el && depth < 8; depth++, el = el.parentElement) {
      if (el === document.body || el === document.documentElement) break;
      if (el.matches(INTERACTIVE)) return true;

      try {
        if (getComputedStyle(el).cursor === "pointer") return true;
      } catch {
        // ignore
      }
    }

    return false;
  }

  private onPointerDown = (e: PointerEvent): void => {
    if (e.pointerType === "mouse") return;

    this.syncTransition();

    // A primary touch means no other finger is down. Anything still tracked is stale
    // (a pointerup / pointercancel was lost while chat / menu / fullscreen swapped the UI),
    // so drop it now instead of leaving the analog or a button dead.
    if (e.isPrimary) {
      this.resetJoystick();
      this.lookPointers.clear();

      for (const release of [...this.releasers]) release();
    }

    if (!this.active) return;

    const target = e.target as Element | null;

    // Our own buttons handle themselves; real page UI (HUD buttons, menus…) keeps its touch.
    if (!target || this.root?.contains(target)) return;
    if (this.isInteractive(target)) return;

    // Look works on BOTH sides of the screen. The fixed joystick base and every button
    // own their touch (the checks above already skipped them), so any other free spot aims.
    this.lookPointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
  };

  private onPointerMove = (e: PointerEvent): void => {
    const prev = this.lookPointers.get(e.pointerId);
    if (!prev || !this.active) return;

    this.addLook(e.clientX - prev.x, e.clientY - prev.y);

    prev.x = e.clientX;
    prev.y = e.clientY;
  };

  private onPointerEnd = (e: PointerEvent): void => {
    this.lookPointers.delete(e.pointerId);
  };

  private addLook(dx: number, dy: number): void {
    const scale = clamp(window.innerWidth / 900, 0.82, 1.25);

    this.input.addVirtualLook(
      dx * this.sensitivityX * scale,
      dy * this.sensitivityY * scale * (this.invertY ? -1 : 1),
    );
  }

  // ==========================================================
  // CHAT SEND BUTTON
  // ==========================================================

  private createSendButton(): void {
    const btn = document.createElement("button");

    btn.type = "button";
    btn.tabIndex = -1;
    btn.className = "vkm-send";
    btn.innerHTML = ICON.send;
    btn.setAttribute("aria-label", "Send chat");

    // Never let the tap steal focus from the chat field (that would close the keyboard / chat).
    const keepFocus = (e: Event) => e.preventDefault();

    btn.addEventListener("mousedown", keepFocus);
    btn.addEventListener("touchstart", keepFocus, { passive: false });

    let pid: number | null = null;

    btn.addEventListener("pointerdown", (e) => {
      if (pid !== null || !this.input.chatOpen) return;

      e.preventDefault();
      e.stopPropagation();

      pid = e.pointerId;
      btn.classList.add("vkm-on");
    });

    btn.addEventListener("pointerup", (e) => {
      if (e.pointerId !== pid) return;

      e.preventDefault();

      pid = null;
      btn.classList.remove("vkm-on");

      this.sendChat();
    });

    const cancel = (e: PointerEvent) => {
      if (e.pointerId !== pid) return;

      pid = null;
      btn.classList.remove("vkm-on");
    };

    btn.addEventListener("pointercancel", cancel);
    btn.addEventListener("pointerleave", cancel);

    this.sendBtn = btn;
    this.root!.appendChild(btn);
  }

  /** The chat text field: the focused field, else the first chat-looking one on the page. */
  private chatField(): HTMLInputElement | HTMLTextAreaElement | null {
    const a = document.activeElement;

    if (
      (a instanceof HTMLInputElement || a instanceof HTMLTextAreaElement) &&
      !this.root?.contains(a)
    ) {
      return a;
    }

    return document.querySelector<HTMLInputElement | HTMLTextAreaElement>(
      '[id*="chat" i] input, [id*="chat" i] textarea, [class*="chat" i] input, [class*="chat" i] textarea',
    );
  }

  /** Same as pressing Enter in the chat field. */
  private sendChat(): void {
    if (!this.input.chatOpen || this.destroyed) return;

    this.buzz();

    const field = this.chatField();
    const before = field?.value ?? "";

    this.tapKeyEvent("Enter", field ?? document.body);

    // Fallback for a field the game submits through a <form> instead of a key handler:
    // only when the chat is still open and the text is untouched (so it cannot send twice).
    window.setTimeout(() => {
      if (this.destroyed || !this.input.chatOpen || !field) return;
      if (!before.trim() || field.value !== before) return;

      try {
        field.form?.requestSubmit();
      } catch {
        // ignore
      }
    }, 90);
  }

  /** Tombol Send di pojok kanan bawah viewport yang terlihat (di atas keyboard), sama dengan tombol global. */
  private positionSend(): void {
    const btn = this.sendBtn;

    if (!btn || !this.input.chatOpen || this.destroyed) return;

    const size = 36;
    const m = 12;
    const vv = window.visualViewport;
    const right = (vv ? vv.offsetLeft + vv.width : window.innerWidth) - m;
    const bottom = (vv ? vv.offsetTop + vv.height : window.innerHeight) - m;

    btn.style.left = `${right - size}px`;
    btn.style.top = `${bottom - size}px`;
  }

  // ==========================================================
  // JOYSTICK (floating)
  // ==========================================================

  private get joySize(): number {
    return this.joystickSize * this.uiScale;
  }

  /** Centre of the fixed base as it is drawn right now (always matches what the finger sees). */
  private readJoyCenter(): { x: number; y: number; r: number } | null {
    if (!this.ghost) return null;

    const r = this.ghost.getBoundingClientRect();

    if (r.width < 1 || r.height < 1) return null;

    return { x: r.left + r.width / 2, y: r.top + r.height / 2, r: r.width / 2 };
  }

  private startJoystick(x: number, y: number): void {
    const c = this.readJoyCenter();

    if (!c || !this.joy) return;

    this.joyCenter = { x: c.x, y: c.y };
    this.joy.classList.add("vkm-show");
    this.moveJoystick(x, y);
  }

  /** The fixed base takes its own touches with pointer capture, exactly like the buttons. */
  private bindJoystick(base: HTMLElement): void {
    base.addEventListener("pointerdown", (e) => {
      this.syncTransition();

      if (!this.active || this.joyPointer !== null) return;

      e.preventDefault();
      e.stopPropagation();

      this.joyPointer = e.pointerId;
      this.joyCaptured = false;

      try {
        base.setPointerCapture(e.pointerId);
        this.joyCaptured = true;
      } catch {
        // optional
      }

      this.startJoystick(e.clientX, e.clientY);
    });

    base.addEventListener("pointermove", (e) => {
      if (e.pointerId !== this.joyPointer) return;

      e.preventDefault();
      this.moveJoystick(e.clientX, e.clientY);
    });

    const end = (e: PointerEvent) => {
      if (e.pointerId !== this.joyPointer) return;

      this.resetJoystick();
    };

    base.addEventListener("pointerup", end);
    base.addEventListener("pointercancel", end);
    base.addEventListener("lostpointercapture", end);
  }

  private moveJoystick(x: number, y: number): void {
    if (!this.stick) return;

    // re-read every move: keyboard / bars / rotation can shift the base under a held finger
    const c = this.readJoyCenter();
    if (c) this.joyCenter = { x: c.x, y: c.y };

    // Ukuran basis di layar (sudah termasuk ukuran yang diatur pemain lewat editor tata letak)
    const shown = c ? c.r * 2 : this.joySize;
    const zoom = shown / this.joySize || 1;
    const travel = shown * 0.32;

    let dx = x - this.joyCenter.x;
    let dy = y - this.joyCenter.y;

    const dist = Math.hypot(dx, dy);

    if (dist > travel) {
      const k = travel / dist;
      dx *= k;
      dy *= k;
    }

    // stick berada di dalam basis yang diskalakan: geser dalam satuan lokal
    this.stick.style.transform = `translate3d(${dx / zoom}px, ${dy / zoom}px, 0)`;
    this.applyDirection(dx / travel, dy / travel);
  }

  private applyDirection(x: number, y: number): void {
    const inside = Math.hypot(x, y) >= this.deadzone;
    const t = this.directionThreshold;

    this.input.setVirtualKey(this.keys.left, inside && x <= -t);
    this.input.setVirtualKey(this.keys.right, inside && x >= t);
    this.input.setVirtualKey(this.keys.forward, inside && y <= -t);
    this.input.setVirtualKey(this.keys.back, inside && y >= t);
  }

  private resetJoystick(): void {
    this.joyPointer = null;
    this.joyCaptured = false;

    this.input.setVirtualKey(this.keys.forward, false);
    this.input.setVirtualKey(this.keys.back, false);
    this.input.setVirtualKey(this.keys.left, false);
    this.input.setVirtualKey(this.keys.right, false);

    if (this.stick) this.stick.style.transform = "translate3d(0,0,0)";
    this.joy?.classList.remove("vkm-show");
  }

  // ==========================================================
  // CUSTOM LAYOUT
  // Pemain memindah, memperbesar / memperkecil, dan menyembunyikan tiap tombol lewat tombol gear.
  // Disimpan di localStorage (storageKey). Posisi disimpan sebagai pecahan lebar / tinggi layar,
  // jadi tetap masuk akal di layar berukuran lain. Tombol inti (analog, menu, gear) tidak bisa
  // disembunyikan, supaya pemain tidak mengunci dirinya dari editor.
  // ==========================================================

  /** True selama editor tata letak terbuka. */
  get isEditing(): boolean {
    return this.editing;
  }

  /** Buka editor tata letak (sama seperti menekan tombol gear di baris kiri-atas). */
  openEditor(retry = true): void {
    if (!this.customizable || !this.root || this.destroyed || this.editing) return;
    if (!this.enabled || !this.playing || this.collapsed || this.input.chatOpen) return;

    // Menu ESC game sedang terbuka: tutup dulu, lalu buka editor
    if (this.paused) {
      if (!retry) return;

      this.closeMenu();
      window.setTimeout(() => this.openEditor(false), 250);
      return;
    }

    this.rescueCore();

    this.snapshot = {
      items: JSON.parse(JSON.stringify(this.layout)),
      opacity: this.opacity,
      scale: this.uiScale,
    };

    this.editing = true;

    this.releaseAll();
    this.input.setTouchLock(false);
    this.selectEditable(null);
    this.attachRoot();
    this.syncState();
  }

  /** Tutup editor. save=false membatalkan semua perubahan sejak editor dibuka. */
  closeEditor(save = true): void {
    this.exitEditor(save);
  }

  /** Kembalikan semua tombol ke posisi / ukuran bawaan dan hapus pengaturan tersimpan. */
  resetLayout(): void {
    this.layout = {};
    this.opacity = this.defaults.opacity;
    this.uiScale = this.defaults.scale;

    try {
      localStorage.removeItem(this.storageKey);
    } catch {
      // ignore
    }

    this.applyVars();
    this.applyLayout();
    this.refreshPanel();
  }

  private exitEditor(save: boolean): void {
    if (!this.editing) return;

    if (save) {
      this.saveLayout();
    } else if (this.snapshot) {
      this.layout = this.snapshot.items;
      this.opacity = this.snapshot.opacity;
      this.uiScale = this.snapshot.scale;
      this.applyVars();
      this.applyLayout();
    }

    this.snapshot = null;
    this.editing = false;
    this.selectEditable(null);

    this.input.setTouchLock(this.enabled && this.playing && !this.paused);
    this.syncState();
    this.scanHud();
  }

  private loadLayout(): void {
    try {
      const raw = localStorage.getItem(this.storageKey);
      if (!raw) return;

      const data = JSON.parse(raw) as {
        v?: number;
        items?: Record<string, Partial<ItemLayout>>;
        opacity?: unknown;
        scale?: unknown;
      };

      if (!data || data.v !== 1 || !data.items || typeof data.items !== "object") return;

      const num = (v: unknown, d: number) =>
        typeof v === "number" && Number.isFinite(v) ? v : d;

      for (const [id, o] of Object.entries(data.items)) {
        if (!o || typeof o !== "object") continue;

        this.layout[id] = {
          x: clamp(num(o.x, 0), -1.5, 1.5),
          y: clamp(num(o.y, 0), -1.5, 1.5),
          s: clamp(num(o.s, 1), ITEM_SCALE_MIN, ITEM_SCALE_MAX),
          hidden: o.hidden === true,
        };
      }

      if (typeof data.opacity === "number") this.opacity = clamp(data.opacity, 0.25, 1);
      if (typeof data.scale === "number") this.uiScale = clamp(data.scale, 0.7, 1.5);
    } catch {
      // storage kosong / rusak / diblokir: pakai tata letak bawaan
    }
  }

  private saveLayout(): void {
    const r4 = (n: number) => Math.round(n * 10000) / 10000;
    const items: Record<string, ItemLayout> = {};

    for (const [id, o] of Object.entries(this.layout)) {
      const same = Math.abs(o.x) < 1e-4 && Math.abs(o.y) < 1e-4 && o.s === 1 && !o.hidden;

      if (same) {
        delete this.layout[id];
        continue;
      }

      items[id] = { x: r4(o.x), y: r4(o.y), s: r4(o.s), hidden: o.hidden };
    }

    try {
      localStorage.setItem(
        this.storageKey,
        JSON.stringify({ v: 1, items, opacity: this.opacity, scale: this.uiScale }),
      );
    } catch {
      // storage penuh / diblokir: tata letak hanya berlaku di sesi ini
    }
  }

  private entry(id: string): ItemLayout {
    if (!this.layout[id]) this.layout[id] = { x: 0, y: 0, s: 1, hidden: false };
    return this.layout[id];
  }

  /** Terapkan posisi / ukuran / sembunyi milik satu tombol. */
  private applyOne(id: string): void {
    const ed = this.editables.get(id);
    if (!ed) return;

    const o = this.layout[id];
    const tx = o ? `${o.x * window.innerWidth}px ${o.y * window.innerHeight}px` : "";

    // `translate` / `scale` berdiri sendiri: tidak bentrok dengan transform efek tekan (.vkm-on)
    ed.el.style.setProperty("translate", tx);
    ed.el.style.setProperty("scale", o && o.s !== 1 ? String(o.s) : "");
    ed.el.classList.toggle("vkm-hidden", !!o?.hidden && !ed.core);

    // Z / X / C dan deretan nomor radio ikut berpindah bersama tombol Radio
    if (id === "radio") {
      this.topBar
        ?.querySelectorAll<HTMLElement>(".vkm-radio-grp")
        .forEach((b) => b.style.setProperty("translate", tx));
      this.radioNums?.style.setProperty("translate", tx);
    }
  }

  private applyLayout(): void {
    for (const id of this.editables.keys()) this.applyOne(id);
  }

  /** Jaga tombol tetap berada di dalam layar (dipakai saat menggeser / mengubah ukuran). */
  private clampOne(id: string): void {
    const ed = this.editables.get(id);
    const o = this.layout[id];

    if (!ed || !o) return;

    const r = ed.el.getBoundingClientRect();

    if (r.width < 1 || r.height < 1) return;

    const W = window.innerWidth;
    const H = window.innerHeight;
    const m = 2;

    let sx = 0;
    let sy = 0;

    if (r.left < m) sx = m - r.left;
    else if (r.right > W - m) sx = W - m - r.right;

    if (r.top < m) sy = m - r.top;
    else if (r.bottom > H - m) sy = H - m - r.bottom;

    if (!sx && !sy) return;

    o.x += sx / W;
    o.y += sy / H;
    this.applyOne(id);
  }

  /** Tombol inti yang tersimpan sepenuhnya di luar layar kembali ke posisi bawaan. */
  private rescueCore(): void {
    for (const [id, ed] of this.editables) {
      if (!ed.core || !this.layout[id]) continue;

      const r = ed.el.getBoundingClientRect();

      if (r.width < 1 || r.height < 1) continue;

      if (r.right < 0 || r.left > window.innerWidth || r.bottom < 0 || r.top > window.innerHeight) {
        delete this.layout[id];
        this.applyOne(id);
      }
    }
  }

  /** Daftarkan elemen sebagai bagian yang bisa digeser pemain saat editor aktif. */
  private makeEditable(id: string, el: HTMLElement, label: string, core = false): void {
    if (!this.customizable) return;

    this.editables.set(id, { el, label, core });
    el.classList.add("vkm-ed");

    let pid: number | null = null;
    let sx = 0;
    let sy = 0;
    let bx = 0;
    let by = 0;

    el.addEventListener("pointerdown", (e) => {
      if (!this.editing || pid !== null) return;

      e.preventDefault();
      e.stopPropagation();

      const o = this.entry(id);

      pid = e.pointerId;
      sx = e.clientX;
      sy = e.clientY;
      bx = o.x * window.innerWidth;
      by = o.y * window.innerHeight;

      this.selectEditable(id);

      try {
        el.setPointerCapture(e.pointerId);
      } catch {
        // optional
      }
    });

    el.addEventListener("pointermove", (e) => {
      if (e.pointerId !== pid || !this.editing) return;

      e.preventDefault();

      const o = this.entry(id);

      o.x = (bx + e.clientX - sx) / window.innerWidth;
      o.y = (by + e.clientY - sy) / window.innerHeight;

      this.applyOne(id);
      this.clampOne(id);
    });

    const end = (e: PointerEvent) => {
      if (e.pointerId === pid) pid = null;
    };

    el.addEventListener("pointerup", end);
    el.addEventListener("pointercancel", end);
    el.addEventListener("lostpointercapture", end);
  }

  private selectEditable(id: string | null): void {
    if (this.selected) this.editables.get(this.selected)?.el.classList.remove("vkm-sel");

    this.selected = id;

    if (id) this.editables.get(id)?.el.classList.add("vkm-sel");

    this.refreshPanel();
  }

  private createEditorPanel(): void {
    if (!this.customizable || !this.root) return;

    const panel = document.createElement("div");

    panel.className = "vkm-ed-panel";
    panel.setAttribute("data-vkm-ignore", "");
    panel.innerHTML = `
      <div class="vkm-ed-title">Customize button layout</div>
      <div class="vkm-ed-hint">Drag a button to where you want it.</div>
      <div class="vkm-ed-sel"></div>
      <label class="vkm-ed-row"><span>Button size</span><input class="vkm-ed-size" type="range" min="50" max="200" step="5"><b class="vkm-ed-size-v"></b></label>
      <div class="vkm-ed-actions">
        <button type="button" class="vkm-ed-btn vkm-ed-toggle">Hide</button>
        <button type="button" class="vkm-ed-btn vkm-ed-reset1">Reset button</button>
      </div>
      <label class="vkm-ed-row"><span>Opacity</span><input class="vkm-ed-opa" type="range" min="25" max="100" step="5"><b class="vkm-ed-opa-v"></b></label>
      <label class="vkm-ed-row"><span>Scale all</span><input class="vkm-ed-scl" type="range" min="70" max="150" step="5"><b class="vkm-ed-scl-v"></b></label>
      <div class="vkm-ed-actions">
        <button type="button" class="vkm-ed-btn vkm-ed-all">Reset all</button>
        <button type="button" class="vkm-ed-btn vkm-ed-cancel">Cancel</button>
        <button type="button" class="vkm-ed-btn vkm-ed-primary vkm-ed-save">Save</button>
      </div>`;

    this.root.appendChild(panel);
    this.panel = panel;

    const q = <T extends HTMLElement>(sel: string) => panel.querySelector(sel) as T;

    q<HTMLInputElement>(".vkm-ed-size").addEventListener("input", (e) => {
      if (!this.selected) return;

      this.entry(this.selected).s = clamp(
        Number((e.target as HTMLInputElement).value) / 100,
        ITEM_SCALE_MIN,
        ITEM_SCALE_MAX,
      );

      this.applyOne(this.selected);
      this.refreshPanel();
    });

    q<HTMLInputElement>(".vkm-ed-size").addEventListener("change", () => {
      if (this.selected) this.clampOne(this.selected);
    });

    q<HTMLButtonElement>(".vkm-ed-toggle").addEventListener("click", () => {
      const ed = this.selected ? this.editables.get(this.selected) : null;

      if (!this.selected || !ed || ed.core) return;

      const o = this.entry(this.selected);

      o.hidden = !o.hidden;
      this.applyOne(this.selected);
      this.refreshPanel();
    });

    q<HTMLButtonElement>(".vkm-ed-reset1").addEventListener("click", () => {
      if (!this.selected) return;

      delete this.layout[this.selected];
      this.applyOne(this.selected);
      this.refreshPanel();
    });

    q<HTMLInputElement>(".vkm-ed-opa").addEventListener("input", (e) => {
      this.opacity = clamp(Number((e.target as HTMLInputElement).value) / 100, 0.25, 1);
      this.applyVars();
      this.refreshPanel();
    });

    q<HTMLInputElement>(".vkm-ed-scl").addEventListener("input", (e) => {
      this.uiScale = clamp(Number((e.target as HTMLInputElement).value) / 100, 0.7, 1.5);
      this.applyVars();
      this.refreshPanel();
    });

    q<HTMLInputElement>(".vkm-ed-scl").addEventListener("change", () => {
      for (const id of Object.keys(this.layout)) this.clampOne(id);
    });

    q<HTMLButtonElement>(".vkm-ed-all").addEventListener("click", () => {
      this.layout = {};
      this.opacity = this.defaults.opacity;
      this.uiScale = this.defaults.scale;

      this.applyVars();
      this.applyLayout();
      this.refreshPanel();
    });

    q<HTMLButtonElement>(".vkm-ed-cancel").addEventListener("click", () => this.exitEditor(false));
    q<HTMLButtonElement>(".vkm-ed-save").addEventListener("click", () => this.exitEditor(true));
  }

  private refreshPanel(): void {
    const panel = this.panel;

    if (!panel) return;

    const q = <T extends HTMLElement>(sel: string) => panel.querySelector(sel) as T;
    const ed = this.selected ? this.editables.get(this.selected) : null;
    const o = this.selected ? this.layout[this.selected] : undefined;
    const pct = (n: number) => `${Math.round(n * 100)}%`;

    q(".vkm-ed-sel").textContent = ed
      ? `Selected: ${ed.label}`
      : "Tap a button to adjust its size";

    const size = q<HTMLInputElement>(".vkm-ed-size");

    size.disabled = !ed;
    size.value = String(Math.round((o?.s ?? 1) * 100));
    q(".vkm-ed-size-v").textContent = pct(o?.s ?? 1);

    const toggle = q<HTMLButtonElement>(".vkm-ed-toggle");

    toggle.disabled = !ed || ed.core;
    toggle.textContent = o?.hidden ? "Show" : "Hide";

    q<HTMLButtonElement>(".vkm-ed-reset1").disabled = !ed;

    q<HTMLInputElement>(".vkm-ed-opa").value = String(Math.round(this.opacity * 100));
    q(".vkm-ed-opa-v").textContent = pct(this.opacity);

    q<HTMLInputElement>(".vkm-ed-scl").value = String(Math.round(this.uiScale * 100));
    q(".vkm-ed-scl-v").textContent = pct(this.uiScale);
  }

  // ==========================================================
  // RELEASE
  // ==========================================================

  private handleBlur = (): void => {
    this.releaseAll();
  };

  private handleVisibility = (): void => {
    if (document.hidden) this.releaseAll();
  };

  private releaseAll(): void {
    this.resetJoystick();
    this.closeRadioUi();

    for (const release of [...this.releasers]) {
      release();
    }

    this.releasers.clear();
    this.lookPointers.clear();

    this.input.releaseVirtual();
  }
}