import 'package:flutter/material.dart';
import 'unit_system.dart';

enum CalculatorCategory {
  concrete('Concrete & Mix', Icons.foundation_rounded, Color(0xFFC85A2B)),
  masonry('Masonry & Walls', Icons.grid_view_rounded, Color(0xFFB53D3D)),
  finishing('Finishing & Paint', Icons.format_paint_rounded, Color(0xFF1C7C8C)),
  steel('Steel & Rebar', Icons.architecture_rounded, Color(0xFF3E5869)),
  rcc('Structure & Roof', Icons.home_work_rounded, Color(0xFF2B5B84)),
  earthwork('Earthwork & Site', Icons.terrain_rounded, Color(0xFF5A7D2C)),
  geometry('Area & Tanks', Icons.square_foot_rounded, Color(0xFF6B4E9B)),
  cost('Budget & Finance', Icons.account_balance_wallet_rounded, Color(0xFF2D7A5E));

  const CalculatorCategory(this.label, this.icon, this.accentColor);
  final String label;
  final IconData icon;
  final Color accentColor;
}

class CalculatorOption {
  const CalculatorOption({required this.value, required this.label});
  final String value;
  final String label;
}

class CalculatorField {
  const CalculatorField({
    required this.key,
    required this.label,
    this.unitMetric = '',
    this.unitImperial = '',
    this.defaultMetric = 0,
    this.defaultImperial = 0,
    this.options,
    this.defaultOption,
    this.isInteger = false,
    this.visibleWhen,
    this.dynamicLabel,
  });

  final String key;
  final String label;
  final String unitMetric;
  final String unitImperial;
  final double defaultMetric;
  final double defaultImperial;
  final List<CalculatorOption>? options;
  final String? defaultOption;
  final bool isInteger;
  final bool Function(Map<String, dynamic> inputs)? visibleWhen;
  final String Function(Map<String, dynamic> inputs)? dynamicLabel;

  bool get isDropdown => options != null && options!.isNotEmpty;

  bool isVisible(Map<String, dynamic> inputs) =>
      visibleWhen == null ? true : visibleWhen!(inputs);

  String labelFor(Map<String, dynamic> inputs) =>
      dynamicLabel == null ? label : dynamicLabel!(inputs);

  String unitFor(UnitSystem system, {String currency = '\$'}) {
    final raw = system == UnitSystem.metric ? unitMetric : unitImperial;
    return raw.replaceAll('\$', currency);
  }

  double defaultFor(UnitSystem system) =>
      system == UnitSystem.metric ? defaultMetric : defaultImperial;

  double convertValue(double value, UnitSystem from, UnitSystem to) {
    if (from == to || unitMetric == unitImperial) return value;
    final toImperial = to == UnitSystem.imperial;
    if (unitMetric == 'm' && unitImperial == 'ft') {
      return toImperial ? value / UnitHelper.metersPerFoot : value * UnitHelper.metersPerFoot;
    }
    if (unitMetric == 'mm' && unitImperial == 'in') {
      return toImperial ? value / UnitHelper.mmPerInch : value * UnitHelper.mmPerInch;
    }
    if (unitMetric == 'm' && unitImperial == 'in') {
      return toImperial ? value / 0.0254 : value * 0.0254;
    }
    if (unitMetric == 'm²' && unitImperial == 'ft²') {
      return toImperial
          ? value / UnitHelper.sqMetersPerSqFoot
          : value * UnitHelper.sqMetersPerSqFoot;
    }
    if (unitMetric == 'm³' && unitImperial == 'yd³') {
      return toImperial
          ? value / UnitHelper.cubicMetersPerCubicYard
          : value * UnitHelper.cubicMetersPerCubicYard;
    }
    if (unitMetric == '\$/m²' && unitImperial == '\$/ft²') {
      return toImperial
          ? value * UnitHelper.sqMetersPerSqFoot
          : value / UnitHelper.sqMetersPerSqFoot;
    }
    return value;
  }
}

class ResultMetric {
  const ResultMetric({
    required this.label,
    required this.value,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;
}

class BreakdownItem {
  const BreakdownItem({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String value;
  final double fraction;
  final Color color;
}

class CalculationOutput {
  const CalculationOutput({
    required this.primaryTitle,
    required this.primaryValue,
    this.primarySubtitle,
    required this.metrics,
    this.breakdown = const [],
    this.notes = const [],
    this.diagramType,
    this.diagramData = const {},
  });

  final String primaryTitle;
  final String primaryValue;
  final String? primarySubtitle;
  final List<ResultMetric> metrics;
  final List<BreakdownItem> breakdown;
  final List<String> notes;
  final String? diagramType;
  final Map<String, double> diagramData;
}

typedef CalculatorEngine = CalculationOutput Function(
  Map<String, dynamic> inputs,
  UnitSystem system,
);

class CalculatorSpec {
  const CalculatorSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.fields,
    required this.calculate,
  });

  final String id;
  final String title;
  final String subtitle;
  final CalculatorCategory category;
  final IconData icon;
  final List<CalculatorField> fields;
  final CalculatorEngine calculate;
}

class HistoryEntry {
  const HistoryEntry({
    required this.timestamp,
    required this.calculatorId,
    required this.calculatorTitle,
    required this.primaryTitle,
    required this.primaryValue,
    required this.unitSystem,
    this.label,
    this.inputs = const {},
  });

  final DateTime timestamp;
  final String calculatorId;
  final String calculatorTitle;
  final String primaryTitle;
  final String primaryValue;
  final UnitSystem unitSystem;
  final String? label;
  final Map<String, dynamic> inputs;

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'calculatorId': calculatorId,
        'calculatorTitle': calculatorTitle,
        'primaryTitle': primaryTitle,
        'primaryValue': primaryValue,
        'unitSystem': unitSystem.name,
        if (label != null && label!.isNotEmpty) 'label': label,
        'inputs': inputs,
      };

  static HistoryEntry? tryFromJson(Map<String, dynamic> json) {
    try {
      final ts = DateTime.tryParse(json['timestamp']?.toString() ?? '');
      final id = json['calculatorId']?.toString();
      final title = json['calculatorTitle']?.toString();
      final pTitle = json['primaryTitle']?.toString();
      final pVal = json['primaryValue']?.toString();
      if (ts == null || id == null || title == null || pTitle == null || pVal == null) {
        return null;
      }
      final unit = json['unitSystem']?.toString() == UnitSystem.imperial.name
          ? UnitSystem.imperial
          : UnitSystem.metric;
      final rawInputs = json['inputs'];
      final parsedInputs = rawInputs is Map
          ? Map<String, dynamic>.from(rawInputs)
          : <String, dynamic>{};
      return HistoryEntry(
        timestamp: ts,
        calculatorId: id,
        calculatorTitle: title,
        primaryTitle: pTitle,
        primaryValue: pVal,
        unitSystem: unit,
        label: json['label']?.toString(),
        inputs: parsedInputs,
      );
    } catch (_) {
      return null;
    }
  }
}
