// 卡片样式域名族匹配 conformance（cardLayout
// v1 二期）：JS 解析单点对向量全判 + 负对照
// （变异期望/变异优先级必红，证判据非恒绿）。
// iOS Swift / Web Rust 同向量由各自单测与
// verify_ios 分段锁同判。用法：
// node bridge/contract/card-layout-host-conformance.mjs
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const require = createRequire(import.meta.url);
const api = require(join(here,
  "../../rust/apps/web/plugin-host/card-layout-hosts.js"));
const vectors = JSON.parse(readFileSync(
  join(here, "card-layout-host-vectors.json"), "utf8"));

function judge(resolve, cases) {
  const bad = [];
  for (const c of cases) {
    const r = resolve(c.plugins, c);
    const got = r
      ? { winner: { plugin: r.plugin,
            variant: r.variant, tier: r.tier },
          tokens: r.tokens }
      : { winner: null, tokens: vectors.default };
    if (JSON.stringify(got)
        !== JSON.stringify(c.expect)) bad.push(c.name);
  }
  return bad;
}

const bad = judge(api.resolve, vectors.cases);
if (bad.length) {
  console.error("FAIL", bad.join(","));
  process.exit(1);
}
// 负对照一：期望变异（胜者布局改 compact）
// 必被判红——判据认真实输出不认恒绿。
const mutated = structuredClone(vectors.cases);
const target = mutated.find(
  (c) => c.name === "exact-beats-suffix");
target.expect.tokens.layout = "row";
if (judge(api.resolve, mutated).length === 0) {
  console.error("FAIL neg-mutated-expectation-green");
  process.exit(1);
}
// 负对照二：无标签边界的后缀匹配（evilqq.com
// 命中 qq.com 的旧式 endsWith）必被向量判红。
const boundaryLess = (plugins, card) => {
  const host = (card.host || "").toLowerCase();
  for (const [pi, p] of plugins.entries()) {
    const vs = p.cardLayout?.variants || [];
    for (const [vi, v] of vs.entries()) {
      const hosts = Array.isArray(v.apply?.hosts)
        ? v.apply.hosts : [];
      if (hosts.some((h) => host.endsWith(h)))
        return { plugin: pi, variant: vi,
          tier: "suffix",
          tokens: { ...vectors.default,
            layout: v.layout || "top" } };
    }
  }
  return null;
};
const negBad = judge(boundaryLess, vectors.cases);
if (!negBad.includes("evil-prefix-label-no-match")) {
  console.error("FAIL neg-boundaryless-green");
  process.exit(1);
}
console.log(`card-layout-host conformance: `
  + `${vectors.cases.length} cases PASS, `
  + `negative controls red as required`);
