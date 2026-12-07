# verify_ios 分段 09：组 [142] 至 [168]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[142] 性能/数据四性审计 F1（audit_perf_data_20261130：搜索 haystack 按版本缓存 + 命中集 Set 化——G-12 余量 / B-8）"
# PD142-1：命中集 Set 持有（声明单点 + 数组形
#   零残留）——visibleMemos 成员判定回 O(1)。
# PD142-2：haystack 缓存接入计算单点（段内经
#   haystack(of:) 且直建调用零残留；静态构建器
#   定义恰 1）。
# PD142-3：缓存失效口径（改判 2026-12-03，
#   D-A1 增量根治）：旧锁「代际键 = memos-
#   Version + 整表作废」随机制退役——新形态
#   按篇失效（段内只读缓存、无整表作废残留；
#   变篇条目由写点登记 noteSearchStale/
#   Removed 摘除、LIBALL 恰 2 处摘除点）。
#   判据意图不变：内容变更必失效、无陈旧窗；
#   登记全集另由 [218] 写点普查锁。
# PD142-4：GroupsKey 命中分量随 Set 化（归组
#   相等比较口径不变）。
CS142=$(awk '/func computeSearchHits\(query:/,/^    }/' "$LIBALL")
HS142=$(awk '/private func haystack\(of memo/,/^    }/' "$LIBALL")
if [ "$(grep -cF '@Published var searchHits: Set<String>? = nil' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'var searchHits: [String]?' "$LIBALL")" = 0 ]; then
  ok "PD142-1 命中集 Set 持有（声明单点 + 数组形零残留）"
else
  bad "PD142-1 命中集持有形态漂移（Set 声明缺失或数组形残留）"
fi
if echo "$CS142" | grep -qF 'haystack(of: m).contains(needle)' \
   && [ "$(echo "$CS142" | grep -cF 'Self.searchHaystack(of:')" = 0 ] \
   && [ "$(grep -cF 'static func searchHaystack(of memo: MemoItem)' "$LIBALL")" = 1 ]; then
  ok "PD142-2 haystack 缓存接入计算单点（直建零残留 + 构建器单点）"
else
  bad "PD142-2 haystack 缓存接线漂移（计算单点未走缓存或构建器分叉）"
fi
if echo "$HS142" | grep -qF 'if let cached = haystackCache[memo.id]' \
   && [ "$(echo "$HS142" | grep -cF 'haystackCache = [:]')" = 0 ] \
   && [ "$(grep -cF 'haystackCache[id] = nil' "$LIBALL")" = 2 ]; then
  ok "PD142-3 haystack 按篇失效（写点登记摘除 ×2 + 整表作废退役）"
else
  bad "PD142-3 haystack 失效形态漂移（陈旧窗或整表作废回潮）"
fi
if [ "$(grep -cF 'var hits: Set<String>?' "$HOMEALL")" = 1 ]; then
  ok "PD142-4 GroupsKey 命中分量 Set 化"
else
  bad "PD142-4 GroupsKey 命中分量形态漂移"
fi

echo
echo "[143] 性能/数据四性审计 F2（audit_perf_data_20261130 R-6：归组缓存键加本地日期分量——跨午夜分桶不刷新）"
# PD143-1：GroupsKey 日期分量在位（字段单点）。
# PD143-2：键构造点喂日期（构造单点计数 1）。
# PD143-3：日期键口径 = Calendar.current 本地
#   日界三元（与分桶同一时区源，段内取核）。
DK143=$(awk '/private static func localDayKey/,/^    }/' "$HOMEALL")
if [ "$(grep -cF 'var day: String' "$HOMEALL")" = 1 ]; then
  ok "PD143-1 GroupsKey 日期分量在位"
else
  bad "PD143-1 GroupsKey 日期分量缺失（跨午夜陈旧口径回潮）"
fi
if [ "$(grep -cF 'day: Self.localDayKey(Date())' "$HOMEALL")" = 1 ]; then
  ok "PD143-2 归组键构造喂本地日期（单点）"
else
  bad "PD143-2 归组键构造未喂日期或喂点分叉"
fi
if echo "$DK143" | grep -qF 'Calendar.current.dateComponents' \
   && echo "$DK143" | grep -qF '[.year, .month, .day]'; then
  ok "PD143-3 日期键口径（Calendar.current 本地日界）"
else
  bad "PD143-3 日期键口径漂移（时区源与分桶分叉）"
fi

echo
echo "[144] 性能/数据四性审计 F3（audit_perf_data_20261130 D-4：SVG 光栅队列作业看门狗——单 job 楔死不再堵死全队列）"
# PD144-1：看门狗状态 + 时限常数在位。
# PD144-2：武装/撤销单点——pump 内武装、
#   finish 内撤销（健康收口先行、看门狗只兜
#   楔死）。
# PD144-3：楔死处置三件——error 行留痕、
#   webview 整只弃置（webView = nil）、
#   finish(nil) 推进队列。
PUMP144=$(awk '/private func pump\(\)/,/^    }/' "$SVGR")
FIN144=$(awk '/private func finish\(_ img/,/^    }/' "$SVGR")
WD144=$(awk '/private func armWatchdog/,/^    }/' "$SVGR")
if [ "$(grep -cF 'private var watchdog: DispatchWorkItem?' "$SVGR")" = 1 ] \
   && [ "$(grep -cF 'static let jobTimeout: TimeInterval = 15' "$SVGR")" = 1 ]; then
  ok "PD144-1 光栅看门狗状态 + 15s 时限常数在位"
else
  bad "PD144-1 光栅看门狗缺失（楔死无兜底回潮）"
fi
if echo "$PUMP144" | grep -qF 'armWatchdog(seq: jobSeq)' \
   && echo "$FIN144" | grep -qF 'watchdog?.cancel()'; then
  ok "PD144-2 看门狗武装/撤销单点（pump 武装 + finish 撤销）"
else
  bad "PD144-2 看门狗武装/撤销点漂移"
fi
if echo "$WD144" | grep -qF 'SVG 光栅化超时' \
   && echo "$WD144" | grep -qF 'self.webView = nil' \
   && echo "$WD144" | grep -qF 'self.finish(nil)' \
   && echo "$WD144" | grep -qF 'self.currentSeq == seq'; then
  ok "PD144-3 楔死处置（留痕 + webview 重建 + 失败推进 + seq 同一性核）"
else
  bad "PD144-3 楔死处置不全（留痕/重建/推进/同一性缺一）"
fi

echo
echo "[145] 性能/数据四性审计 F4（audit_perf_data_20261130 D-8：图片失败闸门级复位 + 图片页失败面点按重试）"
# PD145-1：闸门复位单点 + loader.retry 接线
#   （段内含 resetForRetry 调用与失败态先落）。
# PD145-2：闸门复位行为表驱动（宿主 swiftc
#   编译纯核心实跑：同键 skip → 复位 → 同键
#   回 .start → 再 skip；复位不扰键变语义）。
# PD145-3：图片页失败面消费（loader.retry
#   调用 + media.retry 文案在位）。
RT145=$(awk '/func retry\(fileId: String\?, urlString: String\?,/,/^    }/' "$MDECALL")
if [ "$(grep -cF 'mutating func resetForRetry()' "$IMGCORE")" = 1 ] \
   && echo "$RT145" | grep -qF 'gate.resetForRetry()' \
   && echo "$RT145" | grep -qF 'failed = false'; then
  ok "PD145-1 闸门复位单点 + loader.retry 接线（复位 + 失败态先落）"
else
  bad "PD145-1 闸门复位/loader.retry 接线漂移"
fi
PD145D=$(mktemp -d)
cat > "$PD145D/main.swift" <<'PDEOF'
// 闸门复位行为表驱动（audit_perf_data F4）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

var g = ImageLoadGate()
check(g.offer(fileId: "att-a", urlString: nil)
        == .start, "first start")
check(g.offer(fileId: "att-a", urlString: nil)
        == .skip, "same skip (pre-reset)")
g.resetForRetry()
check(g.currentKey == nil, "reset clears key")
check(g.offer(fileId: "att-a", urlString: nil)
        == .start, "same key start after reset")
check(g.offer(fileId: "att-a", urlString: nil)
        == .skip, "same skip after re-offer")
g.resetForRetry()
check(g.offer(fileId: "att-b", urlString: nil)
        == .start, "other key start after reset")
check(g.offer(fileId: "att-a", urlString: nil)
        == .reload, "key swap still reload")

if failures == 0 {
    print("IMGLOAD_GATE_RESET_PASS")
} else {
    print("IMGLOAD_GATE_RESET_FAIL \(failures)")
}
PDEOF
SWIFTC145=""
for c145 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c145" ] && [ -x "$c145" ]; then
    SWIFTC145="$c145"; break
  fi
done
if [ -n "$SWIFTC145" ] \
   && "$SWIFTC145" -O -o "$PD145D/gate_test" \
        "$IMGCORE" "$PD145D/main.swift" 2>"$PD145D/err.log" \
   && [ "$("$PD145D/gate_test" 2>/dev/null)" = "IMGLOAD_GATE_RESET_PASS" ]; then
  ok "PD145-2 闸门复位行为表驱动全过（skip→复位→start 语义）"
else
  bad "PD145-2 闸门复位行为表驱动失败（swiftc=$SWIFTC145）"
  sed 's/^/    PD145-2: /' "$PD145D/err.log" | head -5
  "$PD145D/gate_test" 2>/dev/null | sed 's/^/    PD145-2: /' | head -5
fi
rm -rf "$PD145D"
if [ "$(grep -cF 'loader.retry(' "$IPAGE")" = 1 ] \
   && [ "$(grep -cF 'Lang.t("media.retry")' "$IPAGE")" = 1 ]; then
  ok "PD145-3 图片页失败面点按重试（loader.retry + media.retry 文案）"
else
  bad "PD145-3 图片页失败面重试消费缺失"
fi

echo
echo "[146] 性能/数据四性审计 F5（audit_perf_data_20261130 E-4：备份导出/校验/导入整包重活脱主线程）"
# PD146-1：Library 备份串行队列 + 三异步入口
#   （本体在队列执行、完成回主线程）。
# PD146-2：设置页三调用点改异步消费、同步直
#   调零残留；同步本体保留（救援页导出仍在）。
# PD146-3：ErrBadge.add 主线程收口（后台投递
#   跳主线程再落 @Published）。
# PD146-4：busy 门（状态位 + 入口行 disabled）。
# 改判（0.9.107 合流，P-05 合并导入）：合并导入
# 新增两异步入口（previewStagedMergeAsync /
# commitStagedMergeAsync，同队列同式），入口
# 3→5、backupQueue.async 计数 3→5。
if [ "$(grep -cF 'label: "moment.backup"' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'func exportZipAsync(' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'func stageImportAsync(' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'func commitStagedImportAsync(' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'func previewStagedMergeAsync(' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'func commitStagedMergeAsync(' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'backupQueue.async' "$LIBALL")" = 5 ]; then
  ok "PD146-1 备份串行队列 + 五异步入口在位"
else
  bad "PD146-1 备份异步入口漂移"
fi
if [ "$(grep -cF 'library.exportZipAsync' "$SETALL")" = 1 ] \
   && [ "$(grep -cF 'library.stageImportAsync' "$SETALL")" = 1 ] \
   && [ "$(grep -cF 'library.commitStagedImportAsync' "$SETALL")" = 1 ] \
   && [ "$(grep -cF 'library.commitStagedImport()' "$SETALL")" = 0 ] \
   && [ "$(grep -cF 'library.stageImport(from: url)' "$SETALL")" = 0 ] \
   && [ "$(grep -cF 'library.exportZip()' "$RESCUE")" = 1 ]; then
  ok "PD146-2 设置页三点异步消费 + 同步直调零残留（救援同步本体保留）"
else
  bad "PD146-2 设置页备份调用形态漂移"
fi
EB146=$(awk '/private func add\(kind: String, message: String,/,/^    }/' "$DIAG")
if echo "$EB146" | grep -qF 'guard Thread.isMainThread else' \
   && echo "$EB146" | grep -qF 'DispatchQueue.main.async'; then
  ok "PD146-3 ErrBadge.add 主线程收口（后台投递跳主线程）"
else
  bad "PD146-3 ErrBadge 线程收口缺失"
fi
if [ "$(grep -cF '@Published var backupBusy' "$SETALL")" = 1 ] \
   && [ "$(grep -cF '.disabled(ui.backupBusy)' "$SETALL")" = 1 ]; then
  ok "PD146-4 备份 busy 门（状态位 + 入口行禁用）"
else
  bad "PD146-4 备份 busy 门漂移"
fi

echo
echo "[147] 性能/数据四性审计 F6（audit_perf_data_20261130：Diag 归档解码脱冷启主线程 + 写出前载入纪律）"
# PD147-1：归档状态机在位 + loadIfNeeded 段
#   内全量同步解码已退役（只余后台解码启动）。
# PD147-2：三变更/写出点（persist/freeze-
#   Today/applyAutodelete）段内各有 ensure
#   同步补完——未载入绝不写盘清档的构造锁。
# PD147-3：落地合并形态（冻结在前 + 存量、
#   60 天截断、自动删除补跑）。
LD147=$(awk '/func loadIfNeeded\(\) \{/,/^    }/' "$DIAG")
if [ "$(grep -cF 'private var archivesState' "$DIAG")" = 1 ] \
   && echo "$LD147" | grep -qF 'startArchivesLoad()' \
   && ! echo "$LD147" | grep -qF 'read(archivePath)'; then
  ok "PD147-1 归档异步状态机 + loadIfNeeded 同步全解码退役"
else
  bad "PD147-1 归档加载形态漂移"
fi
PS147=$(awk '/private func persist\(\) \{/,/^    }/' "$DIAG")
FZ147=$(awk '/private func freezeToday\(\) \{/,/^    }/' "$DIAG")
AD147=$(awk '/func applyAutodelete\(\) \{/,/^    }/' "$DIAG")
if echo "$PS147" | grep -qF 'ensureArchivesLoaded()' \
   && echo "$FZ147" | grep -qF 'ensureArchivesLoaded()' \
   && echo "$AD147" | grep -qF 'ensureArchivesLoaded()'; then
  ok "PD147-2 三变更/写出点 ensure 补完纪律（persist/freeze/autodelete）"
else
  bad "PD147-2 ensure 纪律缺口（写盘清档风险回潮）"
fi
LA147=$(awk '/private func landArchives/,/^    }/' "$DIAG")
if echo "$LA147" | grep -qF 'pendingFrozen + decoded' \
   && echo "$LA147" | grep -qF 'prefix(60)' \
   && echo "$LA147" | grep -qF 'applyAutodelete()'; then
  ok "PD147-3 落地合并形态（冻结在前/60 截断/自动删除补跑）"
else
  bad "PD147-3 落地合并形态漂移"
fi

echo
echo "[148] 性能/数据四性审计 F7（audit_perf_data_20261130 准确性小批：字数同源口径 / lastEditTs 成功后推进 / verifyStore 待删拆分）"
# PD148-1：wordCount 段 = 计数集 + 去 \n +
#   UTF-16 码元。段源改判（impl_list_
#   multiselect）：wordCount 派生单点化为
#   static wordCount(of:)（实例面退化为转
#   调、导出面共用同点），awk 段锚改指
#   static 函数本体。
#   口径改判（2026-12-05 用户裁定，
#   fix_wordcount_all_text_20261205）：计
#   数集由「仅 paragraph」扩为全部文本块
#   ——isText 集（paragraph/heading/quote/
#   todo/callout/codeBlock）+ 列表递归
#   （isList 子项 + list-item 嵌套），原子
#   /卡片块走 guard 落 0；本锁随之改判：
#   锁三分支在位 + UTF-16 + 旧 paragraph
#   单集过滤形态缺席（负对照防旧口径回潮）。
# PD148-2：persist 段内 lastEditTs 写入点在
#   upsertMemoJson 之后（行序锁：失败路不推
#   进）；段内 lastEditTs 恰 1 处。
# PD148-3：verifyStore 回 pending 拆分 + 两
#   消费面（Diag 行 pending= / 桥 payload
#   storePendingCount）同落。
WC148=$(awk '/static func wordCount\(/,/^    }/' "$EMODELALL")
if echo "$WC148" | grep -qF 'block.isList' \
   && echo "$WC148" | grep -qF 'type == "list-item"' \
   && echo "$WC148" | grep -qF 'block.isText' \
   && echo "$WC148" | grep -qF 'utf16.count' \
   && ! echo "$WC148" | grep -qF 'type == "paragraph"'; then
  ok "PD148-1 字数改判口径（文本块全集 + 列表递归 + UTF-16 码元，paragraph 单集退役）"
else
  bad "PD148-1 字数口径漂移"
fi
PS148=$(awk '/^    func persist\(_ item: MemoItem\) \{/,/^    }/' "$LIBALL")
LN_UP=$(echo "$PS148" | grep -n 'upsertMemoJson' | head -1 | cut -d: -f1)
LN_TS=$(echo "$PS148" | grep -n 'lastEditTs' | head -1 | cut -d: -f1)
if [ -n "$LN_UP" ] && [ -n "$LN_TS" ] \
   && [ "$LN_TS" -gt "$LN_UP" ] \
   && [ "$(echo "$PS148" | grep -c 'lastEditTs')" = 1 ]; then
  ok "PD148-2 lastEditTs 落盘成功后推进（行序锁，段内恰 1 处）"
