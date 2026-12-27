# verify_ios 分段 79：组 [348]（AppIntents 元数据
# 抽取桩面同步锁）。抽取遍只编 MomentIOS27.swift +
# scripts/appintents_stubs.swift 桩，IOS27 新增外部
# 引用漏补桩即 sim/真机双链构建红（270 三 Intent、
# 32fe4aa6 locked/sourcedTitle 两度同型，判定轮
# 52064717786 sim-build 红 3 错）。负对照：删桩任一
# 被引用成员（locked/sourcedTitle）本组即红。
echo "[348] AppIntents 桩面同步（负对照：IOS27 引用成员漏补桩即红）"
if python3 ../../../../scripts/check_appintents_stub_parity.py; then
  ok "AI348-1 桩面覆盖 IOS27 全部外部成员访问"
else
  bad "AI348-1 桩面漏成员（补 scripts/appintents_stubs.swift）"
fi
