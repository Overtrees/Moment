// 行内原子二期短代码 Web 全链探针（2026-12-10，core
// 7d610d66）：真浏览器走 段中 /codeBlock 插入混排 →
// mn-atom-code 面同行等宽 → 光标跨原子/选区跨原子/
// 点选 → 双击子编辑字面保真+换行折空格单行守卫 →
// 落盘 children 逐段（无 calloutType/无语言字段）→
// 重开面在 → MD 预览 [[moment-code:]] kind 分发面 →
// 导出 MD 扩展语法/HTML mn-atom-code → 退格整删 →
// 空段 /codeBlock 负对照（仍块级围栏、无原子）。
// 锁行为：旧版段中 /codeBlock 整段转围栏源码，
// atomCode/storedCode 必红；预览旧口径 code 误落
// quote 面，previewKind 必红。
// 用法：node tests/probe_inline_atom_web.mjs [distDir]
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(root, '..');
const distDir = process.argv[2]
  ? path.resolve(process.argv[2])
  : path.join(repo, 'rust', 'apps', 'web', 'dist');
const PORT = 8199;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const MEMO = {
  id: 'codeatomweb1',
  title: '短代码原子探针',
  pinned: false,
  createdAt: '2026-12-09T00:00:00.000Z',
  updatedAt: '2026-12-09T00:00:00.000Z',
  doc: [
    { id: 'p1', type: 'paragraph', children: [{ text: '前文甲后文乙' }] },
    { id: 'p2', type: 'paragraph', children: [{ text: '' }] },
    { id: 'p3', type: 'paragraph', children: [{ text: '> 见 [[moment-code:let y = 2]] 尾' }] },
  ],
};
const memosJson = JSON.stringify({ version: 1, memos: [MEMO] });
const MIME = { '.html': 'text/html', '.js': 'text/javascript',
  '.wasm': 'application/wasm', '.json': 'application/json',
  '.png': 'image/png', '.css': 'text/css' };
const server = http.createServer((req, res) => {
  const p = decodeURIComponent(new URL(req.url, BASE).pathname);
  const file = p === '/seed.html'
    ? null
    : path.join(distDir, p === '/' ? 'index.html' : p);
  const headers = {
    'Cross-Origin-Opener-Policy': 'same-origin',
    'Cross-Origin-Embedder-Policy': 'require-corp',
    'Cross-Origin-Resource-Policy': 'same-origin',
    'Cache-Control': 'no-store',
  };
  if (!file) {
    res.writeHead(200, { 'Content-Type': 'text/html', ...headers });
    res.end('<html><body>seed</body></html>');
    return;
  }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404, headers); res.end('nf'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
      ...headers,
    });
    res.end(data);
  });
});
await new Promise((r) => server.listen(PORT, r));

const exe = process.env.HOME
  + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-codeatomweb-'));
const ctx = await chromium.launchPersistentContext(dir, {
  executablePath: exe, args: ['--no-sandbox'],
});
const seed = await ctx.newPage();
await seed.goto(BASE + 'seed.html', { waitUntil: 'load' });
await seed.evaluate(async (m) => {
  await new Promise((res, rej) => {
    const del = indexedDB.deleteDatabase('moment-web');
    del.onsuccess = () => res(); del.onerror = () => rej(del.error);
    del.onblocked = () => res();
  });
  await new Promise((res, rej) => {
    const req = indexedDB.open('moment-web', 2);
    req.onupgradeneeded = () => {
      const db = req.result;
      db.createObjectStore('kv');
      db.createObjectStore('memos');
      db.createObjectStore('attachments');
    };
    req.onsuccess = () => {
      const db = req.result;
      const tx = db.transaction('kv', 'readwrite');
      tx.objectStore('kv').put(m, 'memos_json');
      tx.objectStore('kv').put('{"version":1,"attachments":{}}', 'manifest_json');
      tx.oncomplete = () => { db.close(); res(); };
      tx.onerror = () => rej(tx.error);
    };
    req.onerror = () => rej(req.error);
  });
}, memosJson);
await seed.close();

