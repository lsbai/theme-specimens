import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'themes.dart';

const storage = MethodChannel('local.themelab/settings');
void main() => runApp(const ThemeLab());

class ThemeLab extends StatefulWidget {
  final bool persist;
  const ThemeLab({super.key, this.persist = true});
  @override
  State<ThemeLab> createState() => _ThemeLabState();
}

class _ThemeLabState extends State<ThemeLab> {
  int seed = seeds[5].value, scheme = 0, page = 0;
  int accent = seeds[5].value;
  ThemeMode mode = ThemeMode.dark;
  bool black = false, followAccent = false;
  double scale = 1;
  List<int> custom = [];

  @override
  void initState() {
    super.initState();
    if (widget.persist) {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final raw = await storage.invokeMethod<String>('read');
      final systemAccent = await storage.invokeMethod<int>('accent');
      if (!mounted) {
        return;
      }
      setState(() {
        accent = systemAccent ?? accent;
        if (raw != null) {
          try {
            final s = jsonDecode(raw) as Map<String, dynamic>;
            seed = (s['seed'] as num?)?.toInt() ?? seed;
            scheme = ((s['scheme'] as num?)?.toInt() ?? 0).clamp(
              0,
              styles.length - 1,
            );
            mode = ThemeMode
                .values[((s['mode'] as num?)?.toInt() ?? 2).clamp(0, 2)];
            black = s['black'] == true;
            followAccent = s['followAccent'] == true;
            scale = ((s['scale'] as num?)?.toDouble() ?? 1).clamp(.8, 1.4);
            custom = (s['custom'] as List? ?? [])
                .whereType<num>()
                .map((e) => e.toInt())
                .take(32)
                .toList();
          } catch (_) {
            /* Invalid preferences fall back to the built-in theme. */
          }
        }
      });
    } on PlatformException {
      /* Defaults remain usable without native storage. */
    } on MissingPluginException {
      /* Widget tests and browser preview. */
    }
  }

  int get currentSeed => followAccent ? accent : seed;
  String get name => followAccent
      ? '系统强调色'
      : seeds.where((s) => s.value == seed).firstOrNull?.name ?? '自定义色';
  void change(VoidCallback fn) {
    setState(fn);
    if (widget.persist) {
      _save();
    }
  }

  Future<void> _save() async {
    try {
      await storage.invokeMethod(
        'write',
        jsonEncode({
          'seed': seed,
          'scheme': scheme,
          'mode': mode.index,
          'black': black,
          'followAccent': followAccent,
          'scale': scale,
          'custom': custom,
        }),
      );
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(const SnackBar(content: Text('主题已切换，设置暂未保存')));
      }
    } on MissingPluginException {
      /* Non-Android preview. */
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: '主题标本',
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    themeMode: mode,
    theme: makeTheme(currentSeed, styles[scheme].variant, Brightness.light),
    darkTheme: makeTheme(
      currentSeed,
      styles[scheme].variant,
      Brightness.dark,
      black: black,
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: Builder(
      builder: (context) {
        final s = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(
            title: const Text('主题标本'),
            actions: [
              IconButton(
                tooltip: '复制当前主题提示词',
                icon: const Icon(Icons.copy_all_outlined),
                onPressed: () => copy(context, currentPrompt(s.brightness)),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: switch (page) {
                0 => themePage(context),
                1 => const SpecimenPage(),
                _ => promptPage(context),
              },
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: page,
            onDestinationSelected: (i) => setState(() => page = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.palette_outlined),
                selectedIcon: Icon(Icons.palette),
                label: '主题',
              ),
              NavigationDestination(
                icon: Icon(Icons.widgets_outlined),
                selectedIcon: Icon(Icons.widgets),
                label: '控件',
              ),
              NavigationDestination(
                icon: Icon(Icons.description_outlined),
                selectedIcon: Icon(Icons.description),
                label: '提示词',
              ),
            ],
          ),
        );
      },
    ),
  );

  String currentPrompt(Brightness b) => promptFor(
    seed: currentSeed,
    name: name,
    style: styles[scheme],
    brightness: b,
    black: black,
    scale: scale,
  );

