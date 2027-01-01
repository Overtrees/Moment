# verify_ios 分段 99：组 [492]（商店安装
# 空白 sheet 锁）。2027-01-01 真机照片：
# 商店详情点安装出现空白半屏。定因：详情
# 先退场、下载完成退场动画中重呈同一 sheet，
# 且待装确认先清 pending 内容先变空。行为：
# 详情内安装原地换待装确认、导入认退场后
# 呈、确认/取消只关 sheet（pending 认
# onDismiss 清）、数据消失记行退场不驻留
# 空白。负对照：任一旧时序回潮即红。
echo "[492] 安装呈现时序（负对照：退场重呈/先清数据回潮即红）"
ord492=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
set_ = code("MomentBridgePluginSettings.swift") + code("MomentBridgePluginSettingsActions.swift")
det = code("MomentBridgePluginDetail.swift")

def store_action(s):
    i = s.find("func detailStoreAction")
    j = s.find("func detailPendingAction")
    seg = s[i:j]
    return ("inDetail: true" in seg
        and seg.find("downloadFromIndex")
            < seg.find("ui.detail = nil"))

def pending_action(s):
    i = s.find("func detailPendingAction")
    seg = s[i:]
    return "ui.pending = nil" not in seg

checks = {
  "in_place_install": store_action(det),
  "pending_on_dismiss": pending_action(det)
      and "onDismiss: {\n            ui.pending = nil"
          in set_,
  "import_deferred": "ui.deferredDetail = .pending"
      in set_
      and "ui.detail = deferred" in set_,
  "missing_data_dismiss":
      "detail_data_missing" in det,
  "uninstall_order":
      det.find("ui.detail = nil\n                    store.uninstall")
      >= 0,
}
mutants = [
  store_action(det.replace("inDetail: true",
                           "inDetail: false")),
  pending_action(det.replace(
      "ui.detail = nil\n                }\n                Button",
      "ui.pending = nil\n                    ui.detail = nil\n                }\n                Button")),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord492" ] && ok "CC492 安装呈现时序在位" \
  || bad "CC492 缺项：$ord492"