const page = await ctx.newPage();
page.on('pageerror', (e) => L('[pageerror]', String(e).slice(0, 200)));
await page.goto(BASE + '?backend=idb&open=codeatomweb1', { waitUntil: 'load' });
await page.waitForFunction(
  () => document.body && document.body.innerText.includes('前文甲后文乙'),
  null, { timeout: 30000, polling: 500 }).catch(() => {});
await sleep(1500);

async function storedChildren() {
  return page.evaluate(() => new Promise((resolve) => {
    const req = indexedDB.open('moment-web');
    req.onerror = () => resolve(null);
    req.onsuccess = () => {
      const db = req.result;
      if (![...db.objectStoreNames].includes('memos')) {
        db.close(); resolve(null); return;
      }
      const tx = db.transaction(['memos'], 'readonly');
      tx.objectStore('memos').getAll().onsuccess = (e) => {
        let found = null;
        for (const v of e.target.result) {
          try {
            const m = typeof v === 'string' ? JSON.parse(v) : v;
            const memo = m && m.id === 'codeatomweb1' ? m
              : (m && Array.isArray(m.memos)
                ? m.memos.find((x) => x.id === 'codeatomweb1') : null);
            if (memo && memo.doc && memo.doc[0]) found = memo.doc[0].children;
          } catch { /* skip */ }
        }
        resolve(found);
      };
      tx.onerror = () => { db.close(); resolve(null); };
    };
  }));
}
const plainOf = (kids) => (kids || []).map(
  (k) => k.text ?? (k.children || []).map((c) => c.text || '').join('')).join('');


// 0) MD 预览 kind 分发：[[moment-code:]] 出 code 面不误落 quote
const preview = await page.evaluate(() => {
  const sp = document.querySelector('[data-bids="p3"] .mn-atom-inline, [data-bid="p3"] .mn-atom-inline');
  return sp ? { cls: sp.className, text: sp.textContent,
    atom: sp.getAttribute('data-moment-atom') } : null;
});
L('[preview kind]', JSON.stringify(preview));

// 1) 段中 /codeBlock 插入混排：光标落 前文甲|后文乙
const para = page.locator('[data-bid="p1"]').first();
await para.click();
await page.keyboard.press('Home');
await page.keyboard.press('ArrowRight');
await page.keyboard.press('ArrowRight');
await page.keyboard.press('ArrowRight');
await page.keyboard.type('/codeBlock');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 10000 })
  .catch(() => {});
await sleep(600);
await page.keyboard.press('Enter');
await sleep(1500);
const atomCode = await page.evaluate(() => {
  const sp = document.querySelector('[data-bid="p1"] .mn-atom-code');
  if (!sp) return null;
  const el = document.querySelector('[data-bid="p1"]');
  const r = sp.getBoundingClientRect();
  const er = el.getBoundingClientRect();
  return {
    text: sp.textContent, cls: sp.className,
    ce: sp.getAttribute('contenteditable'),
    mono: /mono|Menlo|Consolas/i.test(getComputedStyle(sp).fontFamily),
    sameLine: r.top >= er.top - 2 && r.bottom <= er.top + er.height + 2
      && r.height < er.height + 4,
    paraText: el.innerText,
  };
});
L('[insert code]', JSON.stringify(atomCode));
await sleep(2500);
const kids1 = await storedChildren();
L('[stored1]', JSON.stringify(kids1));

// 2) 光标在原子后键入 X（入相邻文本、不入原子）
await page.keyboard.type('X');
await sleep(2500);
const kids2 = await storedChildren();
L('[stored2 after X]', JSON.stringify(kids2), plainOf(kids2));

