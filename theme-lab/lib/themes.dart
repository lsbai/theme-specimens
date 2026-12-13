import 'package:material_ui/material_ui.dart';

String hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class SeedTheme {
  final String id, name, mood;
  final int value;
  const SeedTheme(this.id, this.name, this.value, this.mood);
  Color get color => Color(value);
}

// Seed values verified in the APK's signed variable-length Dart snapshot.
// Chinese names are descriptive names assigned for this catalog.
const seeds = [
  SeedTheme('cocoa', '可可棕', 0xFF795548, '温暖、沉静、自然，适合阅读与记录'),
  SeedTheme('sky', '晴空蓝', 0xFF03A9F4, '清爽、明快、轻盈，适合效率工具'),
  SeedTheme('lemon', '明黄', 0xFFFFFF00, '活泼、醒目、阳光，适合强调操作'),
  SeedTheme('mist', '雾蓝灰', 0xFFBBC9CC, '克制、低饱和、安静，适合长时间使用'),
  SeedTheme('leaf', '嫩叶绿', 0xFFABD397, '柔和、清新、自然，适合健康与生活'),
  SeedTheme('rose', '藕粉', 0xFFD8C0C3, '温柔、灰调、舒缓，适合日记与清单'),
  SeedTheme('iris', '鸢尾紫', 0xFF665390, '含蓄、雅致、微冷，适合创作工具'),
];

class SchemeStyle {
  final DynamicSchemeVariant variant;
  final String name, description;
  const SchemeStyle(this.variant, this.name, this.description);
}

const styles = [
  SchemeStyle(DynamicSchemeVariant.content, '内容', '保留种子色性格，协调地生成容器和辅助色。'),
  SchemeStyle(
    DynamicSchemeVariant.tonalSpot,
    '柔和色调',
    '低彩度的柔和层次，经典 Material You 观感。',
  ),
  SchemeStyle(DynamicSchemeVariant.fidelity, '忠实', '主色容器尽量贴近种子色，保留原色表达。'),
  SchemeStyle(DynamicSchemeVariant.vibrant, '鲜明', '提高主色彩度，让重点操作更鲜明。'),
  SchemeStyle(DynamicSchemeVariant.expressive, '表现力', '更大胆的色相偏移，强调个性与多色关系。'),
  SchemeStyle(DynamicSchemeVariant.neutral, '中性', '很低的彩度，用灰阶和轻微色调建立层次。'),
  SchemeStyle(DynamicSchemeVariant.monochrome, '单色灰阶', '去除彩度，依靠明度区分层级。'),
  SchemeStyle(DynamicSchemeVariant.rainbow, '彩虹', '彩色强调与近中性表面相结合。'),
  SchemeStyle(DynamicSchemeVariant.fruitSalad, '水果沙拉', '主辅色相偏移，形成轻快的多彩组合。'),
];

ColorScheme makeScheme(
  int seed,
  DynamicSchemeVariant variant,
  Brightness brightness, {
  bool black = false,
}) {
  var s = ColorScheme.fromSeed(
    seedColor: Color(seed),
    brightness: brightness,
    dynamicSchemeVariant: variant,
    contrastLevel: 0,
  );
  if (black && brightness == Brightness.dark) {
    final hsl = HSLColor.fromColor(s.surfaceContainer);
    s = s.copyWith(
      surface: Colors.black,
      surfaceContainer: hsl
          .withLightness((hsl.lightness - .05).clamp(0, 1))
          .toColor(),
    );
  }
  return s;
}

ThemeData makeTheme(
  int seed,
  DynamicSchemeVariant variant,
  Brightness brightness, {
  bool black = false,
}) {
  final s = makeScheme(seed, variant, brightness, black: black);
  return ThemeData(
    useMaterial3: true,
    colorScheme: s,
    scaffoldBackgroundColor: s.surface,
    cardTheme: CardThemeData(
      elevation: 0,
      color: s.surfaceContainerLow,
      margin: EdgeInsets.zero,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: s.surfaceContainerHighest),
      ),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: s.surface,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: s.surfaceContainerHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: s.surfaceContainerLow,
      indicatorColor: s.secondaryContainer,
    ),
  );
}

