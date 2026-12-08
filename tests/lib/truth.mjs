// 探针落盘真值读通道（纯 SQLite 切换后 IDB 镜像停更，
// 原直读镜像组装读改判至此单点）：经产品门控只读面
// window.__mnTruth 直读现行后端落盘真值（SQLite
// load_all / IDB 组装读），断言口径与旧镜像组装读逐字
// 等价（同一 BackupFile JSON + manifest_raw）。
// 附件字节两形态同居 IDB attachments 店，读附件键/字节
// 的探针保留该段直读，只换 memos/manifest 段。
//
// 用法：页面/上下文创建后、首次 goto 前 enableTruth；
// 之后 readTruth(page) 取真值。未启用时 __mnTruth 未
// 注册，readTruth 返回 null（探针断言自然红，不假绿）。

export async function enableTruth(target) {
  await target.addInitScript(() => {
    try { localStorage.setItem('moment_truth_v1', '1'); } catch {}
  });
}

// 返回 { backup, memos, manifest, memos_json, manifest_raw }
// 或 null（无存量/未启用）。backup 为 BackupFile 对象，
// memos 为其 memos 数组，manifest 为 manifest_raw 解析值。
export async function readTruth(page) {
  const raw = await page.evaluate(async () => {
    if (typeof window.__mnTruth !== 'function') return null;
    return window.__mnTruth();
  }).catch(() => null);
  if (!raw) return null;
  const snap = JSON.parse(raw);
  if (!snap) return null;
  let backup = null;
  try { backup = JSON.parse(snap.memos_json); } catch {}
  let manifest = null;
  try { manifest = snap.manifest_raw ? JSON.parse(snap.manifest_raw) : null; } catch {}
  return {
    backup,
    memos: backup && Array.isArray(backup.memos) ? backup.memos : null,
    manifest,
    memos_json: snap.memos_json,
    manifest_raw: snap.manifest_raw,
  };
}

// 条件轮询等真值形态落盘（承 probe4red 镜像轮询口径：
// 保存异步落盘，固定等待直读偶发旧值；上限默认 6s）。
// pred(truth) 真即返回该次 truth，超时返回末次 truth。
export async function settleTruth(page, pred, timeoutMs = 6000) {
  const t0 = Date.now();
  let last = null;
  for (;;) {
    last = await readTruth(page);
    if (last && pred(last)) return last;
    if (Date.now() - t0 >= timeoutMs) return last;
    await new Promise((r) => setTimeout(r, 200));
  }
}
