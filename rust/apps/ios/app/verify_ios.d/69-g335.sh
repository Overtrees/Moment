# verify_ios 分段 69：组 [335]（272 批 F 线
# 扩展高级页重叠收口）。负对照：自动化组回
# 队列行/状态组回调用卡/hero 回配对动作/
# blocked 横幅回潮/授权行藏态/guide 键回潮
# 即红（扫描自带内存变异负对照）。
echo "[335] 高级页重叠收口（负对照：队列/调用/配对双面、横幅、藏态、guide 键回潮即红）"
if python3 ../../../../scripts/advanced_overlap_scan.py \
    --self-test >/dev/null 2>&1; then
  ok "CC335 队列/调用/配对执行面唯一+授权常显"
else
  bad "CC335 高级页重叠收口漂移（见 advanced_overlap_scan）"
fi
