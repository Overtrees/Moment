// 行内原子一期 Web 全链探针（引用+callout，2026-12-09）：
// 真浏览器走 插入(/quote 段中混排) → 原子面同行 → 光标
// 跨原子/点选/退格整删 → /callout 插入 → 双击子编辑 →
// 保存落盘 children 逐段 → 重开面在 → 导出 MD/HTML →
// 空段 /quote 负对照（仍块级 MD 双态、无原子）。
// 锁行为不锁文本：旧版段中 /quote 整段转 MD 源码，
// atomQuote/storedQuote 必红。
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
const PORT = 8198;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const MEMO = {
  id: 'atomweb1',
  title: '原子一期探针',
  pinned: false,
  createdAt: '2026-12-09T00:00:00.000Z',
  updatedAt: '2026-12-09T00:00:00.000Z',
  doc: [
    { id: 'p1', type: 'paragraph', children: [{ text: '前文甲后文乙' }] },
    { id: 'p2', type: 'paragraph', children: [{ text: '' }] },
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
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-atomweb-'));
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
await page.goto(BASE + '?backend=idb&open=atomweb1', { waitUntil: 'load' });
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
            const memo = m && m.id === 'atomweb1' ? m
              : (m && Array.isArray(m.memos)
                ? m.memos.find((x) => x.id === 'atomweb1') : null);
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

// 1) 段中 /quote 插入混排：光标落 前文甲|后文乙
const para = page.locator('[data-bid="p1"]').first();
await para.click();
await page.keyboard.press('Home');
await page.keyboard.press('ArrowRight');
await page.keyboard.press('ArrowRight');
await page.keyboard.press('ArrowRight');
await page.keyboard.type('/quote');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 10000 })
  .catch(() => {});
await sleep(600);
await page.keyboard.press('Enter');
await sleep(1500);
const atomQuote = await page.evaluate(() => {
  const sp = document.querySelector('[data-bid="p1"] .mn-atom-quote');
  if (!sp) return null;
  const el = document.querySelector('[data-bid="p1"]');
  const r = sp.getBoundingClientRect();
  const er = el.getBoundingClientRect();
  return {
    text: sp.textContent, cls: sp.className,
    ce: sp.getAttribute('contenteditable'),
    sameLine: r.top >= er.top - 2 && r.bottom <= er.top + er.height + 2
      && r.height < er.height + 4,
    paraText: el.innerText,
  };
});
L('[insert quote]', JSON.stringify(atomQuote));
await sleep(2500);
const kids1 = await storedChildren();
L('[stored1]', JSON.stringify(kids1));

// 2) 光标在原子后键入 X（入相邻文本、不入原子）
await page.keyboard.type('X');
await sleep(2500);
const kids2 = await storedChildren();
L('[stored2 after X]', JSON.stringify(kids2), plainOf(kids2));

// 3) ArrowLeft 两步：X 前 → 跨原子到原子前，键入 Y
await page.keyboard.press('ArrowLeft');
await page.keyboard.press('ArrowLeft');
await page.keyboard.type('Y');
await sleep(2500);
const kids3 = await storedChildren();
L('[stored3 after cross+Y]', JSON.stringify(kids3), plainOf(kids3));

// 4) 选区跨原子：段尾 Shift+Home 全选含原子文本
await para.click();
await page.keyboard.press('End');
await page.keyboard.press('Shift+Home');
await sleep(400);
const selText = await page.evaluate(
  () => String(window.getSelection() || ''));
L('[selection across atom]', JSON.stringify(selText));
await page.keyboard.press('ArrowRight');

// 5) 单击原子直开面板（2026-12-13 口径）+ 键盘整选退格整删
await page.locator('[data-bid="p1"] .mn-atom-quote').first().click();
await sleep(400);
const panelOpen = await page.locator('.mn-atom-editor').first()
  .isVisible().catch(() => false);
const selAfterClick = await page.evaluate(
  () => String(window.getSelection() || ''));
L('[click open panel]', panelOpen, JSON.stringify(selAfterClick));
await page.keyboard.press('Escape');
await sleep(400);
await page.evaluate(() => {
  const sp = document.querySelector('[data-bid="p1"] .mn-atom-quote');
  const r = document.createRange(); r.selectNode(sp);
  const sel = window.getSelection(); sel.removeAllRanges(); sel.addRange(r);
});
const selAtom = await page.evaluate(
  () => String(window.getSelection() || ''));
