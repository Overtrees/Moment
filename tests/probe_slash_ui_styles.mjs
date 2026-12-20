// 审计探针（/菜单非卡片全项 UI 样式）：逐项插入→编辑→
// 渲染→点回编辑，真点击+截图，量测几何/字号字重/行高/
// 颜色/边框底色/内距圆角，与 tokens.css 规格对照断言。
// 用法：node probe_slash_ui_styles.mjs [base] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { mkdirSync } from 'node:fs';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const engine = process.argv[3] || 'webkit';
const SHOT = process.env.SHOT_DIR || '/tmp/slashui-shots';
mkdirSync(SHOT, { recursive: true });
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
// act: [渲染目标选择器, 提交键序列, 期望样式子集]
const SPEC = {
  heading1: ['.editor-body h1', ['Enter'], { fontSize: '26px', fontWeight: '700' }],
  heading2: ['.editor-body h2', ['Enter'], { fontSize: '21px', fontWeight: '700' }],
  heading3: ['.editor-body h3', ['Enter'], { fontSize: '18px', fontWeight: '700' }],
  paragraph: [null, ['Enter'], {}],
  quote: ['.editor-body .mn-atom-quote', ['Enter'],
    { fontSize: '15px', color: 'rgb(26, 26, 26)', borderRadius: '12px' }],
  todo: ['.editor-body li', ['Enter', 'Enter'], {}],
  divider: ['.editor-body hr', [], {}],
  bold: ['.editor-body strong', ['Enter'], { fontWeight: '700' }],
  italic: ['.editor-body em', ['Enter'], { fontStyle: 'italic' }],
  highlight: ['.moment-highlight', ['Enter'], { fontWeight: '700' }],
  // 标签蓝锁行为（fix_web_slash_tag_paint）：/ 插入后渲染
  // 须为 mn-tag-text 蓝字（--glass-label-accent #005bbb），
  // 与手输 #标签 同色；旧探针 selector=null 只查落字漏检黑字。
  hashtag: ['.editor-body .mn-tag-text', ['Enter'], { color: 'rgb(0, 91, 187)' }],
  codeBlock: ['.editor-body .mn-atom-code', ['Enter'],
    { fontSize: '13px', borderRadius: '8px' }],
  bulletList: ['.editor-body ul li', ['Enter', 'Enter'], {}],
  numberList: ['.editor-body ol li', ['Enter', 'Enter'], {}],
  callout: ['.editor-body .mn-atom-callout', ['Enter'],
    { fontSize: '14px', borderRadius: '12px' }],
  link: ['.editor-body a', [], {}],
  code: ['.editor-body code', ['Enter'], {}],
  strikethrough: ['.editor-body del', ['Enter'], { textDecorationLine: 'line-through' }],
  formula: ['.editor-body .mn-atom-formula', ['Enter'], {}],
  mathBlock: ['.editor-body .mn-atom-math', ['Enter'], {}],
};
const ACTS = process.env.ACTS ? process.env.ACTS.split(',') : [...Object.keys(SPEC).filter((a) => a !== 'link'), 'link'];
const FIXTURE = ACTS.map((a) => ({
  id: 'su-' + a + 'x', title: 'su-' + a + 'x', pinned: false,
  createdAt: TS, updatedAt: TS,
  doc: [para('su-' + a + 'x' + '-label', '标签段'), para('su-' + a + 'x' + '-tail', '')],
}));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => { if (String(e).includes('ipapi.co')) return; pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160)); });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'su.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const measure = (sel) => page.evaluate((s) => {
  const el = s ? document.querySelector(s) : null;
  const src = document.querySelector('.editor-body [data-btype="mdsrc"]')
    || document.querySelector('.mn-atom-editor');
  const body = document.querySelector('.editor-body');
  const pick = (e) => {
    if (!e) return null;
    const cs = getComputedStyle(e);
    const r = e.getBoundingClientRect();
    return { tag: e.tagName, cls: e.className, text: (e.innerText || '').slice(0, 40),
      x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height * 10) / 10,
      fontSize: cs.fontSize, fontWeight: cs.fontWeight, fontStyle: cs.fontStyle,
      lineHeight: cs.lineHeight, color: cs.color, backgroundColor: cs.backgroundColor,
      borderLeftWidth: cs.borderLeftWidth, borderLeftColor: cs.borderLeftColor,
      borderBottomWidth: cs.borderBottomWidth, paddingTop: cs.paddingTop,
      paddingLeft: cs.paddingLeft, marginTop: cs.marginTop, marginBottom: cs.marginBottom,
      borderRadius: cs.borderRadius, textDecorationLine: cs.textDecorationLine,
      fontFamily: cs.fontFamily.slice(0, 40) };
  };
  return { render: pick(el), edit: pick(src),
    bodyText: body ? body.innerText.replace(/\n+/g, '|').slice(0, 140) : null,
    html: body ? body.innerHTML.slice(0, 900) : null };
}, sel);

