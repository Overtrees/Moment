# verify_ios 分段 69：组 [334]（插件页分段
# 职责，2026-12-26 用户裁定）。负对照：商店
# 行/详情回更新执行、侧载回共用区、徽章不
# 跳转、分段可更新计数消失即红（实现单源
# scripts/plugin_segment_scan.py --self-test）。
echo "[334] 插件分段职责（负对照：商店第二更新入口/侧载回共用区/徽章不跳转即红）"
if python3 ../../../../scripts/plugin_segment_scan.py \
    --self-test > /tmp/plugin_segment_scan.out 2>&1; then
  ok "CC334 商店管获得/已安装管生命周期（侧载入商店段、更新执行面唯一、已装徽章跳转）"
else
  bad "CC334 插件分段职责漂移：$(cat /tmp/plugin_segment_scan.out)"
fi
