# 主题标本

基于 base.apk 中核实的 7 个种子色和 9 种 Material 3 动态配色算法，重建的离线主题展示器。独立包名 `local.themelab.theme_lab`，只包含主题设置、示例控件、语义色表与提示词/JSON 复制。

- 7 个预设种子色、自定义 HEX、Android 12+ 系统强调色（旧系统回退藕粉）。
- 浅色 / 深色 / 跟随系统；OLED 纯黑；0.8–1.4 倍文字缩放。
- 9 种 DynamicSchemeVariant；普通/选中/禁用/错误控件示例。
- 当前设置与自定义色保存到本机 SharedPreferences。
- 不申请联网、相机、VPN 或运行时敏感权限，无账号、后台服务或原程序业务依赖。AndroidX 自动生成一项仅供应用内部使用的签名级接收器权限。

主题中文名称、气质描述、展示布局是本次整理；色值由当前 SDK 重新生成，不承诺与原商业 APK 像素级一致。原包中需要远端下发的额外主题没有访问和导出。

## 构建

本工作区已经有 `.toolchains`，直接运行：

```bash
./tool/run.sh pub get --offline
./tool/run.sh analyze
./tool/run.sh test --reporter expanded
./tool/run.sh build apk --release --target-platform android-arm,android-arm64 --split-per-abi
```

Flutter 3.50.0 / Dart 3.14.0；Android compileSdk/targetSdk 36；依赖版本见 pubspec.lock。界面测试需要本机回环端口；截图中文使用主机 Noto Sans CJK 字体，APK 正文使用手机系统字体。

发布构建优先使用 `signing/theme-lab.jks` 本地专用证书，密码为 `themes-local-only`，仅用于此离线展示器。签名私钥不上传到 GitHub；无此文件时自动使用 Flutter 开发签名。需要使用同样的本地签名配置时可运行以下命令生成你自己的证书（它与已交付 APK 的证书不同）：

```bash
mkdir -p signing
keytool -genkeypair -keystore signing/theme-lab.jks -alias theme-lab -keyalg RSA -keysize 2048 -validity 10000 -storepass themes-local-only -keypass themes-local-only -dname 'CN=Theme Specimens, O=Local Theme Lab'
```

项目按 GPL-3.0 分发，完整许可证见 LICENSE。主题数据与样式参照 FlClash（missuo/FlClash）的公开实现，配色由 Flutter 官方 material_ui 生成；JetBrains Mono 字体来自用户提供 APK，按 OFL-1.1 分发，许可证随字体及 APK 资源附带。
