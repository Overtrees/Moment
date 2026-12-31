# verify_ios 分段 99：组 [453] 保存提示
# 机制改（2026-12-31 用户裁定）：编辑页删
# 「已保存/保存中」常驻提示，退出编辑态自
# 动生效（防抖落盘+closeSession saveNow 现
# 机制不变），返回首页以现有 toast 显示圆
# 形打勾+笔记标题（单行截断同首页卡片）+
# 时间（右端）。负对照：meta 回保存后缀/
# toast 无尾随时间/丢弃空篇发 toast 必红。
echo "[453] 保存提示改返回toast（负对照：meta后缀/无尾随/丢弃发即红）"
ord453=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def code(p):
    return "\n".join(
        ln for ln in read(p).split("\n")
        if not ln.lstrip().startswith("//"))
header = code("MomentEditorHeader.swift")
empty = code("MomentEmptyNote.swift")
diag = code("MomentDiag.swift")
overlay = code("MomentDiag.swift")
web_editor = code("../../web/src/editor.rs")
web_toast = code("../../web/src/failtoast.rs")
web_css = read("../../web/styles/base.css")
langs = "".join(read("../../web/lang/%s.json" % c)
    for c in ["zh-CN","zh-TW","en-US","ja-JP","ko-KR"])

def judge(header, empty, diag, overlay,
          web_editor, web_toast, web_css, langs):
    return {
      # iOS meta 无保存后缀，死键五语退役
      "ios_meta_no_saved":
          "editor.saved" not in header
          and "editor.saving" not in header
          and "editor.meta_line" in header,
      "dead_keys_retired":
          "editor.saved" not in langs
          and "editor.saving" not in langs,
      # iOS toast：勾+标题+时间尾随，单行截断
      "ios_saved_toast":
          "func showSavedNote" in diag
          and "trailing: time" in diag
          and "checkmarkCircleFill" in overlay
          and "item.trailing" in overlay
          and ".lineLimit(item.trailing == nil" in overlay
          and ".fixedSize()" in overlay,
      # iOS 触发单点：closeSession 保存后发，
      # 丢弃分支不发，双收口去重
      "ios_fire_single":
          empty.count("fireSavedToast()") == 4
          and "savedToastFired" in empty
          and "discardEmptyNewNote" in empty
          and empty.index("discardEmptyNewNote")
              < empty.rindex("fireSavedToast()"),
      # Web：meta 本无后缀；go_back 真保存后发
      # notice_saved_note，丢弃/拒写不发
      "web_saved_toast":
          "notice_saved_note" in web_editor
          and "saved_toast" in web_editor
          and "pub(crate) fn notice_saved_note"
              in web_toast
          and '"SAVED"' in web_toast
          and "check-circle" in web_toast
          and "saved-toast-time" in web_toast,
      "web_css_trunc":
          ".saved-toast-title" in web_css
          and "text-overflow: ellipsis" in web_css
          and ".saved-toast-time" in web_css
          and "flex-shrink: 0" in web_css,
    }

checks = judge(header, empty, diag, overlay,
               web_editor, web_toast, web_css, langs)
neg1 = judge(header + ' Lang.t("editor.saved")',
             empty, diag, overlay,
             web_editor, web_toast, web_css, langs)
checks["neg_meta_suffix_red"] = not all(neg1.values())
neg2 = judge(header, empty, diag,
             overlay.replace("item.trailing", "item.gone"),
             web_editor, web_toast, web_css, langs)
checks["neg_no_trailing_red"] = not all(neg2.values())
neg3 = judge(header,
             empty.replace("fireSavedToast()",
                           "fireSavedToast(); fireSavedToast()"),
             diag, overlay,
             web_editor, web_toast, web_css, langs)
checks["neg_double_fire_red"] = not all(neg3.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord453" != "OK" ]; then
  echo "  FAIL [453] $ord453"; fail=1
else
  echo "  ok [453] 保存提示返回toast+三负对照"
fi
