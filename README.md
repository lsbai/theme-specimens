# 主题标本 · Theme Specimens

离线 Material 3 主题展示器与可复用的 AI 风格提示词。

已核实 7 个原包种子色、9 种动态配色算法；整理为浅色、深色、OLED 纯黑共 **189 套组合，每套 46 个语义颜色 token**。中文主题名为本次整理命名，完整色值由 Flutter 3.50.0 Material 3 重新生成，不承诺与原包每个像素完全一致。

## 下载与使用

- [ARM64 测试 APK](交付/主题标本-arm64.apk)（17.5 MB，Android 7.0+，通常选这个）。
- [32 位 ARM 测试 APK](交付/主题标本-armv7.apk)（旧设备兼容）。
- [主题表与 AI 提示词](主题资料/主题表与提示词.md)。
- [离线主题总览 HTML](主题资料/主题总览.html)：下载后本地打开，可筛选主题、对照配色、复制提示词和 JSON。
- [完整 JSON](主题资料/主题配色.json)、[CSV](主题资料/主题配色.csv)、[按颜色整理的全部提示词](主题资料/完整提示词)。
- [Flutter 完整源码](theme-lab)。

APK 只保留“主题 / 控件 / 提示词”三个页面：预设/自定义种子色、9 种算法、浅深色、纯黑、字号缩放、本机记忆、控件状态预览、提示词和 JSON 复制。没有原程序的代理、VPN、账号、订阅、支付、测速、日志或后台业务。无联网、相机、VPN 或运行时敏感权限；AndroidX 自动生成一项应用内部签名级接收器权限。

独立包名 `local.themelab.theme_lab`。ARM64 安装包比原始安装包减小约 **79%**。原始 `base.apk`、反编译二进制、构建缓存、签名私钥及本机配置均未收录。

## 配色索引

| 中文整理名 | 种子色 | 气质 |
|---|---|---|
| 可可棕 | `#795548` | 温暖、自然、沉静 |
| 晴空蓝 | `#03A9F4` | 清爽、明快、轻盈 |
| 明黄 | `#FFFF00` | 阳光、活泼、醒目 |
| 雾蓝灰 | `#BBC9CC` | 克制、低饱和、安静 |
| 嫩叶绿 | `#ABD397` | 清新、自然、柔和 |
| 藕粉 | `#D8C0C3` | 温柔、灰调、舒缓 |
| 鸢尾紫 | `#665390` | 含蓄、雅致、微冷 |

算法：`content`、`tonalSpot`、`fidelity`、`vibrant`、`expressive`、`neutral`、`monochrome`、`rainbow`、`fruitSalad`。部分灰阶组合会重合；189 指参数组合数量，不代表完全不同的 189 种视觉风格。系统强调色与自定义 HEX 是额外的开放组合。

## 构建

使用 Flutter 3.50.0 / Dart 3.14.0 与 Android SDK 36：

```bash
cd theme-lab
flutter pub get
flutter analyze
flutter test --reporter expanded
flutter build apk --release --target-platform android-arm,android-arm64 --split-per-abi
```

没有本地签名文件时使用 Flutter 开发签名；如需自己的稳定签名，按 [源码说明](theme-lab/README.md) 生成证书。交付 APK 已签名；上传内容不含签名私钥。

重建色表：在 `theme-lab/` 内运行 `flutter test` 生成完整 token 和提示词，然后在仓库根目录运行 `python3 tools/build_catalog.py` 生成 HTML/CSV/主题表。提取验证脚本支持手动传入用户自己的原 APK 路径，仓库不包含原 APK。

## 验证与范围

- Flutter 静态分析无问题；3 项色表/界面测试通过，覆盖主题切换、自定义 HEX 校验、剪贴板导出，以及 320dp 小屏下 1.4 倍字号布局。
- 189 个唯一主题 ID、每套 46 个 token 校验通过。1134 组主要前景/背景配对的最低对比度约 4.536。
- APK 签名与 16KB zip 对齐校验通过；权限清单已核对。[验证记录](验证报告)。
- 当前没有连接 Android 手机，未做真机安装验证。HTML 通过脚本语法和数据一致性检查；自动浏览器不允许打开本地文件，未做浏览器实测。
- 原包可能有服务端下发的额外主题；本次只核实和重建安装包内可确认的主题机制，没有访问原应用账号或服务端。

## 界面预览

![藕粉浅色控件预览](主题资料/预览/03-浅色-控件.png)

## 来源与许可

主题常量和视觉映射参照 [FlClash](https://github.com/missuo/FlClash) 并与用户提供 APK 交叉核对。项目按 GPL-3.0 分发；JetBrains Mono 按 OFL-1.1 分发；Flutter 等依赖许可见 [第三方说明](theme-lab/THIRD_PARTY_NOTICES.md)。