Map<String, Color> tokens(ColorScheme s) => {
  'primary': s.primary,
  'onPrimary': s.onPrimary,
  'primaryContainer': s.primaryContainer,
  'onPrimaryContainer': s.onPrimaryContainer,
  'secondary': s.secondary,
  'onSecondary': s.onSecondary,
  'secondaryContainer': s.secondaryContainer,
  'onSecondaryContainer': s.onSecondaryContainer,
  'tertiary': s.tertiary,
  'onTertiary': s.onTertiary,
  'tertiaryContainer': s.tertiaryContainer,
  'onTertiaryContainer': s.onTertiaryContainer,
  'surface': s.surface,
  'onSurface': s.onSurface,
  'surfaceDim': s.surfaceDim,
  'surfaceBright': s.surfaceBright,
  'surfaceContainerLowest': s.surfaceContainerLowest,
  'surfaceContainerLow': s.surfaceContainerLow,
  'surfaceContainer': s.surfaceContainer,
  'surfaceContainerHigh': s.surfaceContainerHigh,
  'surfaceContainerHighest': s.surfaceContainerHighest,
  'onSurfaceVariant': s.onSurfaceVariant,
  'outline': s.outline,
  'outlineVariant': s.outlineVariant,
  'error': s.error,
  'onError': s.onError,
  'errorContainer': s.errorContainer,
  'onErrorContainer': s.onErrorContainer,
  'inverseSurface': s.inverseSurface,
  'onInverseSurface': s.onInverseSurface,
  'inversePrimary': s.inversePrimary,
  'surfaceTint': s.surfaceTint,
  'shadow': s.shadow,
  'scrim': s.scrim,
  'primaryFixed': s.primaryFixed,
  'primaryFixedDim': s.primaryFixedDim,
  'onPrimaryFixed': s.onPrimaryFixed,
  'onPrimaryFixedVariant': s.onPrimaryFixedVariant,
  'secondaryFixed': s.secondaryFixed,
  'secondaryFixedDim': s.secondaryFixedDim,
  'onSecondaryFixed': s.onSecondaryFixed,
  'onSecondaryFixedVariant': s.onSecondaryFixedVariant,
  'tertiaryFixed': s.tertiaryFixed,
  'tertiaryFixedDim': s.tertiaryFixedDim,
  'onTertiaryFixed': s.onTertiaryFixed,
  'onTertiaryFixedVariant': s.onTertiaryFixedVariant,
};

String promptFor({
  required int seed,
  required String name,
  required SchemeStyle style,
  required Brightness brightness,
  bool black = false,
  double scale = 1,
}) {
  final s = makeScheme(seed, style.variant, brightness, black: black);
  final rows = tokens(s).entries
      .map((e) => '${e.key}: ${hex(e.value)}')
      .join('\n');
  return '''请为我的软件实现以下视觉主题，业务需求另外提供。
主题：$name / ${style.name}（${style.variant.name}） / ${brightness == Brightness.dark ? '深色' : '浅色'}${black && brightness == Brightness.dark ? ' / OLED 纯黑' : ''}。
种子色：${hex(Color(seed))}；Material 3；contrastLevel=0。
风格：${style.description} 使用带轻微主题色调的表面、清晰的明度层级、克制的描边和平面卡片。
布局：页面边距 16dp，间距按 4/8/16/24/32dp；卡片超椭圆圆角 14dp，按钮胶囊形，图标 20–24dp，触摸区域至少 48dp；不使用厚重阴影。
字体：中文与正文使用系统无衬线，数值和色值使用 JetBrains Mono；标题 22sp，分组标题 14sp，正文 14–16sp，说明 12sp；字重以 400/500 为主；当前文字缩放 ${scale.toStringAsFixed(1)}×。
控件：未选卡片 surfaceContainerLow + surfaceContainerHighest 描边；选中卡片 secondaryContainer + primary 描边；选中图标 primary；填充卡片 surfaceContainerHigh；输入框轻填色；保留正常、选中、按下、聚焦、禁用、错误状态。状态层建议 8%/12%，动效 100–300ms。
必须使用下列语义色值，并将前景与对应容器配对。种子色不是最终 primary，不要直接把它用于全部按钮。无 Flutter 的实现也应按下列 token 还原。
$rows
${black && brightness == Brightness.dark ? '纯黑规则：surface=#000000，surfaceContainer 在普通深色基础上将 HSL 明度降低 0.05；其他层级保留。' : ''}
以上色值由 Flutter 3.50.0 Material 3 重新生成，用于主题参考；布局为主题展示规范。'''
      .trim();
}
