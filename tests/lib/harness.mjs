// 探针共享 harness（infra 批 2026-12-08）：断言计数与
// zip 夹具单源，替代各探针逐字复制的 ok/fails/zipStore。
// 输出形态与原复制版逐字一致（✓ / ✗ FAIL + extra），
// 迁移只换来源不改断言语义。启动面仍归 lib/launch.mjs。
// 异构批（2026-12-08）：makeChecker(format) 收编存量 ok 形态变体，
// 各 format 输出与原探针逐字一致；pass/total/asserts 同步计数，
// bump() 供无 ok 的手动 failures 计数段（如 safearea 合并段）。
const FORMATS = {
  // L(cond ? '✓' : '✗ FAIL', name, extra)
  fail: (L, name, cond, extra) => L(cond ? '✓' : '✗ FAIL', name, extra ?? ''),
  // (cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : '')
  eq: (L, name, cond, val) =>
    L((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : '')),
  // (cond ? '✓ ' : '✗ ') + name
  plain: (L, name, cond) => L((cond ? '✓ ' : '✗ ') + name),
  // (cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')
  dash: (L, name, cond, detail) =>
    L((cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')),
  // pass: '  ok' name；fail: '  FAIL' name extra
  okfail: (L, name, cond, extra) =>
    cond ? L('  ok', name) : L('  FAIL', name, extra ?? ''),
  // pass: '  ✓' name；fail: '  ✗' name extra
  check: (L, name, cond, extra) =>
    cond ? L('  ✓', name) : L('  ✗', name, extra ?? ''),
  // console.log((cond ? '✓ ' : '✗ FAIL ') + name, extra)
  music: (L, name, cond, extra) =>
    L((cond ? '✓ ' : '✗ FAIL ') + name, extra ?? ''),
};
export function makeChecker(format = 'fail') {
  const render = FORMATS[format];
  if (!render) throw new Error(`unknown checker format: ${format}`);
  let fails = 0;
  let pass = 0;
  let total = 0;
  const L = (...a) => console.log(...a);
  const ok = (name, cond, extra) => {
    total++;
    if (cond) pass++; else fails++;
    render(L, name, cond, extra);
  };
  return {
    ok,
    L,
    get fails() { return fails; },
    get pass() { return pass; },
    get total() { return total; },
    get asserts() { return total; },
    // 手动计数（无 ok 打印的段内 failures += 1 等价物）
    bump(n = 1) { fails += n; total += n; },
    // 收尾：打印 ALL PASS / FAILURES 并以失败数定退出码。
    // label 缺省与原复制版同形；传参保留各探针原收尾文案。
    finish(label) {
      L(fails === 0 ? 'ALL PASS' : (label || `FAILURES: ${fails}`));
      process.exit(fails === 0 ? 0 : 1);
    },
  };
}

const crcTable = (() => {
  const t = [];
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c >>> 0;
  }
  return t;
})();
export function crc32(buf) {
  let c = 0xFFFFFFFF;
  for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
  return (c ^ 0xFFFFFFFF) >>> 0;
}
// store 法 zip（无压缩）夹具打包，与原复制版逐字节同形。
export function zipStore(files) {
  const enc = new TextEncoder();
  const chunks = [];
  const central = [];
  let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name);
    const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data);
    const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true);
    lh.setUint16(4, 20, true);
    lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true);
    lh.setUint32(18, size, true);
    lh.setUint32(22, size, true);
    lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true);
    ch.setUint16(4, 20, true);
    ch.setUint16(6, 20, true);
    ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true);
    ch.setUint32(20, size, true);
    ch.setUint32(24, size, true);
    ch.setUint16(28, name.length, true);
    ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name));
    offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true);
  end.setUint16(8, files.length, true);
  end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true);
  end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}
