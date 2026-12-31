//! index.html 组装：骨架字面段（关节字节与现行产物逐字同）
//! 与生成段（根背景）、外壳 CSS/JS 常量按序拼装。产物只作
//! 构建输出，禁手改；--check 逐字节锁（verify_rustweb §51）。

pub const HEAD_A: &str = r####"<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover"/>
<script>try{var t=localStorage.getItem('moment_theme_v1');if(t==='light'||t==='dark')document.documentElement.setAttribute('data-theme',t);var th=localStorage.getItem('moment.themeLayout.effectiveAttr.v1');if(th&&/^[a-z-]+( [a-z-]+){3}$/.test(th))document.documentElement.setAttribute('data-theme-layout',th);}catch(e){}</script>
<script>(()=>{let e=document.documentElement,w=()=>e.style.setProperty('--mn-sbw',Math.max(0,innerWidth-e.clientWidth)+'px');w();for(let n of['resize','orientationchange','DOMContentLoaded'])addEventListener(n,w);visualViewport?.addEventListener('resize',w);try{new ResizeObserver(w).observe(e)}catch(_){}})();</script>
"####;
pub const HEAD_B: &str = r####"
<meta name="apple-mobile-web-app-capable" content="yes"/>
<meta name="mobile-web-app-capable" content="yes"/>
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent"/>
<link rel="icon" href="./icon-192.png" fetchpriority="low"/>
<link rel="apple-touch-icon" href="./icon-192.png"/>
<link rel="manifest" href="./manifest.json"/>
<title>此刻 · Rust Web</title>
<style>
"####;
pub const JOINT_PRE_MIGRATION: &str = r####"</style>
</head>
<body>
<div id="main"></div>
<script type="module">
import init from './moment-web.js';
init();
</script>
"####;
pub const JOINT_PRE_SWUPD: &str = r####"
"####;
pub const JOINT_PRE_RESCUE: &str = r####"
"####;
pub const JOINT_PRE_SLOT: &str = r####"
"####;
pub const TAIL: &str = r####"
</body>
</html>
"####;