L('[keyboard select atom]', JSON.stringify(selAtom));
await page.keyboard.press('Backspace');
await sleep(2500);
const kids4 = await storedChildren();
L('[stored4 after delete]', JSON.stringify(kids4), plainOf(kids4));

// 6) 段尾 /callout 插入 + 双击子编辑改文
await para.click();
await page.keyboard.press('End');
await page.keyboard.type('/callout');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 10000 })
  .catch(() => {});
await sleep(600);
await page.keyboard.press('Enter');
await sleep(1500);
const atomCallout = await page.evaluate(() => {
  const sp = document.querySelector('[data-bid="p1"] .mn-atom-callout');
  return sp ? { text: sp.textContent, cls: sp.className } : null;
});
L('[insert callout]', JSON.stringify(atomCallout));
await page.locator('[data-bid="p1"] .mn-atom-callout').first().dblclick();
await sleep(600);
const ta = page.locator('.mn-atom-editor').first();
const taVisible = await ta.isVisible().catch(() => false);
L('[atom editor open]', taVisible);
if (taVisible) {
  await ta.fill('标注新词');
  await page.keyboard.press('Enter');
}
await sleep(2500);
const kids5 = await storedChildren();
L('[stored5 after subedit]', JSON.stringify(kids5), plainOf(kids5));

// 7) 重开：面类与文本在
await page.goto(BASE + '?backend=idb&open=atomweb1', { waitUntil: 'load' });
await page.waitForFunction(
  () => document.body && document.body.innerText.includes('标注新词'),
  null, { timeout: 30000, polling: 500 }).catch(() => {});
await sleep(1500);
const reopen = await page.evaluate(() => {
  const sp = document.querySelector('[data-bid="p1"] .mn-atom-callout');
  return {
    face: !!sp, cls: sp ? sp.className : '',
    text: document.body.innerText.includes('标注新词'),
  };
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
  const choice = page.locator(
    `[data-export-format="${format}"]`).first();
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

// 9) 负对照：空段 /quote 仍块级 MD 双态、无原子落段
const para2 = page.locator('[data-bid="p2"]').first();
await para2.click().catch(() => {});
await page.keyboard.type('/quote');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 10000 })
  .catch(() => {});
await sleep(600);
await page.keyboard.press('Enter');
await sleep(1500);
const emptyNeg = await page.evaluate(() => ({
  atomsInP2: document.querySelectorAll('[data-bid="p2"] .mn-atom').length,
  bodyHasQuoteSrc: document.body.innerText.includes('>'),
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

const checks = {
  atomQuoteFace: !!atomQuote && atomQuote.text.includes('引用文字')
    && atomQuote.ce === 'false' && atomQuote.sameLine,
  storedQuote: Array.isArray(kids1) && kids1.length === 3
    && kids1[0].text === '前文甲' && kids1[1].type === 'quote'
    && !!kids1[1].id && kids1[1].children[0].text === '引用文字'
    && kids1[2].text === '后文乙',
  typeAfterAtom: plainOf(kids2) === '前文甲引用文字X后文乙'
    && kids2.some((k) => k.type === 'quote'
      && k.children[0].text === '引用文字'),
  caretCrossAtom: plainOf(kids3) === '前文甲Y引用文字X后文乙',
  selectionAcross: selText.includes('引用文字')
    && selText.includes('前文甲'),
  clickOpenPanel: panelOpen && selAfterClick === '',
  clickSelectAtom: selAtom === '引用文字',
  deleteAtomWhole: Array.isArray(kids4)
    && !kids4.some((k) => k.type === 'quote')
    && plainOf(kids4) === '前文甲YX后文乙',
  atomCalloutFace: !!atomCallout
    && atomCallout.cls.includes('mn-atom-callout-note'),
  subEditSaved: Array.isArray(kids5) && kids5.some(
    (k) => k.type === 'callout' && k.calloutType === 'note'
      && k.children[0].text === '标注新词'),
  reopenFace: reopen.face && reopen.text
    && reopen.cls.includes('mn-atom-callout-note'),
  exportMd: mdOut.includes('标注新词') && mdOut.includes('前文甲'),
  exportHtmlFace: htmlOut.includes('mn-atom-callout')
    && htmlOut.includes('标注新词'),
  emptyParaNoAtom: emptyNeg.atomsInP2 === 0,
};
L('[atom-web checks]', JSON.stringify(checks));
const ok = Object.values(checks).every(Boolean);
L(ok ? '[atom-web] ALL PASS' : '[atom-web] FAIL');
process.exit(ok ? 0 : 1);