else
  bad "PD148-2 lastEditTs 推进点漂移（up=$LN_UP ts=$LN_TS）"
fi
VS148=$(awk '/func verifyStore\(\)/,/^    }/' "$LIBALL")
if echo "$VS148" | grep -qF 'pending: Int' \
   && echo "$VS148" | grep -qF 'deletedAtMs != nil' \
   && [ "$(grep -cF 'pending=\(v.pending)' "$DIAGVIEW")" = 1 ] \
   && [ "$(grep -cF '"storePendingCount"' "$BTOOLSALL")" = 1 ]; then
  ok "PD148-3 verifyStore 待删拆分 + Diag/桥两消费面同落"
else
  bad "PD148-3 verifyStore 拆分或消费面缺失"
fi

echo
echo "[149] 性能/数据四性审计 F10（audit_perf_data_20261130：桥回读在席分叉标 / 前台猝死冲刷补全 / 附件读失败留痕）"
# PD149-1：notesGet 段含 editorDirty 置键 +
#   isDiverged 判定（在席未落盘对读方可见）。
# PD149-2：冲刷触发三源齐备（background 既
#   有 + terminate + memwarn），同走 saveNow。
# PD149-3：attachmentData 段抛错留痕
#   （logErrorOnce + ATTACH 行），try? 吞错
#   形态零残留。
NG149=$(awk '/static func notesGet\(/,/^    }/' "$BTOOLSALL")
if echo "$NG149" | grep -qF 'payload["editorDirty"] = true' \
   && echo "$NG149" | grep -qF 'BridgeEditorSeat.isDiverged'; then
  ok "PD149-1 notes_get 在席分叉标（editorDirty + isDiverged）"
else
  bad "PD149-1 notes_get 分叉标缺失"
fi
if [ "$(grep -cF 'EDIT flush src=background' "$SRC")" = 1 ] \
   && [ "$(grep -cF 'EDIT flush src=terminate' "$SRC")" = 1 ] \
   && [ "$(grep -cF 'EDIT flush src=memwarn' "$SRC")" = 1 ]; then
  ok "PD149-2 冲刷三源齐备（background/terminate/memwarn 同走 saveNow）"
else
  bad "PD149-2 冲刷触发源不全"
fi
AD149=$(awk '/func attachmentData\(_ id: String\) -> Data \{/,/^    }/' "$LIBALL")
if echo "$AD149" | grep -qF 'ATTACH read failed' \
   && echo "$AD149" | grep -qF 'logErrorOnce' \
   && ! echo "$AD149" | grep -qF 'try? lib?.attachmentData'; then
  ok "PD149-3 附件读失败留痕（抛错不再与缺失同形吞没）"
else
  bad "PD149-3 附件读失败诚实面漂移"
fi

