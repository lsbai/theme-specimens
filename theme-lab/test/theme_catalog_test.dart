import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:theme_lab/main.dart';
import 'package:theme_lab/themes.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
}

void main() {
  test('export all 189 theme combinations and validate text contrast', () {
    final records = <Map<String, dynamic>>[];
    final root = Directory('../主题资料')..createSync(recursive: true);
    final promptDir = Directory('${root.path}/完整提示词')..createSync();
    for (final seed in seeds) {
      final md = StringBuffer(
        '# ${seed.name} ${hex(seed.color)}\n\n${seed.mood}。中文名称为本次整理命名。\n',
      );
      for (final style in styles) {
        for (final display in ['light', 'dark', 'black']) {
          final brightness = display == 'light'
              ? Brightness.light
              : Brightness.dark;
          final s = makeScheme(
            seed.value,
            style.variant,
            brightness,
            black: display == 'black',
          );
          for (final pair in [
            (s.primary, s.onPrimary),
            (s.secondary, s.onSecondary),
            (s.tertiary, s.onTertiary),
            (s.surface, s.onSurface),
            (s.primaryContainer, s.onPrimaryContainer),
            (s.errorContainer, s.onErrorContainer),
          ]) {
            expect(
              contrast(pair.$1, pair.$2),
              greaterThanOrEqualTo(4.5),
              reason: '${seed.id}/${style.variant.name}/$display',
            );
          }
          if (display == 'black') {
            expect(hex(s.surface), '#000000');
          }
          final prompt = promptFor(
            seed: seed.value,
            name: seed.name,
            style: style,
            brightness: brightness,
            black: display == 'black',
          );
          records.add({
            'id': '${seed.id}-${style.variant.name}-$display',
            'name': seed.name,
            'mood': seed.mood,
            'seed': hex(seed.color),
            'scheme': style.variant.name,
            'schemeName': style.name,
            'schemeDescription': style.description,
            'mode': display,
            'tokens': tokens(s).map((k, v) => MapEntry(k, hex(v))),
            'prompt': prompt,
          });
          md.writeln('\n## ${style.name} / $display\n\n```text\n$prompt\n```');
        }
      }
      File('${promptDir.path}/${seed.name}.md')
          .writeAsStringSync(md.toString());
    }
    expect(records.length, 189);
    File('${root.path}/主题配色.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': 1,
        'generator': 'Flutter 3.50.0 / material_ui 1.11.1 / material_color_utilities 0.13.0',
        'origin': 'base.apk: seed constants and variant names verified; generated tokens are reconstruction, not runtime extraction',
        'themes': records,
      }),
    );
  });

  setUpAll(() async {
    final cjk = File('/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc');
    if (cjk.existsSync()) {
      final loader = FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(cjk.readAsBytesSync())));
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('build/unit_test_assets/fonts/MaterialIcons-Regular.otf')
                .readAsBytesSync(),
          ),
        ),
      );
    await icons.load();
    final mono = FontLoader('JetBrainsMono')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/JetBrainsMono-Regular.ttf').readAsBytesSync(),
          ),
        ),
      );
    await mono.load();
  });

  Future<void> capture(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('capture')),
    );
    await tester.runAsync(() async {
      final img = await boundary.toImage(pixelRatio: 2);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      await File('../主题资料/预览/$name.png')
          .writeAsBytes(data!.buffer.asUint8List());
      img.dispose();
    });
  }

  testWidgets(
    'theme picker, custom colors, modes, specimens and prompt export',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const RepaintBoundary(
          key: ValueKey('capture'),
          child: ThemeLab(persist: false),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('主题标本'), findsOneWidget);
      await capture(tester, '01-藕粉深色-主题');
      await tester.tap(find.text('浅色'));
      await tester.pumpAndSettle();
      await capture(tester, '02-藕粉浅色-主题');
      await tester.tap(find.text('控件'));
      await tester.pumpAndSettle();
      await capture(tester, '03-浅色-控件');
      await tester.drag(find.byType(ListView).first, const Offset(0, -650));
      await tester.pumpAndSettle();
      await capture(tester, '04-浅色-输入状态');
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('提示词'));
      await tester.pumpAndSettle();
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.tap(find.text('复制 JSON'));
      await tester.pumpAndSettle();
      expect(copied, isNotNull);
      expect(jsonDecode(copied!)['seed'], '#D8C0C3');
      await tester.tap(find.text('主题'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('添加自定义 HEX 颜色'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('添加自定义 HEX 颜色'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('custom-hex')),
        'zzzzzz',
      );
      await tester.tap(find.text('使用颜色'));
      await tester.pumpAndSettle();
      expect(find.text('请输入 6 位十六进制颜色'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('custom-hex')),
        '#123456',
      );
      await tester.tap(find.text('使用颜色'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('style-3')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('style-3')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('提示词'));
      await tester.pumpAndSettle();
      expect(find.text('自定义色 / vibrant'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('small screen and maximum text scale have no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ThemeLab(persist: false));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(Slider),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    final slider = find.byType(Slider);
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    final sliderRect = tester.getRect(slider);
    await tester.tapAt(Offset(sliderRect.right - 24, sliderRect.center.dy));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(slider).value, 1.4);
    await tester.drag(find.byType(ListView).first, const Offset(0, 5000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final tab in ['控件', '提示词']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -550));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
