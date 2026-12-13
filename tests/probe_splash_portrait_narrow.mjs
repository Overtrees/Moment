// 开屏窄屏锁竖屏探针（fix_splash_portrait_narrow，2026-12-13）：
// 手机横屏（852×393 coarse）静态背板 art 须竖屏画幅居中
// （宽=高×1179/2556、中心=视口中心）；大屏横屏（1180×820）
// 全幅不受影响。伺服源 index.html 本体（其余请求 404，
// 背板不被应用摘除，量测对象=首帧呈现）。
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const INDEX = fs.readFileSync(path.join(ROOT, 'rust/apps/web/index.html'));
const SHOTS = process.env.SHOT_DIR || '/tmp/splash-portrait-shots';
fs.mkdirSync(SHOTS, { recursive: true });

const server = http.createServer((req, res) => {
  if (req.url === '/' || req.url.startsWith('/index')) {
    res.writeHead(200, { 'content-type': 'text/html' }); res.end(INDEX);
  } else { res.writeHead(404); res.end(); }
});
await new Promise(r => server.listen(0, r));
const url = `http://127.0.0.1:${server.address().port}/`;
const browser = await chromium.launch({ executablePath: exe });
let fail = 0;
const ok = (name, cond, detail) => {
  console.log(`${cond ? 'PASS' : 'FAIL'} ${name} ${detail}`);
  if (!cond) fail++;
};

async function measure(viewport, hasTouch, shot) {
  const ctx = await browser.newContext({ viewport, hasTouch, isMobile: hasTouch });
  const page = await ctx.newPage();
  await page.goto(url);
  await page.waitForTimeout(300);
  const box = await page.evaluate(() => {
    const el = document.querySelector('#mn-splash-static .mn-splash-art');
    const r = el.getBoundingClientRect();
    return { x: r.x, y: r.y, w: r.width, h: r.height,
             coarse: matchMedia('(pointer: coarse)').matches };
  });
  await page.screenshot({ path: path.join(SHOTS, shot) });
  await ctx.close();
  return box;
}

const narrow = await measure({ width: 852, height: 393 }, true, 'web-narrow-landscape.png');
const expectW = 393;
ok('窄横屏竖画幅', Math.abs(narrow.w - expectW) < 2 && Math.abs(narrow.h - 393 * 2556 / 1179) < 2,
   `art=${narrow.w.toFixed(1)}x${narrow.h} expectW=${expectW.toFixed(1)} coarse=${narrow.coarse}`);
ok('窄横屏居中', Math.abs(narrow.x + narrow.w / 2 - 426) < 2, `cx=${(narrow.x + narrow.w / 2).toFixed(1)}`);

const large = await measure({ width: 1180, height: 820 }, true, 'web-large-landscape.png');
ok('大屏全幅不受影响', Math.abs(large.w - 1180) < 2 && Math.abs(large.h - 820) < 2,
   `art=${large.w}x${large.h}`);

const portrait = await measure({ width: 393, height: 852 }, true, 'web-narrow-portrait.png');
ok('窄竖屏全幅', Math.abs(portrait.w - 393) < 2 && Math.abs(portrait.h - 852) < 2,
   `art=${portrait.w}x${portrait.h}`);

await browser.close();
server.close();
console.log(fail ? `FAIL ${fail}` : 'ALL PASS');
process.exit(fail ? 1 : 0);
