import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/calculator_models.dart';
import '../models/unit_system.dart';

class ConstructionCalculators {
  static double _num(Map<String, dynamic> inputs, String key, [double fallback = 0]) {
    final v = inputs[key];
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }

  static String _str(Map<String, dynamic> inputs, String key, [String fallback = '']) {
    final v = inputs[key];
    return v?.toString() ?? fallback;
  }

  static String _cur(Map<String, dynamic> inputs) {
    final v = inputs['_currency']?.toString().trim();
    return (v == null || v.isEmpty) ? '\$' : v;
  }

  static ({double c, double s, double a, String name}) _parseMix(String code) {
    switch (code) {
      case 'M10':
        return (c: 1, s: 3, a: 6, name: 'M10 (1:3:6)');
      case 'M15':
        return (c: 1, s: 2, a: 4, name: 'M15 (1:2:4)');
      case 'M20':
        return (c: 1, s: 1.5, a: 3, name: 'M20 (1:1.5:3)');
      case 'M25':
        return (c: 1, s: 1, a: 2, name: 'M25 (1:1:2)');
      default:
        return (c: 1, s: 1.5, a: 3, name: 'M20 (1:1.5:3)');
    }
  }

  static ({double c, double s}) _parseMortar(String code) {
    switch (code) {
      case '1:3':
        return (c: 1, s: 3);
      case '1:4':
        return (c: 1, s: 4);
      case '1:5':
        return (c: 1, s: 5);
      case '1:6':
        return (c: 1, s: 6);
      default:
        return (c: 1, s: 5);
    }
  }

  static final List<CalculatorSpec> all = [
    // 1. Concrete Slab & Mix Design
    CalculatorSpec(
      id: 'concrete_slab',
      title: 'Concrete Slab & Mix',
      subtitle: 'Wet/dry volume, cement bags, sand, aggregate & pre-mix bags',
      category: CalculatorCategory.concrete,
      icon: Icons.layers_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 6, defaultImperial: 20),
        CalculatorField(key: 'width', label: 'Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 4, defaultImperial: 12),
        CalculatorField(key: 'thickness', label: 'Thickness', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 125, defaultImperial: 4),
        CalculatorField(
          key: 'grade',
          label: 'Concrete Grade',
          defaultOption: 'M20',
          options: [
            CalculatorOption(value: 'M10', label: 'M10 (1:3:6) - PCC'),
            CalculatorOption(value: 'M15', label: 'M15 (1:2:4) - Lean'),
            CalculatorOption(value: 'M20', label: 'M20 (1:1.5:3) - Standard RCC'),
            CalculatorOption(value: 'M25', label: 'M25 (1:1:2) - Structural'),
          ],
        ),
        CalculatorField(key: 'waste', label: 'Waste Factor', unitMetric: '%', unitImperial: '%', defaultMetric: 10, defaultImperial: 10),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final w = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final t = UnitHelper.smallLengthToMeters(_num(inputs, 'thickness'), system);
        final waste = _num(inputs, 'waste', 10) / 100.0;
        final mix = _parseMix(_str(inputs, 'grade', 'M20'));

        final wetM3 = l * w * t * (1 + waste);
        final dryM3 = wetM3 * 1.54;
        final parts = mix.c + mix.s + mix.a;
        final cementM3 = dryM3 * (mix.c / parts);
        final sandM3 = dryM3 * (mix.s / parts);
        final aggM3 = dryM3 * (mix.a / parts);
        final cementKg = cementM3 * 1440.0;
        final cementBags50 = (cementKg / 50.0).ceil();
        final waterLiters = cementKg * 0.5;
        final ft3 = wetM3 / UnitHelper.cubicMetersPerCubicFoot;
        final premix80 = (ft3 / 0.60).ceil();

        return CalculationOutput(
          primaryTitle: 'Wet Concrete Volume (incl. waste)',
          primaryValue: UnitHelper.formatVolume(wetM3, system),
          primarySubtitle: '${mix.name} • Dry Vol: ${UnitHelper.formatVolume(dryM3, system)}',
          diagramType: 'slab',
          diagramData: {'l': _num(inputs, 'length'), 'w': _num(inputs, 'width'), 't': _num(inputs, 'thickness')},
          metrics: [
            ResultMetric(label: 'Cement (50 kg bags)', value: '$cementBags50 bags', subtitle: '${UnitHelper.formatNumber(cementKg, decimals: 0)} kg'),
            ResultMetric(label: 'Sand Required', value: UnitHelper.formatVolume(sandM3, system), subtitle: '${(sandM3 / UnitHelper.cubicMetersPerCubicFoot).toStringAsFixed(1)} ft³'),
            ResultMetric(label: 'Aggregate Required', value: UnitHelper.formatVolume(aggM3, system), subtitle: '${(aggM3 / UnitHelper.cubicMetersPerCubicFoot).toStringAsFixed(1)} ft³'),
            ResultMetric(label: 'Water (0.5 w/c)', value: '${waterLiters.round()} L', subtitle: '${(waterLiters / UnitHelper.litersPerUsGallon).toStringAsFixed(0)} gal'),
            ResultMetric(label: '80 lb Pre-Mix Bags', value: '$premix80 bags', subtitle: '0.60 ft³ yield/bag'),
            ResultMetric(label: 'Surface Area', value: UnitHelper.formatArea(l * w, system)),
          ],
          breakdown: [
            BreakdownItem(label: 'Cement', value: '$cementBags50 bags', fraction: mix.c / parts, color: const Color(0xFF64748B)),
            BreakdownItem(label: 'Sand', value: UnitHelper.formatVolume(sandM3, system), fraction: mix.s / parts, color: const Color(0xFFF59E0B)),
            BreakdownItem(label: 'Aggregate', value: UnitHelper.formatVolume(aggM3, system), fraction: mix.a / parts, color: const Color(0xFF3B82F6)),
          ],
          notes: const ['Dry volume factor of 1.54 applied for concrete batching.', 'Cement density assumed at 1,440 kg/m³ (50 kg per bag).'],
        );
      },
    ),

