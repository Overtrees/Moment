# verify_ios 分段 71：组 [336]（合入顺延）（272 批 H 线
# 撤配对子页并入扩展主页合并页）。负对照：
# 配对入口双面/授权双面/回执双显/子页路由
# 回潮/动态行回潮/退役键回潮即红（扫描自带
# 内存变异负对照）。
echo "[336] 扩展合并页唯一面（负对照：配对/授权/回执双面、子页与动态行回潮即红）"
if python3 ../../../../scripts/bridge_merge_scan.py \
    --self-test >/dev/null 2>&1; then
  ok "CC336 hero连接唯一+安全卡指纹吊销+授权认权限行+回执一次"
else
  bad "CC336 扩展合并页漂移（见 bridge_merge_scan）"
fi