// 3) ArrowLeft 两步跨原子，键入 Y 落原子前
await page.keyboard.press('ArrowLeft');
await page.keyboard.press('ArrowLeft');
await page.keyboard.type('Y');
await sleep(2500);
const kids3 = await storedChildren();
L('[stored3 after cross+Y]', JSON.stringify(kids3), plainOf(kids3));

// 4) 选区跨原子 + 单击整选
await para.click();
await page.keyboard.press('End');
await page.keyboard.press('Shift+Home');
await sleep(400);
const selText = await page.evaluate(() => String(window.getSelection() || ''));
L('[selection across atom]', JSON.stringify(selText));
await page.keyboard.press('ArrowRight');
await page.locator('[data-bid="p1"] .mn-atom-code').first().click();
await sleep(400);
const selAtom = await page.evaluate(() => String(window.getSelection() || ''));
L('[click select atom]', JSON.stringify(selAtom));

// 5) 双击子编辑：字面标记逐字保真
await page.locator('[data-bid="p1"] .mn-atom-code').first().dblclick();
await sleep(600);
const ta = page.locator('.mn-atom-editor').first();
const taVisible = await ta.isVisible().catch(() => false);
const taRows = taVisible ? await ta.evaluate((e) => e.rows) : -1;
L('[atom editor open]', taVisible, 'rows', taRows);
if (taVisible) {
  await ta.fill('let x = **字面** <tag>');
  await page.keyboard.press('Enter');
}
await sleep(2500);
const kids4 = await storedChildren();
L('[stored4 after subedit]', JSON.stringify(kids4), plainOf(kids4));

// 6) 单行守卫：子编辑粘入换行 → 折空格落盘，不产多行原子
await page.locator('[data-bid="p1"] .mn-atom-code').first().dblclick();
await sleep(600);
if (await ta.isVisible().catch(() => false)) {
  await ta.fill('甲行\n乙行');
  await page.keyboard.press('Enter');
}
await sleep(2500);
const kids5 = await storedChildren();
L('[stored5 newline fold]', JSON.stringify(kids5));
// 还原字面内文供导出断言
await page.locator('[data-bid="p1"] .mn-atom-code').first().dblclick();
await sleep(600);
if (await ta.isVisible().catch(() => false)) {
  await ta.fill('let x = **字面** <tag>');
  await page.keyboard.press('Shift+Enter');
}
await sleep(2500);
const kids6 = await storedChildren();
const editorGone = !(await ta.isVisible().catch(() => false));
L('[stored6 shift-enter commit]', JSON.stringify(kids6), 'editorGone', editorGone);

// 7) 重开：面类与文本在
await page.goto(BASE + '?backend=idb&open=codeatomweb1', { waitUntil: 'load' });
await page.waitForFunction(
  () => document.body && document.body.innerText.includes('let x = **字面**'),
  null, { timeout: 30000, polling: 500 }).catch(() => {});
await sleep(1500);
const reopen = await page.evaluate(() => {
  const sp = document.querySelector('[data-bid="p1"] .mn-atom-code');
  return { face: !!sp, cls: sp ? sp.className : '',
    text: document.body.innerText.includes('let x = **字面** <tag>') };
});
L('[reopen]', JSON.stringify(reopen));

// 8) 导出 MD/HTML 真 UI
async function exportViaUi(format) {
  const menuBtn = page.locator(
    'button[aria-label*="菜单"], button[aria-label*="more options" i]').first();
  await menuBtn.click({ timeout: 10000 });
  const item = page.locator('.menu-item',
    { hasText: /导出笔记|Export note/ }).first();
  await item.click({ timeout: 10000 });
  const choice = page.locator(`[data-export-format="${format}"]`).first();
  await choice.waitFor({ state: 'visible', timeout: 10000 });
  const dlP = page.waitForEvent('download', { timeout: 20000 });
  await choice.click();
  const dl = await dlP;
  const p = await dl.path();
  const content = p ? fs.readFileSync(p, 'utf8') : '';
  L(`[export ${format}] bytes:`, Buffer.byteLength(content));
  await sleep(800);
  return content;
}
let mdOut = ''; let htmlOut = '';
try {
  mdOut = await exportViaUi('markdown');
  htmlOut = await exportViaUi('html');
} catch (e) {
  L('[export err]', String(e).slice(0, 300));
}

