class UnitDefinition {
  const UnitDefinition({
    required this.symbol,
    required this.name,
    required this.toBaseFactor,
  });

  final String symbol;
  final String name;
  final double toBaseFactor;
}

enum ConversionCategory {
  length('Length'),
  area('Area'),
  volume('Volume'),
  weight('Weight'),
  pressure('Pressure'),
  temperature('Temperature');

  const ConversionCategory(this.label);
  final String label;
}

class UnitConverterEngine {
  static const Map<ConversionCategory, List<UnitDefinition>> units = {
    ConversionCategory.length: [
      UnitDefinition(symbol: 'mm', name: 'Millimeter', toBaseFactor: 0.001),
      UnitDefinition(symbol: 'cm', name: 'Centimeter', toBaseFactor: 0.01),
      UnitDefinition(symbol: 'm', name: 'Meter', toBaseFactor: 1.0),
      UnitDefinition(symbol: 'km', name: 'Kilometer', toBaseFactor: 1000.0),
      UnitDefinition(symbol: 'in', name: 'Inch', toBaseFactor: 0.0254),
      UnitDefinition(symbol: 'ft', name: 'Foot', toBaseFactor: 0.3048),
      UnitDefinition(symbol: 'yd', name: 'Yard', toBaseFactor: 0.9144),
      UnitDefinition(symbol: 'mi', name: 'Mile', toBaseFactor: 1609.344),
    ],
    ConversionCategory.area: [
      UnitDefinition(symbol: 'cm²', name: 'Sq Centimeter', toBaseFactor: 0.0001),
      UnitDefinition(symbol: 'm²', name: 'Sq Meter', toBaseFactor: 1.0),
      UnitDefinition(symbol: 'ft²', name: 'Sq Foot', toBaseFactor: 0.09290304),
      UnitDefinition(symbol: 'yd²', name: 'Sq Yard', toBaseFactor: 0.83612736),
      UnitDefinition(symbol: 'ac', name: 'Acre', toBaseFactor: 4046.8564224),
      UnitDefinition(symbol: 'ha', name: 'Hectare', toBaseFactor: 10000.0),
    ],
    ConversionCategory.volume: [
      UnitDefinition(symbol: 'L', name: 'Liter', toBaseFactor: 0.001),
      UnitDefinition(symbol: 'm³', name: 'Cubic Meter', toBaseFactor: 1.0),
      UnitDefinition(symbol: 'ft³', name: 'Cubic Foot', toBaseFactor: 0.0283168466),
      UnitDefinition(symbol: 'yd³', name: 'Cubic Yard', toBaseFactor: 0.764554858),
      UnitDefinition(symbol: 'gal', name: 'US Gallon', toBaseFactor: 0.0037854118),
    ],
    ConversionCategory.weight: [
      UnitDefinition(symbol: 'g', name: 'Gram', toBaseFactor: 0.001),
      UnitDefinition(symbol: 'kg', name: 'Kilogram', toBaseFactor: 1.0),
      UnitDefinition(symbol: 't', name: 'Metric Ton', toBaseFactor: 1000.0),
      UnitDefinition(symbol: 'oz', name: 'Ounce', toBaseFactor: 0.0283495231),
      UnitDefinition(symbol: 'lb', name: 'Pound', toBaseFactor: 0.45359237),
    ],
    ConversionCategory.pressure: [
      UnitDefinition(symbol: 'Pa', name: 'Pascal', toBaseFactor: 1.0),
      UnitDefinition(symbol: 'kPa', name: 'Kilopascal', toBaseFactor: 1000.0),
      UnitDefinition(symbol: 'MPa', name: 'Megapascal', toBaseFactor: 1000000.0),
      UnitDefinition(symbol: 'bar', name: 'Bar', toBaseFactor: 100000.0),
      UnitDefinition(symbol: 'psi', name: 'PSI (lb/in²)', toBaseFactor: 6894.757293),
      UnitDefinition(symbol: 'kg/cm²', name: 'kgf/cm²', toBaseFactor: 98066.5),
    ],
    ConversionCategory.temperature: [
      UnitDefinition(symbol: '°C', name: 'Celsius', toBaseFactor: 1.0),
      UnitDefinition(symbol: '°F', name: 'Fahrenheit', toBaseFactor: 1.0),
      UnitDefinition(symbol: 'K', name: 'Kelvin', toBaseFactor: 1.0),
    ],
  };

  static double convert({
    required ConversionCategory category,
    required double value,
    required UnitDefinition from,
    required UnitDefinition to,
  }) {
    if (category == ConversionCategory.temperature) {
      double celsius;
      if (from.symbol == '°F') {
        celsius = (value - 32.0) * 5.0 / 9.0;
      } else if (from.symbol == 'K') {
        celsius = value - 273.15;
      } else {
        celsius = value;
      }
      if (to.symbol == '°F') return celsius * 9.0 / 5.0 + 32.0;
      if (to.symbol == 'K') return celsius + 273.15;
      return celsius;
    }

    final inBase = value * from.toBaseFactor;
    return inBase / to.toBaseFactor;
  }

  static String formatConverted(double value) {
    if (!value.isFinite) return '—';
    if (value == 0) return '0';
    final abs = value.abs();
    if (abs >= 100000 || abs < 0.0001) {
      return value.toStringAsExponential(4);
    }
    if (abs >= 100) return value.toStringAsFixed(2);
    if (abs >= 1) return value.toStringAsFixed(4);
    return value.toStringAsFixed(5);
  }
}
