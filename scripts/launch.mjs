// 共享浏览器启动器（波次 2 线 C，审计 §3.2.2）：探针启动面单源。
// 此前 92 处探针硬编码 executablePath、无 proxy/CDP/env 覆盖，
// 本机出网受限时生产域探针无路。本文件独立于 tests/ 供线 B
// run_all 分档与各探针逐步迁移调用；探针本体迁移归线 B。
//
// 环境变量（全部可选，凭据只经 env 传入、绝不打印明文）：
//   MOMENT_CDP_URL      已启动 Chromium 的 CDP 端点（如
//                       http://127.0.0.1:9222），设置后走
//                       connectOverCDP，不再本地 launch。
//   MOMENT_CHROME_EXE   Chromium 可执行文件（兼容旧 CHROME_EXE）；
//                       缺省依次找 ~/.cache/ms-playwright 下
//                       headless shell、/usr/lib/chromium/chromium。
//   MOMENT_PROXY        代理 URL（可含凭据）；缺省回落
//                       HTTPS_PROXY/https_proxy。localhost 恒绕过。
//   MOMENT_PROBE_ENV    playwright-core 所在 node_modules 的父目录；
//                       缺省依次找仓内 node_modules、
//                       ~/workspace/tools/probe-env。
//
// 用法（库）：
//   import { launchBrowser } from '../scripts/launch.mjs';
//   const browser = await launchBrowser();
// 用法（冒烟 CLI，部署后打生产域的最小子集）：
//   node scripts/launch.mjs --smoke https://canopies-moment.pages.dev/
//   打印 status/title/console 错误数，失败非零退出。
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.dirname(HERE);

function playwrightCorePath() {
  const candidates = [];
  if (process.env.MOMENT_PROBE_ENV) {
    candidates.push(path.join(process.env.MOMENT_PROBE_ENV, 'node_modules'));
  }
  candidates.push(path.join(REPO, 'node_modules'));
  candidates.push(path.join(os.homedir(), 'workspace/tools/probe-env/node_modules'));
  for (const dir of candidates) {
    const pkg = path.join(dir, 'playwright-core');
    if (fs.existsSync(path.join(pkg, 'package.json'))) return pkg;
  }
  return null;
}

let chromiumCache = null;
export async function loadChromium() {
  if (chromiumCache) return chromiumCache;
  try {
    ({ chromium: chromiumCache } = await import('playwright-core'));
    return chromiumCache;
  } catch { /* 仓内无 node_modules 时走仓外探针环境 */ }
  const pkg = playwrightCorePath();
  if (!pkg) {
    throw new Error(
      'playwright-core not found: set MOMENT_PROBE_ENV to a dir whose ' +
      'node_modules contains playwright-core (e.g. ~/workspace/tools/probe-env)');
  }
  const req = createRequire(path.join(pkg, 'package.json'));
  ({ chromium: chromiumCache } = req(pkg));
  return chromiumCache;
}

export function chromeExe() {
  const fromEnv = process.env.MOMENT_CHROME_EXE || process.env.CHROME_EXE;
  if (fromEnv) return fromEnv;
  const cache = path.join(os.homedir(), '.cache/ms-playwright');
  try {
    const shells = fs.readdirSync(cache)
      .filter((n) => n.startsWith('chromium_headless_shell-'))
      .sort().reverse();
    for (const s of shells) {
      const exe = path.join(cache, s, 'chrome-headless-shell-linux64/chrome-headless-shell');
      if (fs.existsSync(exe)) return exe;
    }
    const full = fs.readdirSync(cache)
      .filter((n) => n.startsWith('chromium-')).sort().reverse();
    for (const s of full) {
      const exe = path.join(cache, s, 'chrome-linux/chrome');
      if (fs.existsSync(exe)) return exe;
    }
  } catch { /* 无 ms-playwright 缓存时落系统 chromium */ }
  return '/usr/lib/chromium/chromium';
}

// 代理配置：返回 playwright proxy 选项或 undefined。
// 凭据只进选项对象，不进任何日志（describeLaunch 只报 host:port）。
export function proxyOption() {
  const raw = process.env.MOMENT_PROXY
    || process.env.HTTPS_PROXY || process.env.https_proxy || '';
  if (!raw) return undefined;
  let u;
  try { u = new URL(raw); } catch { return undefined; }
  const opt = {
    server: `${u.protocol}//${u.hostname}${u.port ? ':' + u.port : ''}`,
    bypass: 'localhost,127.0.0.1,::1',
  };
  if (u.username) opt.username = decodeURIComponent(u.username);
  if (u.password) opt.password = decodeURIComponent(u.password);
  return opt;
}

export function describeLaunch() {
  if (process.env.MOMENT_CDP_URL) {
    let host = '(unparsed)';
    try { host = new URL(process.env.MOMENT_CDP_URL).host; } catch { /* keep */ }
    return `cdp=${host}`;
  }
  const p = proxyOption();
  return `exe=${chromeExe()} proxy=${p ? new URL(p.server).host : 'none'}`;
}

export async function launchBrowser(opts = {}) {
  const chromium = await loadChromium();
  if (process.env.MOMENT_CDP_URL) {
    return chromium.connectOverCDP(process.env.MOMENT_CDP_URL);
  }
  const proxy = proxyOption();
  return chromium.launch({
    executablePath: chromeExe(),
    args: ['--no-sandbox'],
    ...(proxy ? { proxy } : {}),
    ...opts,
  });
}

// 冒烟子集：打开目标页，等 load + 应用挂载信号（#app 子节点或
// Diag 首行），报 status/title/console 错误。生产域与归档本地
// 服同路；本机 Chromium 出网受限时靠 MOMENT_PROXY/MOMENT_CDP_URL。
export async function smoke(url, timeoutMs = 60000) {
  const browser = await launchBrowser();
  const errors = [];
  try {
    const ctx = await browser.newContext();
    const page = await ctx.newPage();
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
    page.on('pageerror', (e) => errors.push(String(e)));
    const resp = await page.goto(url, { waitUntil: 'load', timeout: timeoutMs });
    const status = resp ? resp.status() : 0;
    await page.waitForFunction(
      () => {
        const app = document.querySelector('#app');
        const diag = localStorage.getItem('moment_diag_v1');
        return (app && app.children.length > 0) || (diag && diag.length > 2);
      },
      null, { timeout: timeoutMs });
    const title = await page.title();
    return { status, title, consoleErrors: errors.length, firstError: errors[0] || '' };
  } finally {
    await browser.close().catch(() => {});
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const args = process.argv.slice(2);
  if (args[0] === '--smoke' && args[1]) {
    console.log(`launch: ${describeLaunch()}`);
    smoke(args[1]).then((r) => {
      console.log(`smoke ${args[1]} status=${r.status} title=${JSON.stringify(r.title)} ` +
        `consoleErrors=${r.consoleErrors}${r.firstError ? ' first=' + r.firstError.slice(0, 160) : ''}`);
      process.exit(r.status === 200 ? 0 : 1);
    }).catch((e) => {
      console.error(`smoke FAILED ${args[1]}: ${String(e).slice(0, 300)}`);
      process.exit(1);
    });
  } else {
    console.log('usage: node scripts/launch.mjs --smoke <url>');
    console.log('env: MOMENT_CDP_URL / MOMENT_CHROME_EXE / MOMENT_PROXY / MOMENT_PROBE_ENV');
    process.exit(args.length ? 2 : 0);
  }
}