  Widget themePage(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ListView(
      key: const PageStorageKey('theme'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: ShapeDecoration(
            color: s.primaryContainer,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '一枚颜色，一整套界面',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: s.onPrimaryContainer),
              ),
              const SizedBox(height: 8),
              Text(
                '$name · ${styles[scheme].name} · ${s.brightness == Brightness.dark ? '深色' : '浅色'}',
                style: TextStyle(color: s.onPrimaryContainer),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final c in [
                    s.primary,
                    s.secondary,
                    s.tertiary,
                    s.surface,
                    s.outline,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: s.onPrimaryContainer.withValues(alpha: .15),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        section(context, '外观模式', '浅色、深色或跟随系统'),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.system,
              icon: Icon(Icons.brightness_auto_outlined),
              label: Text('自动'),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              icon: Icon(Icons.light_mode_outlined),
              label: Text('浅色'),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              icon: Icon(Icons.dark_mode_outlined),
              label: Text('深色'),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (v) => change(() => mode = v.first),
        ),
        section(context, '种子色', '7 个原包预设 · 点击色卡切换'),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final t in [
                ...seeds,
                for (var i = 0; i < custom.length; i++)
                  SeedTheme('custom$i', '自定义 ${i + 1}', custom[i], '长按可移除'),
              ])
                SizedBox(
                  width: (box.maxWidth - 12) / 2,
                  child: seedCard(context, t),
                ),
              SizedBox(
                width: (box.maxWidth - 12) / 2,
                child: Material(
                  color: followAccent
                      ? s.secondaryContainer
                      : s.surfaceContainerLow,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: followAccent
                          ? s.primary
                          : s.surfaceContainerHighest,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => change(() => followAccent = true),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(Icons.wallpaper, color: s.primary),
                          const SizedBox(width: 10),
                          const Expanded(child: Text('系统强调色')),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => customDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('添加自定义 HEX 颜色'),
        ),
        section(context, '配色算法', '同一种子色，九种视觉表达'),
        for (var i = 0; i < styles.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: styleCard(context, i),
          ),
        section(context, '细节', '设置自动保存在本机'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('OLED 纯黑'),
                subtitle: const Text('仅深色模式生效，保留卡片层级'),
                value: black,
                onChanged: (v) => change(() => black = v),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    const Expanded(child: Text('文字大小')),
                    Text(
                      '${scale.toStringAsFixed(1)}×',
                      style: const TextStyle(fontFamily: 'JetBrainsMono'),
                    ),
                  ],
                ),
              ),
              Slider(
                value: scale,
                min: .8,
                max: 1.4,
                divisions: 6,
                label: '${scale.toStringAsFixed(1)}×',
                onChanged: (v) => change(() => scale = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => change(() {
            seed = seeds[5].value;
            scheme = 0;
            mode = ThemeMode.dark;
            black = false;
            followAccent = false;
            scale = 1;
          }),
          child: const Text('恢复藕粉 · 内容 · 深色'),
        ),
        const SizedBox(height: 16),
        Text(
          '离线主题展示器。所有示例数据仅用于观察颜色与控件状态。主题中文名为整理时命名，完整色值按 Material 3 重新生成。',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: s.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget seedCard(BuildContext context, SeedTheme t) {
    final s = Theme.of(context).colorScheme;
    final selected = !followAccent && currentSeed == t.value;
    return Semantics(
      selected: selected,
      button: true,
      label: '${t.name} ${hex(t.color)}',
      child: Material(
        color: selected ? s.secondaryContainer : s.surfaceContainerLow,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? s.primary : s.surfaceContainerHighest,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => change(() {
            seed = t.value;
            followAccent = false;
          }),
          onLongPress: t.id.startsWith('custom')
              ? () => change(() {
                  custom.remove(t.value);
                  if (seed == t.value) {
                    seed = seeds[5].value;
                  }
                })
              : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 28,
                      width: 28,
                      decoration: BoxDecoration(
                        color: t.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Spacer(),
                    if (selected)
                      Icon(Icons.check_circle, color: s.primary, size: 20),
                  ],
                ),
                const SizedBox(height: 12),
                Text(t.name, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  hex(t.color),
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 11,
                    color: s.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget styleCard(BuildContext context, int i) {
    final s = Theme.of(context).colorScheme;
    final preview = makeScheme(currentSeed, styles[i].variant, s.brightness);
    return Material(
      color: scheme == i ? s.secondaryContainer : s.surfaceContainerLow,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: scheme == i ? s.primary : s.surfaceContainerHighest,
        ),
      ),
      child: ListTile(
        key: ValueKey('style-$i'),
        selected: scheme == i,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          scheme == i ? Icons.radio_button_checked : Icons.radio_button_off,
          color: s.primary,
        ),
        title: Text('${styles[i].name} · ${styles[i].variant.name}'),
        subtitle: Text(styles[i].description),
        trailing: SizedBox(
          width: 36,
          child: Wrap(
            spacing: 3,
            runSpacing: 3,
            children: [
              for (final c in [
                preview.primary,
                preview.secondary,
                preview.tertiary,
                preview.surfaceContainerHigh,
              ])
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
        onTap: () => change(() => scheme = i),
      ),
    );
  }

  Future<void> customDialog(BuildContext context) async {
    final controller = TextEditingController(text: hex(Color(currentSeed)));
    String? error;
    final value = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('添加颜色'),
          content: TextField(
            key: const ValueKey('custom-hex'),
            controller: controller,
            autofocus: true,
            maxLength: 7,
            decoration: InputDecoration(
              labelText: 'HEX 色值',
              hintText: '#AABBCC',
              errorText: error,
            ),
            onSubmitted: (_) {},
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final raw = controller.text.trim().replaceFirst('#', '');
                if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(raw)) {
                  update(() => error = '请输入 6 位十六进制颜色');
                  return;
                }
                Navigator.pop(context, 0xFF000000 | int.parse(raw, radix: 16));
              },
              child: const Text('使用颜色'),
            ),
          ],
        ),
      ),
    );
    // The route can still animate out while its field uses the controller.
    if (value != null && mounted) {
      change(() {
        seed = value;
        followAccent = false;
        if (!seeds.any((s) => s.value == value) && !custom.contains(value)) {
          custom = [...custom, value].take(32).toList();
        }
      });
    }
  }

