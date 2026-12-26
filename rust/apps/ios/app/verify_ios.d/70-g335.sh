# verify_ios 分段 70：组 [335]（合入顺延，D/F 同占 69）（272 批 F 线
# 扩展高级页重叠收口）。负对照：自动化组回
# 队列行/状态组回调用卡/配对入口双面/
# blocked 横幅回潮/授权行藏态/guide 键回潮
# 即红（扫描自带内存变异负对照）。
echo "[335] 高级页重叠收口（负对照：队列/调用/连接双面、横幅、藏态、guide 键回潮即红）"
if python3 ../../../../scripts/advanced_overlap_scan.py \
    --self-test >/dev/null 2>&1; then
  ok "CC335 队列/调用/连接执行面唯一+授权常显"
else
  bad "CC335 高级页重叠收口漂移（见 advanced_overlap_scan）"
fi
