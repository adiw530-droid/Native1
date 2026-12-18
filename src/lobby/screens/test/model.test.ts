// screen model: the pure layout the page and the PNG composer share, fed with real vectors.
//   node --test "src/lobby/screens/test/*.test.ts"
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { PacketReader } from "../../../net/packet.ts";
import { fromHex } from "../../../net/bytes.ts";
import { parseInvenInfo, parseUserInfo } from "../../../net/metaAuth.ts";
import { parseChangeInventory, parseCharaInfo, parseMyInfoBasic } from "../../../net/metaGame.ts";
import { ShopCatalog } from "../../../net/shopCatalog.ts";
import { PlayerStore } from "../../state/PlayerStore.ts";
import { ShopStore } from "../../state/ShopStore.ts";
import { itemName, setClientItemNames, setItemNameTable } from "../../state/itemNames.ts";
import { PAGE, defaultMenuUi, inventoryData, ownedPermanentCharas, shopData, shopOffers } from "../model.ts";

const V = JSON.parse(readFileSync(new URL("../../../net/test/meta-vectors.json", import.meta.url), "utf8")) as { vectors: { conn: string; op: number; hex: string; step: string }[] };
const rd = (op: number, step: string, conn?: string) => new PacketReader(fromHex(V.vectors.find((v) => v.op === op && v.step === step && (!conn || v.conn === conn))!.hex), 2);
function player(): PlayerStore {
  const p = new PlayerStore();
  p.dispatch({ type: "authMeta", userInfo: parseUserInfo(rd(2317, "login")), inventory: parseInvenInfo(rd(2319, "login")), wallet: null });
  p.dispatch({ type: "enter", pushes: { basic: parseMyInfoBasic(rd(2371, "login")), charaInfo: parseCharaInfo(rd(2453, "login", "game-A")), loadout: parseChangeInventory(rd(3082, "login")) } });
  return p;
}

test("inventory data: 9 slots max, equipped flags, filters", () => {
  const p = player();
  const ui = { ...defaultMenuUi(), tab: "weapon" as const };
  const d = inventoryData(p, ui);
  assert.ok(d.slots.length <= PAGE && d.slots.length > 0);
  const prim = d.slots.find((s) => s.itemId === p.weaponLoadout().primary)!;
  assert.equal(prim.button, "Equipped");
  const thr = inventoryData(p, { ...ui, filter: "throw" });
  assert.ok(thr.slots.every((s) => Math.floor(s.itemId / 100000) === 4));
});

test("shop data: server prices only, currency tab and options", async () => {
  const cat = new ShopCatalog();
  for (const v of V.vectors.filter((x) => x.step === "catalog")) cat.onPacket(v.op, new PacketReader(fromHex(v.hex), 2));
  const shop = new ShopStore();
  shop.setData(await cat.decode());
  const p = player();
  const ui = { ...defaultMenuUi(), tab: "item" as const, currency: "gold" as const };
  const offer = shopOffers(shop, ui)[0];
  ui.selected = offer.itemId;
  const d = shopData(p, shop, ui);
  // the recorded catalog is cash-only: gold options are "-" and "Comprar" is disabled, no gold price made up
  assert.ok(d.options.every((o) => o.price === "-" && !o.enabled));
  assert.equal(d.actionEnabled, false);
  const dc = shopData(p, shop, { ...ui, currency: "cash" });
  assert.ok(dc.options[0].price.endsWith("Cash") && dc.actionEnabled);
});

test("shop hides permanently owned characters (default Red Bulls / Acid Pol), keeps duration variants", () => {
  const shop = new ShopStore();
  shop.offers = [
    { itemId: 601001, item: null, options: [{ goodId: 1, itemId: 601001, count: 0, priceGold: 100, priceCash: 0, visibility: 1, tag: 0 }] },
    { itemId: 602002, item: null, options: [{ goodId: 2, itemId: 602002, count: 0, priceGold: 100, priceCash: 0, visibility: 1, tag: 0 }] },
    { itemId: 601016, item: null, options: [{ goodId: 3, itemId: 601016, count: 86400, priceGold: 100, priceCash: 0, visibility: 1, tag: 0 }] },
  ];
  const p = player();
  // the server injects the basic Permanent stock characters into every 2319; stand them in explicitly
  // (the recorded 2017 login vector predates that rows-in-inventory spelling)
  p.dispatch({ type: "itemAuth", item: { objectId: 0x40000000 + 601001, itemId: 601001, equip: 3, count: 0 } });
  p.dispatch({ type: "itemAuth", item: { objectId: 0x40000000 + 602002, itemId: 602002, equip: 3, count: 0 } });
  const owned = ownedPermanentCharas(p);
  assert.ok(owned.has(601001) && owned.has(602002), "default characters are permanent stock in the inventory");
  // a Temporary copy is a duration variant, not a duplicate: add one and it must not enter the owned set
  p.dispatch({ type: "itemAuth", item: { objectId: 990001, itemId: 601016, equip: 2, count: 2626122359 } });
  const ui = { ...defaultMenuUi(), tab: "chara" as const };
  const shown = shopOffers(shop, ui, ownedPermanentCharas(p)).map((o) => o.itemId);
  assert.deepEqual(shown, [601016]);
  // hot tab goes through the same filter
  shop.offers.forEach((o) => o.options.forEach((x) => (x.tag = 1)));
  assert.deepEqual(shopOffers(shop, { ...ui, hot: true }, ownedPermanentCharas(p)).map((o) => o.itemId), [601016]);
});

test("item names: client PT-BR name first, then server snapshot", () => {
  setItemNameTable({ names: { "103004": ["K-2 srv", "system_shop"] } });
  setClientItemNames({ "103004": { name: "K-2" }, "999": { name: "한글" } });
  assert.deepEqual(itemName(103004), { name: "K-2", source: "client-pt-BR" });
  assert.equal(itemName(999).source, "none", "hangul skipped");
});