  Widget promptPage(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final prompt = currentPrompt(s.brightness);
    return ListView(
      key: const PageStorageKey('prompt'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text('把这套主题带走', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '提示词包含当前配色、圆角、字体、控件状态与完整语义色值。可直接交给 AI。',
          style: TextStyle(color: s.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => copy(context, prompt),
              icon: const Icon(Icons.copy),
              label: const Text('复制提示词'),
            ),
            OutlinedButton.icon(
              onPressed: () => copy(
                context,
                const JsonEncoder.withIndent('  ').convert({
                  'seed': hex(Color(currentSeed)),
                  'scheme': styles[scheme].variant.name,
                  'brightness': s.brightness.name,
                  'pureBlack': black && s.brightness == Brightness.dark,
                  'tokens': tokens(s).map((k, v) => MapEntry(k, hex(v))),
                }),
              ),
              icon: const Icon(Icons.data_object),
              label: const Text('复制 JSON'),
            ),
          ],
        ),
        section(context, '当前提示词', '$name / ${styles[scheme].variant.name}'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              prompt,
              style: const TextStyle(fontSize: 13, height: 1.65),
            ),
          ),
        ),
        section(context, '语义色表', '点击任意颜色复制 HEX'),
        for (final e in tokens(s).entries)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: e.value,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: s.outlineVariant),
              ),
            ),
            title: Text(e.key, style: const TextStyle(fontSize: 13)),
            subtitle: Text(
              hex(e.value),
              style: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 11),
            ),
            trailing: const Icon(Icons.copy_outlined, size: 18),
            onTap: () => copy(context, hex(e.value)),
          ),
      ],
    );
  }
}

Widget section(BuildContext context, String title, String subtitle) => Padding(
  padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  ),
);
Future<void> copy(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制到剪贴板'), duration: Duration(seconds: 2)),
    );
  }
}

class SpecimenPage extends StatefulWidget {
  const SpecimenPage({super.key});
  @override
  State<SpecimenPage> createState() => _SpecimenPageState();
}

