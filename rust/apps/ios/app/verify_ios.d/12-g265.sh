# verify_ios 分段 12：组 [265]（B5 包内核对机器门）。
echo "[265] 包内核对机器门（B5，2026-12-17 用户批准纳入：R56 三项对账机器化——Info.plist 版本/build 与版本源一致、FFI parity 产物面复核、所称机制标记串在包/退役串零命中；标记串以现行 release 报告「包内核对账」登记为准（登记册 docs/REGISTRY_CHECKLIST.md #11），本组归 ARTIFACT 类只在组版全量 verify 跑。负对照：改报告标记串/改版本源串/退役串回潮任一即红）"
# 版本源（与 [1] 同取材面：$SH 合读面 CFBundle 两串）。
v265_src=$(grep -o 'CFBundleShortVersionString</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
b265_src=$(grep -o 'CFBundleVersion</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
# 产物定位：优先 build/Moment.app（[8] APPB 同面）；缺失时
# 自 $IPA 抽 Info.plist + 可执行（交付包复核路）。
APPB265="build/Moment.app"
PLIST265="$APPB265/Info.plist"
BIN265="$APPB265/Moment"
TMP265=""
if [ ! -f "$PLIST265" ] || [ ! -f "$BIN265" ]; then
  if [ -f "$IPA" ]; then
    TMP265=$(mktemp -d /tmp/moment_g265.XXXXXX)
    unzip -q -o "$IPA" 'Payload/Moment.app/Info.plist' \
      'Payload/Moment.app/Moment' -d "$TMP265" 2>/dev/null
    PLIST265="$TMP265/Payload/Moment.app/Info.plist"
    BIN265="$TMP265/Payload/Moment.app/Moment"
  fi
fi
if [ -f "$PLIST265" ] && [ -f "$BIN265" ]; then
  ok "包内核对产物在位（$PLIST265）"
else
  bad "包内核对产物缺失（build/Moment.app 与 $IPA 均无 Info.plist/可执行，先重新构建）"
fi
# 腿一：Info.plist 版本/build/bundle id 与版本源逐值一致
# （plistlib 双形态解析：XML 与二进制 plist 同判）。
plist265=$(python3 - "$PLIST265" "$v265_src" "$b265_src" <<'PYEOF'
import plistlib, sys
path, v_src, b_src = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    p = plistlib.load(open(path, "rb"))
except Exception as e:
    print(f"Info.plist 解析失败：{e}")
    sys.exit(0)
bad = []
if p.get("CFBundleShortVersionString") != v_src:
    bad.append(f"版本 包内={p.get('CFBundleShortVersionString')} 源={v_src}")
if p.get("CFBundleVersion") != b_src:
    bad.append(f"build 包内={p.get('CFBundleVersion')} 源={b_src}")
if p.get("CFBundleIdentifier") != "app.tiger4240.lychee1720":
    bad.append(f"bundle id 包内={p.get('CFBundleIdentifier')}")
print("；".join(bad))
PYEOF
)
if [ -z "$plist265" ]; then
  ok "Info.plist 与版本源一致（$v265_src/$b265_src/app.tiger4240.lychee1720）"
else
  bad "Info.plist 与版本源不一致：$plist265（包与所称版本脱节，禁止交付）"
fi
# 腿二：FFI parity 产物面复核。parity 认未剥产物符号面
# （剥后符号面不存在、必红，build-app2 剥前已同跑一遍）；
# verify 时点以 build/Moment.unstripped 侧档为靶复核，
# 防构建后换包/换库与报告脱节。侧档缺失即红（先重构建）。
if [ -f build/Moment.unstripped ]; then
  if python3 ../../../../scripts/check_ffi_checksum_parity.py \
       ../bindings/moment_ffi.swift build/Moment.unstripped \
       > /tmp/moment_g265_parity.txt 2>&1; then
    ok "FFI parity 产物面复核通过（bindings 期望 == 未剥产物 checksum 面）"
  else
    bad "FFI parity 产物面复核失败：$(head -3 /tmp/moment_g265_parity.txt | tr '\n' ' ')"
  fi
else
  bad "FFI parity 靶缺失：build/Moment.unstripped 侧档不在（剥后产物无符号面不可判，先重新构建）"
fi
# 腿三：所称机制标记串在包 + 退役串零命中。登记面 =
# 现行 release 报告「包内核对账」节两清单（在包标记串 /
# 零命中标记串，逐行 - `串`）；节缺失或在包清单为空即红
# （登记缺失不静默放行）。判据 = 产物二进制字节面定串
# 命中（消费方口径：剥后字符串面仍在，188 包实证）。
# 报告按版本合并（线 BD）：登记面在 v<主.次>.md 对应版
# 「## <版本> 出包账」节内「包内核对账」小节。
# 登记键控 build（线 CS-② 根治）：同 marketing 版本跨
# 多个 build 时（1.4.7=198–203 机制连替），只认版本会让
# 首包清单冒充后续包登记——新机制未登记、退役串未更新
# 均不红。节首行须声明 build 且与版本源 CFBundleVersion
# 逐值一致，缺失/不一致即红（登记过期不静默放行）；
# bump build 同批更新节首行与两清单（登记册 #11）。
v265_file="v$(printf '%s' "$v265_src" | cut -d. -f1,2).md"
mark265=$(python3 - "$BIN265" \
  "../../../../docs/reports/$v265_file" "$v265_src" "$b265_src" <<'PYEOF'
import re, sys
bin_path, rep_path, ver, b_src = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
try:
    rep = open(rep_path, encoding="utf-8").read()
except OSError:
    print(f"release 报告缺失：{rep_path}")
    sys.exit(0)
m = re.search(r"^## " + re.escape(ver) + r" 出包账.*?(?=^## |\Z)", rep, re.M | re.S)
if not m:
    print(f"release 报告缺「## {ver} 出包账」登记节（B5 登记面）")
    sys.exit(0)
sec_all = m.group(0)
m = re.search(r"包内核对账.*?(?=^### |\Z)", sec_all, re.M | re.S)
if not m:
    print("出包账节缺「包内核对账」登记小节（B5 登记面）")
    sys.exit(0)
sec = m.group(0)
mb = re.search(r"包内核对账（B5 登记面，build (\d+)）", sec)
if not mb:
    print("包内核对账节首行缺 build 声明（登记键控 build，线 CS-②）")
    sys.exit(0)
if mb.group(1) != b_src:
    print(f"包内核对账登记过期：节声明 build {mb.group(1)} ≠ 版本源 build {b_src}（bump 同批更新登记节与两清单）")
    sys.exit(0)
def entries(label):
    mm = re.search(label + r".*?(?=\n(?:在包标记串|零命中标记串)|\Z)",
                   sec, re.S)
    if not mm:
        return None
    return re.findall(r"^- `([^`]+)`", mm.group(0), re.M)
in_list = entries("在包标记串")
zero_list = entries("零命中标记串")
if in_list is None or zero_list is None:
    print("包内核对账节缺在包/零命中清单标题行")
    sys.exit(0)
if not in_list:
    print("在包标记串清单为空（所称机制无登记，禁止交付）")
    sys.exit(0)
data = open(bin_path, "rb").read()
bad = []
for s in in_list:
    if s.encode() not in data:
        bad.append(f"在包标记串未命中「{s}」")
for s in zero_list:
    if s.encode() in data:
        bad.append(f"退役标记串回潮「{s}」")
print("；".join(bad))
PYEOF
)
if [ -z "$mark265" ]; then
  ok "所称机制标记串在包、退役串零命中（$v265_file $v265_src/$b265_src 出包账登记清单全过，登记键控 build）"
else
  bad "包内标记串核对失败：$mark265"
fi
[ -n "$TMP265" ] && rm -rf "$TMP265"
