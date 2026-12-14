import { webkit } from 'playwright-core';
import fs from 'fs';
const root=new URL('../rust/apps/web/styles/',import.meta.url).pathname;
const css=['tokens.css','base.css','editor.css','panels.css'].map(f=>fs.readFileSync(root+f,'utf8')).join('\n');
const LONG="I'm going back hhjkhhhjijhhhjjkhhhjijhhhjjkhhhjijhhhjjkhhhjijhh";
const LONGSP="I'm going back and going back again and again hhjk hhh jij hhh jjk hhh jij";
const rows=[
 ['quote-src','<div class="md-src md-edit-quote" contenteditable>&gt; '+LONG+'</div>'],
 ['callout-src','<div class="md-src md-edit-callout" contenteditable>'+LONGSP+'</div>'],
 ['code-src','<div class="md-src md-edit-code" contenteditable>'+LONG+'</div>'],
 ['math-src','<div class="md-src md-edit-math" contenteditable>$$'+LONG+'$$</div>'],
 ['heading-src','<div class="md-src md-edit-heading md-edit-h1" contenteditable># '+LONGSP+'</div>'],
 ['tag-src','<div class="md-src" contenteditable>#'+LONG+'</div>'],
 ['mark-src','<div class="md-src" contenteditable>**'+LONG+'**</div>'],
 ['atom-quote','<p>前文 <span class="mn-atom-quote">'+LONG+'</span> 后文</p>'],
 ['atom-callout','<p>前文 <span class="mn-atom-callout mn-atom-callout-note">'+LONGSP+'</span> 后文</p>'],
 ['atom-code','<p>前文 <span class="mn-atom-code">'+LONG+'</span> 后文</p>'],
 ['atom-formula','<p>前文 <span class="mn-atom-formula">'+LONG+'</span> 后文</p>'],
 ['atom-heading','<p>前文 <span class="mn-atom-heading mn-atom-heading1">'+LONGSP+'</span> 后文</p>'],
 ['tag-face','<p>前文 <span class="mn-tag-text">#'+LONG+'</span> 后文</p>'],
 ['highlight','<p>前文 <span class="moment-highlight">'+LONG+'</span> 后文</p>'],
 ['panel','<div class="mn-atom-editor-wrap" style="position:relative"><textarea class="mn-atom-editor">'+LONG+'</textarea></div>'],
];
const html=`<!doctype html><meta charset=utf8><style>${css}
body{margin:0;background:#888;font-family:-apple-system,sans-serif}
.editor-body{width:390px;box-sizing:border-box;padding:0 20px;background:var(--bg,#DAE3F0);color:var(--text-main);font-size:16px;line-height:1.625}
.row{border-bottom:1px dashed #999;padding:10px 0}
.lbl{font-size:11px;color:#c00}
</style><div class="editor-body">${rows.map(([n,h])=>`<div class="row" data-row="${n}"><div class="lbl">${n}</div>${h}</div>`).join('')}</div>`;
const b=await webkit.launch();
const p=await b.newPage({viewport:{width:430,height:1400},deviceScaleFactor:2});
await p.setContent(html); await p.waitForTimeout(400);
const res=await p.evaluate(()=>{
 const cont=document.querySelector('.editor-body').getBoundingClientRect();
 return [...document.querySelectorAll('.row')].map(r=>{
  const el=r.children[1]; const rect=el.getBoundingClientRect();
  const range=document.createRange(); range.selectNodeContents(el);
  const trs=[...range.getClientRects()];
  const textRight=Math.max(...trs.map(t=>t.right)), textLeft=Math.min(...trs.map(t=>t.left));
  return {row:r.dataset.row, faceL:Math.round(rect.left),faceR:Math.round(rect.right),faceW:Math.round(rect.width),faceH:Math.round(rect.height),
   contR:Math.round(cont.right), textR:Math.round(textRight), lines:trs.length,
   overflowFace: Math.round(textRight-rect.right), overflowCont: Math.round(rect.right-cont.right),
   scrollOverflow: el.scrollWidth-el.clientWidth};
 });
});
console.table(res);
const bad=res.filter(r=>r.overflowFace>1||r.overflowCont>1||r.scrollOverflow>1);
if(bad.length){console.error('FAIL overflow',bad);process.exitCode=1}else console.log('PASS atom input overflow: all faces wrap inside');
await p.screenshot({path:process.env.HOME+'/workspace/your_files/web-atom-overflow/overflow.png',fullPage:true});
await b.close();