for (const act of ACTS) {
  const [sel, commits, expect] = SPEC[act];
  await page.goto(base + '?open=su-' + act + 'x', { waitUntil: 'load' });
  try {
    await page.waitForSelector(`[data-bid="su-${act}x-label"]`, { timeout: 15000 });
  } catch {
    await page.goto(base, { waitUntil: 'load' });
    await page.waitForTimeout(1500);
    await page.goto(base + '?open=su-' + act + 'x', { waitUntil: 'load' });
    await page.waitForSelector(`[data-bid="su-${act}x-label"]`, { timeout: 30000 });
  }
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
  await page.click(`[data-bid="su-${act}x-label"]`);
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  try { await page.waitForSelector(row, { timeout: 8000 }); }
  catch { ok(act + ' 菜单行存在', false); continue; }
  await page.click(row);
  await page.waitForTimeout(900);
  if (act === 'hashtag') {
    // 插入即时渲染（种子选中态、未打字）：须已蓝字，
    // 与手输 #标签 成形即蓝一致（fix_web_slash_tag_paint
    // 负对照：旧实现此拍恒黑、打字同步后才蓝）。
    const imm = await measure(sel);
    ok('hashtag 插入即时蓝字（种子选中态）',
      !!imm.render && imm.render.color === 'rgb(0, 91, 187)',
      JSON.stringify(imm.render && { cls: imm.render.cls, text: imm.render.text, color: imm.render.color }));
  }
  if (act === 'link') {
    await page.fill('.slash-link-input', 'https://example.com');
    await page.click('.slash-link-submit');
    await page.waitForTimeout(800);
  } else if (act !== 'divider') {
    await page.keyboard.type(act === 'formula' || act === 'mathBlock' ? 'E=mc^2' : '样式文');
    await page.waitForTimeout(500);
  }
  const mEdit = await measure(sel);
  if (['quote','callout','codeBlock','formula','mathBlock'].includes(act)) {
    // 原子项编辑态 = 子编辑面板：面板文本框可见且载打字内容
    const pv = await page.evaluate(() => {
      const ta = document.querySelector('.mn-atom-editor');
      return ta ? { val: ta.value, fontSize: getComputedStyle(ta).fontSize } : null;
    });
    ok(act + ' 编辑态面板载文可见',
      !!pv && pv.val.includes(act === 'formula' || act === 'mathBlock' ? 'E=mc^2' : '样式文') && pv.fontSize !== '0px',
      JSON.stringify(pv));
  }
  if (['heading1','heading2','heading3'].includes(act)) {
    const vis = await page.evaluate(() => {
      const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
      if (!el) return null;
      const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
      let n; const out = [];
      while ((n = walker.nextNode())) {
        if (n.textContent.includes('样式文')) {
          out.push({ parentCls: n.parentElement.className,
            fontSize: getComputedStyle(n.parentElement).fontSize });
        }
      }
      return out;
    });
    ok(act + ' 编辑态正文可见（不在 font-size:0 骨架 span 内）',
      !!vis && vis.length > 0 && vis.every((v) => v.fontSize !== '0px'),
      JSON.stringify(vis));
  }
  if (['bulletList','numberList'].includes(act)) {
    ok(act + ' 种子打字替换（无种子残留）',
      !(mEdit.bodyText || '').includes('列表项'),
      mEdit.bodyText);
  }
  if (act === 'callout') {
    // 原子编辑期面文仍显种子，种子替换认面板值
    const pv = await page.evaluate(() => document.querySelector('.mn-atom-editor')?.value ?? '');
    ok('callout 种子打字替换（面板无种子残留）',
      pv.includes('样式文') && !pv.includes('提示内容'), pv);
  }
  if (act === 'divider') {
    const bg = await page.evaluate(() => {
      const hr = document.querySelector('.editor-body hr');
      return hr ? getComputedStyle(hr).backgroundImage : null;
    });
    ok('divider 分隔线对比达标（非 border-color 极淡）',
      !!bg && !bg.includes('rgba(0, 0, 0, 0.05)'), String(bg));
  }
  await page.screenshot({ path: `${SHOT}/${act}-edit.png` });
  for (const k of commits) { await page.keyboard.press(k); await page.waitForTimeout(700); }
  // 焦点转移兜底提交（点标签段）
  await page.click(`[data-bid="su-${act}x-label"]`).catch(() => {});
  await page.waitForTimeout(700);
  const mRender = await measure(sel);
  await page.screenshot({ path: `${SHOT}/${act}-render.png` });
  console.log('UI', act, JSON.stringify({ edit: mEdit.edit, render: mRender.render, body: mRender.bodyText }));
  if (!mRender.render && sel) console.log('UI-HTML', act, mRender.html);
  if (sel) {
    ok(act + ' 渲染目标存在', !!mRender.render, mRender.bodyText);
    for (const [k, v] of Object.entries(expect)) {
      ok(`${act} 样式 ${k}=${v}`, mRender.render && mRender.render[k] === v,
        mRender.render ? String(mRender.render[k]) : 'no-render');
    }
    if (mRender.render) {
      ok(act + ' 渲染不溢出视口', mRender.render.x >= 0 && mRender.render.x + mRender.render.w <= 394,
        `x=${mRender.render.x} w=${mRender.render.w}`);
      ok(act + ' 渲染高度>0', mRender.render.h > 0, String(mRender.render.h));
    }
    // 点渲染回编辑（divider 无编辑态、todo 点文字区；
    // hashtag 为普通段蓝字、无 mdsrc 编辑态）
    if (act !== 'divider' && act !== 'link' && act !== 'hashtag' && mRender.render) {
      const r = mRender.render;
      await page.mouse.click(r.x + Math.min(r.w - 4, Math.max(36, r.w / 2)), r.y + Math.max(4, r.h / 3));
      await page.waitForTimeout(700);
      const mBack = await measure(sel);
      console.log('UI-BACK', act, JSON.stringify({ edit: mBack.edit, body: mBack.bodyText }));
      ok(act + ' 点击渲染回编辑态', !!mBack.edit, mBack.bodyText);
    }
  } else {
    ok(act + ' 正文落字', (mRender.bodyText || '').includes('样式文'), mRender.bodyText);
  }
}
ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();