echo "[150] 孤儿附件定删回收（fix_orphan_attachment_gc，用户 2026-11-30 裁定：永久删除时回收孤儿附件字节，接受备份口径随之变更）"
# OG150-1 回收漏斗单点（storage）：remove_memo
#   是全库唯一定删函数，回收在其同一事务内
#   （删行 → reclaim_orphans_tx → commit），
#   返回 ReclaimStats；逐 id 删字节行的 SQL
#   只在回收子程内（全表替换的 swap_library
#   整表 DELETE 不带 id 谓词、不在此列）。
# OG150-2 FFI 回串形态：remove_memo 回
#   `reclaimed/bytes/skipped/ids` 四键统计串
#   （Swift 漏斗按键扫描的契约面）。
# OG150-3 引用普查面（core 单点）：全树递归
#   收 fileId 键 + items 裸字符串条目两路、
#   空串不算——引用面清单（attrs.fileId /
#   gallery·attachment items 条目 / 旧形顶层
#   fileId / children 载体）由此二路全覆盖，
#   摘任一路恰红（行为面由 core/storage 单
#   测逐形态锁）。
# OG150-4 Swift 漏斗单点：lib.removeMemo(
#   全文件恰 1 处且在 removeMemoWithReclaim
#   漏斗段内；定删路径全经漏斗（合流改判：
#   本锁落线时三条路径——再水化过期 /
#   commitPendingDeletion / remove 直删；
#   0.9.81 合流随 feat_recycle_bin 两态模型
#   退役其余两路，定删只出 commitPending-
#   Deletion 漏斗，计数改判 def + 1 path，
#   判据意图（定删无旁路）不变）；漏斗段含
#   缩略图随源清（MediaThumbStore.remove）
#   与回收/跳过两条 Diag 记账行。回收页的
#   页面删除亦经此漏斗（同锁自动覆盖）。
# OG150-5 失败不回收 + 待删保留语义标记：
#   回收子程全表扫描 memo_json（无 deleted
#   谓词——待删行在表内、其引用照常保留）；
#   skipped 双路在位（坏行 JSON / 清单不可
#   解析各一）；清单摘除经 manifest_dirty
#   同事务回写（字节与名册不许只改一面）。
# OG150-6 桥景在册：attachment_gc_roundtrip
#   注册 + 分发 + 步表 + 关键断言名（共享回
#   收 / 待删保留）在位（基数由 B27-2/B67-6
#   改判同守）。2026-11-30 fix_gc_scene_
#   step4 改判注：步 4/7 定删驱动由「轮询
#   等窗到期自动提交」（旧步函数 WaitStep
#   形态）改「回收漏斗显式定删」（gcExplicit
#   CommitStep）——窗模型随 0.9.81 回收页
#   两态模型退役，0.9.82 装机实跑步 4 红定
#   界为场景量法缺陷（app 行为与现行口径一
#   致、判据意图不变）；原两断言（truly_
#   deleted_after_window / reclaim_diag_
#   line）逐字保留（前者名为沿革遗留词，
#   同 snapshot_pending_window_restore 景
#   id 口径），新增负对照两断言（定删前仍
#   在集内 / 附件未回收，防自动提交回潮）
#   同入本锁；旧步函数名与旧步标签零残留。
OG150OUT=$(python3 - "$STORAGE_RS" "$FFI_RS" ../../../crates/core/src/model.rs "$LIBALL" "$BSCENALL" <<'PYEOF'
import sys

def read(p):
    return open(p, encoding="utf-8").read()

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

storage = read(sys.argv[1])
ffi = read(sys.argv[2])
model = read(sys.argv[3])
library = read(sys.argv[4])
bscen = read(sys.argv[5])
problems = []

rm = seg(storage, "pub fn remove_memo(")
if "-> Result<ReclaimStats>" not in rm:
    problems.append("OG150-1 remove_memo return drift")
ci = rm.find("Self::reclaim_orphans_tx(&tx)")
ti = rm.find("tx.commit()")
if not (0 <= ci < ti):
    problems.append("OG150-1 reclaim not in remove_memo tx")
if storage.count("fn reclaim_orphans_tx") != 1:
    problems.append("OG150-1 reclaim fn count != 1")
rec = seg(storage, "fn reclaim_orphans_tx(")
if rec.count("DELETE FROM attachments WHERE id = ?1") != 1:
    problems.append("OG150-1 per-id byte delete not in reclaim")

fm = seg(ffi, "pub fn remove_memo(")
if "reclaimed={} bytes={} skipped={} ids={}" not in fm:
    problems.append("OG150-2 ffi stats line drift")

cen = seg(model, "pub fn attachment_refs_in_memo_json(")
for marker in ['k == "fileId"', 'k == "items"',
               "el.as_str()", "!s.is_empty()",
               "walk(val, out)"]:
    if marker not in cen:
        problems.append("OG150-3 census marker missing: "
                        + marker)

if library.count("lib.removeMemo(") != 1:
    problems.append("OG150-4 direct removeMemo count != 1")
fun = seg(library, "func removeMemoWithReclaim(")
if "try lib.removeMemo(id: id)" not in fun:
    problems.append("OG150-4 funnel does not wrap removeMemo")
if library.count("removeMemoWithReclaim(") != 2:
    problems.append("OG150-4 funnel uses != 2 (def + 1 path)")
for marker in ["MediaThumbStore.remove(fid:",
               "ATTACH reclaim memo=",
               "ATTACH reclaim skipped"]:
    if marker not in fun:
        problems.append("OG150-4 funnel marker missing: "
                        + marker)

if "SELECT memo_json FROM memos" not in rec:
    problems.append("OG150-5 census not full-table")
if "deleted" in rec.split("SELECT memo_json FROM memos")[1] \
        .split(";")[0]:
    problems.append("OG150-5 census filters deleted rows")
if rec.count("skipped: true") != 2:
    problems.append("OG150-5 skipped paths != 2")
if "manifest_dirty" not in rec:
    problems.append("OG150-5 manifest writeback missing")

for marker in ['id: "attachment_gc_roundtrip"',
               'case "attachment_gc_roundtrip"',
               "func attachmentGcSteps",
               "func gcExplicitCommitStep",
               "still_pending_before_commit",
               "attachment_not_yet_reclaimed",
               "shared_attachment_reclaimed",
               "pending_reference_retained",
               "reclaim_diag_line"]:
    if marker not in bscen:
        problems.append("OG150-6 scenario marker missing: "
                        + marker)
for retired in ["gcCommitWaitStep",
                "window expiry commits"]:
    if retired in bscen:
        problems.append("OG150-6 retired window-drive "
                        + "residue: " + retired)

# OG150-7 端侧注册表同摘（fix_gc_scene_
#   step5_adjudicate 改判新增）：storage 事
#   务摘的是字节行 + 磁盘清单条目，端侧名册/
#   类型注册表缓存（attachmentNames /
#   attachmentTypes）是清单的会话镜像——漏
#   斗收口段须按实回收集（r.ids 循环内、与
#   缩略图同摘、记账行之前）摘除两缓存，全
#   文件各恰一处（单点）；0.9.83 装机步 5 红
#   定界为此面残留（字节已真消、名册缓存报
#   present），非场景量法缺陷，场景判据一
#   字未动。
mi = fun.find("MediaThumbStore.remove(fid:")
ni = fun.find("attachmentNames.removeValue(forKey: fid)")
ti2 = fun.find("attachmentTypes.removeValue(forKey: fid)")
di = fun.find("ATTACH reclaim memo=")
if not (0 <= mi < ni < di and 0 <= mi < ti2 < di):
    problems.append("OG150-7 registry eviction not in "
                    + "reclaim branch (thumb<names/types<diag)")
if library.count("attachmentNames.removeValue") != 1:
    problems.append("OG150-7 names eviction count != 1")
if library.count("attachmentTypes.removeValue") != 1:
    problems.append("OG150-7 types eviction count != 1")

if problems:
    print("OG150 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("OG150 OK")
PYEOF
)
if [ "$OG150OUT" = "OG150 OK" ]; then
  ok "OG150-1..7 定删回收漏斗单点（storage 同事务）+ FFI 回串 + 普查两路 + Swift 漏斗/缩略图/记账 + 失败不回收/待删保留 + 回收桥景 + 端侧注册表同摘"
else
  bad "OG150 孤儿附件回收机制漂移：$OG150OUT"
fi

echo "[151] 回收页（feat_recycle_bin：两态模型——软删只进集不定删/定删只出 commitPendingDeletion 漏斗/toast 纯呈现过期零副作用/窗机制零残留/route 与入口/五语 recycle 族/构建接线/回收全环景；用户 2026-11-30 裁定；组号沿革：本组在回收线自编 [137] RB137，与已发 [137] UR137 撞号，0.9.81 组版改判 [151] RB151，锁值/判据一字不动）"
# RB151-1 生命周期单点：softRemove 段内无
#   定删调用（软删只登记）；全 Library 内
#   try lib.removeMemo 恰一且在漏斗段
#   removeMemoWithReclaim 内，commit 段经漏
#   斗包装落盘（0.9.81 合流改判：孤儿回收线
#   的漏斗包装在合流时替换 commit 段直调
#   点，锁点随之改指包装形，与 AU127-2 改
#   指同点；定删漏斗单点意图不变，孤儿直
#   删 remove 已随尾巴清零删除）；回收页定
#   删/恢复只走漏斗与恢复单点；桥 restore
#   走核心恢复单点、旧「仅最近一篇」守卫零
#   残留。
# RB151-2 窗机制零残留：窗状态机标识（arm/
#   窗常量/计时字典/再水化分流）与窗语义字
#   面（不支持错误码/到期字段键）在全部 app
#   源码计数为 0；新呈现常量 undoToastMs 与
#   presentUndoToast 在位。
# RB151-3 toast 纯呈现：Home 呈现绑
#   undoToastId、撤销钮按呈现 id 走恢复单
#   点；presentUndoToast 段内不触待删集与
#   定删（过期零副作用的执行面）。
# RB151-4 route/入口：Sub.recycle + 数据区
#   行（标题键 + 计数同源 pendingDeletions）
#   + openRecycle 动作（目的地构造由
#   BR126-3 八页普查同守）。
# RB151-5 回收页形态：行集由待删集单点派
#   生（values.sorted）、fontHub 观察恰一、
#   Diag 打点齐、ChromeView + 内容框在位；
#   五语 recycle.* 键族齐备（集合恒等由
#   [9] 同守，本条锁族在位）。改判沿革
#   （feat_recycle_multiselect）：多选改判后
#   页面 Diag 面由单篇四行（restore id= /
#   purge id= / purge_all n=）改批量两行
#   （restore_batch / purge_batch），本条针
#   随之改指批量行（进页行不变）；键族由
#   十键改十一键——清空三键（empty_all /
#   empty_title / empty_msg）与单篇确认两
#   键（purge_title / purge_msg）随面退役、
#   多选六键（edit / confirm / select_all /
#   deselect_all / purge_batch_title /
#   purge_batch_msg）新立，锁族在位意图不
#   变。多选机制全集由 [160] RM160 同守。
# RB151-6 构建接线：新文件 69 遍 +
#   recyclebin.o ×2 + primary 在位。
# RB151-7 回收全环景：注册（B27-2 守基
#   数）+ 分发 + 非最近篇恢复断言 + 负对照
#   断言在景体内。
RB151OUT=$(python3 - "$LIBALL" "$RBV" "$BTOOLSALL" \
    "$SETALL" "$HOMEALL" "$BSCENALL" "$LANGDIR" <<'PYEOF'
import glob, json, os, sys
lib = open(sys.argv[1], encoding="utf-8").read()
rbv = open(sys.argv[2], encoding="utf-8").read()
btools = open(sys.argv[3], encoding="utf-8").read()
sv = open(sys.argv[4], encoding="utf-8").read()
home = open(sys.argv[5], encoding="utf-8").read()
bscen = open(sys.argv[6], encoding="utf-8").read()
langdir = sys.argv[7]
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# RB151-1
sr = seg(lib, "func softRemove(_ item: MemoItem)")
if not sr:
    problems.append("RB151-1 softRemove missing")
else:
    if "commitPendingDeletion" in sr \
            or "removeMemo" in sr:
        problems.append(
            "RB151-1 softRemove must not commit")
    # 改判（fix_cover_fid_follow）：登记动作
    # 随登记核心抽单点迁入 stagePending-
    # Deletion（softRemove 与静默入口共用）；
    # 判据改指核心段登记恰在位 + softRemove
    # 经核心落登记，单点意图（软删只登记、
    # 登记形态逐字）不变。
    core = seg(lib,
               "private func stagePendingDeletion(")
    if "pendingDeletions[item.id] = (it, now)" \
            not in core \
            or "stagePendingDeletion(item)" \
            not in sr:
        problems.append(
            "RB151-1 softRemove registration missing")
if lib.count("try lib.removeMemo") != 1:
    problems.append("RB151-1 removeMemo call != 1")
commit = seg(lib, "func commitPendingDeletion(id: String,")
if "try removeMemoWithReclaim(id: id, via: lib)" \
        not in commit:
    problems.append(
        "RB151-1 removeMemo not in commit funnel")
if "func remove(_ item: MemoItem)" in lib:
    problems.append("RB151-1 orphan remove residue")
if rbv.count("commitPendingDeletion") < 2:
    problems.append(
        "RB151-1 recycle purge not via funnel")
if rbv.count("restorePendingDeletion(id:") != 1:
    problems.append(
        "RB151-1 recycle restore not via core")
rst = seg(btools, "static func restoreDeleted(")
if "library.restorePendingDeletion(id: id)" \
        not in rst:
    problems.append(
        "RB151-1 bridge restore not via core")
if "library.undoDeletion()" in rst:
    problems.append(
        "RB151-1 bridge restore still latest-only path")

# RB151-2
# appdir 沿革（上帝文件第二轮库道收口改判）：
# argv[1] 自 LIBRARY 改指 $LIBALL 后是 /tmp
# 合读面临时文件，其 dirname 不再是 App 目录
# ——普查根改以 argv[2]（$RBV，App 目录内实
# 文件）派生，普查面（本目录全部 *.swift）
# 与口径不变。
appdir = os.path.dirname(os.path.abspath(
    sys.argv[2]))
allsrc = ""
for p in glob.glob(os.path.join(appdir,
                                "*.swift")):
    with open(p, encoding="utf-8") as f:
        allsrc += f.read()
for token in ("armDeletion", "undoWindowMs",
              "deletionWorks", "rehydratePlan",
              "RehydratePlan",
              '"restore_unsupported"',
              '"undoExpiresAtMs"'):
    if token in allsrc:
        problems.append(
            "RB151-2 window residue: " + token)
if "static let undoToastMs" not in lib:
    problems.append("RB151-2 undoToastMs missing")
if "func presentUndoToast" not in lib:
    problems.append("RB151-2 presentUndoToast missing")

# RB151-3
if "library.undoToastId != nil" not in home:
    problems.append(
        "RB151-3 toast not bound to undoToastId")
toast = seg(lib, "func presentUndoToast")
if not toast:
    problems.append("RB151-3 toast arm missing")
else:
    if "pendingDeletions" in toast \
            or "commitPendingDeletion" in toast:
        problems.append(
            "RB151-3 toast arm touches deletion state")
if "library.restorePendingDeletion(id: id)" \
        not in home:
    problems.append(
        "RB151-3 toast undo not via restore core")

# RB151-4
for needle in ("case .recycle:",
               "nav.route = .recycle",
               '"openRecycle"',
               'Lang.t("recycle.title")',
               "library.pendingDeletions.count"):
    if needle not in sv:
        problems.append("RB151-4 settings: " + needle)

# RB151-5
if "library.pendingDeletions.values.sorted" \
        not in rbv:
    problems.append(
        "RB151-5 rows not derived from pending set")
if rbv.count("@ObservedObject private var "
             "fontHub") != 1:
    problems.append("RB151-5 fontHub observe != 1")
for needle in ("RECYCLE enter n=",
               "RECYCLE restore_batch n=",
               "RECYCLE purge_batch n=",
               "ChromeView(title:",
               ".settingsContentFrame()"):
    if needle not in rbv:
        problems.append("RB151-5 recycle: " + needle)
keys = ["recycle.title", "recycle.empty",
        "recycle.meta", "recycle.restore",
        "recycle.purge", "recycle.edit",
        "recycle.confirm", "recycle.select_all",
        "recycle.deselect_all",
        "recycle.purge_batch_title",
        "recycle.purge_batch_msg"]
for c in ("zh-CN", "zh-TW", "en-US", "ja-JP",
          "ko-KR"):
    with open(os.path.join(langdir, c + ".json"),
              encoding="utf-8") as f:
        pack = json.load(f)
    for k in keys:
        if k not in pack:
            problems.append(
                "RB151-5 lang %s missing %s" % (c, k))

# RB151-7
for needle in ('case "recycle_bin_roundtrip"',
               "func recycleBinSteps",
               "non_latest",
               "no_expiry_delete"):
    if needle not in bscen:
        problems.append("RB151-7 scenario: " + needle)

if problems:
    print("RB151 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RB151 OK")
PYEOF
)
if [ "$RB151OUT" = "RB151 OK" ] \
   && [ "$(grep -c 'MomentRecycleBin.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'recyclebin.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentRecycleBin.swift"' "$SH"; then
  ok "RB151-1..7 生命周期单点 + 窗机制零残留 + toast 纯呈现 + 设置入口 + 回收页形态/五语 + 构建接线（69 遍 + recyclebin.o ×2） + 回收全环景"
else
  bad "RB151 回收页机制漂移：$RB151OUT（RB=$(grep -c 'MomentRecycleBin.swift' "$SH") o=$(grep -c 'recyclebin.o' "$SH")）"
fi

echo "[152] 桥腿回根驱动裁定（fix_bridge_return_step4_adjudicate：0.9.79 装机复跑步 4 同签名再红、同窗 SET route 全段无 (root) 行——归属裁定 = 场景驱动量法缺陷为主：关页 route=nil 直写非产品路径；组号沿革：本组在裁定线自编 [143] BR143，与审计线 [143] PD143 撞号，0.9.81 组版改判 [152] BR152，锁值/判据一字不动）"
# BR152 口径：步 4 三轮红的常量因子 = 驱动
# 法 + 桥页本身（两代导航形态下签名不变）。
# 本组锁裁定落码三件：BR152-1 桥面条目
# dismiss 动作在位且绑本页 dismiss() 本人
# （与 ChromeView 返回钮 onBack 同调用、
# 全文件恰一）；BR152-2 桥步回根经桥面条
# 目本体驱动（guard 取桥面 + dismiss 调
# 用）；BR152-3 判据不放宽——回根断言仍
# 以 rootReached 见证判定、actual 仍带三
# 元组，且新增同窗 Diag (root) 行见证断
# 言（return_diag_witness：windowEntries
# 内 SET route ->(root) 恰以步窗为界）；
# BR152-4 桥步内 closeRoute 驱动零残留
# （与 BR126-6 改判同向、本组自带一份）。
# 负对照口径：桥步回根改回 closeRoute →
# BR152-2/4 + BR126-6 恰红；摘桥面
# dismiss 动作 → BR152-1 恰红；摘 Diag
# 见证断言 → BR152-3 恰红。定因全文见
# 报告 fix_bridge_return_step4_adjudicate
# .md（含对 fix_settings_bridge_return_
# step4 proven 驱动等价项的更正账）。
BR152OUT=$(python3 - "$UITESTALL" "$BSET" <<'PYEOF'
import sys
uit = open(sys.argv[1], encoding="utf-8").read()
bset = open(sys.argv[2], encoding="utf-8").read()
problems = []
# BR152-1 桥面 dismiss 动作（返回钮同体）。
if bset.count('"dismiss": { _ in dismiss() }') != 1:
    problems.append(
        "BR152-1 bridge dismiss action missing "
        "or not singleton")
else:
    bi = bset.find('id: "settings.bridge"')
    di = bset.find('"dismiss": { _ in dismiss() }')
    if bi < 0 or di < bi:
        problems.append(
            "BR152-1 dismiss action not inside "
            "settings.bridge entry")
# 场景段切片（与 BR115/BR126 同法）。
i = uit.find("enum UITestScenarioSettings")
seg = ""
if i < 0:
    problems.append("BR152 settings segment missing")
else:
    j = uit.find("\nenum UITestScenario", i + 10)
    seg = uit[i:j] if j > 0 else uit[i:]
x = seg.find("static func bridgeStep()")
y = seg.find("static func ensureSettingsRoot", x)
bs = seg[x:y] if x >= 0 and y > x else ""
if not bs:
    problems.append("BR152 bridgeStep missing")
else:
    # BR152-2 回根经桥面本体 dismiss 驱动。
    if "guard let bridge = ctx.surface(" not in bs \
            or '"settings.bridge") else {' not in bs:
        problems.append(
            "BR152-2 bridge surface fetch missing")
    if 'bridge.actions["dismiss"]' not in bs:
        problems.append(
            "BR152-2 dismiss drive missing")
    # BR152-3 判据与见证（不放宽 + Diag 同窗）。
    if "rootReached(ctx)" not in bs \
            or '"bridge_returned_to_root"' not in bs \
            or "witnessText(ctx)" not in bs:
        problems.append(
            "BR152-3 root criterion weakened")
    if '"return_diag_witness"' not in bs \
            or '"SET route ->(root)"' not in bs \
            or "windowEntries()" not in bs:
        problems.append(
            "BR152-3 diag root witness missing")
    # BR152-4 模型直写回根零残留（桥步内）。
    if '"closeRoute"]' in bs:
        problems.append(
            "BR152-4 closeRoute drive residue "
            "in bridgeStep")
if problems:
    print("BR152 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BR152 OK")
PYEOF
)
if [ "$BR152OUT" = "BR152 OK" ]; then
  ok "BR152-1..4 桥面 dismiss 动作在位（返回钮同体、全文件恰一） / 桥步回根经桥面本体驱动 / 判据不放宽（rootReached + 三元组）+ Diag (root) 同窗见证断言 / 桥步 closeRoute 零残留"
else
  bad "BR152 桥腿回根驱动裁定漂移：$BR152OUT"
fi

# ── [153] EO153：媒体空态组合单点（fix_image_empty_state_overlap；组号沿革：本组在空态线自编 [144] EO144，与审计线 [144] PD144 撞号，0.9.81 组版改判 [153] EO153，锁值/判据一字不动）──
# EO153-1 构成单点：MediaEmptyState 全仓恰一、体内 VStack
# （间距 = MediaGeom.gap）图标先于文案、无 ZStack 第二居中通道。
# EO153-2 消费面计数：MomentBlockViews 内调用恰 3（gallery 空瓦 /
# 图文卡图区 / 图文行图半）。
# EO153-3 非同位机制：图文卡图区段内只有组件承载图标 + 文案（旧
# 「图标 overlay 居中 + 文案 ZStack 直子级居中」签名零残留——
# Image(systemName: Icons.camera) 全文件归零、图区段无 Text(editor
# 直子级）；图文行图半段含组件与双态文案键。
# EO153-4 文案口径守恒：edit_add_hint 全两文件恰 4、add_image 恰 3
# （行形态本批补齐后计数，摘任一面文案即红）。
EO153OUT=$(python3 - <<'PYEOF'
import sys
bv = "".join(open(f, encoding="utf-8").read() for f in (
    "MomentBlockViews.swift", "MomentCardBlockView.swift",
    "MomentAttachmentBlocks.swift"))
iv = open("MomentImageViews.swift", encoding="utf-8").read()
problems = []
if iv.count("struct MediaEmptyState") != 1:
    problems.append("EO153-1 component not singleton")
else:
    seg = iv[iv.find("struct MediaEmptyState"):]
    nxt = seg.find("\nstruct ")
    if nxt >= 0:
        seg = seg[:nxt]
    if "VStack(spacing: MediaGeom.gap)" not in seg:
        problems.append("EO153-1 group stack/token missing")
    if "ZStack" in seg:
        problems.append("EO153-1 second centering channel")
    ii = seg.find("Image(systemName: icon)")
    ti = seg.find("Text(text)")
    if ii < 0 or ti < 0 or ti < ii:
        problems.append("EO153-1 icon/text order broken")
if bv.count("MediaEmptyState(") != 3:
    problems.append(
        "EO153-2 call sites != 3: %d"
        % bv.count("MediaEmptyState("))
gal = bv[bv.find("struct GalleryBlockView"):
         bv.find("struct MusicPillView")]
if gal.count("MediaEmptyState(") != 1:
    problems.append("EO153-2 gallery call site missing")
a0 = bv.find("private var imageArea")
a1 = bv.find(".imageFaceHit(Rectangle())", a0)
area = bv[a0:a1] if a0 >= 0 and a1 > a0 else ""
if "MediaEmptyState(" not in area:
    problems.append("EO153-3 card area not via component")
if "Text(editor" in area or "Image(systemName:" in area:
    problems.append("EO153-3 dual-layer residue in card area")
if bv.count("Image(systemName: Icons.camera)") != 0:
    problems.append("EO153-3 standalone camera image residue")
r0 = bv.find("private func rowImageFace")
r1 = bv.find("private var textLabel", r0)
row = bv[r0:r1] if r0 >= 0 and r1 > r0 else ""
if "MediaEmptyState(" not in row:
    problems.append("EO153-3 row face not via component")
if "media.edit_add_hint" not in row \
        or "media.add_image" not in row:
    problems.append("EO153-3 row state text missing")
both = bv + iv
if both.count('Lang.t("media.edit_add_hint")') != 4:
    problems.append(
        "EO153-4 edit_add_hint count != 4: %d"
        % both.count('Lang.t("media.edit_add_hint")'))
if both.count('Lang.t("media.add_image")') != 3:
    problems.append(
        "EO153-4 add_image count != 3: %d"
        % both.count('Lang.t("media.add_image")'))
if problems:
    print("EO153 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("EO153 OK")
PYEOF
)
if [ "$EO153OUT" = "EO153 OK" ]; then
  ok "EO153-1..4 媒体空态组合单点（MediaEmptyState 恰一、VStack 纵向成组无第二居中通道） / 消费面恰 3（gallery/图文卡/图文行） / 双层独立居中签名零残留、行形态双态文案在位 / 门禁文案计数守恒（4/3）"
else
  bad "EO153 媒体空态构成漂移：$EO153OUT"
fi

echo
echo "[156] 三指提示条（fix_undo_system_ui_feedback：系统三指快捷条的自持等价提示面——三指点按呼出常驻条 + 三指滑步进后同条闪现；组号沿革：本组在提示条线自编 [151] UB151，与步 7 线 [151] UR151 撞号，0.9.81 组版改判 [156] UB156，锁值/判据一字不动）"
# UB156 机制普查：提示面与投递面同点同主——
# 呈现触发（点按呼出/滑后闪现）只在 UndoSwipe-
# Engine 的既有触发点与条本体单点；条恒单实例
# 不叠层（在席刷新 + 世代计时 + 收起单点）；动
# 作单源（撤销/重做只经模型漏斗、编辑动作只经
# 响应链标准动作、条内无第二记账面）；Diag 三
# 行（show/action/hide）与图标单源、五语新键在
# 位。负对照见 fix_undo_system_ui_feedback.md。
UB156OUT=$(python3 - "$DRAG" "$ICONS" <<'PYEOF'
import json, sys
drag = open(sys.argv[1], encoding="utf-8").read()
icons = open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(text, start, end=None):
    i = text.find(start)
    if i < 0: return ""
    if end is None: return text[i:]
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
bar = seg(drag, "final class UndoGestureBar")
eng = seg(drag, "final class UndoSwipeEngine",
          "/// 行级注册锚点")
fired = seg(drag, "@objc private func fired(",
            "/// 步进后提示闪现")
# UB156-1 提示条单点 + 三指点按识别器（条段内
# 三指点按恰一；引擎段三指计数恒 2 不受扰）。
if drag.count("final class UndoGestureBar") != 1:
    problems.append("UB156-1 bar class count drift")
if bar.count("numberOfTouchesRequired = 3") != 1 \
        or bar.count("sv.addGestureRecognizer(t)") != 1:
    problems.append("UB156-1 tap recognizer drift")
if eng.count("numberOfTouchesRequired = 3") != 2:
    problems.append("UB156-1 engine recognizers disturbed")
# UB156-2 呈现触发与漏斗步进同点（fired 两向
# 步进后各恰一闪现调用、闪现漏斗与点按呼出在位）。
if fired.count("promptFlash(source: .flashUndo") != 1 \
        or fired.count("promptFlash(source: .flashRedo") != 1:
    problems.append("UB156-2 flash calls drift")
if ".flash(source: source, editor: ed)" not in drag \
        or "present(source: .tap, sticky: true)" not in bar:
    problems.append("UB156-2 present entries missing")
# UB156-3 单实例不叠层（在席刷新分支 + 世代计
# 时守卫 + 收起单点）。
if bar.count("private var barView") != 1 \
        or "if barView != nil" not in bar \
        or "refreshButtons()" not in bar:
    problems.append("UB156-3 single-instance drift")
if "generation += 1" not in bar \
        or "self.generation == gen" not in bar \
        or bar.count("private func dismiss(reason:") != 1:
    problems.append("UB156-3 dismiss machinery drift")
# UB156-4 动作单源（撤销/重做各恰一漏斗调用、
# 编辑动作经响应链投递、条内无第二记账面）。
if bar.count("editor?.undo()") != 1 \
        or bar.count("editor?.redo()") != 1:
    problems.append("UB156-4 funnel calls drift")
if "sendAction(" not in bar \
        or "canPerformAction(" not in bar:
    problems.append("UB156-4 responder dispatch missing")
for forbidden in ("performUndo(", "performRedo(",
                  "registerUndo", "noteTextWillChange"):
    if forbidden in bar:
        problems.append("UB156-4 second ledger: "
                        + forbidden)
# UB156-5 Diag 三行各恰一 + 图标单源三值 + 锚
# 点同点绑定（bar(for:) 调用恰二：闪现 + 锚点；
# bind 同点恰二：引擎 + 提示条）。
for line in ("EDIT gesture bar show src=",
             "EDIT gesture bar action ",
             "EDIT gesture bar hide reason="):
    if drag.count(line) != 1:
        problems.append("UB156-5 diag line drift: "
                        + line)
for ic in ('static let scissors = "scissors"',
           'static let docOnDoc = "doc.on.doc"',
           'static let docOnClipboard = '
           '"doc.on.clipboard"'):
    if ic not in icons:
        problems.append("UB156-5 icon missing: " + ic)
if drag.count("UndoGestureBar.bar(for: sv)") != 2 \
        or drag.count(
            ".bind(editor: anchor.editor)") != 2:
    problems.append("UB156-5 wiring count drift")
# UB156-6 五语新键（edit.cut/copy/paste 五包齐
# 平在位——条按钮无障碍标签的单源）。
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    try:
        pack = json.load(open(
            "../../web/lang/" + code + ".json",
            encoding="utf-8"))
    except Exception:
        problems.append("UB156-6 lang unreadable: "
                        + code)
        continue
    for k in ("edit.cut", "edit.copy", "edit.paste"):
        if k not in pack:
            problems.append("UB156-6 lang key missing: "
                            + code + " " + k)
if problems:
    print("UB156 FAIL: " + "; ".join(problems))
else:
    print("UB156 OK")
PYEOF
)
if [ "$UB156OUT" = "UB156 OK" ]; then
  ok "UB156-1..6 提示条单点/同点触发/单实例不叠层/动作单源/Diag 三行/五语新键"
else
  bad "UB156 三指提示条机制漂移：$UB156OUT"
fi

echo "[157] 头像长按没反应根治（fix_avatar_longpress_dead：SwiftUI 长按载体真机未触发整组退役、收编 DragPressEngine 同源 UIKit 单识别器 + 全程打点 + 头像门禁全链桥景；组号沿革：本组在头像线自编 [150] AP150，与孤儿线 [150] OG150、步 7 线 [150] US150 三撞，0.9.81 组版改判 [157] AP157，锁值/判据一字不动）"
# AP157-1 识别文件在位与构成：单识别器持
# 有者 + 注册锚点 + 双框架导入。
if [ -f "$APRESS" ] \
   && has 'final class AvatarPressRecognizer' "$APRESS" \
   && has 'UILongPressGestureRecognizer' "$APRESS" \
   && has 'struct AvatarPressAnchor' "$APRESS" \
   && has 'import SwiftUI' "$APRESS" \
   && has 'import UIKit' "$APRESS"; then
  ok "AP157-1 头像长按识别文件在位（AvatarPressRecognizer + AvatarPressAnchor）"
else
  bad "AP157-1 头像长按识别文件缺件"
fi
# AP157-2 参数同源：0.48/10 与 DragPress-
# Engine 逐值同（跨文件对读，不许单方漂移）。
if has 'lp.minimumPressDuration = 0.48' "$APRESS" \
   && has 'lp.allowableMovement = 10' "$APRESS" \
   && has 'lp.minimumPressDuration = 0.48' "$DRAG" \
   && has 'lp.allowableMovement = 10' "$DRAG"; then
  ok "AP157-2 长按参数同源（0.48s/10pt 与 DragPressEngine 逐值同）"
else
  bad "AP157-2 长按参数漂移（APRESS/DRAG 对读不一致）"
fi
# AP157-3 仲裁姿态与命中过滤：并行全放开
# （两 delegate 方法同式）、不取消触摸、
# 头像帧过滤认领。
if [ "$(grep -c 'gr === recognizer' "$APRESS")" -eq 2 ] \
   && has 'return gr === recognizer' "$APRESS" \
   && has 'lp.cancelsTouchesInView = false' "$APRESS" \
   && has 'frame.contains(pt)' "$APRESS" \
   && has 'shouldRecognizeSimultaneouslyWith' "$APRESS"; then
  ok "AP157-3 仲裁姿态全放开 + 帧过滤认领 + 点按不取消"
else
  bad "AP157-3 识别器姿态/过滤漂移（simul=$(grep -c 'gr === recognizer' "$APRESS"))"
fi
# AP157-4 全程打点：认领/状态/装载/超时四
# 行齐（[139] 零打点盲区根治的锁）。改判
# （impl_home_avatar_20261204）：记行改
# tag 插值分面（EDIT/HOME 共用识别器），
# 判据随形改四行词干 + tag 默认 EDIT 锁
# ——EDIT 面输出逐字不变、HOME 面同式可读，
# 判据不降。
if has 'avatar press target' "$APRESS" \
   && has 'avatar press state=' "$APRESS" \
   && has 'avatar press attached' "$APRESS" \
   && has 'avatar press attach timeout' "$APRESS" \
   && has 'var tag: String = "EDIT"' "$APRESS"; then
  ok "AP157-4 长按全程打点（target/state/attached/timeout 四行，tag 分面）"
else
  bad "AP157-4 长按打点缺行"
fi
# AP157-5 接线与旧载体零残留：锚点挂钮 +
# 两单点（长按投递/点按分流）同体复用；
# SwiftUI 长按调用形全文件归零。
if has 'AvatarPressAnchor {' "$EVIEWALL" \
   && [ "$(grep -c 'avatarLongPressFired()' "$EVIEWALL")" -ge 3 ] \
   && [ "$(grep -c 'avatarTapAction()' "$EVIEWALL")" -ge 3 ] \
   && [ "$(grep -c 'onLongPressGesture(' "$EVIEWALL")" -eq 0 ]; then
  ok "AP157-5 头像钮接线（锚点 + 两单点同体）+ SwiftUI 长按载体零残留"
else
  bad "AP157-5 接线漂移（fired=$(grep -c 'avatarLongPressFired()' "$EVIEWALL") tap=$(grep -c 'avatarTapAction()' "$EVIEWALL") swiftuiLP=$(grep -c 'onLongPressGesture(' "$EVIEWALL"))"
fi
# AP157-6 构建接线：新文件 69 遍 +
# avatarpress.o 两处 + primary 在位。
if [ "$(grep -c 'MomentAvatarPress.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'avatarpress.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentAvatarPress.swift"' "$SH"; then
  ok "AP157-6 头像长按文件构建接线（69 遍 + avatarpress.o ×2 + primary 在位）"
else
  bad "AP157-6 构建接线漂移（AP=$(grep -c 'MomentAvatarPress.swift' "$SH") o=$(grep -c 'avatarpress.o' "$SH"))"
fi
# AP157-7 门禁全链桥景在位：目录 def + 景
# 体 + 头像注册面 + 核心断言名。
if has 'name: "avatar_longpress_gate"' "$UITESTALL" \
   && has 'enum UITestScenarioAvatarGate' "$UITESTALL" \
   && has '"picker_presented"' "$UITESTALL" \
   && has '"gated_again"' "$UITESTALL" \
   && has 'id: "editor.avatar"' "$EVIEWALL"; then
  ok "AP157-7 头像门禁全链景在位（avatar_longpress_gate + editor.avatar 面）"
else
  bad "AP157-7 门禁全链景缺件"
fi

echo "[159] 单删闪退 0.9.81 复发根治（fix_delete_crash_0981：呈现段重构——toast 呈现延拍分周期 + 动画作用域收口 + 三段耐久打点；home_row_delete_sync 景量法修法；定界与装机判读见 docs/reports/fix_delete_crash_0981.md；组号沿革：本组在线内自编 [158] DC158，与重做落点线 [158] RC158 撞号，0.9.82 组版改判 [159] DC159，锁值/判据一字不动）"
# DC159-1 toast 呈现延拍：presentUndoToast
# 段内真呈现（undoToastId 赋值）只出现在
# DispatchQueue.main.async 的待呈现闭包内、
# 且呈现轮次 token 守卫在位；同步直置归零
# （段内 undoToastId = id 只许在闭包内一
# 处——以「async(execute: work) 在位 + 段内
# DispatchWorkItem 计数与 token 引用」锁形
# 态，负对照回植同步形态恰红，见报告）。
DC159SEG=$(python3 - "$LIBALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
i = src.find("func presentUndoToast")
j = src.find("func dismissUndoToast", i)
seg = src[i:j] if i >= 0 and j > i else ""
problems = []
if not seg:
    problems.append("segment missing")
else:
    if "DispatchQueue.main.async(execute: work)" not in seg:
        problems.append("no deferred present dispatch")
    if "undoToastPresentToken == token" not in seg:
        problems.append("no present token guard")
    if seg.count("self.undoToastId = id") != 1:
        problems.append("present assignment != 1")
    k = seg.find("self.undoToastId = id")
    a = seg.find("DispatchQueue.main.async(execute: work)")
    if k < 0 or a < 0:
        problems.append("present/dispatch anchor missing")
print("DC159SEG OK" if not problems else
      "DC159SEG FAIL: " + "; ".join(problems))
PYEOF
)
if [ "$DC159SEG" = "DC159SEG OK" ]; then
  ok "DC159-1 toast 呈现延拍（待呈现调度 + 轮次守卫 + 置位恰一在调度面内）"
else
  bad "DC159-1 呈现延拍漂移：$DC159SEG"
fi
# DC159-2 收起全清：dismissUndoToast 同步
# 取消待呈现 + 递增轮次 + 收已呈现（待呈现
# 期收起则 toast 永不出现）。
if awk '/func dismissUndoToast/,/^    }/' "$LIBALL" | grep -q 'undoToastPresentWork?.cancel()' \
   && awk '/func dismissUndoToast/,/^    }/' "$LIBALL" | grep -q 'undoToastPresentToken += 1'; then
  ok "DC159-2 toast 收起全清（取消待呈现 + 轮次递增 + 收已呈现）"
else
  bad "DC159-2 收起面漂移"
fi
# DC159-3 动画作用域收口：.animation(value:
# undoToastId) 全文恰一（toast 子树在位）+
# 根 ZStack 尾旧挂点零残留（旧挂点紧跟
# .onDisappear 之后——其后 3 行内无
# .animation；其余 .animation 属其他子视
# 图、不在本判据面）。
if [ "$(grep -c 'value: library.undoToastId ?? ""' "$HOMEALL")" = 1 ] \
   && has 'toast 动画作用域（fix_delete_' "$HOMEALL" \
   && ! awk '/onDisappear { clearRowRegistry\(\) }/{f=3; next} f>0 {print; f--}' "$HOMEALL" | grep -q '\.animation'; then
  ok "DC159-3 toast 动画作用域收口（动画值恰一且在 toast 子树、List 不再被捕获）"
else
  bad "DC159-3 动画作用域漂移"
fi
# DC159-4 呈现段三段耐久打点在位：P1 派生
# 段行（Home listRows 签名变化点）+ P2 对
# 账行升耐久（rows sync 同点 flushNow）+
# P3 呈现执行点行（Library present 闭包
# 内、DC120-2 第五落点同点）。
if has 'APP home rows derived n=' "$HOMEALL" \
   && awk '/func syncRowRegistry/,/private func clearRowRegistry/' "$HOMEALL" | grep -q 'DiagLog.shared.flushNow()' \
   && has 'APP home toast present id=' "$LIBALL"; then
  ok "DC159-4 呈现段三段耐久打点（派生 P1 / 对账 P2 / 呈现 P3）"
else
  bad "DC159-4 呈现打点缺段"
fi
# DC159-5 景量法修法：home_row_delete_sync
# 基线待删全集快照 + 步 3 定向恢复核心直
# 调 + 全集对账判据；latest 派生驱动
# （undoDeletion 直调 / pendingDeletionId
# 集空判据）在本景体内零残留。
if has 'hrdPending0' "$UITESTALL" \
   && has 'restorePendingDeletion(' "$UITESTALL" \
   && awk '/enum UITestScenarioHomeRowDelete/,/enum UITestScenarioImagePage/' "$UITESTALL" | grep -q 'pending = baseline set' \
   && ! awk '/enum UITestScenarioHomeRowDelete/,/enum UITestScenarioImagePage/' "$UITESTALL" | grep -q 'actions\["undoDelete"\]'; then
  ok "DC159-5 单删景量法修法（基线全集 + 定向恢复 + 全集对账）"
else
  bad "DC159-5 景量法漂移"
fi

echo
echo "[158] 重做落点真实路径根治（fix_redo_caret_real_path：0.9.81 真机复报——组字提交不经馈入面、存储 selAfter 只是组字会话开头的单字符碎片（loc 0 + count 1 = @1），整行重做仍落第一字右；重构 = 步进时刻以载荷前后态的单单元文本差分派生重做落点，取值次序 派生→记录→抓取，存储记录降兜底；断言组 RC158）"
# RC158-1 表驱动（核心独立编译实跑）：真实馈
# 入两形态（碎片馈入 + 组字静默提交 / 零馈入
# op 条目 + 无抓取）装派生器后 redo 落点恒为
# 文末、往返不漂；场景形态与 [155] 等价诸形态
# （单键/选区替换/删除爆发）落点逐值不变；派
# 生不可得面回落旧次序（无记录无抓取恒 nil）；
# 负对照（无派生器）旧签名 @1 同表在锁。
RC158D=$(mktemp -d)
cat > "$RC158D/main.swift" <<'RCEOF'
import Foundation

// 修复验证 harness：与复现 harness 同形态，核心装
// selDeriver（String 载荷下派生器 = undoDerivedSels
// 的 after 面，与 EditorModel.deriveAfterSel 的单
// 单元规则同构）。断言：真实形态落点恒为文末、场
// 景形态与 [155] 记录值逐值不变、无派生器时旧签名
// 复现（负对照）。

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func sel(_ loc: Int, _ len: Int = 0) -> UndoSel {
    UndoSel(blockId: "A", location: loc, length: len)
}
func fmt(_ s: UndoSel?) -> String {
    guard let s else { return "nil" }
    return "@\(s.location)+\(s.length)"
}
let line = "重做落点测试甲乙丙" // 9 字
let derive: (String, String) -> UndoSel? = { b, a in
    undoDerivedSels(blockId: "A", before: b, after: a)?.after
}

// ── C′ 碎片馈入 + 组字静默提交（装派生器）：存储
// selAfter 仍是 1（记录面不改），步进派生覆盖之。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    _ = h.noteTextWillChange(
        entry: { ("", "") },
        sel: sel(0), selAfter: sel(1), now: 0)
    check(h.undoStack.last?.selAfter == sel(1),
          "frag_stored_selafter_unchanged")
    let u = h.performUndo(currentPayload: line,
                          currentKey: line,
                          currentSel: nil)
    check(u?.sel == sel(0), "frag_undo_landing_record")
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(9), "frag_redo_landing_derived_end")
    // 往返稳定：再 undo/redo 落点不漂。
    let u2 = h.performUndo(currentPayload: line,
                           currentKey: line,
                           currentSel: nil)
    check(u2?.sel == sel(0), "frag_roundtrip_undo")
    let r2 = h.performRedo(currentPayload: "",
                           currentKey: "", currentSel: nil)
    check(r2?.sel == sel(9), "frag_roundtrip_redo")
}

// ── B′ 组字零馈入 + op 条目（装派生器）：无记录、
// 无抓取，派生仍给文末（情境依赖退役）。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    _ = h.recordOpBoundary(payload: "", key: "",
                           sel: sel(0))
    _ = h.performUndo(currentPayload: line,
                      currentKey: line, currentSel: nil)
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(9), "silent_redo_landing_derived_end")
}