class _SpecimenPageState extends State<SpecimenPage> {
  bool checked = true, enabled = true;
  double slider = .64;
  int selection = 0;
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ListView(
      key: const PageStorageKey('specimens'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text('控件里的颜色', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '仅供视觉展示，交互只改变本页示例状态。',
          style: TextStyle(color: s.onSurfaceVariant),
        ),
        section(context, '信息卡片', '普通 / 选中 / 强调'),
        Card(
          child: ListTile(
            leading: Icon(Icons.folder_outlined, color: s.primary),
            title: const Text('普通卡片'),
            subtitle: const Text('轻填色 · 细描边 · 14dp 圆角'),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: ShapeDecoration(
            color: s.secondaryContainer,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: s.primary),
            ),
          ),
          child: ListTile(
            leading: Icon(Icons.check_circle, color: s.primary),
            title: Text(
              '选中卡片',
              style: TextStyle(color: s.onSecondaryContainer),
            ),
            subtitle: Text(
              'secondaryContainer + primary',
              style: TextStyle(color: s.onSecondaryContainer, fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: ShapeDecoration(
            color: s.primaryContainer,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '今日灵感',
                style: TextStyle(
                  color: s.onPrimaryContainer,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '64.0%',
                style: TextStyle(
                  color: s.onPrimaryContainer,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 30,
                ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: .64,
                backgroundColor: s.primary.withValues(alpha: .15),
              ),
            ],
          ),
        ),
        section(context, '按钮与标签', '填充 / 轻填充 / 描边 / 禁用'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('主操作'),
            ),
            FilledButton.tonal(onPressed: () {}, child: const Text('次操作')),
            OutlinedButton(onPressed: () {}, child: const Text('描边按钮')),
            TextButton(onPressed: () {}, child: const Text('文字按钮')),
            const FilledButton(onPressed: null, child: Text('禁用状态')),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < 3; i++)
              FilterChip(
                label: Text(['已选择', '备选项', '更多'][i]),
                selected: selection == i,
                onSelected: (_) => setState(() => selection = i),
              ),
          ],
        ),
        section(context, '输入与选择', '可交互状态示例'),
        const TextField(
          decoration: InputDecoration(
            labelText: '输入框',
            hintText: '试着输入一些文字',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 16),
        const TextField(
          readOnly: true,
          decoration: InputDecoration(
            labelText: '错误状态',
            errorText: '这里展示错误提示的颜色',
            prefixIcon: Icon(Icons.error_outline),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('开关示例'),
                subtitle: const Text('启用和关闭均可观察'),
                value: enabled,
                onChanged: (v) => setState(() => enabled = v),
              ),
              CheckboxListTile(
                title: const Text('复选框示例'),
                value: checked,
                onChanged: (v) => setState(() => checked = v!),
              ),
              Slider(
                value: slider,
                onChanged: (v) => setState(() => slider = v),
              ),
              const SwitchListTile(
                title: Text('禁用开关'),
                value: false,
                onChanged: null,
              ),
            ],
          ),
        ),
        section(context, '字体层级', '系统字体与等宽数字'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '清晰，温柔，有秩序',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  '正文通过留白与明度建立阅读节奏。',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  '辅助说明 · 12sp',
                  style: TextStyle(color: s.onSurfaceVariant, fontSize: 12),
                ),
                const SizedBox(height: 12),
                const Text(
                  '0123456789  Aa Bb  #D8C0C3',
                  style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        section(context, '表面层级', '从低到高的同色系容器'),
        for (final c in [
          s.surfaceContainerLowest,
          s.surfaceContainerLow,
          s.surfaceContainer,
          s.surfaceContainerHigh,
          s.surfaceContainerHighest,
        ])
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: c,
            alignment: Alignment.centerLeft,
            child: Text(
              hex(c),
              style: TextStyle(
                color: s.onSurface,
                fontFamily: 'JetBrainsMono',
                fontSize: 12,
              ),
            ),
          ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: s.errorContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '错误与提醒：始终使用 errorContainer / onErrorContainer 配对。',
            style: TextStyle(color: s.onErrorContainer),
          ),
        ),
      ],
    );
  }
}
