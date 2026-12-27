// Moment Web AI 连接面（扩展主页 hero 唯一入口）：
// 状态合成句 + 启用开关 + 配对（App 内确认 /
// 二维码扫码同一 pending 会话二选一）+ 一次性
// 客户端密钥卡 + 安全卡（指纹/断开吊销/回执）
// + 权限行（四层 ✓/—，授权只认此行，原地调整
// 认配对上限交集）。与 iOS BridgeSettingsView
// hero/securityCard/permissionRow 同语义；主页
// 不设最近动态行（记录归高级面，relay-client
// recentCalls 供数）。文案由主线经 opts.strings
// 注入五语单源（lang bridge.*），本文件不另立
// 文案表。安全面标记 data-moment-safety，界面
// 操控落点命中一律拒（宿主钩子判）。
(function (global) {
  "use strict";

  // ── QR 编码（byte 模式 / ECC M / 版本 1–10）──
  // 配对 URL 约 110 字节，版本 8 内可容；无外部
  // 依赖（静态资源随仓交付口径）。 Reed-Solomon
  // GF(256) 本原多项式 0x11D，掩模按四条罚分
  // 规则选最优，格式/版本信息 BCH 同规范。
  const QR_EC_PER_BLOCK_M =
    [10, 16, 26, 18, 24, 16, 18, 22, 22, 26];
  const QR_NUM_BLOCKS_M = [1, 1, 1, 2, 2, 4, 4, 4, 5, 5];
  const QR_ALIGN = [[], [6, 18], [6, 22], [6, 26],
    [6, 30], [6, 34], [6, 22, 38], [6, 24, 42],
    [6, 26, 46], [6, 28, 50]];
  const QR_REMAINDER = [0, 7, 7, 7, 7, 7, 0, 0, 0, 0];
  const GF_EXP = new Uint8Array(512);
  const GF_LOG = new Uint8Array(256);
  (() => {
    let x = 1;
    for (let i = 0; i < 255; i++) {
      GF_EXP[i] = x; GF_LOG[x] = i;
      x <<= 1;
      if (x & 0x100) x ^= 0x11d;
    }
    for (let i = 255; i < 512; i++) GF_EXP[i] = GF_EXP[i - 255];
  })();
  const gfMul = (a, b) =>
    a && b ? GF_EXP[GF_LOG[a] + GF_LOG[b]] : 0;
  function rsDivisor(degree) {
    const result = new Uint8Array(degree);
    result[degree - 1] = 1;
    let root = 1;
    for (let i = 0; i < degree; i++) {
      for (let j = 0; j < result.length; j++) {
        result[j] = gfMul(result[j], root);
        if (j + 1 < result.length) result[j] ^= result[j + 1];
      }
      root = gfMul(root, 0x02);
    }
    return result;
  }
  function rsRemainder(data, divisor) {
    const result = new Array(divisor.length).fill(0);
    for (const b of data) {
      const factor = b ^ result.shift();
      result.push(0);
      divisor.forEach((coef, i) => {
        result[i] ^= gfMul(coef, factor);
      });
    }
    return result;
  }
  function qrRawDataModules(ver) {
    let result = (16 * ver + 128) * ver + 64;
    if (ver >= 2) {
      const numAlign = Math.floor(ver / 7) + 2;
      result -= (25 * numAlign - 10) * numAlign - 55;
      if (ver >= 7) result -= 36;
    }
    return result;
  }
  function qrDataCodewords(ver) {
    return Math.floor(qrRawDataModules(ver) / 8)
      - QR_EC_PER_BLOCK_M[ver - 1] * QR_NUM_BLOCKS_M[ver - 1];
  }
  function qrEncodeData(bytes, ver) {
    const capBits = qrDataCodewords(ver) * 8;
    const bits = [];
    const push = (val, len) => {
      for (let i = len - 1; i >= 0; i--)
        bits.push((val >>> i) & 1);
    };
    push(0x4, 4); // byte 模式
    push(bytes.length, ver <= 9 ? 8 : 16);
    for (const b of bytes) push(b, 8);
    push(0, Math.min(4, capBits - bits.length));
    push(0, (8 - bits.length % 8) % 8);
    for (let pad = 0xec; bits.length < capBits;
         pad ^= 0xec ^ 0x11) push(pad, 8);
    const out = new Uint8Array(capBits / 8);
    bits.forEach((bit, i) => {
      out[i >> 3] |= bit << (7 - (i & 7));
    });
    return out;
  }
  function qrInterleave(data, ver) {
    const numBlocks = QR_NUM_BLOCKS_M[ver - 1];
    const ecLen = QR_EC_PER_BLOCK_M[ver - 1];
    const totalCw = Math.floor(qrRawDataModules(ver) / 8);
    const shortBlockLen = Math.floor(totalCw / numBlocks);
    const longBlocks = totalCw % numBlocks;
    const divisor = rsDivisor(ecLen);
    const blocks = [];
    let k = 0;
    for (let i = 0; i < numBlocks; i++) {
      const datLen = shortBlockLen - ecLen
        + (i >= numBlocks - longBlocks ? 1 : 0);
      const block = data.slice(k, k + datLen);
      k += datLen;
      const ecc = rsRemainder(block, divisor);
      if (i < numBlocks - longBlocks)
        blocks.push([...block, 0, ...ecc]);
      else blocks.push([...block, ...ecc]);
    }
    const out = [];
    for (let i = 0; i < blocks[0].length; i++)
      blocks.forEach((block, j) => {
        if (i !== shortBlockLen - ecLen
            || j >= numBlocks - longBlocks)
          out.push(block[i]);
      });
    return out;
  }
  // 回 {size, modules:Uint8Array 行主序 0/1}；超
  // 版本 10 容量回 null（呈现层回落链接文本）。
  function qrMatrix(text) {
    const bytes = new TextEncoder().encode(text);
    let ver = 0;
    for (let v = 1; v <= 10; v++) {
      const need = 4 + (v <= 9 ? 8 : 16) + bytes.length * 8;
      if (need <= qrDataCodewords(v) * 8) { ver = v; break; }
    }
    if (!ver) return null;
    const size = ver * 4 + 17;
    const modules = new Int8Array(size * size).fill(-1);
    const set = (x, y, val) => {
      if (0 <= x && x < size && 0 <= y && y < size)
        modules[y * size + x] = val ? 1 : 0;
    };
    const get = (x, y) => modules[y * size + x];
    // 时序与定位图案
    for (let i = 0; i < size; i++) {
      set(6, i, i % 2 === 0);
      set(i, 6, i % 2 === 0);
    }
    const finder = (x, y) => {
      for (let dy = -4; dy <= 4; dy++)
        for (let dx = -4; dx <= 4; dx++) {
          const dist = Math.max(Math.abs(dx), Math.abs(dy));
          set(x + dx, y + dy, dist !== 2 && dist !== 4);
        }
    };
    finder(3, 3); finder(size - 4, 3); finder(3, size - 4);
    const align = QR_ALIGN[ver - 1];
    for (const y of align) for (const x of align) {
      if ((x === align[0] && y === align[0])
          || (x === align[0] && y === align[align.length - 1])
          || (x === align[align.length - 1] && y === align[0]))
        continue;
      for (let dy = -2; dy <= 2; dy++)
        for (let dx = -2; dx <= 2; dx++)
          set(x + dx, y + dy,
            Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
    }
    // 格式信息占位 + 版本信息
    const drawFormat = (mask) => {
      const data = mask; // ECC M 格式位 = 0
      let rem = data;
      for (let i = 0; i < 10; i++)
        rem = (rem << 1) ^ ((rem >>> 9) * 0x537);
      const bits = ((data << 10) | rem) ^ 0x5412;
      const bit = (i) => ((bits >>> i) & 1) !== 0;
      for (let i = 0; i <= 5; i++) set(8, i, bit(i));
      set(8, 7, bit(6)); set(8, 8, bit(7)); set(7, 8, bit(8));
      for (let i = 9; i < 15; i++) set(14 - i, 8, bit(i));
      for (let i = 0; i < 8; i++) set(size - 1 - i, 8, bit(i));
      for (let i = 8; i < 15; i++) set(8, size - 15 + i, bit(i));
      set(8, size - 8, true);
    };
    drawFormat(0);
    if (ver >= 7) {
      let rem = ver;
      for (let i = 0; i < 12; i++)
        rem = (rem << 1) ^ ((rem >>> 11) * 0x1f25);
      const bits = (ver << 12) | rem;
      for (let i = 0; i < 18; i++) {
        const bit = ((bits >>> i) & 1) !== 0;
        set(size - 11 + i % 3, Math.floor(i / 3), bit);
        set(Math.floor(i / 3), size - 11 + i % 3, bit);
      }
    }
    // 数据位流（交织码字 + 余位）之字形填入
    const codewords = qrInterleave(qrEncodeData(bytes, ver), ver);
    const dataBits = [];
    for (const cw of codewords)
      for (let i = 7; i >= 0; i--) dataBits.push((cw >>> i) & 1);
    for (let i = 0; i < QR_REMAINDER[ver - 1]; i++)
      dataBits.push(0);
    let idx = 0;
    for (let right = size - 1; right >= 1; right -= 2) {
      if (right === 6) right = 5;
      for (let vert = 0; vert < size; vert++) {
        for (let j = 0; j < 2; j++) {
          const x = right - j;
          const upward = ((right + 1) & 2) === 0;
          const y = upward ? size - 1 - vert : vert;
          if (get(x, y) === -1 && idx < dataBits.length)
            set(x, y, dataBits[idx++]);
        }
      }
    }
    // 掩模试选：罚分四规则取最小
    const maskBit = (mask, x, y) => {
      switch (mask) {
        case 0: return (x + y) % 2 === 0;
        case 1: return y % 2 === 0;
        case 2: return x % 3 === 0;
        case 3: return (x + y) % 3 === 0;
        case 4: return (Math.floor(y / 2)
          + Math.floor(x / 3)) % 2 === 0;
        case 5: return (x * y) % 2 + (x * y) % 3 === 0;
        case 6: return ((x * y) % 2 + (x * y) % 3) % 2 === 0;
        default: return ((x + y) % 2 + (x * y) % 3) % 2 === 0;
      }
    };
    const isFunction = (() => {
      // 功能模块图：重演占位判定——数据区在掩模
      // 前以 -1 标记过，填后无法区分；故以坐标
      // 规则重建（定位/时序/对齐/格式/版本）。
      const fn = new Uint8Array(size * size);
      const mark = (x, y) => {
        if (0 <= x && x < size && 0 <= y && y < size)
          fn[y * size + x] = 1;
      };
      for (let i = 0; i < size; i++) { mark(6, i); mark(i, 6); }
      const fmark = (x, y) => {
        for (let dy = -4; dy <= 4; dy++)
          for (let dx = -4; dx <= 4; dx++)
            mark(x + dx, y + dy);
      };
      fmark(3, 3); fmark(size - 4, 3); fmark(3, size - 4);
      for (const y of align) for (const x of align) {
        if ((x === align[0] && y === align[0])
            || (x === align[0] && y === align[align.length - 1])
            || (x === align[align.length - 1] && y === align[0]))
          continue;
        for (let dy = -2; dy <= 2; dy++)
          for (let dx = -2; dx <= 2; dx++) mark(x + dx, y + dy);
      }
      for (let i = 0; i < 9; i++) { mark(8, i); mark(i, 8); }
      for (let i = 0; i < 8; i++) {
        mark(size - 1 - i, 8); mark(8, size - 1 - i);
      }
      if (ver >= 7)
        for (let i = 0; i < 18; i++) {
          mark(size - 11 + i % 3, Math.floor(i / 3));
          mark(Math.floor(i / 3), size - 11 + i % 3);
        }
      return fn;
    })();
    const penalty = (m) => {
      let score = 0;
      const runPenalty = (line) => {
        let s = 0, runColor = line[0], runLen = 1;
        for (let i = 1; i <= line.length; i++) {
          if (i < line.length && line[i] === runColor) runLen++;
          else {
            if (runLen >= 5) s += 3 + runLen - 5;
            if (i < line.length) {
              runColor = line[i]; runLen = 1;
            }
          }
        }
        return s;
      };
      for (let y = 0; y < size; y++) {
        const row = [], col = [];
        for (let x = 0; x < size; x++) {
          row.push(m[y * size + x]);
          col.push(m[x * size + y]);
        }
        score += runPenalty(row) + runPenalty(col);
      }
      for (let y = 0; y < size - 1; y++)
        for (let x = 0; x < size - 1; x++) {
          const c = m[y * size + x];
          if (c === m[y * size + x + 1]
              && c === m[(y + 1) * size + x]
              && c === m[(y + 1) * size + x + 1]) score += 3;
        }
      const pat = [1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0];
      const patRev = [...pat].reverse();
      const matchAt = (line, i, p) =>
        p.every((v, j) => line[i + j] === v);
      for (let y = 0; y < size; y++) {
        const row = [], col = [];
        for (let x = 0; x < size; x++) {
          row.push(m[y * size + x]);
          col.push(m[x * size + y]);
        }
        for (const line of [row, col])
          for (let i = 0; i + 11 <= size; i++)
            if (matchAt(line, i, pat)
                || matchAt(line, i, patRev)) score += 40;
      }
      let dark = 0;
      for (const v of m) if (v === 1) dark++;
      const ratio = dark * 100 / (size * size);
      score += Math.floor(Math.abs(ratio - 50) / 5) * 10;
      return score;
    };
    let best = null, bestScore = Infinity, bestMask = 0;
    for (let mask = 0; mask < 8; mask++) {
      const trial = Int8Array.from(modules);
      for (let y = 0; y < size; y++)
        for (let x = 0; x < size; x++)
          if (!isFunction[y * size + x]
              && maskBit(mask, x, y))
            trial[y * size + x] ^= 1;
      // 格式位随掩模重绘（借 modules 暂存交换）
      const saved = Int8Array.from(modules);
      modules.set(trial);
      drawFormat(mask);
      const scored = Int8Array.from(modules);
      modules.set(saved);
      const score = penalty(scored);
      if (score < bestScore) {
        bestScore = score; best = scored; bestMask = mask;
      }
    }
    void bestMask;
    return { size, version: ver,
      modules: Uint8Array.from(best) };
  }
  function qrSvg(text, px) {
    const qr = qrMatrix(text);
    if (!qr) return null;
    const quiet = 4;
    const total = qr.size + quiet * 2;
    let path = "";
    for (let y = 0; y < qr.size; y++)
      for (let x = 0; x < qr.size; x++)
        if (qr.modules[y * qr.size + x])
          path += `M${x + quiet} ${y + quiet}h1v1h-1z`;
    return `<svg width="${px}" height="${px}" `
      + `viewBox="0 0 ${total} ${total}" role="img" `
      + `aria-label="QR" style="background:#fff;`
      + `border-radius:8px;display:block">`
      + `<path d="${path}" fill="#000"/></svg>`;
  }

  // ── 连接面 UI ──
  const esc = (s) => String(s ?? "").replace(/[&<>"]/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;",
      '"': "&quot;" }[c]));
  const SCOPES = ["read", "write", "ops", "ui"];

  function mount(el, opts) {
    const S = (opts && opts.strings) || {};
    const t = (key, vars) => {
      let s = S[key] || key;
      for (const [k, v] of Object.entries(vars || {}))
        s = s.replace("{" + k + "}", v);
      return s;
    };
    const relay = global.MomentRelayClient;
    // 旧独立 grants 账退役：授权只认配对勾选，
    // 存量勾选不继承（注销重配可再选同口径）。
    try {
      localStorage.removeItem("moment_web_plugin_grants_v1");
    } catch (_) {}
    let grant = { write: false, ops: false, ui: false };
    let pendingId = null;
    let showQR = false;
    let confirmRevoke = false;
    let keyCopied = false;
    let editorOpen = false;
    let draft = { write: false, ops: false, ui: false };
    let busy = false;

    const scopeName = (s) => t("bridge.cap_"
      + { read: "view", write: "edit",
          ops: "maintain", ui: "uidrive" }[s]);
    function statusText(st) {
      if (!st.paired && !st.pending)
        return t("bridge.status_unpaired");
      if (st.pending && !st.paired)
        return t("bridge.state_pairing");
      if (!st.enabled)
        return t("bridge.status_paired_off");
      if (st.state === "connected") {
        const names = st.scopes.length
          ? st.scopes.map(scopeName).join(" · ")
          : t("bridge.scopes_none");
        return t("bridge.status_connected_caps",
          { names });
      }
      const linkKey = {
        connecting: "bridge.state_connecting",
        backoff: "bridge.state_backoff",
        revoked: "bridge.state_revoked",
        unpaired: "bridge.state_unpaired",
        pairing: "bridge.state_pairing",
        off: "bridge.state_off",
      }[st.state] || "bridge.state_off";
      return t("bridge.status_paired_link",
        { link: t(linkKey) });
    }
    function reasonText(st) {
      if (st.state !== "backoff"
          && st.state !== "connecting") return "";
      if (["receive_error", "send_error", "close"]
          .includes(st.reason))
        return t("bridge.reason_network");
      if (["heartbeat_timeout", "probe_timeout"]
          .includes(st.reason))
        return t("bridge.reason_timeout");
      return st.reason ? t("bridge.reason_unknown") : "";
    }
    const card = (inner) =>
      `<div style="border:.5px solid var(--border-color,`
      + `rgba(128,128,128,.35));border-radius:16px;`
      + `padding:14px 16px;margin:12px 0">${inner}</div>`;
    const primaryBtn = (act, label, disabled) =>
      `<button data-act="${act}" ${disabled ? "disabled" : ""} `
      + `style="width:100%;min-height:44px;border:0;`
      + `border-radius:12px;background:var(--color-accent,#2379dc);`
      + `color:#fff;font-size:15px;font-weight:600;`
      + `opacity:${disabled ? ".45" : "1"}">${esc(label)}</button>`;
    function scopeRow(scope, noteKey, checked, disabled,
                      badge, warning) {
      return `<label data-scope-row="${scope}" style="display:flex;`
        + `gap:10px;align-items:center;min-height:44px;`
        + (warning
          ? "background:var(--fill-warning-soft,rgba(255,149,0,.12));"
            + "border-radius:10px;padding:6px 10px;"
          : "padding:6px 0;")
        + `"><span style="flex:1"><span style="font-weight:600">`
        + `${esc(scopeName(scope))}</span>`
        + (badge
          ? ` <span style="font-size:11px;border-radius:999px;`
            + `padding:2px 8px;background:var(--fill-accent-soft,`
            + `rgba(35,121,220,.14))">${esc(badge)}</span>` : "")
        + `<br><span style="font-size:12px;opacity:.65">`
        + `${esc(t(noteKey))}</span></span>`
        + `<input type="checkbox" data-grant="${scope}" `
        + `${checked ? "checked" : ""} ${disabled ? "disabled" : ""} `
        + `aria-label="${esc(scopeName(scope))}" `
        + `style="width:22px;height:22px"></label>`;
    }
    function pendingHtml(st) {
      const expired = Date.now() > st.pending.expiresAtMs;
      const locked = expired || st.pairConfirming;
      const wide = el.clientWidth >= 560;
      const time = new Date(st.pending.expiresAtMs)
        .toLocaleTimeString([], { hour: "2-digit",
          minute: "2-digit" });
      const qr = (wide || showQR) && st.pairingUrl
        ? qrSvg(st.pairingUrl, 148) : null;
      const identity = `<div style="flex:0 1 190px;min-width:170px">`
        + `<span style="font-size:11px;font-weight:700;`
        + `border-radius:999px;padding:3px 9px;background:`
        + `var(--fill-accent-soft,rgba(35,121,220,.14))">`
        + `${esc(t(expired ? "bridge.pair_status_expired"
          : "bridge.pair_status_pending"))}</span>`
        + (!expired
          ? ` <span style="font-size:12px;opacity:.65">`
            + `${esc(t("bridge.pair_expires", { time }))}</span>`
          : "")
        + `<div style="font-size:12px;opacity:.65;margin-top:10px">`
        + `${esc(t("bridge.fingerprint"))}</div>`
        + `<div style="font-family:var(--font-family-mono,monospace);`
        + `font-size:18px;font-weight:700;word-break:break-all">`
        + `${esc(st.fingerprint || "-")}</div>`
        + `<div style="font-size:12px;opacity:.65">`
        + `${esc(t("bridge.pair_fingerprint_hint"))}</div>`
        + (qr
          ? `<div style="margin-top:10px" data-role="pair-qr">`
            + `${qr}</div>`
            + `<div style="font-weight:600;margin-top:8px">`
            + `${esc(t(wide ? "bridge.pair_qr_or_scan"
              : "bridge.pair_qr_hint"))}</div>`
            + (wide
              ? `<div style="font-size:12px;opacity:.65">`
                + `${esc(t("bridge.pair_qr_same_session"))}</div>`
              : "")
          : "")
        + `</div>`;
      const grantHtml = `<div style="flex:1 1 240px;min-width:220px" `
        + `data-moment-safety="pairing-scopes">`
        + `<div style="font-size:13px;font-weight:700;opacity:.75">`
        + `${esc(t("bridge.pair_grant_title"))}</div>`
        + scopeRow("read", "bridge.pair_cap_view_note",
            true, true, t("bridge.pair_required"), false)
        + scopeRow("write", "bridge.pair_cap_edit_note",
            grant.write, locked, "", false)
        + scopeRow("ops", "bridge.pair_cap_maintain_note",
            grant.ops, locked, "", false)
        + scopeRow("ui", "bridge.pair_cap_uidrive_note",
            grant.ui, locked, "", true)
        + `<div style="font-size:12px;opacity:.65;margin:8px 0">`
        + `${esc(t("bridge.pair_plugin_note"))}</div>`
        + (st.pairConfirmError
          ? `<div style="color:var(--color-warning,#b26a00);`
            + `font-size:13px;margin:8px 0">`
            + `${esc(t("bridge.pair_confirm_failed",
              { error: st.pairConfirmError }))}</div>` : "")
        + (expired
          ? `<div style="color:var(--color-warning,#b26a00);`
            + `font-size:13px;margin:8px 0">`
            + `${esc(t("bridge.pair_expired"))}</div>`
            + primaryBtn("pair-restart",
                t("bridge.pair_restart"), busy)
          : primaryBtn("pair-confirm",
              t(st.pairConfirming ? "bridge.pair_waiting"
                : "bridge.pair_confirm"),
              locked || busy))
        + `<div style="display:flex;justify-content:space-between;`
        + `align-items:center;margin-top:6px" `
        + `data-moment-safety="pairing-confirm">`
        + `<button data-act="pair-cancel" `
        + `${st.pairConfirming ? "disabled" : ""} `
        + `style="min-height:44px;background:none;border:0;`
        + `color:var(--color-danger,#d70015);font-size:14px">`
        + `${esc(t("bridge.pair_cancel"))}</button>`
        + (!wide
          ? `<button data-act="pair-qr-toggle" `
            + `style="min-height:44px;background:none;border:0;`
            + `color:var(--color-accent,#2379dc);font-size:14px">`
            + `${esc(t("bridge.pair_qr_show"))}</button>` : "")
        + `</div></div>`;
      return `<div style="display:flex;flex-wrap:wrap;gap:16px;`
        + `margin-top:12px">${identity}${grantHtml}</div>`;
    }
    function heroHtml(st) {
      const dot = st.state === "connected" && st.enabled
          && st.paired
        ? "var(--color-success,#248a3d)"
        : ["backoff", "revoked"].includes(st.state)
          ? "var(--color-warning,#b26a00)"
          : "rgba(128,128,128,.7)";
      let body = "";
      if (st.pending && !st.paired) {
        body = pendingHtml(st);
      } else if (!st.paired) {
        body = `<div style="font-weight:700;margin-top:10px">`
          + `${esc(t("bridge.hero_connect_title"))}</div>`
          + `<div style="font-size:12px;opacity:.65;margin:4px 0 10px">`
          + `${esc(t("bridge.hero_connect_note"))}</div>`
          + (st.pairStartFailed
            ? `<div style="color:var(--color-warning,#b26a00);`
              + `font-size:13px;margin:8px 0">`
              + `${esc(t("bridge.pair_start_failed_note"))}</div>`
            : "")
          + primaryBtn("pair-start", t("bridge.pair_start"), busy);
      } else {
        const reason = reasonText(st);
        body = `<div style="font-size:12px;opacity:.65;margin-top:8px">`
          + `${esc(t("bridge.hero_enable_note"))}</div>`
          + (reason
            ? `<div style="color:var(--color-warning,#b26a00);`
              + `font-size:13px;margin-top:6px">${esc(reason)}</div>`
            : "");
      }
      return card(
        `<div style="display:flex;align-items:center;gap:10px">`
        + `<span data-role="status-dot" style="width:10px;height:10px;`
        + `border-radius:50%;background:${dot};flex:none"></span>`
        + `<strong data-role="status-text" style="flex:1">`
        + `${esc(statusText(st))}</strong>`
        + `<label style="display:flex;align-items:center;gap:6px;`
        + `font-size:13px"><span>${esc(t("bridge.enable"))}</span>`
        + `<input type="checkbox" data-act="enable-toggle" `
        + `role="switch" ${st.enabled ? "checked" : ""} `
        + `aria-label="${esc(t("bridge.enable"))}" `
        + `style="width:22px;height:22px"></label></div>`
        + body);
    }
    function keyHtml(st) {
      if (!st.oneTimeClientKey) return "";
      return card(
        `<div style="font-weight:700">`
        + `${esc(t("bridge.key_title"))}</div>`
        + `<div data-role="client-key" style="font-family:`
        + `var(--font-family-mono,monospace);font-size:13px;`
        + `word-break:break-all;user-select:all;margin:8px 0">`
        + `${esc(st.oneTimeClientKey)}</div>`
        + `<div style="font-size:12px;opacity:.65">`
        + `${esc(t("bridge.key_note"))}</div>`
        + `<div style="display:flex;gap:16px;margin-top:6px">`
        + `<button data-act="key-copy" style="min-height:44px;`
        + `background:none;border:0;font-weight:700;`
        + `color:var(--color-accent,#2379dc)">`
        + `${esc(t(keyCopied ? "bridge.key_copied"
          : "bridge.key_copy"))}</button>`
        + `<button data-act="key-saved" style="min-height:44px;`
        + `background:none;border:0">`
        + `${esc(t("bridge.key_saved"))}</button></div>`);
    }
    function securityHtml(st) {
      if (st.pending && !st.paired) return "";
      let inner = `<div style="display:flex;gap:12px;`
        + `align-items:center"><strong style="flex:1">`
        + `${esc(t("bridge.fingerprint"))}</strong>`
        + `<span data-role="fingerprint" style="font-family:`
        + `var(--font-family-mono,monospace);font-size:13px;`
        + `opacity:.75">${esc(st.fingerprint || "-")}</span></div>`;
      if (st.paired) {
        inner += `<div style="font-size:12px;opacity:.65;margin:8px 0">`
          + `${esc(t("bridge.disconnect_note"))}</div>`
          + `<button data-act="revoke" data-moment-safety="revoke" `
          + `style="min-height:44px;background:none;border:0;`
          + `font-weight:700;color:var(--color-warning,#b26a00)">`
          + `${esc(t(confirmRevoke
            ? "bridge.disconnect_confirm"
            : "bridge.disconnect"))}</button>`;
      } else if (st.revokeOutcome) {
        const key = {
          pending: "bridge.revoke_pending",
          confirmed: "bridge.revoke_confirmed",
          unconfirmed: "bridge.revoke_unconfirmed",
        }[st.revokeOutcome];
        if (key) inner += `<div data-role="revoke-outcome" `
          + `style="font-size:13px;margin-top:8px;`
          + (st.revokeOutcome === "unconfirmed"
            ? "color:var(--color-warning,#b26a00)" : "opacity:.75")
          + `">${esc(t(key))}</div>`;
      }
      return card(inner);
    }
    function permissionHtml(st) {
      const line = SCOPES.map((s) =>
        scopeName(s) + ((st.scopes.includes(s)
          || (s === "read" && st.paired)) ? " ✓" : " —"))
        .join(" · ");
      let inner = `<div style="display:flex;align-items:center;`
        + `gap:12px"><div style="flex:1">`
        + `<div style="font-weight:700">`
        + `${esc(t("bridge.group_permissions"))}</div>`
        + `<div data-role="permission-line" style="font-size:12px;`
        + `opacity:.75;margin-top:4px">${esc(line)}</div></div>`
        + (st.paired
          ? `<button data-act="perm-adjust" style="min-height:44px;`
            + `background:none;border:0;font-weight:700;`
            + `color:var(--color-accent,#2379dc)">`
            + `${esc(t("bridge.permission_adjust"))}</button>` : "")
        + `</div>`;
      if (editorOpen && st.paired) {
        inner += `<div data-moment-safety="scope-editor" `
          + `style="margin-top:10px">`
          + `<div style="font-weight:700">`
          + `${esc(t("bridge.permission_adjust_title"))}</div>`
          + `<div style="font-size:12px;opacity:.65;margin:4px 0">`
          + `${esc(t("bridge.scope_editor_note"))}</div>`
          + scopeRow("read", "bridge.scope_read_locked",
              true, true, "", false)
          + ["write", "ops", "ui"].map((s) =>
              scopeRow(s, "bridge.pair_cap_"
                + { write: "edit", ops: "maintain",
                    ui: "uidrive" }[s] + "_note",
                draft[s], false, "", s === "ui")).join("")
          + `<div style="display:flex;gap:16px;align-items:center">`
          + `<button data-act="perm-save" style="min-height:44px;`
          + `background:none;border:0;font-weight:700;`
          + `color:var(--color-accent,#2379dc)">`
          + `${esc(t("bridge.scope_save"))}</button>`
          + `<button data-act="perm-cancel" style="min-height:44px;`
          + `background:none;border:0">`
          + `${esc(t("bridge.plugin_cancel"))}</button></div></div>`;
      }
      return card(inner);
    }
    function render(st) {
      st = st || relay.getState();
      const pid = st.pending ? st.pending.id : null;
      if (pid !== pendingId) {
        // 会话更替勾选复位：授权只属于其所属会话，
        // 注销重配算首次、不继承旧勾选（同 iOS）。
        pendingId = pid;
        grant = { write: false, ops: false, ui: false };
        showQR = false;
      }
      if (!st.paired) { confirmRevoke = false; editorOpen = false; }
      el.innerHTML = heroHtml(st) + keyHtml(st)
        + securityHtml(st) + permissionHtml(st);
      wire(st);
    }
    async function act(fn) {
      if (busy) return;
      busy = true;
      try { await fn(); }
      catch (ex) {
        if (opts.onLog) opts.onLog("connection action failed "
          + (ex.code || ex.message || ex) + " src=connection");
      } finally {
        busy = false;
        render();
      }
    }
    function wire(st) {
      el.querySelectorAll("[data-grant]").forEach((input) => {
        input.onchange = () => {
          const scope = input.dataset.grant;
          if (editorOpen && st.paired
              && input.closest("[data-moment-safety=scope-editor]"))
            draft[scope] = input.checked;
          else if (scope !== "read")
            grant[scope] = input.checked;
        };
      });
      const on = (actName, fn) => {
        const btn = el.querySelector(
          `[data-act="${actName}"]`);
        if (btn) btn.onclick = fn;
      };
      const toggle = el.querySelector(
        "[data-act=enable-toggle]");
      if (toggle) toggle.onchange = () =>
        act(() => relay.setEnabled(toggle.checked));
      on("pair-start", () => act(() => relay.startPairing()));
      on("pair-confirm", () => act(() => {
        const sel = ["read"];
        for (const s of ["write", "ops", "ui"])
          if (grant[s]) sel.push(s);
        return relay.confirmPairing(sel);
      }));
      on("pair-cancel", () => act(() => relay.cancelPairing()));
      on("pair-restart", () => act(async () => {
        // 先向中继校准再定夺：扫码路可能已确认，
        // 本地过期无权判死（同 iOS revalidate）。
        await relay.revalidatePairing();
        const now = relay.getState();
        if (!now.paired && now.pending
            && Date.now() > now.pending.expiresAtMs) {
          relay.cancelPairing();
          await relay.startPairing();
        }
      }));
      on("pair-qr-toggle", () => { showQR = !showQR; render(); });
      on("key-copy", async () => {
        try {
          await navigator.clipboard.writeText(
            st.oneTimeClientKey || "");
          keyCopied = true;
        } catch (_) { keyCopied = false; }
        render();
      });
      on("key-saved", () => {
        keyCopied = false;
        relay.dismissClientKey();
        render();
      });
      on("revoke", () => {
        if (!confirmRevoke) {
          confirmRevoke = true;
          render();
          return;
        }
        confirmRevoke = false;
        act(() => relay.revoke());
      });
      on("perm-adjust", () => {
        const base = st.desiredScopes || st.scopes;
        draft = { write: base.includes("write"),
          ops: base.includes("ops"),
          ui: base.includes("ui") };
        editorOpen = true;
        render();
      });
      on("perm-save", () => {
        const sel = ["read"];
        for (const s of ["write", "ops", "ui"])
          if (draft[s]) sel.push(s);
        relay.updateScopes(sel);
        editorOpen = false;
        render();
      });
      on("perm-cancel", () => { editorOpen = false; render(); });
    }
    relay.configure({
      onState: (st) => {
        if (opts.onState) opts.onState(st);
        render(st);
      },
    });
    render();
    // 进页校准待配对会话（同 iOS onAppear）。
    relay.revalidatePairing().then(() => render())
      .catch(() => {});
    return { render: () => render() };
  }

  // 五语文案装载：lang 包与 i18n.rs 同源同回落
  // （当前语言包覆盖 zh-CN 保底），只取 bridge.*
  // 键；fetch 失败认 localStorage 语言包缓存。
  async function loadStrings(lang) {
    const fetchPack = async (code) => {
      try {
        const resp = await fetch("./lang/" + code + ".json");
        if (resp.ok) return await resp.json();
      } catch (_) {}
      try {
        return JSON.parse(localStorage.getItem(
          "moment_pack_" + code) || "null") || {};
      } catch (_) { return {}; }
    };
    const zh = await fetchPack("zh-CN");
    const pack = lang && lang !== "zh-CN"
      ? { ...zh, ...(await fetchPack(lang)) } : zh;
    const out = {};
    for (const [k, v] of Object.entries(pack))
      if (k.startsWith("bridge.")) out[k] = v;
    return out;
  }

  // 面板装配单点（主线 plugin_host.rs 只传快照/
  // 语言/send 通道，胶水外置懒加载不入 wasm）：
  // relay 分发认实时有效集+调用前快照刷新+apply
  // 回执（并发拒绝不假成功）；界面操控认坐标命
  // 中+安全面免疫；已开启已配对开面板即恢复连接。
  async function bootstrap(opts) {
    const send = opts.send;
    let snap = opts.snapshot;
    const strings = await loadStrings(opts.lang);
    global.__mnApplyWaiters = global.__mnApplyWaiters || {};
    global.__mnApplySeq = global.__mnApplySeq || 0;
    global.__mnApplyAck = (id, ok, code) => {
      const w = global.__mnApplyWaiters[id];
      if (!w) return;
      delete global.__mnApplyWaiters[id];
      if (ok) w.resolve();
      else w.reject(Object.assign(
        new Error(code || "apply_rejected"),
        { code: code || "apply_rejected" }));
    };
    const applyAndWait = (memos, ops, baseMemos) =>
      new Promise((resolve, reject) => {
        const id = ++global.__mnApplySeq;
        global.__mnApplyWaiters[id] = { resolve, reject };
        setTimeout(() => {
          if (global.__mnApplyWaiters[id]) {
            delete global.__mnApplyWaiters[id];
            reject(Object.assign(
              new Error("apply_timeout"),
              { code: "apply_timeout" }));
          }
        }, 10000);
        send({ type: "apply", id, memos, ops, baseMemos });
      });
    global.__mnSnapWaiters = global.__mnSnapWaiters || {};
    global.__mnSnapResolve = (id, fresh) => {
      const w = global.__mnSnapWaiters[id];
      if (!w) return;
      delete global.__mnSnapWaiters[id];
      w(fresh);
    };
    const freshSnapshot = () => new Promise((resolve) => {
      const id = ++global.__mnApplySeq;
      global.__mnSnapWaiters[id] = resolve;
      setTimeout(() => {
        if (global.__mnSnapWaiters[id]) {
          delete global.__mnSnapWaiters[id];
          resolve(snap);
        }
      }, 5000);
      send({ type: "snapshot", id });
    });
    const liveGrants = () => {
      const scopes = global.MomentRelayClient
        .getState().scopes || [];
      return { read: scopes.includes("read"),
        write: scopes.includes("write"),
        ops: scopes.includes("ops"),
        ui: scopes.includes("ui") };
    };
    const relayDispatcher = async (tool, args) => {
      snap = await freshSnapshot();
      const d = global.MomentPluginHost
        .makeDispatcher(snap, liveGrants(), {});
      const manifest = { id: "relay",
        tools: global.MomentPluginHost
          .REGISTRY.implemented };
      const out = await d.call(manifest, tool, args);
      const changed = JSON.stringify(d.memos)
        !== JSON.stringify(snap.memos);
      if (changed || d.ops.length)
        await applyAndWait(d.memos, d.ops, snap.memos);
      snap = { ...snap, memos: d.memos };
      return out;
    };
    global.MomentRelayClient.configure(
      { dispatcher: relayDispatcher });
    let lastConnState = "";
    global.MomentPluginPanel.openPanel({
      snapshot: snap,
      lang: opts.lang,
      connectionStrings: strings,
      grantsProvider: liveGrants,
      uiBannerText: strings["bridge.uidrive_banner"],
      uiStopText: strings["bridge.uidrive_stop"],
      onConnectionState: (st) => {
        const sig = st.state + "/" + st.reason
          + "/" + (st.scopes || []).join(",");
        if (sig === lastConnState) return;
        lastConnState = sig;
        send({ type: "log", msg:
          "connection state=" + st.state
          + " reason=" + (st.reason || "")
          + " paired=" + (st.paired ? 1 : 0)
          + " enabled=" + (st.enabled ? 1 : 0)
          + " scopes=" + (st.scopes || []).join(",")
          + " src=connection" });
      },
      onUiDrive: async (action, args) => {
        const safety = (el) => !!(el && el.closest
          && el.closest("#mn-plugin-panel,"
            + "#mn-uidrive-banner,[data-moment-safety],"
            + "[role=alertdialog]"));
        const noTarget = () => Object.assign(
          new Error("ui_drive_no_target"),
          { code: "ui_drive_no_target" });
        const safetyErr = () => Object.assign(
          new Error("ui_drive_safety_surface"),
          { code: "ui_drive_safety_surface" });
        if (action === "tap") {
          const el = document.elementFromPoint(args.x, args.y);
          if (!el) throw noTarget();
          if (safety(el)) throw safetyErr();
          const target = el.closest(
            "button,a,input,select,textarea,label,"
            + "[role=button]");
          if (!target || target.disabled) throw noTarget();
          if (safety(target)) throw safetyErr();
          target.click();
          return { action, ok: true };
        }
        if (action === "scroll") {
          const el = document.elementFromPoint(
            window.innerWidth / 2, window.innerHeight / 2);
          if (safety(el)) throw safetyErr();
          let node = el;
          while (node && node !== document.body) {
            const st = getComputedStyle(node);
            if (/(auto|scroll)/.test(
                st.overflowY + st.overflowX)
                && (node.scrollHeight > node.clientHeight
                  || node.scrollWidth > node.clientWidth))
              break;
            node = node.parentElement;
          }
          const scroller = node && node !== document.body
            ? node : document.scrollingElement;
          if (!scroller) throw noTarget();
          scroller.scrollBy(args.dx || 0, args.dy || 0);
          return { action, ok: true };
        }
        if (action === "input") {
          const el = document.activeElement;
          const editable = el && (el.isContentEditable
            || el.tagName === "INPUT"
            || el.tagName === "TEXTAREA");
          if (!editable) throw noTarget();
          if (safety(el)) throw safetyErr();
          el.focus();
          if (!document.execCommand("insertText",
              false, String(args.text || ""))) {
            if (el.isContentEditable)
              el.textContent += String(args.text || "");
            else {
              el.value += String(args.text || "");
              el.dispatchEvent(new Event("input",
                { bubbles: true }));
            }
          }
          return { action, ok: true };
        }
        throw Object.assign(new Error("ui_drive_unknown"),
          { code: "ui_drive_unknown" });
      },
      onLog: (msg) => send({ type: "log", msg }),
      snapshotProvider: async () => {
        snap = await freshSnapshot();
        return snap;
      },
      onApply: async (memos, ops, baseMemos) => {
        await applyAndWait(memos, ops,
          baseMemos || snap.memos);
        snap = { ...snap, memos };
      },
      onClose: () => send({ type: "closed" }),
    });
    const st0 = global.MomentRelayClient.getState();
    if (st0.enabled && st0.paired)
      global.MomentRelayClient.connect();
    else if (st0.enabled && st0.pending)
      global.MomentRelayClient.revalidatePairing();
  }

  global.MomentConnection = { mount, qrMatrix, qrSvg,
    bootstrap, loadStrings };
})(window);