// ── A′ 场景形态（装派生器）：整段馈入，派生值与
// 记录值同为文末、行为不变。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    _ = h.noteTextWillChange(
        entry: { ("", "") },
        sel: sel(0), selAfter: sel(9), now: 0)
    _ = h.performUndo(currentPayload: line,
                      currentKey: line, currentSel: nil)
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(9), "scenario_redo_landing_same")
}

// ── 等价性：忠实馈入的 [155] 诸形态装派生器后落
// 点逐值不变（单键/选区替换/删除爆发）。
do {
    // 单键（步 7 形态）：前态 6 字、键入 1 字。
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    let b6 = "自检段落甲己", a7 = "自检段落甲己庚"
    _ = h.noteTextWillChange(
        entry: { (b6, b6) },
        sel: sel(6), selAfter: sel(7), now: 0)
    let u = h.performUndo(currentPayload: a7,
                          currentKey: a7, currentSel: nil)
    check(u?.sel == sel(6), "equiv_single_undo_sel")
    let r = h.performRedo(currentPayload: b6,
                          currentKey: b6, currentSel: nil)
    check(r?.sel == sel(7), "equiv_single_redo_sel")
    // 选区替换（步 5 形态）：前态选 (1,2) 替换为
    // 1 字——undo 落点仍走记录 sel（派生不介入
    // before 方向），redo 落派生 = 替换后光标。
    var h2 = UndoHistoryCore<String>()
    h2.selDeriver = derive
    let sb = "甲乙丙丁", sa = "甲戊丁"
    _ = h2.noteTextWillChange(
        entry: { (sb, sb) },
        sel: sel(1, 2), selAfter: sel(2), now: 0,
        breaksBurst: true)
    let u2 = h2.performUndo(currentPayload: sa,
                            currentKey: sa,
                            currentSel: nil)
    check(u2?.sel == sel(1, 2), "equiv_replace_undo_sel")
    let r2 = h2.performRedo(currentPayload: sb,
                            currentKey: sb,
                            currentSel: nil)
    check(r2?.sel == sel(2), "equiv_replace_redo_sel")
    // 删除爆发：末三字连删（600ms 内），redo 落
    // 删除后光标（派生 = 记录刷新值）。
    var h3 = UndoHistoryCore<String>()
    h3.selDeriver = derive
    let db = "甲乙丙丁戊"
    _ = h3.noteTextWillChange(
        entry: { (db, db) },
        sel: sel(4, 1), selAfter: sel(4), now: 0)
    _ = h3.noteTextWillChange(
        entry: { ("x", "x") },
        sel: sel(3, 1), selAfter: sel(3), now: 0.2)
    _ = h3.noteTextWillChange(
        entry: { ("x", "x") },
        sel: sel(2, 1), selAfter: sel(2), now: 0.4)
    _ = h3.performUndo(currentPayload: "甲乙",
                       currentKey: "甲乙",
                       currentSel: nil)
    let r3 = h3.performRedo(currentPayload: db,
                            currentKey: db,
                            currentSel: nil)
    check(r3?.sel == sel(2), "equiv_delburst_redo_sel")
}

