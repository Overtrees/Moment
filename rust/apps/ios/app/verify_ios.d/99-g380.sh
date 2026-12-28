# verify_ios 分段 99：组 [380] Duo 展开竖
# 编辑正文与竖栏钮重叠根治（2026-12-28
# 审计：正文右缘距屏 16、钮列横跨距屏
# 20.9~75.1、重叠 59.1 靠顶距避让、滚动
# 钻钮下；首页/子页同形态预留 95，编辑未
# 消费 railContentReserve）。负对照：右距
# 回恒 16/分支扩到系统竖栏或 iPad/三面任
# 一不消费令牌任一即红。
echo "[380] Duo展开竖编辑右距认预留95净空≥12（负对照：回16重叠59.1即红）"
ord380=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
duo = code("MomentDuoRail.swift")
vc = code("MomentEditorViewContent.swift")
# 右距令牌段（至下一令牌 editorScroll-
# IndicatorTrailingMargin）
i = duo.find("var editorContentTrailingPad")
j = duo.find("var editorScrollIndicator", i)
seg = duo[i:j if j > i else len(duo)]
# 展开竖谓词段：须含 !hasRail 与几何签名，
# 系统竖栏（折叠/展开横）与 iPad 不入分支
p = duo.find("var duoUnfoldedPortrait")
pred = duo[p:duo.find("enum HomeForm", p)]
# ── 展开竖几何账（669 宽、缩放 1.18）──
scale = 1.18
col_w = 56 * scale            # 栏列宽 66.08
rail_pad = 48 - col_w / 2     # 右距 14.96
reserve = col_w + rail_pad + 14
btn_left = 48 + 23 * scale    # 编辑钮左缘距屏 75.14
body_edge = reserve           # 正文右缘距屏 95.04
clearance = body_edge - btn_left
old_overlap = btn_left - 16   # 旧恒 16 重叠 59.14
def branch_ok(s):
    return ("if duoUnfoldedPortrait {" in s
        and "return railContentReserve" in s)
checks = {
  # 分支在位且只认展开竖谓词：不认 duoRail
  # 独判（会误伤系统竖栏）、不认 hasRail
  "reserve_branch_scoped":
      branch_ok(seg)
      and "homeForm == .duoRail" not in seg
      and "hasRail" not in seg,
  # 负对照变异：摘分支/回恒 16 即不成立
  "branch_mutation_red":
      not branch_ok(seg.replace(
          "if duoUnfoldedPortrait {", "if false {"))
      and not branch_ok(seg.replace(
          "return railContentReserve", "return 16")),
  # 谓词作用域：展开竖恒 !hasRail、宽
  # 600-767、顶安全区>=40，iPad 竖（宽
  # >=768/顶 24）与系统竖栏恒不入
  "predicate_scope":
      "!hasRail" in pred
      and "winSize.width >= 600" in pred
      and "winSize.width < 768" in pred
      and "insets.top >= 40" in pred,
  # 净空账：预留 95.04、右缘>=87.14（钮左
  # 缘+12）、净空 19.9>=12；旧 16 重叠
  # 59.14 为负对照（净空为负）
  "clearance_ge_12":
      abs(reserve - 95.04) < 0.01
      and body_edge >= btn_left + 12
      and clearance >= 12
      and abs(clearance - 19.9) < 0.01
      and abs(old_overlap - 59.14) < 0.01
      and 16 - btn_left < 0,
  # 三面同消费：单列/独立双栏/flow 右距
  # 恒认本令牌（计数>=3），无散算右距 16
  # 贴钮面（leading 16 不在此判）
  "three_surfaces_consume":
      vc.count("duoChrome.editorContentTrailingPad")
          >= 3
      and ".padding(.trailing, 16)" not in vc,
  # 预留单源未漂移：railContentReserve 仍
  # 列宽+右距+14（与首页/子页同值 95），
  # 编辑不另造常数
  "reserve_single_source":
      "return railColumnWidth + railTrailingPad + 14"
          in duo,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord380" | grep -qv '=1$'; then
  bad "380 Duo展开竖编辑净空锁未过：$ord380"
else
  ok "380 展开竖右距认预留95净空19.9/旧重叠59.1负对照/系统竖栏iPad不入"
fi