    // 2. Concrete Column / Tube
    CalculatorSpec(
      id: 'concrete_column',
      title: 'Column & Sonotube',
      subtitle: 'Round or rectangular concrete columns, piers & mix materials',
      category: CalculatorCategory.concrete,
      icon: Icons.view_column_rounded,
      fields: [
        const CalculatorField(
          key: 'shape',
          label: 'Column Shape',
          defaultOption: 'round',
          options: [
            CalculatorOption(value: 'round', label: 'Round / Cylinder'),
            CalculatorOption(value: 'rect', label: 'Rectangular / Square'),
          ],
        ),
        CalculatorField(
          key: 'dim1',
          label: 'Diameter',
          unitMetric: 'mm',
          unitImperial: 'in',
          defaultMetric: 300,
          defaultImperial: 12,
          dynamicLabel: (inputs) =>
              inputs['shape'] == 'rect' ? 'Column Width' : 'Column Diameter',
        ),
        CalculatorField(
          key: 'dim2',
          label: 'Column Depth',
          unitMetric: 'mm',
          unitImperial: 'in',
          defaultMetric: 300,
          defaultImperial: 12,
          visibleWhen: (inputs) => inputs['shape'] == 'rect',
        ),
        const CalculatorField(key: 'height', label: 'Column Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 3.0, defaultImperial: 10),
        const CalculatorField(key: 'count', label: 'No. of Columns', defaultMetric: 6, defaultImperial: 6, isInteger: true),
        const CalculatorField(
          key: 'grade',
          label: 'Concrete Grade',
          defaultOption: 'M20',
          options: [
            CalculatorOption(value: 'M15', label: 'M15 (1:2:4)'),
            CalculatorOption(value: 'M20', label: 'M20 (1:1.5:3)'),
            CalculatorOption(value: 'M25', label: 'M25 (1:1:2)'),
          ],
        ),
      ],
      calculate: (inputs, system) {
        final shape = _str(inputs, 'shape', 'round');
        final d1 = UnitHelper.smallLengthToMeters(_num(inputs, 'dim1'), system);
        final d2 = UnitHelper.smallLengthToMeters(_num(inputs, 'dim2'), system);
        final h = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final count = math.max(1, _num(inputs, 'count', 1).round());
        final mix = _parseMix(_str(inputs, 'grade', 'M20'));

        final area = shape == 'round' ? math.pi * (d1 / 2) * (d1 / 2) : d1 * d2;
        final singleM3 = area * h;
        final totalWetM3 = singleM3 * count;
        final dryM3 = totalWetM3 * 1.54;
        final parts = mix.c + mix.s + mix.a;
        final cementBags = ((dryM3 * (mix.c / parts) * 1440) / 50).ceil();
        final sandM3 = dryM3 * (mix.s / parts);
        final aggM3 = dryM3 * (mix.a / parts);
        final ft3 = totalWetM3 / UnitHelper.cubicMetersPerCubicFoot;

        return CalculationOutput(
          primaryTitle: 'Total Concrete ($count Columns)',
          primaryValue: UnitHelper.formatVolume(totalWetM3, system),
          primarySubtitle: 'Per column: ${UnitHelper.formatVolume(singleM3, system)} • ${mix.name}',
          diagramType: 'column',
          diagramData: {'isRound': shape == 'round' ? 1 : 0, 'd': _num(inputs, 'dim1'), 'h': _num(inputs, 'height')},
          metrics: [
            ResultMetric(label: 'Cement (50 kg)', value: '$cementBags bags'),
            ResultMetric(label: 'Sand', value: UnitHelper.formatVolume(sandM3, system)),
            ResultMetric(label: 'Aggregate', value: UnitHelper.formatVolume(aggM3, system)),
            ResultMetric(label: '80 lb Pre-Mix', value: '${(ft3 / 0.60).ceil()} bags'),
            ResultMetric(label: 'Est. Wet Weight', value: UnitHelper.formatWeight(totalWetM3 * 2400, system)),
            ResultMetric(label: 'Formwork Area', value: UnitHelper.formatArea((shape == 'round' ? math.pi * d1 : 2 * (d1 + d2)) * h * count, system)),
          ],
          breakdown: [
            BreakdownItem(label: 'Cement', value: '$cementBags bags', fraction: mix.c / parts, color: const Color(0xFF64748B)),
            BreakdownItem(label: 'Sand', value: UnitHelper.formatVolume(sandM3, system), fraction: mix.s / parts, color: const Color(0xFFF59E0B)),
            BreakdownItem(label: 'Aggregate', value: UnitHelper.formatVolume(aggM3, system), fraction: mix.a / parts, color: const Color(0xFF3B82F6)),
          ],
        );
      },
    ),

    // 3. Staircase Concrete & Stringer
    CalculatorSpec(
      id: 'concrete_stairs',
      title: 'Staircase & Stringer',
      subtitle: 'Steps, run, stringer length, IRC code check & RCC volume',
      category: CalculatorCategory.concrete,
      icon: Icons.stairs_rounded,
      fields: const [
        CalculatorField(key: 'totalRise', label: 'Total Rise (Floor-to-Floor)', unitMetric: 'm', unitImperial: 'in', defaultMetric: 3.0, defaultImperial: 108),
        CalculatorField(key: 'riser', label: 'Target Riser Height', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 175, defaultImperial: 7.5),
        CalculatorField(key: 'tread', label: 'Tread Depth (Run)', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 250, defaultImperial: 10),
        CalculatorField(key: 'width', label: 'Stair Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 1.2, defaultImperial: 3.5),
        CalculatorField(key: 'waist', label: 'Waist Slab Thickness', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 150, defaultImperial: 6),
      ],
      calculate: (inputs, system) {
        final totalRiseM = system == UnitSystem.metric
            ? _num(inputs, 'totalRise')
            : _num(inputs, 'totalRise') * 0.0254;
        final targetRiserM = UnitHelper.smallLengthToMeters(_num(inputs, 'riser'), system);
        final treadM = UnitHelper.smallLengthToMeters(_num(inputs, 'tread'), system);
        final widthM = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final waistM = UnitHelper.smallLengthToMeters(_num(inputs, 'waist'), system);

        final hasValidDims = totalRiseM > 0 && widthM > 0 && treadM > 0;
        final risers = hasValidDims
            ? math.max(2, (totalRiseM / math.max(0.05, targetRiserM)).round())
            : 0;
        final actualRiserM = risers > 0 ? totalRiseM / risers : 0.0;
        final treads = risers > 0 ? risers - 1 : 0;
        final totalRunM = treads * treadM;
        final slopeLenM = hasValidDims
            ? math.sqrt(totalRiseM * totalRiseM + totalRunM * totalRunM)
            : 0.0;
        final angleDeg = (hasValidDims && treadM > 0)
            ? math.atan2(actualRiserM, treadM) * 180 / math.pi
            : 0.0;

        final stepsVolM3 = hasValidDims
            ? treads * (0.5 * actualRiserM * treadM * widthM)
            : 0.0;
        final waistVolM3 = hasValidDims ? slopeLenM * waistM * widthM : 0.0;
        final totalVolM3 = stepsVolM3 + waistVolM3;
        final cementBags = ((totalVolM3 * 1.54 * (1 / 5.5) * 1440) / 50).ceil();

        final actualRiserIn = actualRiserM / 0.0254;
        final treadIn = treadM / 0.0254;
        final ircOk = hasValidDims && actualRiserIn <= 7.755 && treadIn >= 9.95;

        return CalculationOutput(
          primaryTitle: 'Steps & Actual Riser',
          primaryValue: '$risers Risers • ${system == UnitSystem.metric ? "${(actualRiserM * 1000).toStringAsFixed(1)} mm" : "${actualRiserIn.toStringAsFixed(2)}\""}',
          primarySubtitle: !hasValidDims
              ? 'Enter positive rise, tread, and width dimensions'
              : (ircOk
                  ? 'Within typical residential comfort range'
                  : 'Outside typical step comfort range — verify local code'),
          diagramType: 'stairs',
          diagramData: {'risers': risers.toDouble(), 'angle': angleDeg},
          metrics: [
            ResultMetric(label: 'Number of Treads', value: '$treads treads'),
            ResultMetric(label: 'Total Run', value: UnitHelper.formatLength(totalRunM, system)),
            ResultMetric(label: 'Stringer / Slope', value: UnitHelper.formatLength(slopeLenM, system)),
            ResultMetric(label: 'Slope Angle', value: '${angleDeg.toStringAsFixed(1)}°'),
            ResultMetric(label: 'RCC Concrete Vol', value: UnitHelper.formatVolume(totalVolM3, system)),
            ResultMetric(label: 'Cement (M20)', value: '$cementBags bags'),
          ],
          notes: const ['Waist slab + triangular steps volume included.', 'Check local building codes for headroom and landing requirements.'],
        );
      },
    ),

    // 4. Brick Wall & Mortar
    CalculatorSpec(
      id: 'brick_wall',
      title: 'Brick Wall & Mortar',
      subtitle: 'Brick count, mortar volume, cement bags & sand for walls',
      category: CalculatorCategory.masonry,
      icon: Icons.grid_view_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Wall Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 10, defaultImperial: 30),
        CalculatorField(key: 'height', label: 'Wall Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 3, defaultImperial: 10),
        CalculatorField(
          key: 'thickness',
          label: 'Wall Thickness',
          defaultOption: '230',
          options: [
            CalculatorOption(value: '115', label: 'Half Brick (115 mm / 4.5")'),
            CalculatorOption(value: '230', label: 'Full Brick (230 mm / 9")'),
            CalculatorOption(value: '345', label: '1.5 Brick (345 mm / 13.5")'),
          ],
        ),
        CalculatorField(
          key: 'ratio',
          label: 'Mortar Ratio',
          defaultOption: '1:5',
          options: [
            CalculatorOption(value: '1:4', label: '1:4 (Rich / Load-bearing)'),
            CalculatorOption(value: '1:5', label: '1:5 (Standard)'),
            CalculatorOption(value: '1:6', label: '1:6 (Partition Wall)'),
          ],
        ),
        CalculatorField(key: 'deduct', label: 'Openings Deduction', unitMetric: '%', unitImperial: '%', defaultMetric: 10, defaultImperial: 10),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final h = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final thkMm = double.tryParse(_str(inputs, 'thickness', '230')) ?? 230;
        final deduct = (_num(inputs, 'deduct', 10) / 100.0).clamp(0.0, 0.95);
        final ratio = _parseMortar(_str(inputs, 'ratio', '1:5'));

        final netWallVol = math.max(0.0, l * h * (thkMm / 1000.0) * (1 - deduct));
        // Standard modular brick with 10mm mortar joint: 200x100x100mm = 0.002 m3 => 500 bricks/m3
        const brickWithMortarM3 = 0.20 * 0.10 * 0.10;
        const brickOnlyM3 = 0.19 * 0.09 * 0.09;
        final bricks = (netWallVol / brickWithMortarM3).ceil();
        final bricksWithWaste = (bricks * 1.05).ceil();

        final wetMortarM3 = math.max(0.0, netWallVol - bricks * brickOnlyM3);
        final dryMortarM3 = wetMortarM3 * 1.33;
        final parts = ratio.c + ratio.s;
        final cementBags = ((dryMortarM3 * (ratio.c / parts) * 1440) / 50).ceil();
        final sandM3 = dryMortarM3 * (ratio.s / parts);

        return CalculationOutput(
          primaryTitle: 'Total Bricks (incl. 5% wastage)',
          primaryValue: '${UnitHelper.formatNumber(bricksWithWaste.toDouble(), decimals: 0)} bricks',
          primarySubtitle: 'Net exact: ${UnitHelper.formatNumber(bricks.toDouble(), decimals: 0)} • Wall Vol: ${UnitHelper.formatVolume(netWallVol, system)}',
          diagramType: 'wall',
          diagramData: {'l': _num(inputs, 'length'), 'h': _num(inputs, 'height')},
          metrics: [
            ResultMetric(label: 'Wall Area (Net)', value: UnitHelper.formatArea(l * h * (1 - deduct), system)),
            ResultMetric(label: 'Cement (50 kg)', value: '$cementBags bags'),
            ResultMetric(label: 'Sand Required', value: UnitHelper.formatVolume(sandM3, system)),
            ResultMetric(label: 'Dry Mortar Vol', value: UnitHelper.formatVolume(dryMortarM3, system)),
          ],
          breakdown: [
            BreakdownItem(label: 'Bricks', value: '$bricksWithWaste pcs', fraction: 0.77, color: const Color(0xFFDC2626)),
            BreakdownItem(label: 'Mortar (C+S)', value: UnitHelper.formatVolume(wetMortarM3, system), fraction: 0.23, color: const Color(0xFF64748B)),
          ],
          notes: const ['Based on standard modular brick (190×90×90 mm) with 10 mm mortar joint.', 'Dry mortar factor of 1.33 applied.'],
        );
      },
    ),

    // 5. Concrete Block (CMU) Wall
    CalculatorSpec(
      id: 'block_wall',
      title: 'Concrete Block (CMU)',
      subtitle: 'Hollow/solid concrete blocks, mortar cement & sand',
      category: CalculatorCategory.masonry,
      icon: Icons.view_module_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Wall Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 10, defaultImperial: 32),
        CalculatorField(key: 'height', label: 'Wall Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 3, defaultImperial: 8),
        CalculatorField(key: 'blockL', label: 'Block Length', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 400, defaultImperial: 16),
        CalculatorField(key: 'blockH', label: 'Block Height', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 200, defaultImperial: 8),
        CalculatorField(key: 'waste', label: 'Waste Factor', unitMetric: '%', unitImperial: '%', defaultMetric: 5, defaultImperial: 5),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final h = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final bl = UnitHelper.smallLengthToMeters(_num(inputs, 'blockL'), system) + 0.01;
        final bh = UnitHelper.smallLengthToMeters(_num(inputs, 'blockH'), system) + 0.01;
        final waste = _num(inputs, 'waste', 5) / 100.0;

        final wallArea = l * h;
        final blocks = ((wallArea / math.max(0.001, bl * bh)) * (1 + waste)).ceil();
        final mortarM3 = wallArea * 0.018 * 1.33;
        final cementBags = ((mortarM3 * (1 / 6) * 1440) / 50).ceil();
        final sandM3 = mortarM3 * (5 / 6);

        return CalculationOutput(
          primaryTitle: 'Concrete Blocks Needed',
          primaryValue: '${UnitHelper.formatNumber(blocks.toDouble(), decimals: 0)} blocks',
          primarySubtitle: 'Wall Area: ${UnitHelper.formatArea(wallArea, system)}',
          diagramType: 'wall',
          diagramData: {'l': _num(inputs, 'length'), 'h': _num(inputs, 'height')},
          metrics: [
            ResultMetric(label: 'Mortar Cement', value: '$cementBags bags', subtitle: '1:5 mortar mix'),
            ResultMetric(label: 'Mortar Sand', value: UnitHelper.formatVolume(sandM3, system)),
            ResultMetric(label: 'Courses High', value: '${(h / math.max(0.05, bh)).ceil()} courses'),
            ResultMetric(label: 'Blocks / Course', value: '${(l / math.max(0.05, bl)).ceil()} blocks'),
          ],
        );
      },
    ),