// ── 派生不可得面：结构变更（载荷差分非单单元文
// 本——harness 以 deriver 返 nil 模拟）→ 回落记
// 录/抓取次序，旧行为不回退、无记录无抓取恒 nil。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = { _, _ in nil }
    _ = h.recordOpBoundary(payload: "S0", key: "S0",
                           sel: sel(2))
    _ = h.performUndo(currentPayload: "S1",
                      currentKey: "S1", currentSel: nil)
    let r = h.performRedo(currentPayload: "S0",
                          currentKey: "S0",
                          currentSel: nil)
    check(r?.sel == nil, "underivable_redo_sel_nil")
    // 纯函数面：两态相等 → nil。
    check(undoDerivedSels(blockId: "A", before: "甲乙",
                          after: "甲乙") == nil,
          "derive_equal_texts_nil")
    // 纯函数 before 面 = 被替换范围（与馈入 sel
    // 同值口径）：中段替换 (1,2)→1 字。
    let d = undoDerivedSels(blockId: "A",
                            before: "甲乙丙丁",
                            after: "甲戊丁")
    check(d?.before == sel(1, 2), "derive_before_range")
    check(d?.after == sel(2), "derive_after_caret")
}

// ── 负对照：同 C 形态、无派生器 → 旧签名 @1 复现
// （证明治效来自派生面、非记录面改动）。
do {
    var h = UndoHistoryCore<String>()
    _ = h.noteTextWillChange(
        entry: { ("", "") },
        sel: sel(0), selAfter: sel(1), now: 0)
    _ = h.performUndo(currentPayload: line,
                      currentKey: line, currentSel: nil)
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(1), "negctl_no_deriver_old_signature")
}

if failures == 0 { print("REDO_CARET_PASS") }
else { print("REDO_CARET_FAIL \(failures)") }
RCEOF
SWIFTC158=""
for c158 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c158" ] && [ -x "$c158" ]; then
    SWIFTC158="$c158"; break
  fi
done
if [ -n "$SWIFTC158" ] \
   && "$SWIFTC158" -O -o "$RC158D/rc_test" \
        "$UNDO" "$RC158D/main.swift" 2>"$RC158D/err.log" \
   && [ "$("$RC158D/rc_test" 2>/dev/null)" = "REDO_CARET_PASS" ]; then
  ok "RC158-1 派生落点表驱动全过（碎片馈入/静默提交恒文末 + 等价诸形态不变 + 不可派生回落 + 无派生器负对照 @1）"
else
  bad "RC158-1 派生落点表驱动失败（swiftc=$SWIFTC158）"
  sed 's/^/    RC158-1: /' "$RC158D/err.log" | head -5
  "$RC158D/rc_test" 2>/dev/null | sed 's/^/    RC158-1: /' | head -5
fi
rm -rf "$RC158D"
# RC158-2 核心形态：派生注入面在位 + performUndo
# 以（被弹载荷, 当前载荷）调派生 + derive 事件
# 留痕 + 次序字面（派生在记录之前）。
RC158PU=$(awk '/mutating func performUndo/,/mutating func performRedo/' "$UNDO")
if grep -q 'var selDeriver:' "$UNDO" \
   && echo "$RC158PU" | grep -q 'selDeriver?(target.payload' \
   && echo "$RC158PU" | grep -q 'derive side=undo' \
   && echo "$RC158PU" | grep -q 'sel: derivedAfter'; then
  ok "RC158-2 核心派生面（selDeriver 注入 + 步进差分调用 + derive 留痕 + 派生优先次序）"
else
  bad "RC158-2 核心派生面漂移"
fi
# RC158-3 模型接线：init 装派生器 + deriveAfterSel
# 三重守卫（标题相等 / 单元 id 集相等 / 恰一单
# 元文本异）+ 载荷文本表提取面在位。
if grep -q 'history.selDeriver = {' "$EMODELALL" \
   && grep -q 'static func deriveAfterSel' "$EMODELALL" \
   && grep -q 'Set(b.keys) == Set(a.keys)' "$EMODELALL" \
   && grep -q 'if hit != nil { return nil }' "$EMODELALL" \
   && grep -q 'private static func payloadTextUnits' "$EMODELALL"; then
  ok "RC158-3 模型派生接线（init 注入 + 单单元差分守卫 + 载荷文本表）"
else
  bad "RC158-3 模型派生接线漂移"
fi
# RC158-4 Diag 证据面：文本馈入全结果行（块/
# 结果/sel/after 同格）+ 旧 push 行保留（UR137-2
# 两面计数不动）。
if grep -q 'EDIT undo feed text block=' "$EMODELALL" \
   && grep -q 'after=@' "$EMODELALL" \
   && [ "$(grep -c '"EDIT undo feed push depth="' "$EMODELALL")" = 2 ]; then
  ok "RC158-4 馈入全结果 Diag 行（feed text 同格落 sel/after + push 两面保留）"
else
  bad "RC158-4 馈入 Diag 证据面漂移"
fi
echo "[160] 回收页多选模式（feat_recycle_multiselect：行内钮/清空面退役、页头三态单点派生、批量恢复/定删经共享核心与单漏斗、底部悬浮胶囊钮文本成形；用户 2026-11-30 规格；组号沿革：本组在本线自编 [158] RM158，0.9.83 组版按合流序顺延改判 [160] RM160（[158] RC158 / [159] DC159 已在位），锁值/判据一字不动）"
# RM160-1 页头状态机单点：headerState 派
#   生恰一（模式 + 全选态），左槽/右槽/
#   动作钮呈现三消费面只读此派生。
# RM160-2 卡片按钮零残留：行内钮的形态件
#   （CardPressStyle/单篇确认态/单篇 Diag
#   行）在回收页文件计数为 0；行改点按勾
#   选形态（onTapGesture + 勾选圈图标）。
# RM160-3 清空面零残留：清空三键 + 单篇
#   确认两键 + purge_all Diag + 清空确认
#   态在全部 app 源码计数为 0、五语包同
#   步摘除（僵尸键反向扫描 [9] 同守）。
# RM160-4 批量路径：批量恢复经呈现序选集
#   + 恢复核心调用点恰一；批量定删在确认
#   面内经定删漏斗 + 批量消息键 + 计数
#   Diag 行。
# RM160-5 ChromeView 槽位单点：双槽可选参
#   数在 ChromeView 定义在位（默认 nil、
#   既有页面行为不变）；回收页双槽接线 +
#   编辑/确认图标 + 全选/取消全选键 + 空
#   集右槽隐藏守在位。
# RM160-6 Diag 多选全集：进/出多选、全选
#   /取消全选四行齐（批量两行由 RB151-5
#   同守）。
# RM160-7 悬浮胶囊成形：actionCapsule 段
#   内内距成形（横 18 / 纵 12）+ glassControl
#   pill + disabled 置灰在位，段内无写死
#   宽高 frame。
RM160OUT=$(python3 - "$RBV" "$SETALL" \
    "$LANGDIR" <<'PYEOF'
import glob, json, os, re, sys
rbv = open(sys.argv[1], encoding="utf-8").read()
sv = open(sys.argv[2], encoding="utf-8").read()
langdir = sys.argv[3]
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# RM160-1
if rbv.count("private var headerState: "
             "HeaderState") != 1:
    problems.append(
        "RM160-1 headerState derivation != 1")
for needle in ("case selecting(allSelected: Bool)",
               "guard case .selecting(let all) "
               "= headerState",
               "switch headerState",
               "if case .selecting = headerState"):
    if needle not in rbv:
        problems.append(
            "RM160-1 state consumer: " + needle)

# RM160-2
for token in ("CardPressStyle", "confirmPurgeId",
              "RECYCLE restore id=",
              "RECYCLE purge id="):
    if token in rbv:
        problems.append(
            "RM160-2 row-button residue: " + token)
row = seg(rbv, "private func recycleRow")
if not row:
    problems.append("RM160-2 recycleRow missing")
else:
    # P-06 改判注（2026-12-03）：判据原为段内
    # 子串 "Button" 零出现——无障碍特征
    # .isButton 非 Button 视图、不属本锁禁面；
    # 改锁 Button 视图构造形态（Button(/{
    # /action/role），真钮回植仍恰红。
    if re.search(r"Button\s*(\(|{|action|role)", row):
        problems.append(
            "RM160-2 row still carries buttons")
    if "onTapGesture" not in row \
            or "Icons.checkmarkCircleFill" \
            not in row:
        problems.append(
            "RM160-2 row select form missing")

# RM160-3
appdir = os.path.dirname(os.path.abspath(
    sys.argv[1]))
allsrc = ""
for p in glob.glob(os.path.join(appdir,
                                "*.swift")):
    with open(p, encoding="utf-8") as f:
        allsrc += f.read()
for token in ("recycle.empty_all",
              "recycle.empty_title",
              "recycle.empty_msg",
              "recycle.purge_title",
              "recycle.purge_msg",
              "RECYCLE purge_all",
              "confirmEmptyAll"):
    if token in allsrc:
        problems.append(
            "RM160-3 cleared-surface residue: "
            + token)
deadkeys = ("recycle.empty_all",
            "recycle.empty_title",
            "recycle.empty_msg",
            "recycle.purge_title",
            "recycle.purge_msg")
for c in ("zh-CN", "zh-TW", "en-US", "ja-JP",
          "ko-KR"):
    with open(os.path.join(langdir, c + ".json"),
              encoding="utf-8") as f:
        pack = json.load(f)
    for k in deadkeys:
        if k in pack:
            problems.append(
                "RM160-3 cleared key residue "
                "%s %s" % (c, k))

# RM160-4
fa = seg(rbv, "private var floatingActions")
if "selectedInOrder" not in fa \
        or "RECYCLE restore_batch n=" not in fa:
    problems.append(
        "RM160-4 batch restore path missing")
cs = seg(rbv, "private var confirmSheet")
if "commitPendingDeletion" not in cs \
        or "RECYCLE purge_batch n=" not in cs \
        or "recycle.purge_batch_msg" not in cs:
    problems.append(
        "RM160-4 batch purge path missing")
if rbv.count("restorePendingDeletion(id:") != 1:
    problems.append(
        "RM160-4 restore core call sites != 1")

# RM160-5
for needle in ("var leadingOverride: "
               "AnyView? = nil",
               "var trailing: AnyView? = nil"):
    if needle not in sv:
        problems.append(
            "RM160-5 chrome slot: " + needle)
for needle in ("leadingOverride: headerLeading",
               "trailing: headerTrailing",
               "Icons.pencil", "Icons.checkmark",
               "recycle.select_all",
               "recycle.deselect_all",
               "guard !entries.isEmpty else "
               "{ return nil }"):
    if needle not in rbv:
        problems.append(
            "RM160-5 recycle header: " + needle)

# RM160-6
for needle in ("RECYCLE select_begin n=",
               "RECYCLE select_end",
               "RECYCLE select_all n=",
               "RECYCLE select_none"):
    if needle not in rbv:
        problems.append("RM160-6 diag: " + needle)

# RM160-7
ac = seg(rbv, "private func actionCapsule")
if not ac:
    problems.append("RM160-7 actionCapsule missing")
else:
    for needle in (".padding(.horizontal, 18)",
                   ".padding(.vertical, 12)",
                   "glassControl(radius: "
                   "Radius.pill)",
                   ".disabled(!enabled)"):
        if needle not in ac:
            problems.append(
                "RM160-7 capsule form: " + needle)
    if ".frame(width:" in ac \
            or ".frame(height:" in ac:
        problems.append(
            "RM160-7 capsule fixed-size residue")

if problems:
    print("RM160 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RM160 OK")
PYEOF
)
if [ "$RM160OUT" = "RM160 OK" ]; then
  ok "RM160-1..7 页头三态单点 + 卡片钮零残留 + 清空面零残留 + 批量经恢复核心/定删漏斗 + ChromeView 双槽 + Diag 多选全集 + 悬浮胶囊文本成形"
else
  bad "RM160 回收页多选漂移：$RM160OUT"
fi

