// 探针：编辑器资产分片（B 件，2026-12-23 冷启体积
// 审计）——JS 桥 + editor CSS 外置（panels 内嵌首帧）指纹资产、
// 不内嵌主 wasm，SW BIG idle 预缓存、开编辑器前
// fetch 注入、同代锁定错代有界刷新。
// 行为锁（负对照：旧内嵌形态必红）：
// ① dist 恰一件 editor-asset.<gen>.js，文件名世代与
//    资产内嵌世代逐字一致；
// ② 主 wasm 不含桥/CSS 标记串（内嵌残留即红），资产
//    含桥函数与 editor 规则；
// ③ 资产在假 DOM 求值后 style#mn-editor-css 填入
//    CSS 且 __mnEditorBridge 为函数（注入行为）；
// ④ 错代负对照：篡改世代后 ready 判据不成立
//    （与 editor_asset.rs 同判据复刻）；
// ⑤ sw.js BIG 含资产、cacheFirst 认指纹名，CORE 不含。
// Diag 决策行锚：EDITOR-ASSET verdict=（ready/refresh/fail）
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { makeChecker } from './lib/harness.mjs';

const distDir = path.resolve(process.argv[2] || 'rust/apps/web/dist');
const chk = makeChecker();
const ok = chk.ok;

const files = fs.readdirSync(distDir);
const assets = files.filter((f) => /^editor-asset\.[a-f0-9]{10}\.js$/.test(f));
ok(assets.length === 1, `dist 编辑器资产恰一件（实 ${assets.length}）`);
const assetName = assets[0] || '';
const gen = (assetName.match(/^editor-asset\.([a-f0-9]{10})\.js$/) || [])[1] || '';
const asset = assetName ? fs.readFileSync(path.join(distDir, assetName), 'utf8') : '';
ok(asset.startsWith(`window.__mnEditorAssetGen='${gen}';`),
  '资产内嵌世代与文件名世代逐字一致（同代锁定）');

const wasmName = files.find((f) => /moment-web-[a-f0-9]{10}_bg\.wasm$/.test(f)) || '';
const wasm = wasmName ? fs.readFileSync(path.join(distDir, wasmName)) : Buffer.alloc(0);
// 桥标记（core.js 独有串）与 editor CSS 独有类名
for (const marker of ['__mnBridgeCleanup', 'mn-bridge-err', '.editor-root']) {
  ok(!wasm.includes(marker), `主 wasm 不内嵌 ${marker}（分片出关键路径）`);
  ok(asset.includes(marker), `资产含 ${marker}`);
}
// panels 子页首帧关键样式内嵌主 wasm、资产不含（负对照：
// 延后注入致设置页首入无样式跳变，真机实证回归锁）
ok(wasm.includes('.backup-modal'), '主 wasm 内嵌 panels .backup-modal（子页首帧有样式）');
ok(!asset.includes('.backup-modal'), '资产不含 panels 规则（不延后子页样式）');
// 共用面（返回钮/空状态/分区头/开关）内嵌首帧、资产不含
// （负对照：随 editor 延后致首入子页返回钮无样式小方块、
// 开过编辑器才正常，真机 2026-12-23 间歇实证回归锁）
for (const marker of ['.editor-fab {', '.empty-state {', '.section-header {', '.editor-column-toggle-track {']) {
  ok(wasm.includes(marker), `主 wasm 内嵌共用面 ${marker}（首帧有样式）`);
  ok(!asset.includes(marker), `资产不含共用面 ${marker}（不延后）`);
}

// 注入行为：假 DOM 求值资产
const styleEl = { id: '', textContent: '' };
const sandbox = {
  window: {},
  document: {
    getElementById: (id) => (id === 'mn-editor-css' ? styleEl : null),
    createElement: () => ({ id: '', textContent: '' }),
    head: { appendChild: () => {} },
  },
};
sandbox.window = sandbox;
vm.createContext(sandbox);
vm.runInContext(asset, sandbox);
ok(styleEl.textContent.includes('.editor-root')
  && !styleEl.textContent.includes('.backup-modal'),
  '资产求值只填入 editor CSS 到占位 style');
ok(typeof sandbox.__mnEditorBridge === 'function', '资产求值登记桥函数');
ok(sandbox.__mnEditorAssetGen === gen, '求值后世代在位');

// 错代负对照：与 editor_asset.rs ready 判据同形复刻
const ready = (g, bridge) => g === gen && typeof bridge === 'function';
ok(ready(gen, sandbox.__mnEditorBridge), '同代 ready 成立');
ok(!ready('0000000000', sandbox.__mnEditorBridge), '错代 ready 不成立（触发有界刷新面）');
ok(!ready(gen, null), '桥缺失 ready 不成立（失败提示面）');

const sw = fs.readFileSync(path.join(distDir, 'sw.js'), 'utf8');
const core = sw.split('const BIG')[0];
ok(!core.includes('editor-asset'), 'SW CORE 不含编辑器资产（不争首启带宽）');
ok(sw.includes(`'./${assetName}'`), 'SW BIG 含指纹资产（idle 预缓存）');
ok(sw.includes('editor-asset\\.[a-f0-9]{10}\\.js'), 'SW cacheFirst 认资产指纹名');

console.log(`asset=${assetName} bytes=${asset.length} wasm=${wasmName} bytes=${wasm.length}`);
chk.finish('probe_editor_asset_split');
