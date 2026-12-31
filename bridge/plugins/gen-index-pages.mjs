#!/usr/bin/env node
// 插件索引后端真分页生成器（2026-12-31 插件页
// 进入卡根治）：index.json 为条目真源，本脚本
// 派生静态分页面随仓发布（raw 即后端，不自建
// 服务器守裁定 B）：
//   index-meta.json          总数/分类计数/页数
//                            + slim 账（id/name/
//                            version/tint/page，
//                            更新判定与按 id 定位
//                            页用，不承载全字段）
//   index-p{n}.json          全部分类第 n 页
//   index-cat-{cat}-p{n}.json 分类第 n 页
// 客户端进页只拉 meta+第 1 页，滚动近底懒加载
// 下一页；永不全量下载 index.json（旧宿主仍可
// 拉全量，兼容不破）。
// 页长 16 评估：单列行高约 92pt、852 高视口
// 可见约 7-8 行，16 约两屏；双列卡约 110pt、
// 两列可见约 12-14 件，16 覆盖首屏加余量，
// 进页不触发第二页。10 条双列不足一屏、进页
// 即追拉；字节差 15KB vs 24KB 远小于一趟
// RTT，故 16。
// 用法：node gen-index-pages.mjs [--check]
//   缺省写派生文件并清陈旧页；--check 只核对
//   派生面与 index.json 逐字重构一致（锁用）。
import { readFileSync, writeFileSync,
  readdirSync, unlinkSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

export const PAGE_SIZE = 16;
export const CATEGORIES =
  ["ops", "diag", "create", "connector"];
const dir = dirname(fileURLToPath(import.meta.url));

export function buildPages(index) {
  const plugins = index.plugins;
  const files = new Map();
  const counts = { all: plugins.length };
  const pages = {};
  const chunk = (list) => {
    const out = [];
    for (let i = 0; i < list.length;
         i += PAGE_SIZE)
      out.push(list.slice(i, i + PAGE_SIZE));
    return out.length ? out : [[]];
  };
  const allChunks = chunk(plugins);
  pages.all = allChunks.length;
  allChunks.forEach((part, i) => {
    files.set(`index-p${i + 1}.json`, {
      version: 1, page: i + 1,
      pageSize: PAGE_SIZE,
      total: plugins.length, plugins: part,
    });
  });
  for (const cat of CATEGORIES) {
    const list = plugins.filter(
      (p) => p.icon && p.icon.tint === cat);
    counts[cat] = list.length;
    const parts = chunk(list);
    pages[cat] = parts.length;
    parts.forEach((part, i) => {
      files.set(`index-cat-${cat}-p${i + 1}.json`, {
        version: 1, category: cat, page: i + 1,
        pageSize: PAGE_SIZE,
        total: list.length, plugins: part,
      });
    });
  }
  const slim = plugins.map((p, i) => ({
    id: p.id, name: p.name, version: p.version,
    tint: (p.icon && p.icon.tint) || "",
    page: Math.floor(i / PAGE_SIZE) + 1,
  }));
  files.set("index-meta.json", {
    version: 1, updatedAt: index.updatedAt,
    pageSize: PAGE_SIZE, total: plugins.length,
    counts, pages, slim,
  });
  return files;
}

const render = (obj) =>
  JSON.stringify(obj, null, 2) + "\n";

function main() {
  const check = process.argv.includes("--check");
  const index = JSON.parse(readFileSync(
    join(dir, "index.json"), "utf8"));
  if (index.version !== 1
      || !Array.isArray(index.plugins)) {
    console.error("index.json malformed");
    process.exit(1);
  }
  const files = buildPages(index);
  const stale = readdirSync(dir).filter((n) =>
    /^index-(meta|p\d+|cat-[a-z]+-p\d+)\.json$/
      .test(n) && !files.has(n));
  if (check) {
    const bad = [];
    for (const [name, obj] of files) {
      let cur = null;
      try {
        cur = readFileSync(join(dir, name), "utf8");
      } catch { /* 缺文件记 bad */ }
      if (cur !== render(obj)) bad.push(name);
    }
    if (stale.length) bad.push(...stale);
    if (bad.length) {
      console.error("index pages drift: "
        + bad.join(","));
      process.exit(1);
    }
    console.log(`index pages OK total=${
      index.plugins.length} pageSize=${PAGE_SIZE}`
      + ` files=${files.size}`);
    return;
  }
  for (const [name, obj] of files)
    writeFileSync(join(dir, name), render(obj));
  for (const name of stale)
    unlinkSync(join(dir, name));
  console.log(`index pages written total=${
    index.plugins.length} files=${files.size}`
    + (stale.length
      ? ` removed=${stale.join(",")}` : ""));
}

if (process.argv[1]
    && fileURLToPath(import.meta.url)
      === process.argv[1]) main();
