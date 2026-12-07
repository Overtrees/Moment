// 探针共享 launcher（波次2 W3，2026-12-07）：Chromium 路径单源，
// 替代 92 处硬编码。env 覆盖：CHROME_EXE / CHROME 指定 exe；
// MOMENT_PROXY 透传代理（生产域探针出网受限时）；MOMENT_CDP
// 给出时 launchBrowser 走 connectOverCDP（boot_probe 先例）。
import { chromium } from 'playwright-core';

export const exe = process.env.CHROME_EXE || process.env.CHROME
  || (process.env.HOME
    + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');

export const launchOpts = (extra = {}) => ({
  executablePath: exe,
  args: ['--no-sandbox'],
  ...(process.env.MOMENT_PROXY ? { proxy: { server: process.env.MOMENT_PROXY } } : {}),
  ...extra,
});

export async function launchBrowser(extra = {}) {
  if (process.env.MOMENT_CDP) {
    return chromium.connectOverCDP(process.env.MOMENT_CDP);
  }
  return chromium.launch(launchOpts(extra));
}
