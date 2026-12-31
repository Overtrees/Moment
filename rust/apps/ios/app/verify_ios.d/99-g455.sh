# verify_ios 分段 99：组 [455] 使用指南
# 全面审计同步（2026-12-31）：卡片样式
# 六形态条目双端入表、保存 toast、分享
# 文案粘贴/卡重试、权限徽章、插件详情
# 页尾运行卸载、灵动岛调用触发五语同步；
# 文档指南回收页/备份含回收站/双栏设置
# 无开关/Web 无配对三层等旧话术退役。
# 负对照：删条目/旧话术回潮必红。
echo "[455] 使用指南审计同步（负对照：删条目/旧话术即红）"
ord455=$(python3 - <<'PYEOF'
import json
def read(p):
    try: return open(p).read()
    except Exception: return ""
ios = read("MomentUserGuide.swift")
web = read("../../web/src/guide.rs")
docs = read("../../../../docs/user/guide.md")
docsen = read("../../../../docs/user/guide.en.md")
langs = {}
for c in ["zh-CN","zh-TW","en-US","ja-JP","ko-KR"]:
    try:
        langs[c] = json.loads(
            read("../../web/lang/%s.json" % c))
    except Exception:
        langs[c] = {}
def judge(ios, web, docs, docsen, langs):
    zh = langs.get("zh-CN", {})
    return {
      "entry_both_ends":
          "guide.cardstyle_title" in ios
          and "guide.cardstyle_body" in ios
          and "guide.cardstyle_title" in web
          and "guide.cardstyle_body" in web,
      "five_lang_keys":
          len({len(v) for v in langs.values()}) == 1
          and all(
              (d.get("guide.cardstyle_title") or "").strip()
              and (d.get("guide.cardstyle_body") or "").strip()
              for d in langs.values()),
      "cardstyle_current_only":
          "设为当前样式" in zh.get("guide.cardstyle_body", "")
          and "仅安装不会改变卡片" in zh.get("guide.cardstyle_body", ""),
      "save_toast_guide":
          "底部提示打勾" in zh.get("guide.first_body", "")
          and "不常驻显示已保存" in zh.get("guide.s1_body", ""),
      "paste_retry_guide":
          "自动只留链接成卡" in zh.get("guide.s3_body", "")
          and "点卡上的重试" in zh.get("guide.s3_body", ""),
      "perm_badge_guide":
          "绿色打勾徽章" in zh.get("guide.s6b_body", ""),
      "detail_scroll_guide":
          "页尾随页面滚动" in zh.get("guide.s6c_body", ""),
      "island_call_guide":
          "只在任务实际运行时出现" in zh.get("guide.notify_body", "")
          and "闲时不挂岛" in zh.get("guide.s6d_body", ""),
      "docs_no_stale":
          "回收页" not in docs
          and "仍算在备份范围内" not in docs
          and "设置里没有这一项" not in docs
          and "无配对" not in docs
          and "授权分查看、修改、维护三层" not in docs
          and "no pairing" not in docsen
          and "Settings has no such switch" not in docsen
          and "still part of your backups" not in docsen,
      "docs_new_faces":
          "卡片样式" in docs and "Card styles" in docsen
          and "备份不含回收站" in docs
          and "Backups exclude the recycle bin" in docsen,
    }
checks = judge(ios, web, docs, docsen, langs)
neg1 = judge(ios.replace("guide.cardstyle_title", "guide.gone"),
             web, docs, docsen, langs)
checks["neg_entry_red"] = not all(neg1.values())
neg2 = judge(ios, web, docs + "回收页仍算在备份范围内",
             docsen, langs)
checks["neg_stale_red"] = not all(neg2.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord455" != "OK" ]; then
  echo "  FAIL [455] $ord455"; fail=1
else
  echo "  ok [455] 指南审计同步+双负对照"
fi
