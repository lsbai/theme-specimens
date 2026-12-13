from pathlib import Path
import json,csv,html,hashlib
root=Path(__file__).resolve().parents[1]
out=root/'主题资料'
catalog=json.loads((out/'主题配色.json').read_text())
themes=catalog['themes'];primary=[r for r in themes if r['scheme']=='content' and r['mode']=='light']
with (out/'主题配色.csv').open('w',encoding='utf-8-sig',newline='') as f:
 cols=['id','name','seed','scheme','mode',*themes[0]['tokens']]
 w=csv.DictWriter(f,fieldnames=cols);w.writeheader()
 for r in themes:w.writerow({k:v for k,v in {**r,**r['tokens']}.items() if k in cols})
lines=['# 主题表与 AI 提示词','','来源：`base.apk`，青云梯-极速版 7.5.1。种子色、配色算法名和字体清单从安装包核实；中文主题名和气质描述是本次整理命名。完整语义色值使用 Flutter 3.50.0 / Material 3 重建，不是从原应用运行时逐项导出，不保证与原包每个像素完全一致。','','## 怎么使用','','1. 双击打开同目录的 `主题总览.html`，切换种子色、算法及外观，观察控件和色表。','2. 点击“复制当前提示词”，把完整提示词交给 AI，再补充你的软件功能需求。','3. 需要全部 token 时使用 `主题配色.json` 或 `主题配色.csv`；`完整提示词/` 中按颜色保存了全部组合。','4. 安卓上安装 `交付/主题标本-arm64.apk`，在“主题”中调色，“控件”中看效果，“提示词”中复制。','','## 七个已核实的原包预设','','| 中文整理名 | 种子色 | 气质与建议用途 | 浅色 primary / surface | 深色 primary / surface |','|---|---|---|---|---|']
for r in primary:
 d=next(x for x in themes if x['name']==r['name'] and x['scheme']=='content' and x['mode']=='dark')
 lines.append(f"| {r['name']} | `{r['seed']}` | {r['mood']} | `{r['tokens']['primary']}` / `{r['tokens']['surface']}` | `{d['tokens']['primary']}` / `{d['tokens']['surface']}` |")
lines+=['','以上 primary/surface 是 `content + contrastLevel=0` 的生成值。种子色并不等于最终按钮的 primary；尤其灰调、黄色、表现力及灰阶算法，不能用种子色替代全部语义颜色。','','## 九种配色风格','','| 参数值 | 中文整理名 | 视觉特征 |','|---|---|---|']
for r in themes[::3][:9]:lines.append(f"| `{r['scheme']}` | {r['schemeName']} | {r['schemeDescription']} |")
lines+=['','每个种子色有 9 × 3 = 27 种组合，总计 189 种。单色灰阶会消除种子色的彩度，不同种子色下部分结果相同，所以这不是 189 种完全不同的视觉风格。系统强调色随壁纸与设备变化、自定义 HEX 是额外的开放组合，不列入固定表。','','## 公共视觉提示词（与任一主题的 token 一起使用）','','```text','请为我的软件实现 Material 3 风格。使用所选主题的完整语义色值，所有颜色按 token 引用。','整体气质：简洁、克制、轻盈、略带主题色调；平面卡片，弱描边，清晰的表面层级。','页面横向留白 16dp，分组垂直留白 16–24dp，间距采用 4/8/16/24/32dp。','卡片使用 14dp 超椭圆圆角，主按钮胶囊形，输入框轻填色；触摸区域至少 48dp。','字体使用系统无衬线；数字、色值用 JetBrains Mono。标题 22sp，分组 14sp，正文 14–16sp，说明 12sp；字重 400/500 为主。','普通卡片：surfaceContainerLow 填色，surfaceContainerHighest 描边。','选中卡片：secondaryContainer 填色，primary 描边，onSecondaryContainer 文字。','填充卡片：surfaceContainerHigh；选中填充卡片：secondaryContainer 的 80% 不透明度。','按钮使用 primary / onPrimary；输入框使用 surfaceContainerHigh，聚焦边框使用 primary。','正文 onSurface，辅助说明 onSurfaceVariant，分隔线 outlineVariant，错误 error / onError 或 errorContainer / onErrorContainer。','保留悬停、按下、聚焦、选中、禁用、错误状态。状态层以 8%/12% 为起点，轻量动效 100–300ms。','深色使用主题生成的深灰底；纯黑模式只将 surface 置黑，surfaceContainer 的 HSL 明度降低 0.05，其他色值保持生成结果。','禁止只改主色而忽略容器和文字配对；不要任意加入霓虹、渐变、大面积毛玻璃或厚重阴影。','```','','14dp 卡片、选中色与普通卡片映射、纯黑算法、16dp 间距及 100/200/300ms 动效与匹配的上游主题源码一致。标题字号、输入框配置、状态层建议及展示页布局是本次整理的可复用规范，未证明都是 APK 的原始值。','','## 一份可直接粘贴的示例：藕粉 / 内容 / 浅色','','```text',next(r['prompt'] for r in themes if r['id']=='rose-content-light'),'```','','## 提取依据与限制','','- 原包 SHA-256：`'+hashlib.sha256((root/'base.apk').read_bytes()).hexdigest()+'`。','- 7 个 ARGB 常量在 ARM64 `libapp.so` 的 Dart signed-varint 中逐项匹配，文件偏移见 `analysis/theme-lab/提取证据.json`。','- APK 内存在 9 个 DynamicSchemeVariant 名称、themeMode、pureBlack、primaryColors 等字段，并包含 JetBrains Mono、Twemoji、MaterialIcons 字体资源。正文中文没有独立捆绑字体，展示版使用系统字体。','- 色值与算法交叉核对 [上游常量](https://github.com/missuo/FlClash/blob/main/lib/common/constant.dart)、[生成逻辑](https://github.com/missuo/FlClash/blob/main/lib/providers/state.dart)、[卡片映射](https://github.com/missuo/FlClash/blob/main/lib/widgets/card.dart)、[纯黑逻辑](https://github.com/missuo/FlClash/blob/main/lib/common/color.dart)。源码与原包常量一致；不代表上游当前分支与商业定制 APK 完全等同。','- 原包含远程 client_theme 配置字段；没有访问账号或服务端，服务端下发的额外主题不在本次提取范围。','- 展示版是独立重建的纯主题应用，保留视觉主题功能；原程序的网络、VPN、账号、订阅、支付、日志、测速、扫码和后台服务都未纳入。原始 base.apk 保留。','- 当前没有连接 Android 手机；已完成的构建/测试结果见交付说明。','','## 最小 Flutter 实现','','```dart','final colors = ColorScheme.fromSeed(','  seedColor: const Color(0xFFD8C0C3),','  brightness: Brightness.light,','  dynamicSchemeVariant: DynamicSchemeVariant.content,','  contrastLevel: 0,',');','final theme = ThemeData(useMaterial3: true, colorScheme: colors);','```','','Web / Qt / Compose 等技术栈无需复刻生成算法，直接使用 JSON 中对应主题的完整 token，能保持这份资料内部一致。']
(out/'主题表与提示词.md').write_text('\n'.join(lines)+'\n')
# The viewer is a self-contained local document: no libraries, analytics or network.
data=json.dumps(catalog,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')
template=Path(__file__).with_name('catalog.template.html').read_text()
(out/'主题总览.html').write_text(template.replace('__CATALOG_JSON__',data))
print(f'Wrote {len(themes)} theme records, Markdown, CSV and offline viewer')
