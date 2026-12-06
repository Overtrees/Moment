/* __isPlatformVersionAtLeast 桩：该符号由真机 Swift 运行时
 * 提供，Linux 工具链无实现，链接期补等价桩（ios-dev-linux
 * 技能 link.md ②）。部署目标 17.0：major<=17 返回 1（与 build-app2 -target arm64-apple-ios17.0 对齐）。 */
int __isPlatformVersionAtLeast(int platform, int major, int minor, int patch) {
  (void)platform; (void)minor; (void)patch;
  return major <= 17 ? 1 : 0;
}
