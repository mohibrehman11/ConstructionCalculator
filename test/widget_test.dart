import 'package:construction_calculator/calculators/construction_calculators.dart';
import 'package:construction_calculator/calculators/unit_converter.dart';
import 'package:construction_calculator/main.dart';
import 'package:construction_calculator/models/unit_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Construction calculator engines', () {
    test('all 22 calculators execute cleanly in Metric and Imperial', () {
      expect(ConstructionCalculators.all.length, 22);

      for (final spec in ConstructionCalculators.all) {
        for (final system in UnitSystem.values) {
          final inputs = <String, dynamic>{};
          for (final f in spec.fields) {
            inputs[f.key] = f.isDropdown
                ? (f.defaultOption ?? f.options!.first.value)
                : f.defaultFor(system);
          }
          final out = spec.calculate(inputs, system);
          expect(out.primaryValue.isNotEmpty, isTrue, reason: '${spec.id} ($system)');
          expect(out.metrics.isNotEmpty, isTrue, reason: '${spec.id} ($system)');
        }
      }
    });

    test('concrete slab M20 calculation matches standard volume formula', () {
      final slab = ConstructionCalculators.byId('concrete_slab')!;
      final out = slab.calculate(
        {'length': 10.0, 'width': 5.0, 'thickness': 100.0, 'grade': 'M20', 'waste': 0.0},
        UnitSystem.metric,
      );
      expect(out.primaryValue, '5.00 m³');
    });

    test('rebar weight follows D^2 / 162.2 kg/m', () {
      final rebar = ConstructionCalculators.byId('rebar_weight')!;
      final out = rebar.calculate(
        {'dia': 16.0, 'length': 10.0, 'qty': 1.0, 'price': 1.0},
        UnitSystem.metric,
      );
      expect(out.primaryValue, '15.8 kg');
    });

    test('unit converter handles length and temperature accurately', () {
      final meters = UnitConverterEngine.units[ConversionCategory.length]!
          .firstWhere((u) => u.symbol == 'm');
      final feet = UnitConverterEngine.units[ConversionCategory.length]!
          .firstWhere((u) => u.symbol == 'ft');
      final converted = UnitConverterEngine.convert(
        category: ConversionCategory.length,
        value: 1.0,
        from: meters,
        to: feet,
      );
      expect(converted, closeTo(3.28084, 0.001));

      final c = UnitConverterEngine.units[ConversionCategory.temperature]!
          .firstWhere((u) => u.symbol == '°C');
      final f = UnitConverterEngine.units[ConversionCategory.temperature]!
          .firstWhere((u) => u.symbol == '°F');
      final temp = UnitConverterEngine.convert(
        category: ConversionCategory.temperature,
        value: 100.0,
        from: c,
        to: f,
      );
      expect(temp, closeTo(212.0, 0.001));
    });
  });

  group('Multi-device zero-overflow layout tests', () {
    final viewports = <({String name, Size size, double textScale})>[
      (name: 'Small phone (320x568)', size: const Size(320, 568), textScale: 1.0),
      (name: 'Small phone large font (320x568 @ 1.3x)', size: const Size(320, 568), textScale: 1.3),
      (name: 'Standard phone (360x800 @ 1.0x)', size: const Size(360, 800), textScale: 1.0),
      (name: 'Standard phone large font (360x800 @ 1.35x)', size: const Size(360, 800), textScale: 1.35),
      (name: 'Landscape phone (800x360)', size: const Size(800, 360), textScale: 1.0),
      (name: 'Tablet (834x1194)', size: const Size(834, 1194), textScale: 1.0),
    ];

    for (final vp in viewports) {
      testWidgets('Zero overflow on ${vp.name}', (tester) async {
        tester.view.physicalSize = vp.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final errors = <FlutterErrorDetails>[];
        final prevHandler = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(details);
        addTearDown(() => FlutterError.onError = prevHandler);

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: vp.size,
              textScaler: TextScaler.linear(vp.textScale),
            ),
            child: const ConstructionCalculatorApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Open Concrete Slab detail screen (has dropdowns, diagram, metrics, breakdown)
        await tester.tap(find.text('Concrete Slab & Mix'));
        await tester.pumpAndSettle();

        // Scroll to bottom of detail screen
        await tester.scrollUntilVisible(
          find.text('DETAILED BREAKDOWN'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        // Go back and open Converter & Saved tabs
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Converter'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Saved'));
        await tester.pumpAndSettle();

        expect(
          errors,
          isEmpty,
          reason: errors.map((e) => e.exceptionAsString()).join('\n'),
        );
      });
    }
  });
}
