# iOS 包体全套瘦身（2026-12-15，用户裁定全套含资产/mathjax）

> 状态：证据（2026-12-15）
> 结论状态：现行

基线 1.3.2/182：IPA 15,175,022 B，解压 38.4MB，真机 App 大小 44.1MB。
主二进制 30.68MB（符号表 13.19MB、Swift -Onone 代码段 14.12MB）、
Assets.car 5.66MB、mathjax-svg.js 1.82MB。

## 落地四项（逐项实测）

| 项 | 机制 | 实测收益 |
|---|---|---|
| strip | 链接后 check-macho/FFI parity 对未剥产物跑，未剥副本+nm 符号表留 build/ 作 dSYM 侧档（无 -g 无 DWARF），llvm-objcopy --strip-all 入包，entitle 剥后重签 | Onone 旧件 30.68→17.54MB（−13.14，审计预估 −13.2） |
| -Osize | 生产 COMMON 与模拟器链同档（audit 验生产优化档）；const 抽取遍模拟器侧保持 -Onone | 与 dead_strip 合计：未剥 30.68→18.26MB |
| -dead_strip | 主+widget 双链，-Wl,-u,___isPlatformVersionAtLeast 保 stub 符号（widget 无引用曾被摘致 check-macho 红）；链接后核 App Intents 六类型名存活（零代码引用类型靠元数据按名发现，摘掉静默失效） | Onone 旧件剥后 17.54→15.72MB（净 −1.82，预估 −1~3）；ObjC 类符号 169→169，parity/check 全过 |
| mathjax deflate | 仓内明文真源不动，构建期 raw DEFLATE 入包 mathjax-svg.js.deflate，运行时 NSData.decompressed(.zlib) 解压，失败 Diag reason=inflate 与 asset 缺失分开 | 1,819,747→615,354 B（−1.20MB 安装体积；IPA zip 本已 deflate，下载体积此项 ≈0） |

组合实测（本机交叉编译全量）：主二进制入包 9,328,337 B，
.app 解压 15.87MB（目标 13~16 达成，含未动的 Assets.car 5.66MB），
IPA 10,734,662 B（15.18→10.73MB）。FFI parity 100 项、entitle
validate、appintents 元数据、widget check 全过。

编译时长：全量 build-app2 本轮 21m10s（-Osize + 并行线抢 CPU，
load 峰值 6.6；基线 -Onone 约 11 分钟同机无争抢口径）。模拟器链
-Osize 单模块 WMO 编译时长待 Actions 首轮实测（job 上限 45min）。

## Assets.car：无损压缩不存在（已由合并形态落码，见 fix_ios_assets_car_slim_20261215.md 落码账）

accord 选项逐一实测（同源三外观图标+colorset）：
- 现行口径 5,663,560 B；--compress-pngs 逐字节同值（渲染图
  compression=4 非 PNG 面，开关无效）；standalone all/none 同值；
  --xcode-version 26 同值。
- 构成：三外观预渲染图 iPhone/iPad 双 idiom 各一份重复
  （Any 1.27MB×2、Dark 0.88MB×2、Tintable 同族），源图层仅 0.20MB。
- 唯一大收益项 --xcode-version 26 --enable-icon-stack-fallback-generation NO
  → 218,648 B（−5.44MB）：只留图层栈、删预渲染 fallback。
  非视觉等价：iOS 26 以下无预渲染图标面（MinimumOSVersion 17，
  旧系统图标形态未验），CoreUI 版本 1010→975、keyformat 丢
  Dimension2，iOS 27 玻璃渲染是否同形未实证。按「无损/视觉
  等价才落」红线未落码，等用户裁定是否接受旧系统图标降级。
- iphone-only target-device → 2,941,208 B（−2.72MB）：iPad idiom
  图标面缺失、iPad/Duo 展开图标回落形态未验，同样未落。

## 锁与验证

- 新增 SLIM-1..7（verify_ios 11 段）：-Osize 双链/dead_strip
  双链/strip+侧档/check 与 parity 剥前序/mathjax deflate/
  负对照明文入包零残留。MJ189-5 改判 deflate 往返 sha 恒等。
- verify_ios 整档：1245 ✓、唯一红为 SLIM-1 锁面误伤注释内
  -Onone 字样，已改锁 COMMON 行口径后复跑（结果见交付账）。
- 未验：Actions audit 严格 27.2 全景（-Osize 行为/时序量测漂移、
  公式 deflate 解压真渲染、App Intents 真调）、真机终判
  （App 大小新值、图标三外观、公式、Siri/快捷指令）。
