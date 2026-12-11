/* __isPlatformVersionAtLeast 真实现（fix_ios_glass_realdevice
 * 真根因，2026-12-11）：该符号是 compiler-rt 可用性判定
 * 入口，Xcode 构建由 libclang_rt 静态链入；Linux 交叉链
 * 无此库，旧桩以部署目标阈值冒充判定（major<=17 恒真、
 * 其余恒假），致真机 iOS 27.2.1 上一切 #available(iOS 26)
 * 恒假——系统玻璃永不显形、Foundation Models 恒报 os<26
 * （真机日志 GLASS branch=composite / ai=os<26 实证）。
 * 整替为 compiler-rt os_version_check.c 同语义：转调
 * libSystem 的 _availability_version_check（iOS 13+，
 * 部署目标 17 恒在位，weak_import 只作链接面声明）。
 * platform 为 dyld 平台 id（iOS=2），版本打包
 * (major&0xffff)<<16|(minor&0xff)<<8|(patch&0xff)。 */
#include <stdint.h>
#include <stdbool.h>

typedef struct {
  uint32_t platform;
  uint32_t version;
} dyld_build_version_t;

extern __attribute__((weak_import)) bool
_availability_version_check(uint32_t count,
                            dyld_build_version_t versions[]);

int __isPlatformVersionAtLeast(int platform, int major,
                               int minor, int patch) {
  if (!_availability_version_check) {
    /* iOS 13 以下不可达（部署目标 17）；保守按
     * 13 以下口径：仅 major<13 的判定为真。 */
    return major < 13 ? 1 : 0;
  }
  dyld_build_version_t v = {
      (uint32_t)platform,
      (((uint32_t)major & 0xffff) << 16) |
          (((uint32_t)minor & 0xff) << 8) |
          ((uint32_t)patch & 0xff)};
  return _availability_version_check(1, &v) ? 1 : 0;
}
