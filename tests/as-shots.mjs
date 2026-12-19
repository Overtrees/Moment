import { chromium } from 'playwright-core';
import { zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import fs from 'fs';
const base = 'http://localhost:8096/';
const out = process.env.HOME + '/workspace/your_files/export-optimize-20261219/';
const b64 = fs.readFileSync('/tmp/bigpng.b64','utf8').trim();
const bigPng = Buffer.from(b64,'base64');
const ts = new Date().toISOString();
const para=(id,text)=>({id,type:'paragraph',children:[{text}]});
const zip = zipStore([
  { name:'memos.json', data: JSON.stringify({version:2,exportedAt:ts,memos:[{id:'as1',title:'压缩测试',pinned:false,createdAt:ts,updatedAt:ts,doc:[para('a-p1','压缩段正文，导出面板同景图夹具。'),{id:'a-img',type:'image',attrs:{fileId:'big1'},children:[]}]}],avatars:{}})},
  { name:'manifest.json', data: JSON.stringify({version:1,attachments:{big1:{name:'截图.png',type:'image/png'}}})},
  { name:'attachments/big1', data: bigPng },
]);
const browser = await chromium.launch({ executablePath: exe, args:['--no-sandbox'] });
for (const scheme of ['light','dark']) {
  const ctx = await browser.newContext({ viewport:{width:393,height:852}, hasTouch:true, colorScheme: scheme });
  const page = await ctx.newPage();
  await page.goto(base,{waitUntil:'load'});
  await page.waitForSelector('.list-item',{timeout:20000});
  await page.$eval('h1.page-title',e=>e.click());
  await page.waitForSelector('.page-content',{timeout:8000});
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import',{state:'attached',timeout:8000});
  await page.setInputFiles('#file-import',{name:'as.zip',mimeType:'application/zip',buffer:zip});
  await page.waitForSelector('.backup-modal',{timeout:8000});
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(()=>document.querySelector('.backup-toast')?.innerText.includes('已导入'),null,{timeout:15000});
  await page.goto(base+'?open=as1',{waitUntil:'load'});
  await page.waitForSelector('.editor-body [data-bid]',{timeout:15000});
  await page.waitForFunction(()=>!document.querySelector('#mn-splash'),null,{timeout:10000});
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel',{timeout:8000});
  await page.locator('.editor-menu-panel .menu-item',{hasText:'导出'}).first().click();
  await page.waitForSelector('.editor-export-panel',{timeout:8000});
  await page.waitForTimeout(600);
  await page.screenshot({ path: out + `web-panel-${scheme}.png` });
  await page.click('[data-export-format="markdown"]');
  await page.waitForSelector('.export-go',{timeout:8000});
  await page.locator('.export-opt-group .seg-btn',{hasText:'体积优先'}).click();
  await page.locator('.export-opt-group .seg-btn',{hasText:'WebP'}).click();
  await page.waitForTimeout(400);
  await page.screenshot({ path: out + `web-md-sub-${scheme}.png` });
  await page.click('.export-back').catch(()=>{});
  await page.waitForTimeout(300);
  const htmlRow = page.locator('[data-export-format="html"]');
  if (await htmlRow.count()) {
    await htmlRow.click();
    await page.waitForSelector('.export-go',{timeout:8000});
    await page.waitForTimeout(400);
    await page.screenshot({ path: out + `web-html-sub-${scheme}.png` });
  }
  await ctx.close();
}
await browser.close();
console.log('shots done');