// 9) 单击整选 + 退格整删
await page.locator('[data-bid="p1"] .mn-atom-code').first().click();
await sleep(400);
await page.keyboard.press('Backspace');
await sleep(2500);
const kids7 = await storedChildren();
L('[stored7 after delete]', JSON.stringify(kids7), plainOf(kids7));

// 10) 负对照：空段 /codeBlock 仍块级围栏、无原子落段
const para2 = page.locator('[data-bid="p2"]').first();
await para2.click().catch(() => {});
await page.keyboard.type('/codeBlock');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 10000 })
  .catch(() => {});
await sleep(600);
await page.keyboard.press('Enter');
await sleep(1500);
const emptyNeg = await page.evaluate(() => ({
  atomsInP2: document.querySelectorAll('[data-bid="p2"] .mn-atom').length,
  bodyHasFence: document.body.innerText.includes('```'),
}));
L('[empty para negative]', JSON.stringify(emptyNeg));

const diag = await page.evaluate(() => {
  try {
    const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
    return (Array.isArray(v) ? v.map(String) : []).slice(-25);
  } catch { return []; }
});
L('[diag tail]\n' + diag.join('\n'));

await ctx.close();
server.close();

const codeKid = (kids) => (kids || []).find((k) => k.type === 'codeBlock');
const checks = {
  previewKind: !!preview && preview.cls.includes('mn-atom-code')
    && !preview.cls.includes('mn-atom-quote')
    && preview.atom === 'codeBlock' && preview.text.includes('let y = 2'),
  atomCodeFace: !!atomCode && atomCode.text === 'code'
    && atomCode.ce === 'false' && atomCode.sameLine && atomCode.mono,
  storedCode: Array.isArray(kids1) && kids1.length === 3
    && kids1[0].text === '前文甲' && kids1[1].type === 'codeBlock'
    && !!kids1[1].id && kids1[1].children[0].text === 'code'
    && !('calloutType' in kids1[1]) && kids1[2].text === '后文乙',
  typeAfterAtom: plainOf(kids2) === '前文甲codeX后文乙'
    && codeKid(kids2)?.children[0].text === 'code',
  caretCrossAtom: plainOf(kids3) === '前文甲YcodeX后文乙',
  selectionAcross: selText.includes('code') && selText.includes('前文甲'),
  clickSelectAtom: selAtom === 'code',
  subEditLiteral: taVisible && taRows === 1
    && codeKid(kids4)?.children[0].text === 'let x = **字面** <tag>',
  newlineFolded: codeKid(kids5)?.children[0].text === '甲行 乙行',
  shiftEnterCommits: editorGone
    && codeKid(kids6)?.children[0].text === 'let x = **字面** <tag>',
  reopenFace: reopen.face && reopen.text
    && reopen.cls.includes('mn-atom-code'),
  exportMdSyntax: mdOut.includes('[[moment-code:let x = **字面** <tag>]]'),
  exportHtmlFace: htmlOut.includes('mn-atom-code')
    && htmlOut.includes('&lt;tag&gt;'),
  deleteAtomWhole: Array.isArray(kids7) && !codeKid(kids7)
    && plainOf(kids7) === '前文甲YX后文乙',
  emptyParaNoAtom: emptyNeg.atomsInP2 === 0 && emptyNeg.bodyHasFence,
};
L('[code-atom-web checks]', JSON.stringify(checks));
const ok = Object.values(checks).every(Boolean);
L(ok ? '[code-atom-web] ALL PASS' : '[code-atom-web] FAIL');
process.exit(ok ? 0 : 1);
