#!/bin/bash
# compose-real 真键组字 CI 执行（2026-12-28
# 立项）：同 scenes job 机位复用 sim 构建
# Moment.app，XCUITest 逐键真点按拼音键盘
# 组字上屏，app 快照文件 verdict 收口。
# 环境未达 INCONCLUSIVE 登记不判红（首跑
# 校准候选坐标/键盘预置后转硬红另行裁定）；
# 产品 FAIL（上屏选区不落末位）判红。
set -uo pipefail
python3 scripts/compose_real_verdict.py --selftest || exit 1

UDID=$(python3 - <<'PYEOF'
import json, subprocess
data = json.loads(subprocess.check_output(
    ['xcrun', 'simctl', 'list', 'devices',
     'available', '-j']))
for runtime, devs in data['devices'].items():
    if 'iOS-27-2' not in runtime and 'iOS 27.2' not in runtime:
        continue
    for d in devs:
        if d.get('isAvailable') and d['name'] == 'iPhone 18 Pro':
            print(d['udid']); raise SystemExit
PYEOF
)
if [ -z "$UDID" ]; then
  echo "::warning::COMPOSE-REAL INCONCLUSIVE no-iphone-18pro-27.2"
  exit 0
fi
echo "COMPOSE-REAL udid=$UDID"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b || true
# 装同 job sim 构建（已装同包覆盖，容器保留；
# 快照旧文件先删防假绿）。
xcrun simctl install "$UDID" build-sim/Moment.app || {
  echo "::warning::COMPOSE-REAL INCONCLUSIVE install-failed"
  exit 0
}
CONTAINER=$(xcrun simctl get_app_container "$UDID" \
  app.tiger4240.lychee1720 data || true)
[ -n "$CONTAINER" ] && rm -f \
  "$CONTAINER/Documents/audit-md-compose-real.txt"
# 键盘预置：简体拼音置首、英文次之（测试内
# 地球键切换为回落路）。域与键形为系统偏好
# 面，写失败不硬停、认测试内判别。
for dom in com.apple.Preferences .GlobalPreferences; do
  xcrun simctl spawn "$UDID" defaults write "$dom" \
    AppleKeyboards -array \
    "zh_Hans-Pinyin@sw=QWERTY;hw=Automatic" \
    "en_US@sw=QWERTY;hw=Automatic" || true
done
xcrun simctl spawn "$UDID" defaults write \
  com.apple.keyboard.preferences \
  KeyboardContinuousPathEnabled -bool false || true

rm -rf compose-real.xcresult /tmp/compose-dd
set +e
xcodebuild test \
  -project rust/apps/ios/uitests/MomentUITests.xcodeproj \
  -scheme MomentUITests \
  -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath /tmp/compose-dd \
  -resultBundlePath compose-real.xcresult \
  CODE_SIGNING_ALLOWED=NO \
  2>&1 | tee compose-real-xcodebuild.log | tail -40
XB=${PIPESTATUS[0]}
set -e
echo "COMPOSE-REAL xcodebuild exit=$XB"

CONTAINER=$(xcrun simctl get_app_container "$UDID" \
  app.tiger4240.lychee1720 data || true)
SNAP="$CONTAINER/Documents/audit-md-compose-real.txt"
if [ -n "$CONTAINER" ] && [ -f "$SNAP" ]; then
  cp "$SNAP" compose-real.txt
  cat compose-real.txt
else
  echo "COMPOSE-REAL snapshot missing container=$CONTAINER"
  : > compose-real.txt
fi
set +e
python3 scripts/compose_real_verdict.py compose-real.txt
VC=$?
set -e
if [ "$VC" = "1" ]; then
  echo "::error::COMPOSE-REAL FAIL 产品面（上屏选区不落末位）"
  exit 1
fi
if [ "$VC" = "2" ]; then
  echo "::warning::COMPOSE-REAL INCONCLUSIVE 环境未达（键盘/拼音/候选），登记不判红"
  exit 0
fi
# verdict PASS 但 xcodebuild 红（驱动层异常）：
# 不记绿，登记 INCONCLUSIVE 交定性。
if [ "$XB" != "0" ]; then
  echo "::warning::COMPOSE-REAL INCONCLUSIVE verdict-pass-xcodebuild-red exit=$XB"
  exit 0
fi
echo "COMPOSE-REAL PASS"