    // 6. Plastering Calculator
    CalculatorSpec(
      id: 'plaster',
      title: 'Plastering Estimator',
      subtitle: 'Cement & sand required for wall or ceiling plaster',
      category: CalculatorCategory.finishing,
      icon: Icons.format_paint_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Wall Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 12, defaultImperial: 40),
        CalculatorField(key: 'height', label: 'Wall Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 3, defaultImperial: 10),
        CalculatorField(key: 'thickness', label: 'Plaster Thickness', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 12, defaultImperial: 0.5),
        CalculatorField(
          key: 'ratio',
          label: 'Mix Ratio',
          defaultOption: '1:4',
          options: [
            CalculatorOption(value: '1:3', label: '1:3 (Ceiling / Rich)'),
            CalculatorOption(value: '1:4', label: '1:4 (Internal Wall)'),
            CalculatorOption(value: '1:5', label: '1:5 (External Wall)'),
            CalculatorOption(value: '1:6', label: '1:6 (Rough Coat)'),
          ],
        ),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final h = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final t = UnitHelper.smallLengthToMeters(_num(inputs, 'thickness'), system);
        final ratio = _parseMortar(_str(inputs, 'ratio', '1:4'));

        final area = l * h;
        final wetVol = area * t;
        final dryVol = wetVol * 1.33 * 1.20; // 20% for joints/uneven surface + 33% dry
        final parts = ratio.c + ratio.s;
        final cementKg = dryVol * (ratio.c / parts) * 1440;
        final cementBags = (cementKg / 50).ceil();
        final sandM3 = dryVol * (ratio.s / parts);

        return CalculationOutput(
          primaryTitle: 'Cement Required (50 kg bags)',
          primaryValue: '$cementBags bags',
          primarySubtitle: 'Plaster Area: ${UnitHelper.formatArea(area, system)}',
          metrics: [
            ResultMetric(label: 'Cement Weight', value: UnitHelper.formatWeight(cementKg, system)),
            ResultMetric(label: 'Sand Required', value: UnitHelper.formatVolume(sandM3, system)),
            ResultMetric(label: 'Wet Mortar Vol', value: UnitHelper.formatVolume(wetVol, system)),
            ResultMetric(label: 'Dry Mortar Vol', value: UnitHelper.formatVolume(dryVol, system)),
          ],
          breakdown: [
            BreakdownItem(label: 'Cement', value: '$cementBags bags', fraction: ratio.c / parts, color: const Color(0xFF64748B)),
            BreakdownItem(label: 'Fine Sand', value: UnitHelper.formatVolume(sandM3, system), fraction: ratio.s / parts, color: const Color(0xFFF59E0B)),
          ],
        );
      },
    ),

    // 7. Paint Calculator
    CalculatorSpec(
      id: 'paint',
      title: 'Paint & Primer',
      subtitle: 'Paint liters/gallons, primer & net paintable wall area',
      category: CalculatorCategory.finishing,
      icon: Icons.brush_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Total Wall Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 20, defaultImperial: 60),
        CalculatorField(key: 'height', label: 'Wall Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 3, defaultImperial: 9),
        CalculatorField(key: 'coats', label: 'Number of Coats', defaultMetric: 2, defaultImperial: 2, isInteger: true),
        CalculatorField(key: 'doors', label: 'Doors (deduct)', defaultMetric: 2, defaultImperial: 2, isInteger: true),
        CalculatorField(key: 'windows', label: 'Windows (deduct)', defaultMetric: 3, defaultImperial: 3, isInteger: true),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final h = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final coats = math.max(1, _num(inputs, 'coats', 2).round());
        final doors = _num(inputs, 'doors', 0);
        final wins = _num(inputs, 'windows', 0);

        final grossArea = l * h;
        final deduct = doors * 1.95 + wins * 1.40;
        final netArea = math.max(0.0, grossArea - deduct);
        // ~10 m2 per liter per coat (~350-400 sq ft per gallon)
        final paintLiters = (netArea * coats) / 10.0;
        final primerLiters = netArea / 12.0;
        final paintGal = paintLiters / UnitHelper.litersPerUsGallon;
        final primerGal = primerLiters / UnitHelper.litersPerUsGallon;

        return CalculationOutput(
          primaryTitle: 'Paint Required ($coats Coats)',
          primaryValue: system == UnitSystem.metric
              ? '${paintLiters.ceil()} Liters'
              : '${paintGal.ceil()} US Gal',
          primarySubtitle: 'Exact: ${system == UnitSystem.metric ? "${paintLiters.toStringAsFixed(1)} L" : "${paintGal.toStringAsFixed(1)} gal"}',
          metrics: [
            ResultMetric(label: 'Net Paint Area', value: UnitHelper.formatArea(netArea, system)),
            ResultMetric(label: 'Primer (1 Coat)', value: system == UnitSystem.metric ? '${primerLiters.ceil()} L' : '${primerGal.ceil()} gal'),
            ResultMetric(
              label: 'Putty Est.',
              value: UnitHelper.formatWeight(netArea * 0.5, system),
              subtitle: system == UnitSystem.metric ? '~0.5 kg/m²' : '~0.1 lb/ft²',
            ),
            ResultMetric(label: 'Openings Deducted', value: UnitHelper.formatArea(deduct, system)),
          ],
        );
      },
    ),

    // 8. Floor & Wall Tiles
    CalculatorSpec(
      id: 'tiles',
      title: 'Tiles & Flooring',
      subtitle: 'Tile count, boxes, wastage & bedding mortar estimate',
      category: CalculatorCategory.finishing,
      icon: Icons.grid_on_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Room Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 5, defaultImperial: 16),
        CalculatorField(key: 'width', label: 'Room Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 4, defaultImperial: 12),
        CalculatorField(key: 'tileL', label: 'Tile Length', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 600, defaultImperial: 24),
        CalculatorField(key: 'tileW', label: 'Tile Width', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 600, defaultImperial: 24),
        CalculatorField(key: 'waste', label: 'Cutting Waste', unitMetric: '%', unitImperial: '%', defaultMetric: 10, defaultImperial: 10),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final w = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final tl = UnitHelper.smallLengthToMeters(_num(inputs, 'tileL'), system);
        final tw = UnitHelper.smallLengthToMeters(_num(inputs, 'tileW'), system);
        final waste = _num(inputs, 'waste', 10) / 100.0;

        final roomArea = l * w;
        final tileArea = math.max(0.0001, tl * tw);
        final netTiles = (roomArea / tileArea).ceil();
        final totalTiles = (netTiles * (1 + waste)).ceil();
        final boxes = (totalTiles / 4).ceil();
        final adhesiveBags = (roomArea / 4.5).ceil(); // 20kg bag covers ~4.5 m2

        return CalculationOutput(
          primaryTitle: 'Total Tiles (incl. waste)',
          primaryValue: '$totalTiles tiles',
          primarySubtitle: 'Net: $netTiles tiles • Room Area: ${UnitHelper.formatArea(roomArea, system)}',
          metrics: [
            ResultMetric(label: 'Area w/ Waste', value: UnitHelper.formatArea(roomArea * (1 + waste), system)),
            ResultMetric(label: 'Est. Boxes (4/box)', value: '$boxes boxes'),
            ResultMetric(label: 'Tile Adhesive (20kg)', value: '$adhesiveBags bags'),
            ResultMetric(label: 'Grout Est.', value: UnitHelper.formatWeight(roomArea * 0.4, system)),
          ],
        );
      },
    ),

    // 9. Drywall / Gypsum Board
    CalculatorSpec(
      id: 'drywall',
      title: 'Drywall & Gypsum',
      subtitle: '4×8 & 4×12 sheets, joint compound & drywall screws',
      category: CalculatorCategory.finishing,
      icon: Icons.dashboard_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Room Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 5, defaultImperial: 16),
        CalculatorField(key: 'width', label: 'Room Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 4, defaultImperial: 12),
        CalculatorField(key: 'height', label: 'Ceiling Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 2.7, defaultImperial: 8),
        CalculatorField(key: 'doors', label: 'Doors', defaultMetric: 1, defaultImperial: 1, isInteger: true),
        CalculatorField(key: 'windows', label: 'Windows', defaultMetric: 2, defaultImperial: 2, isInteger: true),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final w = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final h = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final deduct = _num(inputs, 'doors', 0) * 1.95 + _num(inputs, 'windows', 0) * 1.4;

        final netArea = math.max(0.0, 2 * (l + w) * h + l * w - deduct);
        final withWaste = netArea * 1.10;
        const sheet4x8M2 = 2.9729;
        const sheet4x12M2 = 4.4593;
        final s8 = (withWaste / sheet4x8M2).ceil();
        final s12 = (withWaste / sheet4x12M2).ceil();
        final screws = s8 * 32;

        return CalculationOutput(
          primaryTitle: '4×8 Drywall Sheets (Walls + Ceiling)',
          primaryValue: '$s8 sheets',
          primarySubtitle: 'Or $s12 sheets of 4×12 (incl. 10% waste)',
          metrics: [
            ResultMetric(label: 'Net Surface Area', value: UnitHelper.formatArea(netArea, system)),
            ResultMetric(label: 'Drywall Screws', value: '$screws pcs'),
            ResultMetric(
              label: 'Joint Compound',
              value: system == UnitSystem.metric
                  ? '${(withWaste / 9.3 * UnitHelper.litersPerUsGallon).ceil()} L'
                  : '${(withWaste / 9.3).ceil()} gal',
            ),
            ResultMetric(label: 'Joint Tape', value: UnitHelper.formatLength(s8 * 3.7, system)),
          ],
        );
      },
    ),

    // 10. Steel Rebar Weight
    CalculatorSpec(
      id: 'rebar_weight',
      title: 'Steel Rebar Weight',
      subtitle: 'D²/162.2 rebar unit weight, total tonnage & cost',
      category: CalculatorCategory.steel,
      icon: Icons.linear_scale_rounded,
      fields: const [
        CalculatorField(key: 'dia', label: 'Bar Diameter', unitMetric: 'mm', unitImperial: 'mm', defaultMetric: 12, defaultImperial: 12),
        CalculatorField(key: 'length', label: 'Length per Bar', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 12, defaultImperial: 20),
        CalculatorField(key: 'qty', label: 'Number of Bars', defaultMetric: 25, defaultImperial: 25, isInteger: true),
        CalculatorField(key: 'price', label: 'Price per kg', unitMetric: '\$/kg', unitImperial: '\$/kg', defaultMetric: 0.95, defaultImperial: 0.95),
      ],
      calculate: (inputs, system) {
        final d = _num(inputs, 'dia', 12);
        final lenM = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final qty = math.max(1, _num(inputs, 'qty', 1).round());
        final price = _num(inputs, 'price', 0);

        final unitKgPerM = (d * d) / 162.2;
        final singleKg = unitKgPerM * lenM;
        final totalKg = singleKg * qty;
        final tons = totalKg / 1000.0;
        final cost = totalKg * price;

        final cur = _cur(inputs);
        final unitWeightText = system == UnitSystem.metric
            ? '${unitKgPerM.toStringAsFixed(3)} kg/m'
            : '${(unitKgPerM / UnitHelper.kgPerPound * UnitHelper.metersPerFoot).toStringAsFixed(3)} lb/ft';
        final stdBarLenM = system == UnitSystem.metric ? 12.0 : 20.0 * UnitHelper.metersPerFoot;
        final tonText = system == UnitSystem.metric
            ? '${tons.toStringAsFixed(3)} Metric Tons'
            : '${(totalKg / UnitHelper.kgPerPound / 2000.0).toStringAsFixed(3)} US Tons';

        return CalculationOutput(
          primaryTitle: 'Total Rebar Weight',
          primaryValue: UnitHelper.formatWeight(totalKg, system),
          primarySubtitle: '$tonText • Est. $cur${UnitHelper.formatNumber(cost)}',
          metrics: [
            ResultMetric(label: 'Unit Weight', value: unitWeightText),
            ResultMetric(label: 'Weight per Bar', value: UnitHelper.formatWeight(singleKg, system)),
            ResultMetric(label: 'Total Length', value: UnitHelper.formatLength(lenM * qty, system)),
            ResultMetric(
              label: system == UnitSystem.metric ? '12m Bars (~)' : '20ft Bars (~)',
              value: '${(lenM * qty / stdBarLenM).ceil()} bars',
            ),
          ],
          notes: const ['Formula: Weight (kg/m) = D² / 162.2 (steel density 7,850 kg/m³).'],
        );
      },
    ),

    // 11. Structural Steel Shapes
    CalculatorSpec(
      id: 'steel_sections',
      title: 'Steel Section Weight',
      subtitle: 'Weight of Round, Square, Flat Bar, Hollow Pipe & Angle',
      category: CalculatorCategory.steel,
      icon: Icons.architecture_rounded,
      fields: [
        const CalculatorField(
          key: 'shape',
          label: 'Section Type',
          defaultOption: 'pipe',
          options: [
            CalculatorOption(value: 'round', label: 'Round Bar'),
            CalculatorOption(value: 'square', label: 'Square Bar'),
            CalculatorOption(value: 'flat', label: 'Flat Bar'),
            CalculatorOption(value: 'pipe', label: 'Round Pipe / Tube'),
          ],
        ),
        CalculatorField(
          key: 'a',
          label: 'Outer Dia / Width',
          unitMetric: 'mm',
          unitImperial: 'in',
          defaultMetric: 60,
          defaultImperial: 2.5,
          dynamicLabel: (inputs) {
            switch (inputs['shape']) {
              case 'round':
                return 'Bar Diameter';
              case 'square':
                return 'Side Width';
              case 'flat':
                return 'Flat Width';
              default:
                return 'Outer Diameter';
            }
          },
        ),
        CalculatorField(
          key: 'b',
          label: 'Wall Thickness',
          unitMetric: 'mm',
          unitImperial: 'in',
          defaultMetric: 4,
          defaultImperial: 0.25,
          visibleWhen: (inputs) =>
              inputs['shape'] == 'flat' || inputs['shape'] == 'pipe' || inputs['shape'] == null,
          dynamicLabel: (inputs) =>
              inputs['shape'] == 'flat' ? 'Bar Thickness' : 'Wall Thickness',
        ),
        const CalculatorField(key: 'length', label: 'Total Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 6, defaultImperial: 20),
        const CalculatorField(key: 'qty', label: 'Pieces', defaultMetric: 5, defaultImperial: 5, isInteger: true),
      ],
      calculate: (inputs, system) {
        final shape = _str(inputs, 'shape', 'pipe');
        final a = UnitHelper.smallLengthToMeters(_num(inputs, 'a'), system);
        final b = UnitHelper.smallLengthToMeters(_num(inputs, 'b'), system);
        final lenM = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final qty = math.max(1, _num(inputs, 'qty', 1).round());

        double areaM2;
        if (shape == 'round') {
          areaM2 = math.pi * (a / 2) * (a / 2);
        } else if (shape == 'square') {
          areaM2 = a * a;
        } else if (shape == 'flat') {
          areaM2 = a * b;
        } else {
          final innerR = math.max(0.0, (a / 2) - b);
          areaM2 = math.pi * ((a / 2) * (a / 2) - innerR * innerR);
        }

        final kgPerM = areaM2 * 7850.0;
        final totalKg = kgPerM * lenM * qty;

        final unitWtText = system == UnitSystem.metric
            ? '${kgPerM.toStringAsFixed(2)} kg/m'
            : '${(kgPerM / UnitHelper.kgPerPound * UnitHelper.metersPerFoot).toStringAsFixed(2)} lb/ft';
        final crossSecText = system == UnitSystem.metric
            ? '${(areaM2 * 1e6).toStringAsFixed(1)} mm²'
            : '${(areaM2 / (0.0254 * 0.0254)).toStringAsFixed(2)} in²';
        final tonLabel = system == UnitSystem.metric ? 'Metric Tons' : 'US Short Tons';
        final tonVal = system == UnitSystem.metric
            ? '${(totalKg / 1000).toStringAsFixed(3)} t'
            : '${(totalKg / UnitHelper.kgPerPound / 2000.0).toStringAsFixed(3)} t';

        return CalculationOutput(
          primaryTitle: 'Total Steel Weight ($qty pcs)',
          primaryValue: UnitHelper.formatWeight(totalKg, system),
          primarySubtitle: 'Unit Weight: $unitWtText',
          metrics: [
            ResultMetric(label: 'Cross-Section', value: crossSecText),
            ResultMetric(label: 'Per Piece', value: UnitHelper.formatWeight(kgPerM * lenM, system)),
            ResultMetric(label: tonLabel, value: tonVal),
            ResultMetric(
              label: 'Density Used',
              value: system == UnitSystem.metric ? '7,850 kg/m³' : '490 lb/ft³',
            ),
          ],
        );
      },
    ),

    // 12. Slab Rebar Mesh
    CalculatorSpec(
      id: 'slab_rebar',
      title: 'Slab Rebar Mesh',
      subtitle: 'Main & distribution bars count, cutting length & steel weight',
      category: CalculatorCategory.steel,
      icon: Icons.grid_4x4_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Slab Length (Long)', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 6, defaultImperial: 20),
        CalculatorField(key: 'width', label: 'Slab Width (Short)', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 4, defaultImperial: 14),
        CalculatorField(key: 'mainDia', label: 'Main Bar Dia', unitMetric: 'mm', unitImperial: 'mm', defaultMetric: 10, defaultImperial: 10),
        CalculatorField(key: 'mainSpc', label: 'Main Bar Spacing', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 150, defaultImperial: 6),
        CalculatorField(key: 'distDia', label: 'Dist. Bar Dia', unitMetric: 'mm', unitImperial: 'mm', defaultMetric: 8, defaultImperial: 8),
        CalculatorField(key: 'distSpc', label: 'Dist. Bar Spacing', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 200, defaultImperial: 8),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final w = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final mainDia = _num(inputs, 'mainDia', 10);
        final mainSpc = math.max(0.05, UnitHelper.smallLengthToMeters(_num(inputs, 'mainSpc'), system));
        final distDia = _num(inputs, 'distDia', 8);
        final distSpc = math.max(0.05, UnitHelper.smallLengthToMeters(_num(inputs, 'distSpc'), system));

        final hasArea = l > 0 && w > 0;
        final mainCount = hasArea ? (l / mainSpc).floor() + 1 : 0;
        final distCount = hasArea ? (w / distSpc).floor() + 1 : 0;
        final mainLenM = hasArea ? mainCount * math.max(0.0, w - 0.05) : 0.0;
        final distLenM = hasArea ? distCount * math.max(0.0, l - 0.05) : 0.0;

        final mainKg = mainLenM * (mainDia * mainDia / 162.2);
        final distKg = distLenM * (distDia * distDia / 162.2);
        final totalKg = (mainKg + distKg) * 1.05; // 5% lap/wastage
        final areaM2 = l * w;
        final intensityText = system == UnitSystem.metric
            ? '${(areaM2 > 0 ? totalKg / areaM2 : 0.0).toStringAsFixed(1)} kg/m²'
            : '${(areaM2 > 0 ? (totalKg / UnitHelper.kgPerPound) / (areaM2 / UnitHelper.sqMetersPerSqFoot) : 0.0).toStringAsFixed(2)} lb/ft²';

        return CalculationOutput(
          primaryTitle: 'Total Slab Steel (incl. 5% lap)',
          primaryValue: UnitHelper.formatWeight(totalKg, system),
          primarySubtitle: 'Main: $mainCount bars • Dist: $distCount bars',
          metrics: [
            ResultMetric(label: 'Main Steel (${mainDia.round()} mm)', value: UnitHelper.formatWeight(mainKg, system), subtitle: '$mainCount pcs'),
            ResultMetric(label: 'Dist Steel (${distDia.round()} mm)', value: UnitHelper.formatWeight(distKg, system), subtitle: '$distCount pcs'),
            ResultMetric(label: 'Steel / Area', value: intensityText),
            ResultMetric(label: 'Binding Wire', value: UnitHelper.formatWeight(totalKg * 0.01, system)),
          ],
          breakdown: [
            BreakdownItem(label: 'Main Bars', value: UnitHelper.formatWeight(mainKg, system), fraction: mainKg / math.max(1, mainKg + distKg), color: const Color(0xFF2563EB)),
            BreakdownItem(label: 'Distribution', value: UnitHelper.formatWeight(distKg, system), fraction: distKg / math.max(1, mainKg + distKg), color: const Color(0xFF64748B)),
          ],
        );
      },
    ),

    // 13. RCC Beam Concrete & Steel
    CalculatorSpec(
      id: 'rcc_beam',
      title: 'RCC Beam Estimator',
      subtitle: 'Concrete volume, longitudinal bars & stirrups weight',
      category: CalculatorCategory.rcc,
      icon: Icons.view_stream_rounded,
      fields: const [
        CalculatorField(key: 'span', label: 'Beam Span', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 5, defaultImperial: 16),
        CalculatorField(key: 'width', label: 'Beam Width', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 230, defaultImperial: 9),
        CalculatorField(key: 'depth', label: 'Beam Depth', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 450, defaultImperial: 18),
        CalculatorField(key: 'barDia', label: 'Main Bar Dia', unitMetric: 'mm', unitImperial: 'mm', defaultMetric: 16, defaultImperial: 16),
        CalculatorField(key: 'barCount', label: 'Total Main Bars', defaultMetric: 4, defaultImperial: 4, isInteger: true),
        CalculatorField(key: 'stirSpc', label: 'Stirrup Spacing (8mm)', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 150, defaultImperial: 6),
      ],
      calculate: (inputs, system) {
        final span = UnitHelper.lengthToMeters(_num(inputs, 'span'), system);
        final w = UnitHelper.smallLengthToMeters(_num(inputs, 'width'), system);
        final d = UnitHelper.smallLengthToMeters(_num(inputs, 'depth'), system);
        final barDia = _num(inputs, 'barDia', 16);
        final barCount = math.max(2, _num(inputs, 'barCount', 4).round());
        final stirSpc = math.max(0.05, UnitHelper.smallLengthToMeters(_num(inputs, 'stirSpc'), system));

        final hasBeam = span > 0 && w > 0 && d > 0;
        final volM3 = hasBeam ? span * w * d : 0.0;
        final cementBags = ((volM3 * 1.54 * (1 / 5.5) * 1440) / 50).ceil();
        final mainKg = hasBeam ? barCount * span * (barDia * barDia / 162.2) : 0.0;
        final stirCount = hasBeam ? (span / stirSpc).floor() + 1 : 0;
        final stirPerim = 2 * (math.max(0.05, w - 0.05) + math.max(0.05, d - 0.05)) + 0.16;
        final stirKg = hasBeam ? stirCount * stirPerim * (64 / 162.2) : 0.0; // 8mm stirrup
        final totalSteel = mainKg + stirKg;

        return CalculationOutput(
          primaryTitle: 'Beam Concrete & Total Steel',
          primaryValue: '${UnitHelper.formatVolume(volM3, system)} • ${UnitHelper.formatWeight(totalSteel, system)}',
          primarySubtitle: '$barCount × ${barDia.round()}mm bars + $stirCount stirrups (8mm)',
          diagramType: 'beam',
          diagramData: {'span': _num(inputs, 'span')},
          metrics: [
            ResultMetric(label: 'Main Bars Weight', value: UnitHelper.formatWeight(mainKg, system)),
            ResultMetric(label: 'Stirrups Weight', value: UnitHelper.formatWeight(stirKg, system), subtitle: '$stirCount pcs'),
            ResultMetric(label: 'Cement (M20)', value: '$cementBags bags'),
            ResultMetric(label: 'Formwork Area', value: UnitHelper.formatArea((w + 2 * d) * span, system)),
          ],
        );
      },
    ),

    // 14. Isolated Footing
    CalculatorSpec(
      id: 'rcc_footing',
      title: 'Isolated Footing',
      subtitle: 'Foundation pad concrete, excavation & mesh steel',
      category: CalculatorCategory.rcc,
      icon: Icons.foundation_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Footing Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 1.5, defaultImperial: 5),
        CalculatorField(key: 'width', label: 'Footing Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 1.5, defaultImperial: 5),
        CalculatorField(key: 'depth', label: 'Pad Thickness', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 450, defaultImperial: 18),
        CalculatorField(key: 'count', label: 'No. of Footings', defaultMetric: 8, defaultImperial: 8, isInteger: true),
        CalculatorField(key: 'barDia', label: 'Rebar Dia (150mm OC)', unitMetric: 'mm', unitImperial: 'mm', defaultMetric: 12, defaultImperial: 12),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final w = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final d = UnitHelper.smallLengthToMeters(_num(inputs, 'depth'), system);
        final count = math.max(1, _num(inputs, 'count', 1).round());
        final dia = _num(inputs, 'barDia', 12);

        final totalVol = l * w * d * count;
        final cementBags = ((totalVol * 1.54 * (1 / 5.5) * 1440) / 50).ceil();
        final barsX = (w / 0.15).floor() + 1;
        final barsY = (l / 0.15).floor() + 1;
        final steelPerFooting = (barsX * l + barsY * w) * (dia * dia / 162.2);
        final totalSteel = steelPerFooting * count;

        return CalculationOutput(
          primaryTitle: 'Total Concrete ($count Footings)',
          primaryValue: UnitHelper.formatVolume(totalVol, system),
          primarySubtitle: 'Total Steel: ${UnitHelper.formatWeight(totalSteel, system)}',
          diagramType: 'slab',
          diagramData: {'l': _num(inputs, 'length'), 'w': _num(inputs, 'width'), 't': _num(inputs, 'depth')},
          metrics: [
            ResultMetric(label: 'Cement (M20)', value: '$cementBags bags'),
            ResultMetric(label: 'Steel / Footing', value: UnitHelper.formatWeight(steelPerFooting, system)),
            ResultMetric(label: 'PCC Bed (100mm)', value: UnitHelper.formatVolume((l + 0.2) * (w + 0.2) * 0.1 * count, system)),
            ResultMetric(label: 'Bearing Area', value: UnitHelper.formatArea(l * w * count, system)),
          ],
        );
      },
    ),

    // 15. Roof Pitch & Shingles
    CalculatorSpec(
      id: 'roof_pitch',
      title: 'Roof Pitch & Shingles',
      subtitle: 'Rafter length, pitch angle, ridge rise & roofing squares',
      category: CalculatorCategory.rcc,
      icon: Icons.roofing_rounded,
      fields: const [
        CalculatorField(key: 'span', label: 'Building Span', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 8.5, defaultImperial: 28),
        CalculatorField(key: 'length', label: 'Ridge Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 12, defaultImperial: 40),
        CalculatorField(key: 'pitch', label: 'Pitch (X / 12)', unitMetric: '/12', unitImperial: '/12', defaultMetric: 6, defaultImperial: 6),
        CalculatorField(key: 'overhang', label: 'Eave Overhang', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 300, defaultImperial: 12),
        CalculatorField(key: 'waste', label: 'Waste Factor', unitMetric: '%', unitImperial: '%', defaultMetric: 10, defaultImperial: 10),
      ],
      calculate: (inputs, system) {
        final spanM = UnitHelper.lengthToMeters(_num(inputs, 'span'), system);
        final lenM = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final pitch = _num(inputs, 'pitch', 6);
        final overM = UnitHelper.smallLengthToMeters(_num(inputs, 'overhang'), system);
        final waste = _num(inputs, 'waste', 10) / 100.0;

        final halfSpan = spanM / 2;
        final factor = math.sqrt(144 + pitch * pitch) / 12.0;
        final angle = math.atan(pitch / 12.0) * 180 / math.pi;
        final rafterM = (halfSpan + overM) * factor;
        final riseM = halfSpan * (pitch / 12.0);
        final areaM2 = 2 * rafterM * lenM;
        final areaSqFt = (areaM2 * (1 + waste)) / UnitHelper.sqMetersPerSqFoot;
        final squares = areaSqFt / 100.0;
        final bundles = (squares * 3).ceil();

        return CalculationOutput(
          primaryTitle: 'Rafter Length (with Overhang)',
          primaryValue: UnitHelper.formatLength(rafterM, system),
          primarySubtitle: 'Pitch: ${pitch.toStringAsFixed(1)}/12 (${angle.toStringAsFixed(1)}°) • Factor ×${factor.toStringAsFixed(3)}',
          diagramType: 'roof',
          diagramData: {'pitch': pitch, 'angle': angle},
          metrics: [
            ResultMetric(label: 'Ridge Rise', value: UnitHelper.formatLength(riseM, system)),
            ResultMetric(label: 'Total Roof Area', value: UnitHelper.formatArea(areaM2, system)),
            ResultMetric(label: 'Roofing Squares', value: '${squares.toStringAsFixed(1)} sq', subtitle: 'incl. waste'),
            ResultMetric(label: 'Shingle Bundles', value: '$bundles bundles', subtitle: '3 bundles / sq'),
          ],
        );
      },
    ),

    // 16. Timber Wall Framing
    CalculatorSpec(
      id: 'wall_framing',
      title: 'Wall Framing & Studs',
      subtitle: 'Studs, top/bottom plates & 4×8 sheathing sheets',
      category: CalculatorCategory.rcc,
      icon: Icons.carpenter_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Wall Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 7.3, defaultImperial: 24),
        CalculatorField(key: 'height', label: 'Wall Height', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 2.4, defaultImperial: 8),
        CalculatorField(
          key: 'oc',
          label: 'Stud Spacing (OC)',
          defaultOption: '16',
          options: [
            CalculatorOption(value: '12', label: '12" OC (305 mm)'),
            CalculatorOption(value: '16', label: '16" OC (406 mm)'),
            CalculatorOption(value: '24', label: '24" OC (610 mm)'),
          ],
        ),
        CalculatorField(key: 'extra', label: 'Corners / Openings Studs', defaultMetric: 4, defaultImperial: 4, isInteger: true),
      ],
      calculate: (inputs, system) {
        final lenM = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final htM = UnitHelper.lengthToMeters(_num(inputs, 'height'), system);
        final ocIn = double.tryParse(_str(inputs, 'oc', '16')) ?? 16;
        final extra = _num(inputs, 'extra', 4).round();

        final hasWall = lenM > 0 && htM > 0;
        final ocM = ocIn * 0.0254;
        final studs = hasWall ? (lenM / ocM).ceil() + 1 + extra : 0;
        final platesM = hasWall ? lenM * 3 : 0.0; // Double top + single bottom
        final totalTimberM = hasWall ? studs * htM + platesM : 0.0;
        final sheets = hasWall ? ((lenM * htM) / 2.9729).ceil() : 0;

        return CalculationOutput(
          primaryTitle: 'Wall Studs Needed',
          primaryValue: '$studs studs',
          primarySubtitle: '+10% spare: ${(studs * 1.1).ceil()} studs @ ${ocIn.round()}" OC',
          metrics: [
            ResultMetric(label: 'Plates (3×)', value: UnitHelper.formatLength(platesM, system)),
            ResultMetric(label: 'Total Linear Lumber', value: UnitHelper.formatLength(totalTimberM, system)),
            ResultMetric(label: '4×8 Sheathing', value: '$sheets sheets'),
            ResultMetric(label: 'Wall Area', value: UnitHelper.formatArea(lenM * htM, system)),
          ],
        );
      },
    ),

    // 17. Excavation & Earthwork
    CalculatorSpec(
      id: 'excavation',
      title: 'Excavation & Fill',
      subtitle: 'Bank volume, swell factor & dump truck loads',
      category: CalculatorCategory.earthwork,
      icon: Icons.terrain_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Pit Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 12, defaultImperial: 40),
        CalculatorField(key: 'width', label: 'Pit Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 8, defaultImperial: 25),
        CalculatorField(key: 'depth', label: 'Excavation Depth', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 2, defaultImperial: 6),
        CalculatorField(key: 'swell', label: 'Soil Swell Factor', unitMetric: '%', unitImperial: '%', defaultMetric: 25, defaultImperial: 25),
        CalculatorField(key: 'truck', label: 'Truck Capacity', unitMetric: 'm³', unitImperial: 'yd³', defaultMetric: 10, defaultImperial: 12),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final w = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final d = UnitHelper.lengthToMeters(_num(inputs, 'depth'), system);
        final swell = _num(inputs, 'swell', 25) / 100.0;
        final truckCapM3 = system == UnitSystem.metric
            ? math.max(1.0, _num(inputs, 'truck', 10))
            : math.max(1.0, _num(inputs, 'truck', 12)) * UnitHelper.cubicMetersPerCubicYard;

        final bankM3 = l * w * d;
        final looseM3 = bankM3 * (1 + swell);
        final trucks = (looseM3 / truckCapM3).ceil();
        final weightTons = bankM3 * 1.6; // ~1600 kg/m3 average soil

        return CalculationOutput(
          primaryTitle: 'Bank Excavation Volume',
          primaryValue: UnitHelper.formatVolume(bankM3, system),
          primarySubtitle: 'Loose (with ${(swell * 100).round()}% swell): ${UnitHelper.formatVolume(looseM3, system)}',
          diagramType: 'slab',
          diagramData: {'l': _num(inputs, 'length'), 'w': _num(inputs, 'width'), 't': _num(inputs, 'depth')},
          metrics: [
            ResultMetric(label: 'Dump Truck Loads', value: '$trucks loads'),
            ResultMetric(
              label: 'Est. Soil Weight',
              value: system == UnitSystem.metric
                  ? '${weightTons.toStringAsFixed(1)} t'
                  : '${(weightTons * 1.10231).toStringAsFixed(1)} US tons',
            ),
            ResultMetric(label: 'Pit Footprint', value: UnitHelper.formatArea(l * w, system)),
            ResultMetric(label: 'Loose Volume', value: UnitHelper.formatVolume(looseM3, system)),
          ],
        );
      },
    ),

    // 18. Trench Excavation & Bedding
    CalculatorSpec(
      id: 'trench',
      title: 'Trench & Bedding',
      subtitle: 'Trapezoidal trench volume, pipe bedding & backfill',
      category: CalculatorCategory.earthwork,
      icon: Icons.line_style_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Trench Length', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 30, defaultImperial: 100),
        CalculatorField(key: 'bottomW', label: 'Bottom Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 0.8, defaultImperial: 2.5),
        CalculatorField(key: 'topW', label: 'Top Width', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 1.4, defaultImperial: 4.5),
        CalculatorField(key: 'depth', label: 'Trench Depth', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 1.5, defaultImperial: 5),
        CalculatorField(key: 'pipeDia', label: 'Pipe Diameter', unitMetric: 'mm', unitImperial: 'in', defaultMetric: 200, defaultImperial: 8),
      ],
      calculate: (inputs, system) {
        final l = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final bw = UnitHelper.lengthToMeters(_num(inputs, 'bottomW'), system);
        final tw = UnitHelper.lengthToMeters(_num(inputs, 'topW'), system);
        final d = UnitHelper.lengthToMeters(_num(inputs, 'depth'), system);
        final pipeD = UnitHelper.smallLengthToMeters(_num(inputs, 'pipeDia'), system);

        final trenchVol = ((bw + tw) / 2.0) * d * l;
        final pipeVol = math.pi * (pipeD / 2) * (pipeD / 2) * l;
        final beddingVol = bw * math.min(d, 0.15 + pipeD) * l - pipeVol;
        final backfillVol = math.max(0.0, trenchVol - pipeVol - math.max(0.0, beddingVol));

        return CalculationOutput(
          primaryTitle: 'Total Trench Volume',
          primaryValue: UnitHelper.formatVolume(trenchVol, system),
          primarySubtitle: 'Cross-section: ${UnitHelper.formatArea(((bw + tw) / 2) * d, system)}',
          diagramType: 'trench',
          diagramData: {'top': _num(inputs, 'topW'), 'base': _num(inputs, 'bottomW')},
          metrics: [
            ResultMetric(label: 'Pipe Bedding Sand', value: UnitHelper.formatVolume(math.max(0, beddingVol), system)),
            ResultMetric(label: 'Backfill Required', value: UnitHelper.formatVolume(backfillVol, system)),
            ResultMetric(label: 'Pipe Displacement', value: UnitHelper.formatVolume(pipeVol, system)),
            ResultMetric(label: 'Spoil to Haul', value: UnitHelper.formatVolume(trenchVol - backfillVol, system)),
          ],
        );
      },
    ),

    // 19. Plot & Geometric Area
    CalculatorSpec(
      id: 'area_calc',
      title: 'Plot & Shape Area',
      subtitle: 'Rectangle, Triangle, Circle & Trapezoid in m², ft², Acres',
      category: CalculatorCategory.geometry,
      icon: Icons.square_foot_rounded,
      fields: [
        const CalculatorField(
          key: 'shape',
          label: 'Shape',
          defaultOption: 'rect',
          options: [
            CalculatorOption(value: 'rect', label: 'Rectangle / Square'),
            CalculatorOption(value: 'triangle', label: 'Triangle (Base × Height)'),
            CalculatorOption(value: 'circle', label: 'Circle'),
            CalculatorOption(value: 'trap', label: 'Trapezoid'),
          ],
        ),
        CalculatorField(
          key: 'a',
          label: 'Length',
          unitMetric: 'm',
          unitImperial: 'ft',
          defaultMetric: 15,
          defaultImperial: 50,
          dynamicLabel: (inputs) {
            switch (inputs['shape']) {
              case 'circle':
                return 'Radius';
              case 'triangle':
                return 'Base';
              case 'trap':
                return 'Bottom Side (A)';
              default:
                return 'Length';
            }
          },
        ),
        CalculatorField(
          key: 'b',
          label: 'Width',
          unitMetric: 'm',
          unitImperial: 'ft',
          defaultMetric: 10,
          defaultImperial: 30,
          visibleWhen: (inputs) => inputs['shape'] != 'circle',
          dynamicLabel: (inputs) {
            switch (inputs['shape']) {
              case 'triangle':
                return 'Height';
              case 'trap':
                return 'Top Side (B)';
              default:
                return 'Width';
            }
          },
        ),
        CalculatorField(
          key: 'c',
          label: 'Height',
          unitMetric: 'm',
          unitImperial: 'ft',
          defaultMetric: 8,
          defaultImperial: 25,
          visibleWhen: (inputs) => inputs['shape'] == 'trap',
        ),
      ],
      calculate: (inputs, system) {
        final shape = _str(inputs, 'shape', 'rect');
        final a = UnitHelper.lengthToMeters(_num(inputs, 'a'), system);
        final b = UnitHelper.lengthToMeters(_num(inputs, 'b'), system);
        final c = UnitHelper.lengthToMeters(_num(inputs, 'c'), system);

        double areaM2;
        double perimM;
        if (shape == 'triangle') {
          areaM2 = 0.5 * a * b;
          perimM = a + b + math.sqrt(a * a + b * b);
        } else if (shape == 'circle') {
          areaM2 = math.pi * a * a;
          perimM = 2 * math.pi * a;
        } else if (shape == 'trap') {
          areaM2 = 0.5 * (a + b) * c;
          final side = math.sqrt(math.pow((a - b).abs() / 2, 2) + c * c);
          perimM = a + b + 2 * side;
        } else {
          areaM2 = a * b;
          perimM = 2 * (a + b);
        }

        final sqFt = areaM2 / UnitHelper.sqMetersPerSqFoot;
        final sqYd = sqFt / 9.0;
        final acres = areaM2 / 4046.8564;

        return CalculationOutput(
          primaryTitle: 'Calculated Area',
          primaryValue: UnitHelper.formatArea(areaM2, system),
          primarySubtitle: system == UnitSystem.metric
              ? '${UnitHelper.formatNumber(sqFt, decimals: 1)} ft²'
              : '${UnitHelper.formatNumber(areaM2, decimals: 2)} m²',
          metrics: [
            ResultMetric(
              label: shape == 'triangle' ? 'Right-Tri Perimeter' : 'Perimeter',
              value: UnitHelper.formatLength(perimM, system),
            ),
            ResultMetric(label: 'Square Yards', value: '${UnitHelper.formatNumber(sqYd, decimals: 1)} yd²'),
            ResultMetric(label: 'Acres', value: '${acres.toStringAsFixed(4)} ac'),
            ResultMetric(label: 'Hectares', value: '${(areaM2 / 10000).toStringAsFixed(4)} ha'),
          ],
        );
      },
    ),

    // 20. 3D Volume & Water Tank Capacity
    CalculatorSpec(
      id: 'volume_calc',
      title: 'Tank & 3D Volume',
      subtitle: 'Rectangular, Cylindrical & Cone volume + water capacity',
      category: CalculatorCategory.geometry,
      icon: Icons.water_drop_rounded,
      fields: [
        const CalculatorField(
          key: 'shape',
          label: '3D Shape',
          defaultOption: 'cyl',
          options: [
            CalculatorOption(value: 'rect', label: 'Rectangular Tank / Sump'),
            CalculatorOption(value: 'cyl', label: 'Cylindrical Tank'),
            CalculatorOption(value: 'cone', label: 'Cone / Aggregate Pile'),
          ],
        ),
        CalculatorField(
          key: 'a',
          label: 'Diameter',
          unitMetric: 'm',
          unitImperial: 'ft',
          defaultMetric: 2.5,
          defaultImperial: 8,
          dynamicLabel: (inputs) => inputs['shape'] == 'rect' ? 'Tank Length' : 'Diameter',
        ),
        CalculatorField(
          key: 'b',
          label: 'Height',
          unitMetric: 'm',
          unitImperial: 'ft',
          defaultMetric: 3.0,
          defaultImperial: 10,
          dynamicLabel: (inputs) => inputs['shape'] == 'rect' ? 'Tank Width' : 'Height',
        ),
        CalculatorField(
          key: 'c',
          label: 'Tank Depth',
          unitMetric: 'm',
          unitImperial: 'ft',
          defaultMetric: 2.0,
          defaultImperial: 6,
          visibleWhen: (inputs) => inputs['shape'] == 'rect',
        ),
      ],
      calculate: (inputs, system) {
        final shape = _str(inputs, 'shape', 'cyl');
        final a = UnitHelper.lengthToMeters(_num(inputs, 'a'), system);
        final b = UnitHelper.lengthToMeters(_num(inputs, 'b'), system);
        final c = UnitHelper.lengthToMeters(_num(inputs, 'c'), system);

        double volM3;
        if (shape == 'rect') {
          volM3 = a * b * c;
        } else if (shape == 'cone') {
          volM3 = (1 / 3) * math.pi * (a / 2) * (a / 2) * b;
        } else {
          volM3 = math.pi * (a / 2) * (a / 2) * b;
        }

        final liters = volM3 * 1000.0;
        final gallons = liters / UnitHelper.litersPerUsGallon;
        final ft3 = volM3 / UnitHelper.cubicMetersPerCubicFoot;

        return CalculationOutput(
          primaryTitle: 'Water / Storage Capacity',
          primaryValue: system == UnitSystem.metric
              ? '${UnitHelper.formatNumber(liters, decimals: 0)} Liters'
              : '${UnitHelper.formatNumber(gallons, decimals: 0)} US Gal',
          primarySubtitle: 'Volume: ${UnitHelper.formatVolume(volM3, system)}',
          diagramType: 'tank',
          diagramData: {'a': _num(inputs, 'a'), 'b': _num(inputs, 'b')},
          metrics: [
            ResultMetric(label: 'Cubic Meters', value: '${volM3.toStringAsFixed(2)} m³'),
            ResultMetric(label: 'Cubic Feet', value: '${ft3.toStringAsFixed(1)} ft³'),
            ResultMetric(label: 'US Gallons', value: '${UnitHelper.formatNumber(gallons, decimals: 0)} gal'),
            ResultMetric(
              label: 'Water Weight',
              value: system == UnitSystem.metric
                  ? '${(liters / 1000).toStringAsFixed(2)} t'
                  : UnitHelper.formatWeight(liters, system),
            ),
          ],
        );
      },
    ),

    // 21. Construction Cost Breakdown
    CalculatorSpec(
      id: 'construction_cost',
      title: 'Building Cost Estimator',
      subtitle: 'Total house budget & standard material/labor breakdown',
      category: CalculatorCategory.cost,
      icon: Icons.attach_money_rounded,
      fields: const [
        CalculatorField(key: 'area', label: 'Built-up Area', unitMetric: 'm²', unitImperial: 'ft²', defaultMetric: 150, defaultImperial: 1600),
        CalculatorField(key: 'rate', label: 'Cost per Unit Area', unitMetric: '\$/m²', unitImperial: '\$/ft²', defaultMetric: 1200, defaultImperial: 150),
      ],
      calculate: (inputs, system) {
        final area = _num(inputs, 'area', 0);
        final rate = _num(inputs, 'rate', 0);
        final total = area * rate;

        final cement = total * 0.164;
        final sand = total * 0.123;
        final agg = total * 0.074;
        final steel = total * 0.246;
        final finishers = total * 0.165;
        final fittings = total * 0.228;

        final cur = _cur(inputs);
        return CalculationOutput(
          primaryTitle: 'Estimated Total Construction Cost',
          primaryValue: '$cur${UnitHelper.formatNumber(total, decimals: 0)}',
          primarySubtitle: 'Based on standard civil thumb-rule distribution',
          metrics: [
            ResultMetric(label: 'Steel (24.6%)', value: '$cur${UnitHelper.formatNumber(steel, decimals: 0)}'),
            ResultMetric(label: 'Fittings & MEP (22.8%)', value: '$cur${UnitHelper.formatNumber(fittings, decimals: 0)}'),
            ResultMetric(label: 'Finishers (16.5%)', value: '$cur${UnitHelper.formatNumber(finishers, decimals: 0)}'),
            ResultMetric(label: 'Cement (16.4%)', value: '$cur${UnitHelper.formatNumber(cement, decimals: 0)}'),
            ResultMetric(label: 'Sand (12.3%)', value: '$cur${UnitHelper.formatNumber(sand, decimals: 0)}'),
            ResultMetric(label: 'Aggregate (7.4%)', value: '$cur${UnitHelper.formatNumber(agg, decimals: 0)}'),
          ],
          breakdown: [
            BreakdownItem(label: 'Steel', value: '24.6%', fraction: 0.246, color: const Color(0xFF475569)),
            BreakdownItem(label: 'Fittings', value: '22.8%', fraction: 0.228, color: const Color(0xFF2563EB)),
            BreakdownItem(label: 'Finishers', value: '16.5%', fraction: 0.165, color: const Color(0xFF0891B2)),
            BreakdownItem(label: 'Cement', value: '16.4%', fraction: 0.164, color: const Color(0xFFD97706)),
            BreakdownItem(label: 'Sand & Agg', value: '19.7%', fraction: 0.197, color: const Color(0xFF10B981)),
          ],
        );
      },
    ),

    // 22. Home / Construction Loan EMI
    CalculatorSpec(
      id: 'loan_emi',
      title: 'Construction Loan EMI',
      subtitle: 'Monthly payment, total interest & amortization split',
      category: CalculatorCategory.cost,
      icon: Icons.account_balance_rounded,
      fields: const [
        CalculatorField(key: 'principal', label: 'Loan Amount', unitMetric: '\$', unitImperial: '\$', defaultMetric: 250000, defaultImperial: 250000),
        CalculatorField(key: 'rate', label: 'Annual Interest Rate', unitMetric: '%', unitImperial: '%', defaultMetric: 6.5, defaultImperial: 6.5),
        CalculatorField(key: 'years', label: 'Loan Tenure', unitMetric: 'yrs', unitImperial: 'yrs', defaultMetric: 20, defaultImperial: 20, isInteger: true),
      ],
      calculate: (inputs, system) {
        final p = math.max(0.0, _num(inputs, 'principal', 0));
        final annualRate = _num(inputs, 'rate', 0).clamp(0.0, 100.0);
        final years = _num(inputs, 'years', 1).clamp(1.0, 100.0);
        final months = math.max(1, (years * 12).round());
        final r = annualRate / 12.0 / 100.0;

        double emi;
        if (p <= 0) {
          emi = 0.0;
        } else if (r == 0) {
          emi = p / months;
        } else {
          final pow = math.pow(1 + r, months);
          emi = pow.isFinite ? (p * r * pow / (pow - 1)) : (p * r);
        }

        final totalPay = emi * months;
        final totalInt = math.max(0.0, totalPay - p);
        final pFrac = totalPay > 0 ? p / totalPay : 1.0;

        final cur = _cur(inputs);
        return CalculationOutput(
          primaryTitle: 'Monthly EMI Payment',
          primaryValue: '$cur${UnitHelper.formatNumber(emi, decimals: 2)} / mo',
          primarySubtitle: '$months monthly installments @ ${annualRate.toStringAsFixed(2)}%',
          metrics: [
            ResultMetric(label: 'Principal Amount', value: '$cur${UnitHelper.formatNumber(p, decimals: 0)}'),
            ResultMetric(label: 'Total Interest', value: '$cur${UnitHelper.formatNumber(totalInt, decimals: 0)}'),
            ResultMetric(label: 'Total Payable', value: '$cur${UnitHelper.formatNumber(totalPay, decimals: 0)}'),
            ResultMetric(label: 'Interest Ratio', value: '${((1 - pFrac) * 100).toStringAsFixed(1)}%'),
          ],
          breakdown: [
            BreakdownItem(label: 'Principal', value: '${(pFrac * 100).toStringAsFixed(0)}%', fraction: pFrac, color: const Color(0xFF059669)),
            BreakdownItem(label: 'Interest', value: '${((1 - pFrac) * 100).toStringAsFixed(0)}%', fraction: 1 - pFrac, color: const Color(0xFFDC2626)),
          ],
        );
      },
    ),
    // 23. Square & Diagonal (3-4-5 Layout Check)
    CalculatorSpec(
      id: 'diagonal_square',
      title: 'Square & Diagonal (3-4-5)',
      subtitle: 'Corner squaring diagonal, tape-measure fractions, area & angle',
      category: CalculatorCategory.geometry,
      icon: Icons.straighten_rounded,
      fields: const [
        CalculatorField(key: 'length', label: 'Side A (Length)', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 4, defaultImperial: 12),
        CalculatorField(key: 'width', label: 'Side B (Width)', unitMetric: 'm', unitImperial: 'ft', defaultMetric: 3, defaultImperial: 9),
      ],
      calculate: (inputs, system) {
        final aM = UnitHelper.lengthToMeters(_num(inputs, 'length'), system);
        final bM = UnitHelper.lengthToMeters(_num(inputs, 'width'), system);
        final diagM = math.sqrt(aM * aM + bM * bM);
        final diagDisplay = system == UnitSystem.metric
            ? diagM
            : diagM / UnitHelper.metersPerFoot;
        final angleDeg = (aM > 0 || bM > 0) ? math.atan2(bM, aM) * 180 / math.pi : 0.0;
        final areaM2 = aM * bM;
        final perimM = 2 * (aM + bM);
        final diagMm = (diagM * 1000).round();
        final diagFtIn = UnitHelper.inchesToFtInFrac(diagM / UnitHelper.metersPerFoot * 12.0);

        return CalculationOutput(
          primaryTitle: 'Exact Diagonal (90° Corner Check)',
          primaryValue: UnitHelper.formatLength(diagM, system),
          primarySubtitle: system == UnitSystem.metric
              ? '$diagMm mm • Imperial: $diagFtIn'
              : '${(diagM / UnitHelper.metersPerFoot).toStringAsFixed(3)} ft • Metric: ${diagM.toStringAsFixed(3)} m',
          diagramType: 'diagonal',
          diagramData: {
            'a': _num(inputs, 'length'),
            'b': _num(inputs, 'width'),
            'd': diagDisplay,
          },
          metrics: [
            ResultMetric(label: 'Corner Angle', value: '${angleDeg.toStringAsFixed(1)}°'),
            ResultMetric(label: 'Enclosed Area', value: UnitHelper.formatArea(areaM2, system)),
            ResultMetric(label: 'Perimeter', value: UnitHelper.formatLength(perimM, system)),
            ResultMetric(label: 'Feet-Inch Exact', value: diagFtIn),
          ],
          notes: const [
            'Measure diagonally corner-to-corner; matching this diagonal verifies a true 90° layout (3-4-5 rule).',
          ],
        );
      },
    ),
  ];

  static CalculatorSpec? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
