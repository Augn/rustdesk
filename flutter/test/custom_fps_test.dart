import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/widgets/setting_widgets.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/models/input_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Binding extends Fake implements RustdeskImpl {
  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name;
}

void main() {
  test('FPS limit follows the rounded display refresh rate', () {
    expect(fpsLimitForRefreshRate(59.94), 60);
    expect(fpsLimitForRefreshRate(144), 144);
    expect(fpsLimitForRefreshRate(double.nan), kFallbackMaxFps);
  });

  test('custom FPS stays within the display range', () {
    expect(normalizeCustomFps(1, 144), 1);
    expect(normalizeCustomFps(80, 60), 60);
    expect(normalizeCustomFps(0, 60), kDefaultFps);
  });

  testWidgets('the FPS slider sends the displayed frame rate', (tester) async {
    platformFFI.setBindingForTesting(_Binding());
    double? sent;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: customImageQualityWidget(
                initQuality: 50,
                initFps: 30,
                maxFps: 144,
                setQuality: null,
                setFps: (fps) => sent = fps,
                showFps: true,
                showMoreQuality: false))));
    final slider = tester.widget<Slider>(find.byType(Slider).last);
    slider.onChanged!(slider.min + 79 / 143 * (slider.max - slider.min));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('80'), findsOneWidget);
    expect(sent, 80);
  });

  test('extreme color shortcut uses the platform primary modifier', () {
    expect(
      isExtremeColorTestShortcut(
        logicalKey: LogicalKeyboardKey.keyC,
        isMac: false,
        controlPressed: true,
        altPressed: true,
        shiftPressed: true,
        commandPressed: false,
      ),
      isTrue,
    );
    expect(
      isExtremeColorTestShortcut(
        logicalKey: LogicalKeyboardKey.keyC,
        isMac: true,
        controlPressed: false,
        altPressed: true,
        shiftPressed: true,
        commandPressed: true,
      ),
      isTrue,
    );
    expect(
      isExtremeColorTestShortcut(
        logicalKey: LogicalKeyboardKey.keyC,
        isMac: false,
        controlPressed: true,
        altPressed: false,
        shiftPressed: true,
        commandPressed: false,
      ),
      isFalse,
    );
  });
}