echo "[161] 设置步 4 见证产线改判（fix_settings_step4_witness：0.9.82 装机步 4 dismiss 真回根而 return_diag_witness 红——SET route 产线原挂根面 .onChange 视图生命周期消费者、快速连续导航下 →nil 迁移不被采样成行；产线迁模型层单点 SettingsNav.route didSet 写时落行，判据/读面一字未动；BR126-4 同步改判见该块头注；定因全文见 docs/reports/fix_settings_step4_witness.md；组号沿革：本组在线内自编 [160] SW160，0.9.83 组版按合流序顺延改判 [161] SW161，锁值/判据一字不动）"
# SW161-1 全树单产线：SET route 行的产
# 生字面全 app 恰一处且在设置文件（防双
# 产线同迁移双行、防产线再漂移回视图
# 层）。
SW161PROD=$(grep -l '"SET route ->"' ./*.swift 2>/dev/null)
if [ "$SW161PROD" = "./MomentSettings.swift" ] \
   && [ "$(grep -c '"SET route ->"' MomentSettings.swift)" = 1 ]; then
  ok "SW161-1 SET route 全树单产线（仅 MomentSettings.swift 恰一处）"
else
  bad "SW161-1 SET route 产线单点漂移（files=$SW161PROD count=$(grep -c '"SET route ->"' MomentSettings.swift))"
fi
# SW161-2 写时产线形态：didSet 内 id 变
# 化守卫 + (root) 映射——同值写不落行
# （序列恒为真迁移序）、回根记 (root)。
SW161NAV=$(awk '/final class SettingsNav/,/^    }/' MomentSettings.swift)
if echo "$SW161NAV" | grep -q 'didSet' \
   && echo "$SW161NAV" | grep -q 'guard oldId != newId' \
   && echo "$SW161NAV" | grep -q '"(root)"'; then
  ok "SW161-2 产线写时形态（didSet + id 变化守卫 + (root) 映射）"
else
  bad "SW161-2 产线写时形态漂移"
fi
# SW161-3 见证判据与读面原样：桥步
# return_diag_witness 仍以全等匹配判
# 逐步窗、windowEntries 仍读内存环
# （ts ≥ stepStart）——本线只迁产线、
# 判据不放宽、读面不换。
SW161BS=$(awk '/static func bridgeStep\(\)/,/static func ensureSettingsRoot/' MomentBridgeUITestSettingsRoutes.swift)
if echo "$SW161BS" | grep -q 'return_diag_witness' \
   && echo "$SW161BS" | grep -q '== "SET route ->(root)"' \
   && grep -q 'DiagLog.shared.today.filter' MomentBridgeUITest.swift; then
  ok "SW161-3 见证判据原样（全等匹配 + 逐步窗 + 内存环读面未动）"
else
  bad "SW161-3 见证判据/读面漂移"
fi
echo "[162] QQ 音乐封面糊根治（fix_qq_music_cover_blur：原生卡封面读侧向 Web proxy_img 的 QQ 分支对齐——CardCoverURL.upgradeQQ 纯核心逐位扫描 T002R\d+x\d+ → T002R800x800、LinkCardView.cover 单点接入，mzstatic 分支不动；组号沿革：本组在线内自编 [161] QC161，0.9.83 组版按合流序顺延改判 [162] QC162（[160] 归回收页多选线 RM160），锁值/判据不动；置位沿革：本组须置于旧 [116] 汇总门之前的组区——门后在本地环境红下不可达（RC158 同坑先例））"
# QC162-1 行为表驱动：MomentImageLoad.swift 与
# 内嵌断言体一起以宿主 swiftc 编译运行——
# Worker 活探实形（300x300 + 专辑 ID 保全）、
# 各尺寸段升 800、已 800 幂等、查询串保全、
# 无扩展名、0x0 退化形（与 Web 逐位扫描同
# 果）恰改写；T001R/无数字/缺 x/缺二段数字/
# 异主机/网易云/Spotify/空串恰原样。任一不
# 符即红（目标尺寸回植 300 时改写六例恰红、
# 已实测）。
QC162D=$(mktemp -d)
cat > "$QC162D/main.swift" <<'QQEOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let cases: [(String, String)] = [
    ("https://y.gtimg.cn/music/photo_new/T002R300x300M000000MkMni19ClKG.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000000MkMni19ClKG.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R150x150M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R500x500M000abc.jpg?x=1",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg?x=1"),
    ("https://y.gtimg.cn/music/photo_new/T002R300x300M000abc",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc"),
    ("https://y.gtimg.cn/music/photo_new/T002R0x0M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T001R300x300M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T001R300x300M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002RM000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002RM000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R300M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R300M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R300xM000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R300xM000abc.jpg"),
    ("https://example.com/music/photo_new/T002R300x300M000abc.jpg",
     "https://example.com/music/photo_new/T002R300x300M000abc.jpg"),
    ("https://p2.music.126.net/HXfXIIBCk5w96MiY1Wdsqw==/109951171836610847.jpg",
     "https://p2.music.126.net/HXfXIIBCk5w96MiY1Wdsqw==/109951171836610847.jpg"),
    ("https://i.scdn.co/image/ab67616d0000b273baf89eb11ec7c657805d2da0",
     "https://i.scdn.co/image/ab67616d0000b273baf89eb11ec7c657805d2da0"),
    ("", ""),
]
for (idx, c) in cases.enumerated() {
    check(CardCoverURL.upgradeQQ(c.0) == c.1,
          "case \(idx)")
}
if failures == 0 {
    print("QQ_COVER_PASS")
} else {
    print("QQ_COVER_FAIL \(failures)")
    exit(1)
}
QQEOF
SWIFTC162=""
for c161 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c161" ] && [ -x "$c161" ]; then
    SWIFTC162="$c161"; break
  fi
done
if [ -n "$SWIFTC162" ] \
   && "$SWIFTC162" -O -o "$QC162D/qq_test" \
        "$IMGCORE" "$QC162D/main.swift" 2>"$QC162D/err.log" \
   && [ "$("$QC162D/qq_test" 2>/dev/null)" = "QQ_COVER_PASS" ]; then
  ok "QC162-1 QQ 封面升尺寸行为表驱动全过（改写六形 + 透传八形、与 Web 逐位扫描同果）"
else
  bad "QC162-1 QQ 封面升尺寸行为表驱动失败（swiftc=$SWIFTC162，详见编译/运行输出）"
  sed 's/^/    QC162-1: /' "$QC162D/err.log" | head -5
  "$QC162D/qq_test" 2>/dev/null | sed 's/^/    QC162-1: /' | head -5
fi
rm -rf "$QC162D"
# QC162-2 单点锁：纯核心在位且全 App 仅此一
# 文件含目标尺寸字面；getter 恰一处接入；纯
# 核心保持 Foundation-only（无 SwiftUI 混入、
# 宿主可测性不丢）。
if grep -q 'enum CardCoverURL' "$IMGCORE" \
   && [ "$(grep -c 'static func upgradeQQ' "$IMGCORE")" = 1 ] \
   && [ "$(grep -l 'T002R800x800' ./*.swift)" = "./MomentImageLoad.swift" ] \
   && [ "$(grep -c '= CardCoverURL.upgradeQQ(raw)' "$BVIEWSALL")" = 1 ] \
   && ! grep -q 'import SwiftUI' "$IMGCORE"; then
  ok "QC162-2 QQ 升尺寸单点（纯核心独占字面 + getter 恰一接入 + Foundation-only）"
else
  bad "QC162-2 QQ 升尺寸单点漂移"
fi
# QC162-3 同 getter 邻支不动锁：mzstatic 归一
# （600x600bb）逐字在位——本批只加 QQ 分支、
# Apple 分支行为零漂移。
if grep -Fq 'mzstatic.com' "$BVIEWSALL" \
   && grep -Fq '"600x600bb."' "$BVIEWSALL"; then
  ok "QC162-3 mzstatic 归一邻支不动（600x600bb 在位）"
else
  bad "QC162-3 mzstatic 归一邻支漂移"
fi
echo "[163] 使用指南更新 + 老用户一次性刷新（feat_guide_refresh，用户 2026-11-30 拍板：种子指南换现行版；存量库 guide 与旧种子逐值等价才原地换新、改过/已删绝不碰、版本标记一次性；组号沿革：本组在线内自编 [161] GR161，0.9.83 组版按合流序顺延改判 [163] GR163（[160] 归回收页多选线 RM160），锁值/判据不动）"
# GR163-1 表驱动（抽段独立编译实跑）：纯段
# （legacyGuideSeedJson + seedDocValue +
# canonicalJSONData + guideRefreshVerdict，
# static 剥离后自包含）+ 现行种子 guide 本体
# 喂入——三态（未改→refreshed / 改过→
# skipped-edited / 缺篇→absent）+ current 防
# 御态 + 键序鲁棒（无序重序列化仍判等价）+
# 内容基线（旧 5 块 / 新 17 块（2026-12-03 补 g17 多选试行条，GM220 同批改判）、关键行为词、
# 过期词不在新版）。
GR163D=$(mktemp -d)
python3 - "$LIBALL" "$GR163D/main.swift" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
b = src.index("// GUIDE-REFRESH-PURE-BEGIN")
e = src.index("// GUIDE-REFRESH-PURE-END")
seg = src[b:e]
seg = seg[seg.index("\n") + 1:]
seg = re.sub(r"^(\s*)static ", r"\1", seg, flags=re.M)
i = src.index("static let seedMemos")
j = src.index('"""', i)
k = src.index('"""', j + 3)
guide_json = src[j + 3:k]
out = "import Foundation\n" + seg \
    + '\nlet currentGuideJson = """' + guide_json + '"""\n'
out += r'''
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func allText(_ doc: Any?) -> String {
    guard let nodes = doc as? [[String: Any]] else {
        return ""
    }
    var parts: [String] = []
    for n in nodes {
        for c in (n["children"] as? [[String: Any]]) ?? [] {
            if let t = c["text"] as? String {
                parts.append(t)
            }
        }
    }
    return parts.joined(separator: "\n")
}
let legacyDoc = seedDocValue(in: legacyGuideSeedJson)
let currentDoc = seedDocValue(in: currentGuideJson)
check(legacyDoc != nil, "legacy parses")
check(currentDoc != nil, "current parses")
check((legacyDoc as? [[String: Any]])?.count == 5,
      "legacy 5 blocks")
check((currentDoc as? [[String: Any]])?.count == 17,
      "current 17 blocks")
let curText = allText(currentDoc)
for kw in ["回收页", "长按编辑添加", "三指", "多选",
           "ZIP", "拼音", "头像"] {
    check(curText.contains(kw), "current covers " + kw)
}
for stale in ["后续轮", "只读占位", "原生阶段 2 首版"] {
    check(!curText.contains(stale),
          "current free of stale " + stale)
}
check(allText(legacyDoc).contains("只读占位"),
      "legacy reference authentic")
check(guideRefreshVerdict(present: true, doc: legacyDoc,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "refreshed", "untouched->refreshed")
let reser = try! JSONSerialization.data(
    withJSONObject: legacyDoc!)
let reparsed = try! JSONSerialization.jsonObject(with: reser)
check(guideRefreshVerdict(present: true, doc: reparsed,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "refreshed", "keyorder-robust")
var edited = legacyDoc as! [[String: Any]]
var n0 = edited[0]
var ch = n0["children"] as! [[String: Any]]
ch[0]["text"] = "改"
n0["children"] = ch
edited[0] = n0
check(guideRefreshVerdict(present: true, doc: edited,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "skipped-edited", "edited->skipped")
check(guideRefreshVerdict(present: false, doc: nil,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "absent", "missing->absent")
check(guideRefreshVerdict(present: true, doc: currentDoc,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "current", "current-form")
check(canonicalJSONData(legacyDoc!)
      != canonicalJSONData(currentDoc!), "legacy!=current")
if failures == 0 { print("GUIDE_REFRESH_PASS") }
else { print("GUIDE_REFRESH_FAIL \(failures)") }
'''
open(sys.argv[2], "w", encoding="utf-8").write(out)
PYEOF
SWIFTC162=""
for c161 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c161" ] && [ -x "$c161" ]; then
    SWIFTC162="$c161"; break
  fi
done
if [ -n "$SWIFTC162" ] \
   && "$SWIFTC162" -O -o "$GR163D/gr_test" \
        "$GR163D/main.swift" 2>"$GR163D/err.log" \
   && [ "$("$GR163D/gr_test" 2>/dev/null)" = "GUIDE_REFRESH_PASS" ]; then
  ok "GR163-1 刷新判定表驱动全过（三态 + current + 键序鲁棒 + 内容基线 5→17 块/关键行为词/过期词零残留）"
else
  bad "GR163-1 刷新判定表驱动失败（swiftc=$SWIFTC162）"
  sed 's/^/    GR163-1: /' "$GR163D/err.log" | head -5
  "$GR163D/gr_test" 2>/dev/null | sed 's/^/    GR163-1: /' | head -5
fi
rm -rf "$GR163D"
# GR163-2..4 静态锁（python 单点）：接线（标记
# 键定义恰一 / forKey 计数 3=门读一 + 落标二 /
# 执行调用恰一 / load 段序 门→执行→落标 /
# 首灌段双标同落 / 只读守卫在位）、执行面
# 锁面迁移（fix_scroll_arch_debt D3）：load
# 段尾锚随 load 改判分阶 reloadStaged 迁为
# try self.reloadStaged(lib: lib（段序判据
# 门→执行→落标与段内相对位置一字不变）。
# （待删同判 absent / raw 为底只换 doc+
# updatedAt / title·pinned·createdAt 零写 /
# Diag 行恰一 / parseStrict 中止面）、纯段
# 四态字面齐 + 内容锁（新版 guide 关键行为词
# 与过期词负断言 / 旧参照真实性 / welcome 零残留——2026-12-02 改判：《第一篇备忘》退出种子集）。
GR163OUT=$(python3 - "$LIBALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []

def seg(text, start_pat, oc="{", cc="}"):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find(oc, i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == oc:
            depth += 1
        elif text[k] == cc:
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

def arr_seg(text, name):
    i = text.find(name)
    if i < 0:
        return ""
    eq = text.find("=", i)
    if eq < 0:
        return ""
    return seg(text[eq:], "[", "[", "]")

if src.count('static let guideRefreshKey = '
             '"moment_guide_refresh_v1"') != 1:
    problems.append("refresh key def != 1")
# 触碰计数改判（0.9.98 组版）：[208] 标记迁库内
# meta 后触碰形态 forKey: → 「Self.…, lib: lib」，
# 读 1 + 写 2 恒 3，判据等强。
if src.count("Self.guideRefreshKey, lib: lib") != 3:
    problems.append("refresh key forKey != 3")
if src.count("Self.refreshGuideSeed(lib: lib)") != 1:
    problems.append("refresh call != 1")
load_seg = src[src.index("使用指南一次性刷新（feat_guide_refresh"):
               src.index("try self.reloadStaged(lib: lib")]
p_gate = load_seg.find("seedMarker(")
p_call = load_seg.find("refreshGuideSeed(lib: lib)")
p_mark = load_seg.find("Self.guideRefreshKey",
                       load_seg.find("setSeedMarker(", p_call))
if not (0 <= p_gate < p_call < p_mark):
    problems.append("load order gate<call<mark broken")
if 'writeBlocked("seed")' not in load_seg:
    problems.append("load refresh writeBlocked missing")
ff = seg(src, "if seedFailures == 0")
if "demoBackfillKey" not in ff \
        or "guideRefreshKey" not in ff:
    problems.append("first fill dual marker missing")
ex = seg(src, "static func refreshGuideSeed")
if "deletedAtMs == nil ? $0 : nil" not in ex:
    problems.append("absent verdict (pending) missing")
if 'memo["doc"] = newDoc' not in ex:
    problems.append("doc replace missing")
if 'memo["updatedAt"] = Clock.isoNow()' not in ex:
    problems.append("updatedAt isoNow missing")
for banned in ['memo["title"]', 'memo["pinned"]',
               'memo["createdAt"]']:
    if banned in ex:
        problems.append("surgical breach %s" % banned)
if ex.count('"SEED guide refresh state=') != 1:
    problems.append("refresh diag != 1")
if "parseStrict" not in ex:
    problems.append("refresh parse abort missing")
pure = src[src.index("// GUIDE-REFRESH-PURE-BEGIN"):
           src.index("// GUIDE-REFRESH-PURE-END")]
for lit in ['"absent"', '"refreshed"', '"current"',
            '"skipped-edited"']:
    if lit not in pure:
        problems.append("verdict literal %s missing" % lit)
span = arr_seg(src, "static let seedMemos")
# 改判（2026-12-02）：welcome 已退出种子集，
# guide_part = 全段；welcome 面改判零残留断言。
guide_part = span
for kw in ["回收页", "长按编辑添加", "三指", "多选",
           "ZIP", "拼音"]:
    if kw not in guide_part:
        problems.append("guide missing %s" % kw)
for stale in ["后续轮", "只读占位", "原生阶段 2 首版",
              "欢迎来到此刻（原生版）"]:
    if stale in guide_part:
        problems.append("guide stale %s" % stale)
legacy_seg = seg(src, "static let legacyGuideSeedJson")
for auth in ["只读占位", "后续轮", "原生阶段 2 首版"]:
    if auth not in legacy_seg:
        problems.append("legacy reference lost %s" % auth)
if '"id":"welcome"' in span \
        or "第一篇备忘" in span:
    problems.append("welcome residue in seed set")
if problems:
    print("GR163 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("GR163 OK")
PYEOF
)
if [ "$GR163OUT" = "GR163 OK" ]; then
  ok "GR163-2 刷新接线（标记键恰一 + forKey 3 + load 段序 门→执行→落标 + 首灌双标 + 只读守卫）"
  ok "GR163-3 刷新执行面（待删同判 absent + raw 为底只换 doc/updatedAt + 标题/置顶/创建时间零写 + Diag 恰一 + 解析中止面）"
  ok "GR163-4 内容锁（四态字面齐 + 新版关键行为词在位/过期词零残留 + 旧参照真实 + welcome 零残留）"
else
  bad "GR163 静态锁漂移：$GR163OUT"
fi
echo "[164] 背景图片可选项方案 A（feat_bg_image_option，用户 2026-11-30 拍板：选图豁免长按门禁 + 固定面纱；core bgImage 类型化字段 + 普查双向由 cargo 测锁——core/tests/bg_image.rs 三测 + storage orphan_gc_tests::bg_image_reference_lifecycle；本组锁原生面；组号沿革：本组在线内自编 [160] BG160，0.9.84 组版按合流序顺延改判 [164] BG164（[160]–[163] 已由 0.9.83 四组在位、LA 线同批自编 [160] 顺延 [165]），锁值/判据一字不动）"
# BG164-1 模型状态单点：bgImageFileId 状态 +
# init 读入 + preparedItem 写回/摘除 + 颜色面
# 生效清图（applyBgSheetColor 段内含清图行）
# + setBgImage 三态 Diag 行。
if grep -q '@Published var bgImageFileId' "$EMODELALL" \
   && grep -q 'bgImageFileId = item.bgImageFileId' "$EMODELALL" \
   && grep -q 'it.raw\["bgImage"\] = \["fileId": fid\]' "$EMODELALL" \
   && grep -q 'it.raw.removeValue(forKey: "bgImage")' "$EMODELALL" \
   && awk '/func applyBgSheetColor/,/^    }/' "$EMODELALL" | grep -q 'bgImageFileId = nil' \
   && grep -q '"EDIT bg image ' "$EMODELALL"; then
  ok "BG164-1 背景图模型单点（状态/读入/写回摘除/选色清图/三态 Diag）"
else
  bad "BG164-1 背景图模型面漂移"
fi
# BG164-2 读面形态：bgImage 恒 {fileId} 对象读
# （core 普查同形）；裸串读法零残留（裸串形态
# 普查不认、会被误回收——负面对照）。
if grep -q 'raw\["bgImage"\] as? \[String: Any\]' "$LIBALL" \
   && ! grep -q 'raw\["bgImage"\] as? String' "$LIBALL"; then
  ok "BG164-2 背景引用读面（{fileId} 对象形态、裸串零残留）"
else
  bad "BG164-2 背景引用读面漂移"
fi
# BG164-3 呈现合成单点：MemoBackgroundView 在
# 位（图层 + 面纱 + 背景桶）+ 背景构造消费恰
# 一 + 旧直引颜色面零残留（负面对照）。
# 改判沿革（feat_bg_blur_adaptive_veil /
# fix_bg_image_not_applied）：挂载字面随传播根
# 治改值输入呈递（editor: → library:/bgColor:/
# bgFid: 三参），判据由「旧字面恰一」改「挂载
# 恰一 + 值输入面在 BG169-1 另锁」，三级合成
# 在位与旧直引退役两判不变。再改判沿革
# （fix_bg_bottom_edge 承载重构）：构造点已由
# EVIEW 的 .background 挂载迁至承载宿主 TRANS
# 的 makeBgRoot 单点——判据本体（构造恰一）
# 不变、量面随迁。三改判沿革（fix_bg_bottom_
# band_5 背景整面重构）：合成本体由 SwiftUI
# 结构体改 UIKit 层类 MemoBackgroundLayer-
# View（构造点随迁 TRANS 的 configure、恰一
# 不变），底色消费改 T.memoBgUI(color) 在位、
# 面纱令牌判随令牌退役移 BG164-4 新形、背景
# 桶判（预览层消费）不变。
if grep -q 'final class MemoBackgroundLayerView' "$IMGVALL" \
   && grep -q 'T.memoBgUI(color)' "$IMGVALL" \
   && grep -q 'MediaDecode.backgroundMaxPixel' "$IMGVALL" \
   && [ "$(grep -c 'MemoBackgroundLayerView(' "$TRANS")" = 1 ] \
   && ! grep -q '.background(T.memoBg(editor.bgColor))' "$EVIEWALL"; then
  ok "BG164-3 背景合成单点（三级合成在位、构造恰一、旧直引退役）"
else
  bad "BG164-3 背景合成面漂移"
fi
# BG164-4 面纱令牌单源：定义在 TOKENS（色源
# 派生根背景 bg）+ bgImageVeil 全树只出现在
# 定义与背景层两文件（消费点不散写第二份）。
# 改判沿革（feat_bg_blur_adaptive_veil）：固
# 定 alpha 0.35 整组退役——令牌由 var 改 func
# （只把 BgVeilPolicy 派生 alpha 套到色源上），
# 判据由「bg.opacity(0.35) 在位」改「bg.
# opacity(alpha) 在位 + 0.35 字面零残留（负
# 对照在 BG170-3）」，单源/消费面两判不变。
# 再改判沿革（fix_bg_bottom_band_5）：合成下
# 沉 UIKit 后 SwiftUI 面纱令牌失去唯一消费
# 者、整令牌退役（bgImageVeil 全树零残留）；
# 色源单源纪律由 UIKit 侧同源承接——色走
# TOKENS 的 bgUI（与 bg 同值单源）、alpha 走
# BgVeilPolicy 派生、合成点（withAlpha-
# Component）在 IMGV 恰一处，判据本体（色源
# 单源 + 消费不散）不变、量面随迁。
if [ "$(grep -l 'bgImageVeil' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && grep -q 'static var bgUI' "$TOKENS" \
   && [ "$(grep -c 'withAlphaComponent' "$IMGVALL")" = 1 ] \
   && grep -q 'BgVeilPolicy.veilAlpha' "$IMGVALL"; then
  ok "BG164-4 面纱色源单源（令牌退役零残留 + bgUI 色源 + 派生 alpha 合成恰一）"
else
  bad "BG164-4 面纱令牌漂移"
fi
# BG164-5 底表三路 + 豁免边界：选/换/移除三键
# 在位 + 选图器呈现位 + 回程走 setBgImage +
# 移除行条件含图 + setBgImage 出现文件集恰为
# {模型定义, 编辑页选图回调, 桥场景夹具}——
# 豁免只限底表 UI 面（卡面加图门禁不经此
# 面）；改判沿革（fix_bg_apply_instant）：桥
# 场景 bg_apply_instant 经同一落值入口做真实
# 路径防回归（测试夹具面、非用户面），计数锁
# 升级为具名集锁、判据本体不变。再改判
# （fix_bg_sheet_remove_stale_r2）：移除行条
# 件改读底表镜像（派生输入收口）——含图项锁
# 改判 mirror 形；文件集增桥自检底表场景
# （bg_sheet_remove_refresh 经同一落值入口
# 做同拍翻支防回归，同为测试夹具面）。
BG164FILES=$(grep -l 'setBgImage' ./*.swift \
  | xargs -n1 basename | LC_ALL=C sort | tr '\n' ' ')
if grep -q 'Lang.t("bg.image_add")' "$EVIEWALL" \
   && grep -q 'Lang.t("bg.image_change")' "$EVIEWALL" \
   && grep -q 'Lang.t("bg.image_remove")' "$EVIEWALL" \
   && grep -q 'ui.showBgImagePicker = true' "$EVIEWALL" \
   && grep -q 'editor.setBgImage(fid)' "$EVIEWALL" \
   && grep -q 'mirror.bgImageFileId != nil' "$EVIEWALL" \
   && [ "$BG164FILES" = "MomentBridgeScenariosSnapshot.swift MomentBridgeUITestBgSheet.swift MomentEditorModel.swift MomentEditorModelHistory.swift MomentEditorView.swift MomentEditorViewPanels.swift " ]; then
  ok "BG164-5 底表三路可达（选/换/移除 + 直达选图 + 豁免只限底表面；setBgImage 文件集 = 模型核心+历史扩展/编辑页（含 Panels 分册）/桥场景快照夹具/桥自检底表场景）"
else
  bad "BG164-5 底表图面漂移"
fi
# BG164-6 五语新键齐平：bg.image_* 三键五包
# 都在 + 五包键数互等。
if python3 - <<'PYEOF'
import json
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = []
for c in codes:
    with open(f"../../web/lang/{c}.json",
              encoding="utf-8") as f:
        packs.append(json.load(f))
need = ["bg.image_add", "bg.image_change", "bg.image_remove"]
ok = all(k in p for p in packs for k in need)
ok = ok and len({len(p) for p in packs}) == 1
raise SystemExit(0 if ok else 1)
PYEOF
then
  ok "BG164-6 五语背景图键齐平（三键五包齐 + 键数互等）"
else
  bad "BG164-6 五语背景图键缺失或不齐"
fi
# BG164-7 背景解码桶：纯核心 2800 单点 +
# MediaDecode CGFloat 面同源派生。改判沿革
# （fix_bg_bottom_band_5）：纵向拉伸填充下
# 纵向采样密度 = 解码高/渲染高，桶上限改判
# 4096（覆盖最大渲染高 ÷ 3:4 源宽高比），判
# 据本体（纯核心单点 + 解码面同源）不变、
# 锁值随迁。
if grep -q 'backgroundMaxPixel: Double = 4096' "$IMGCORE" \
   && grep -q 'CGFloat(MediaDecodePolicy.backgroundMaxPixel)' "$MDECALL"; then
  ok "BG164-7 背景解码桶（4096 单点 + 解码面同源）"
else
  bad "BG164-7 背景解码桶漂移"
fi
echo "[165] 桥实况调度根治（fix_live_activity_scheduling：连接态长驻退役——起落只归实际调用、静默窗 5s 收口、启动清扫遗留；组号沿革：本线自编 [160] LA160，0.9.84 组版按合流序顺延改判 [165] LA165（BG 线同批自编 [160] 先行顺延 [164]），锁值/判据一字不动）"
# LA165-1 调度纯核心行为表驱动：MomentLive
# Activity.swift 与内嵌断言体一起以宿主 swiftc
# 编译运行——首工作 start 恰一次/活跃期 refresh
# 不重建/末次结束落窗、窗前 tick 不收口、窗到
# end(idle-timeout) 恰一次/突发串间隙合并（窗
# 内再工作只 refresh 且重起窗）/会话终局
# end(session-end) 恰一次/未配对 workEnded 钳
# 零；负对照三件：无工作时 tick 与 sessionEnded
# 恒 .none（只连接不调用 → 永不产出 start）、
# 清扫裁定在管豁免（自有活动不被误扫）、静默
# 窗取值锁 5（用户区间 5–10 取下限）。任一不
# 符即红。
LA165D=$(mktemp -d)
cat > "$LA165D/main.swift" <<'LAEOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let t0 = Date(timeIntervalSince1970: 1_000_000)

// 负对照：从未有工作——tick/sessionEnded 恒
// .none（只连接不调用，调度永不产出 start）。
var idle = BridgeLiveScheduler()
check(idle.tick(now: t0) == .none, "idle tick none")
check(idle.sessionEnded() == .none,
      "idle sessionEnded none")
check(!idle.active && idle.inFlight == 0,
      "idle state clean")

// 首个工作 → start 恰一次；重叠工作只 refresh
var s = BridgeLiveScheduler()
check(s.workBegan(label: "app_state")
      == .start(trigger: "app_state"),
      "first work starts")
check(s.workBegan(label: "notes_list")
      == .refresh(label: "notes_list"),
      "overlap work refreshes")
check(s.active && s.inFlight == 2,
      "two in flight")
// 一个结束仍有在飞：不落静默窗起点
check(s.workEnded(now: t0) == .none
      && s.lastWorkEndAt == nil,
      "partial end no window")
check(s.workEnded(now: t0) == .none
      && s.lastWorkEndAt == t0,
      "last end opens window")
// 窗前 tick 不收口；窗到收口恰一次
check(s.tick(now: t0.addingTimeInterval(4.9))
      == .none, "tick before window none")
check(s.tick(now: t0.addingTimeInterval(5.0))
      == .end(reason: .idleTimeout),
      "tick at window ends")
check(s.tick(now: t0.addingTimeInterval(6.0))
      == .none, "end exactly once")
check(!s.active, "inactive after end")

// 突发串合并：结束后窗内再来工作 → refresh
// （不重建），再结束重新起窗
var b = BridgeLiveScheduler()
_ = b.workBegan(label: "diag_tail")
_ = b.workEnded(now: t0)
check(b.workBegan(label: "diag_search")
      == .refresh(label: "diag_search"),
      "burst gap merges as refresh")
_ = b.workEnded(now: t0.addingTimeInterval(3))
check(b.tick(now: t0.addingTimeInterval(7.9))
      == .none, "recomputed window holds")
check(b.tick(now: t0.addingTimeInterval(8.0))
      == .end(reason: .idleTimeout),
      "recomputed window ends")

// 会话终局：在位即刻 end(session-end) 恰一次
var e = BridgeLiveScheduler()
_ = e.workBegan(label: "notes_get")
check(e.sessionEnded()
      == .end(reason: .sessionEnd),
      "session end immediate")
check(e.sessionEnded() == .none,
      "session end exactly once")

// 未配对 workEnded 钳零不打穿
var u = BridgeLiveScheduler()
_ = u.workEnded(now: t0)
check(u.inFlight == 0 && !u.active
      && u.tick(now: t0.addingTimeInterval(60))
        == .none, "unpaired end clamps")

// 清扫裁定：无在管全清；在管豁免（负对照：
// 本会话自有活动不被误扫）；空集零动作
check(BridgeLiveScheduler.sweepTargets(
        existing: ["a", "b"], owned: [])
      == ["a", "b"], "sweep all when none owned")
check(BridgeLiveScheduler.sweepTargets(
        existing: ["a", "b"], owned: ["a"])
      == ["b"], "sweep spares owned")
check(BridgeLiveScheduler.sweepTargets(
        existing: [], owned: ["a"]) == [],
      "sweep empty")

// 静默窗取值锁：5（用户区间 5–10s 取下限）
check(BridgeLiveScheduler.idleTimeout == 5,
      "idle timeout is 5")

if failures == 0 {
    print("LIVE_SCHED_PASS")
} else {
    print("LIVE_SCHED_FAIL \(failures)")
    exit(1)
}
LAEOF
SWIFTC160=""
for c160 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c160" ] && [ -x "$c160" ]; then
    SWIFTC160="$c160"; break
  fi
done
if [ -n "$SWIFTC160" ] \
   && "$SWIFTC160" -O -o "$LA165D/sched_test" \
        "$LACT" "$LA165D/main.swift" 2>"$LA165D/err.log" \
   && [ "$("$LA165D/sched_test" 2>/dev/null)" = "LIVE_SCHED_PASS" ]; then
  ok "LA165-1 调度纯核心表驱动全过（start 恰一次/refresh 不重建/静默窗恰一次收口/突发合并/终局即刻/负对照三件）"
else
  bad "LA165-1 调度纯核心表驱动失败（swiftc=$SWIFTC160，详见编译/运行输出）"
  sed 's/^/    LA165-1: /' "$LA165D/err.log" | head -5
  "$LA165D/sched_test" 2>/dev/null | sed 's/^/    LA165-1: /' | head -5
fi
rm -rf "$LA165D"
# LA165-2 三源钩子接线 + 清扫/终局接线 + 连接
# 面零续命锁：分发器 began/ended 各 1、场景引
# 擎 began 2（受理+续跑）/ended 1（release
# Claim 收敛）、UITest began/ended 各 1；协调
# 器 start 段含启动清扫恰 1；心跳段零
# MomentLiveOps 引用（心跳不续命）；回前台段
# MomentLiveOps 引用恰 1 且只是驻留量测的
# bridgeLiveActive 只读（前台返回不刷新不续命）。
SEG160A=$(awk '/func start/,/BRIDGE start enabled/' "$BRIDGEALL")
SEG160B=$(awk '/private func startHeartbeat/,/func stopHeartbeat/' "$BRIDGEALL")
SEG160C=$(awk '/willEnterForegroundNotification/,/didBecomeActiveNotification/' "$BRIDGEALL")
if [ "$(grep -c 'bridgeWorkBegan' "$BTOOLSALL")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkEnded' "$BTOOLSALL")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkBegan' "$BSCENALL")" = 2 ] \
   && [ "$(grep -c 'bridgeWorkEnded' "$BSCENALL")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkBegan' "$UITESTALL")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkEnded' "$UITESTALL")" = 1 ] \
   && [ "$(echo "$SEG160A" | grep -c 'sweepBridgeActivitiesAtLaunch()')" = 1 ] \
   && [ "$(echo "$SEG160B" | grep -c 'MomentLiveOps')" = 0 ] \
   && [ "$(echo "$SEG160C" | grep -c 'MomentLiveOps')" = 1 ]; then
  ok "LA165-2 三源钩子 + 启动清扫 + 心跳/前台零续命"
else
  bad "LA165-2 调度接线漂移"
fi
# LA165-3 壳层收口形态：桥收口走 .immediate
# （immediate: true 传参在位）、sweep 原因行、
# 起止行 flushNow 出节流面（壳层内 ≥3：start/
# end/sweep）、清扫与终局函数在位、静默窗常
# 量 5 在纯核心单点。
if has 'immediate: true' "$LIVEOPS" \
   && has 'BRIDGE live end reason=sweep' "$LIVEOPS" \
   && [ "$(grep -c 'DiagLog.shared.flushNow()' "$LIVEOPS")" -ge 3 ] \
   && has 'idleTimeout: TimeInterval = 5' "$LACT" \
   && has 'func sweepBridgeActivitiesAtLaunch' "$LIVEOPS" \
   && has 'func bridgeSessionEnded' "$LIVEOPS"; then
  ok "LA165-3 壳层收口（.immediate + 原因行 + flushNow ×3 + 清扫/终局在位 + 窗 5 单点）"
else
  bad "LA165-3 壳层收口形态漂移"
fi
# LA165-4 构建接线：新文件 69 遍 + liveactivity
# .o ×2 + primary 在位（遍数随文件登记逐增，
# 本批 61→62）。
if [ "$(grep -c 'MomentLiveActivity.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'liveactivity.o' "$SH")" = 2 ] \
   && has '-primary-file "$HERE/MomentLiveActivity.swift"' "$SH"; then
  ok "LA165-4 调度核心文件构建接线（69 遍 + liveactivity.o ×2 + primary 在位）"
else
  bad "LA165-4 构建接线漂移（MomentLiveActivity.swift=$(grep -c 'MomentLiveActivity.swift' "$SH") liveactivity.o=$(grep -c 'liveactivity.o' "$SH")）"
fi
echo
echo "[187] 滚动架构债三项根治（fix_scroll_arch_debt：fix_home_scroll_perf §7 登记 D1/D2/D3，用户 2026-11-30 21:37 批准「都做」——D1 搜索未命中线性扫改候选验证（索引+增量收窄、结果逐值等价、全扫只留对照源）、D2 归组全量重装改两层增量（per-memo 桶事实缓存 + 组签名复用、MemoGroup 构造收口单点）、D3 冷启全量 parse 改分阶（排序前缀首段先行发布、余篇后台整量发布、代次顶替判定）；机制细节与等价论证见 docs/reports/fix_scroll_arch_debt.md；组号合流定号 [187]（本线自编 [183] 顺延），锁值/判据一字不动；置位沿革：置于旧 [116] 汇总门之前（门后在本地环境红下不可达，[162] 先例），文件尾汇总列全组）"
# SD187-1 D1 候选验证在位 + 全扫退役出产品路径：
# computeSearchHitsFullScan 在 LIBRARY 恰 1（仅
# 定义——产品路径任何一处接回全扫即计数变 2 红）、
# BSCEN 恰 1（场景等价电池对照调用）。
n_fs_lib=$(grep -c 'computeSearchHitsFullScan' "$LIBALL")
n_fs_scen=$(grep -c 'computeSearchHitsFullScan' "$BSCENALL")
if has 'SearchGramIndex' "$LIBALL" \
   && has 'supplementalCandidateIds' "$LIBALL" \
   && has 'ensureSearchIndex' "$LIBALL" \
   && [ "$n_fs_lib" = 1 ] && [ "$n_fs_scen" = 1 ]; then
  ok "SD187-1 搜索候选验证在位（索引+收窄）、全扫仅存对照源（LIBRARY 恰 1/BSCEN 恰 1）"
else
  bad "SD187-1 搜索索引缺失或全扫回潮产品路径（LIBRARY=$n_fs_lib 应 1、BSCEN=$n_fs_scen 应 1）"
fi
# SD187-2 D1 耗时/候选账记行面：search 三路记行
# 均带 searchPathSuffix（fts/scan/candidates）。
if has 'searchPathSuffix' "$LIBALL" \
   && has 'cand=' "$LIBALL" \
   && has 'lastSearchPath' "$LIBALL"; then
  ok "SD187-2 搜索路耗时与候选数记行在位（lastSearchPath/searchPathSuffix）"
else
  bad "SD187-2 搜索耗时账缺失（未命中路成本将再度无判读面）"
fi
# SD187-3 D2 两层增量在位 + MemoGroup 构造收口：
# HOMEF 内 MemoGroup( 恰 1（仅 group() 复用构建
# 点——任何直构绕过复用即计数变 2 红）。
n_mg=$(grep -c 'MemoGroup(' "$HOMEALL")
if has 'GroupFactsStore' "$HOMEALL" \
   && has 'groupsById' "$HOMEALL" \
   && has 'private func groupBucketKey' "$HOMEALL" \
   && has 'HOME groups assemble' "$HOMEALL" \
   && [ "$n_mg" = 1 ]; then
  ok "SD187-3 归组增量在位（事实缓存+组签名复用）、MemoGroup 构造收口单点（恰 1）"
else
  bad "SD187-3 归组增量缺失或 MemoGroup 直构回潮（构造计数=$n_mg 应 1）"
fi
# SD187-4 D3 分阶在位 + load 接线 + 整量 reload
# 保留（其余调用方的不变量不分阶）。
if has 'func reloadStaged' "$LIBALL" \
   && has 'reloadStaged(lib: lib,' "$LIBALL" \
   && has 'LAUNCH staged first' "$LIBALL" \
   && has 'LAUNCH staged rest' "$LIBALL" \
   && has 'stagedFirstCount = 48' "$LIBALL" \
   && has 'func reload(lib: MomentLibrary)' "$LIBALL" \
   && has 'mirrorPublishGeneration' "$LIBALL"; then
  ok "SD187-4 冷启分阶在位（首段 48+整量发布+代次顶替判定）、整量 reload 保留"
else
  bad "SD187-4 冷启分阶缺失或 load 接线漂移"
fi
# SD187-5 场景三步在位（等价电池/增量步/分阶步
# 的断言名逐一锁）。
if has 'search index equivalence (D1)' "$BSCENALL" \
   && has 'search_equiv_all_needles' "$BSCENALL" \
   && has 'search_miss_candidates_zero' "$BSCENALL" \
   && has 'incremental regroup (D2)' "$BSCENALL" \
   && has 'regroup_pin_back_facts_miss_one' "$BSCENALL" \
   && has 'staged reload equivalence (D3)' "$BSCENALL" \
   && has 'staged_final_equals_full_parse' "$BSCENALL" \
   && has 'reloadStagedFromBridge' "$BSCENALL"; then
  ok "SD187-5 场景三步在位（D1 等价电池/D2 增量步/D3 分阶等价步）"
else
  bad "SD187-5 场景三步缺失（机制无真机判读面）"
fi
# SD187-6 新记行已登记覆盖普查（DC181 双向对账的
# 声明面先行锁：三锚须在清单内）。
if has 'LAUNCH staged first' MomentDiagCoverage.swift \
   && has 'LAUNCH staged rest' MomentDiagCoverage.swift \
   && has 'HOME groups assemble' MomentDiagCoverage.swift; then
  ok "SD187-6 新记行锚已登记诊断覆盖清单（staged first/rest、groups assemble）"
else
  bad "SD187-6 新记行未登记覆盖清单（DC181 普查将红）"
fi

if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116])"; else echo "FAIL"; exit 1; fi



echo
echo "[166] 斜杠菜单新项渲染根治（fix_slash_menu_new_items：行内公式占位过门控 + 标题图标梯度；core \$\$ 围栏原子消费由 core 测 math_fence_blank_lines / slash_math_placeholder_contract 守；组号沿革：本组在本线自编 [164] SL164，0.9.84 已发（BG164/LA165 占 [164]/[165]），改判 [166] SL166，锁值/判据不动）"
# SL166-1 占位契约：行内公式（act formula，
# 2026-12-07 自 mathInline 统一为 Web 名）无选区
# 占位 = $x$
# （过 core 内容门控、插入即渲染），光标落其后
# at + 3；旧占位 $文字$ 全文件零残留（负对照——
# CJK 占位过不了 looks_like_math_expression 门
# 控、段落永不入预览，即用户所报「插入如无操作」）。
# 改判注（2026-11-30，feat_math_gate_loosen）：门
# 控已按用户裁定放宽（纯字母词形也认定、[167]
# MG167 守），$文字$ 现亦过门控；本锁的占位口径
# 不变——占位选 $x$ 是插入即渲染的确定性口径，
# 不依赖放宽面，锁值/判据不动。
# SL166-2 图标梯度机制：Marks.headingPointSize 为
# 梯度单点（28/23/20/17），baseFont 非双栏支委托
# 之；SlashCmd.iconScale 三档 = 梯度值/28、默认 1；
# 由源码抽梯度值实算三档比例，断言互不相等、单
# 调递减、相邻差 ≥ 0.10（行标准字号 20 计 ≥ 2pt、
# 肉眼可辨）；slashRow 字号乘 iconScale 且旧无缩
# 放形态零残留（负对照）；三标题图标名仍同指
# Icons.textformatSize 单字形源（负对照：不逐项
# 分叉字形）。
SL166OUT=$(python3 - "$EMODELALL" "$EVIEWALL" "$MARKS" <<'PYEOF'
import re, sys
model = open(sys.argv[1], encoding="utf-8").read()
view = open(sys.argv[2], encoding="utf-8").read()
marks = open(sys.argv[3], encoding="utf-8").read()
problems = []
segs = []
pos = 0
while True:
    try:
        k = model.index('act == "formula"', pos)
    except ValueError:
        break
    s = model[k:]
    segs.append(s[:s.index('} else {')])
    pos = k + 1
seg = next((s for s in segs if "insertRun(b, at: at" in s), "")
if not seg:
    problems.append("no-selection formula branch missing")
if '["text": "$x$"]' not in seg:
    problems.append("placeholder not $x$")
if "pendingCaretOffset = at + 3" not in seg:
    problems.append("caret not at+3")
if "$文字$" in model:
    problems.append("stale $ placeholder residue")
m = re.search(
    r"headingPointSize\(level: Int\) -> CGFloat \{\s*"
    r"level <= 1 \? (\d+) : level == 2 \? (\d+)\s*"
    r": level == 3 \? (\d+) : (\d+)", marks)
if not m:
    problems.append("headingPointSize ladder missing")
    ladder = []
else:
    ladder = [int(g) for g in m.groups()]
if "size = headingPointSize(level: block.level)" not in marks:
    problems.append("baseFont not delegating to ladder")
isc = model[model.index("var iconScale"):]
isc = isc[:isc.index("\n    }\n") + 6]
for lv in (1, 2, 3):
    if ("headingPointSize(level: %d) / 28" % lv) not in isc:
        problems.append("iconScale level %d missing" % lv)
if "default: return 1" not in isc:
    problems.append("iconScale default missing")
if len(ladder) == 4:
    top = ladder[0]
    scales = [ladder[0] / top, ladder[1] / top, ladder[2] / top]
    if not (scales[0] > scales[1] > scales[2]):
        problems.append("scales not strictly decreasing %s" % scales)
    if scales[0] - scales[1] < 0.10 or scales[1] - scales[2] < 0.10:
        problems.append("scale steps too small %s" % scales)
    eff = [20 * s for s in scales]
    if not (eff[0] - eff[1] >= 2.0 and eff[1] - eff[2] >= 2.0):
        problems.append("effective steps < 2pt %s" % eff)
row_seg = view[view.index("func slashRow"):]
row_seg = row_seg[:row_seg.index("\n    }\n") + 6] \
    if "\n    }\n" in row_seg else row_seg
if "min(f20, 24) * cmd.iconScale" not in row_seg:
    problems.append("slashRow not scaled")
if "size: min(f20, 24), weight: .regular" in row_seg:
    problems.append("unscaled slashRow font residue")
# C1 规格单源改判：标题三项图标映射收 iconName 单
# 点（case 三 act 同返 textformatSize），旧逐行表锚
# 退役；判据不变：单字形源不分叉。
if model.count("Icons.textformatSize") != 1 \
        or 'case "heading1", "heading2", "heading3":' not in model:
    problems.append("heading glyph source forked")
if problems:
    print("SL166 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SL166 OK")
PYEOF
)
if [ "$SL166OUT" = "SL166 OK" ]; then
  ok "SL166-1 行内公式占位契约（\$x\$ + 光标 at+3 + 旧 CJK 占位零残留）"
  ok "SL166-2 标题图标梯度机制（梯度单点 28/23/20 + iconScale 三档实算单调递减/步差 ≥2pt + slashRow 乘值接线 + 单字形源不分叉）"
else
  bad "SL166 静态锁漂移：$SL166OUT"
fi
echo "[167] 公式内容门控放宽（feat_math_gate_loosen：用户 2026-11-30 裁定，纯字母词形也渲染、与原版门控有意分叉；core 谓词行为由 core 测 gate_plain_letters_math_by_ruling / gate_expression_heuristic / split_plain_letters_math_by_ruling / slash_math_placeholder_contract 改判锁守，本组锁三移植面同规不分叉）"
# MG167-1 单源（C1 改判）：core looks_like_math_
# expression 为唯一实现（含全字母认定放宽条），
# Web list.rs 直消费、原生 stripLooksLikeMath 经
# FFI 消费；旧三移植面任一回潮即分叉，红。
# MG167-2 改判锚点：core 契约测的旧规断言形态
# （$jdjdjdj$ 判 None）零残留、在位的是 Rich
# 改判形态——防改判被无声回滚回原版同规。
MG167OUT=$(python3 - ../../../crates/core/src/mathml.rs ../../../crates/core/src/md.rs ../../web/src/list.rs "$HOMEALL" <<'PYEOF'
import sys
mathml = open(sys.argv[1], encoding="utf-8").read()
md = open(sys.argv[2], encoding="utf-8").read()
weblist = open(sys.argv[3], encoding="utf-8").read()
home = open(sys.argv[4], encoding="utf-8").read()
problems = []
if mathml.count("chars.iter().all(|c| c.is_alphabetic())") != 1:
    problems.append("core gate rule missing/duplicated")
if "fn gate_plain_letters_math_by_ruling" not in mathml:
    problems.append("core ruling test missing")
if "fn split_plain_letters_math_by_ruling" not in mathml:
    problems.append("core split ruling test missing")
# C1 单源改判（2026-12-07）：Web 摘要剥除直消费
# core 谓词、原生经 FFI 消费，旧两移植面退役——锁
# 消费接线在位 + 移植规则零残留（负对照）。
if "moment_core::looks_like_math_expression(&inner)" not in weblist:
    problems.append("web list not consuming core gate")
if "fn looks_like_math(" in weblist:
    problems.append("web list gate port residue")
seg = home[home.index("static func stripLooksLikeMath"):]
seg = seg[:seg.index("\n    }\n") + 6] \
    if "\n    }\n" in seg else seg
if "looksLikeMathExpression(expr: expr)" not in seg:
    problems.append("swift home not consuming ffi gate")
# 残留腿收窄（2026-12-07 CI 锁面纠错）：旧移植
# 谓词只可能回潮在 stripLooksLikeMath 段内，扫
# HOMEALL 全面会误伤同形异义的合法用法（如
# MomentHomeAvatar 路径解析的 isLetter 判）——
# 改扫 seg 段内，判据不变（段内回潮仍红）。
if "allSatisfy({ $0.isLetter })" in seg:
    problems.append("swift home gate port residue")
if 'gate("$jdjdjdj$"), "None"' in md \
        or 'gate("$abc$"), "None"' in md:
    problems.append("stale pre-ruling gate assertions in md contract")
if 'gate("$jdjdjdj$"), "Rich"' not in md:
    problems.append("md contract ruling form missing")
if problems:
    print("MG167 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MG167 OK")
PYEOF
)
if [ "$MG167OUT" = "MG167 OK" ]; then
  ok "MG167-1 门控单源（core 谓词唯一实现 + Web 直消费 + 原生 FFI 消费，移植面零残留）"
  ok "MG167-2 改判锚点（core 契约测旧规 None 形态零残留、Rich 改判形态在位）"
else
  bad "MG167 静态锁漂移：$MG167OUT"
fi
echo "[168] 背景满幅出血（fix_bg_image_edges：0.9.84 装机实报设图编辑页顶部/底部渲染异常——证据图像素量测：照片带恰为安全区矩形（上 59pt/下 34pt）、带外纯白 255；定因 = 编辑承载树被钳在安全区矩形内、.background 合成面随同钳，根容器 fix_statusbar_root_fullbleed（0.9.67）同型钳制在编辑承载面未解；根治 = 合成单点 MemoBackgroundView 自身 ignoresSafeArea 满幅出血，前景布局零动；组号沿革：本组在线内自编 [166] BG168（[165] 为 0.9.84 终组、未撞号）；0.9.85 组版改判：[166]/[167] 已由 SL166/MG167 在位，按合流序顺延改判 [168] BG168，锁值/判据一字不动；fix_bg_bottom_band_5 再改判：0.9.86 装机量测证托管根形态下带区逐值未变（照片仍止于 825.7pt），合成本体下沉 UIKit 层、满幅改由帧构造钉死（出血语义整组退役），本组判据量面随迁、判据本体（满幅单点 + 前景零扰动 + 面纱均匀）不变）"
# BG168-1 出血锁：MemoBackgroundView 段内三级
# 合成在位 + .ignoresSafeArea() 恰在该段（出血
# 只归合成面本体、位置漂移即红）。
# 改判沿革（feat_bg_blur_adaptive_veil /
# fix_bg_image_not_applied）：底色改读值输入
# bgColor（T.memoBg(editor.bgColor) → T.
# memoBg(bgColor)）、图层改视觉层 MemoBg
# VisualLayer（模糊 + 自适应面纱），出血判据
# 本体（段内合成 + ignoresSafeArea）不变。
# 再改判沿革（fix_bg_bottom_band_5）：段锚随
# 本体改 MemoBackgroundLayerView 段；三级合
# 成判据改读 UIKit 形——底色 T.memoBgUI
# (color) 赋值 + 填充两态之 fill 形（.scale-
# AspectFill）+ 面纱派生 BgVeilPolicy.veil-
# Alpha 在段内；满幅不再靠 ignoresSafeArea
# （帧构造判在 BG173-4/BG171-2 分账）。
# 三改判沿革（fix_bg_extreme_blur_band）：
# 填充扩三态、模式映射由三元式改 switch 三
# 支——fill 形判据改读 case .fill: 支的
# .scaleAspectFill 赋值行，判据本体（三级
# 合成在段内）不变。
BGSEG=$(sed -n '/final class MemoBackgroundLayerView/,/^struct MemoBgImageLayer/p' "$IMGVALL")
if echo "$BGSEG" | grep -q 'T.memoBgUI(color)' \
   && echo "$BGSEG" | grep -q 'imageView.contentMode = .scaleAspectFill' \
   && echo "$BGSEG" | grep -q 'BgVeilPolicy.veilAlpha'; then
  ok "BG168-1 背景合成面满幅构造（三级合成 + 填充/面纱派生在段内）"
else
  bad "BG168-1 背景出血面漂移"
fi
# BG168-2 出血不散 + 前景零扰动（负面对照）：
# IMGV 内 ignoresSafeArea 恰一处（合成面独占、
# 不许第二处出血）；合成构造单点在位且正文面
# 的键盘安全区口径原句在位（前景布局未被整体
# 忽略安全区）。改判沿革（fix_bg_bottom_
# edge 承载重构）：构造点已由 EVIEW 的 .back-
# ground 挂载迁至承载宿主 TRANS 的 makeBgRoot
# 单点——判据本体（构造恰一 + 前景口径不动）
# 不变、量面随迁。再改判沿革（fix_bg_bottom_
# band_5）：出血整组退役——IMGV 内 ignores-
# SafeArea 计数改判 0（背景族不再用它、回潮
# 即红）；构造单点随迁 TRANS 的 configure
# （MemoBackgroundLayerView 构造恰一）；宿
# 主帧钉点 bgView.frame = view.bounds 另在
# 此分账；键盘口径判不变。
if [ "$(grep -c '.ignoresSafeArea()' "$IMGVALL")" = 0 ] \
   && [ "$(grep -c 'MemoBackgroundLayerView(' "$TRANS")" = 1 ] \
   && grep -q 'bgView.frame = view.bounds' "$TRANS" \
   && grep -q '.ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEWALL"; then
  ok "BG168-2 满幅单点不散 + 前景安全区口径原样（构造单点/键盘口径在位）"
else
  bad "BG168-2 出血散布或前景口径漂移"
fi
# BG168-3 面纱均匀性守恒（负面对照）：背景合
# 成两段（MemoBackgroundView + MemoBgImage
# Layer）内无渐变/材质层——面纱恒 T.
# bgImageVeil 均匀单层，渐变压暗混入即红。
# 改判沿革（fix_bg_bottom_band_5）：段锚随本
# 体改 MemoBackgroundLayerView 起至文末；
# 面纱形态改 UIKit 均匀色层（veilView），均
# 匀性判据本体（无渐变/材质混入）不变。
BGBOTH=$(sed -n '/final class MemoBackgroundLayerView/,$p' "$IMGVALL")
if ! echo "$BGBOTH" | grep -q 'LinearGradient\|RadialGradient\|\.ultraThinMaterial\|\.regularMaterial'; then
  ok "BG168-3 背景合成无渐变/材质混入（面纱均匀单层守恒）"
else
  bad "BG168-3 背景合成混入渐变/材质层"
fi
