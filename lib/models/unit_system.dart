enum UnitSystem {
  metric,
  imperial;

  String get label => this == UnitSystem.metric ? 'Metric' : 'Imperial';
  String get shortLabel => this == UnitSystem.metric ? 'm / cm' : 'ft / in';
}

class UnitHelper {
  static const double metersPerFoot = 0.3048;
  static const double mmPerInch = 25.4;
  static const double sqMetersPerSqFoot = 0.09290304;
  static const double cubicMetersPerCubicFoot = 0.0283168466;
  static const double cubicMetersPerCubicYard = 0.764554858;
  static const double kgPerPound = 0.45359237;
  static const double litersPerUsGallon = 3.785411784;

  static double lengthToMeters(double value, UnitSystem system) {
    return system == UnitSystem.metric ? value : value * metersPerFoot;
  }

  static double smallLengthToMeters(double value, UnitSystem system) {
    // Metric input is mm, Imperial input is inches
    return system == UnitSystem.metric
        ? value / 1000.0
        : (value * mmPerInch) / 1000.0;
  }

  static double areaToSqMeters(double value, UnitSystem system) {
    return system == UnitSystem.metric ? value : value * sqMetersPerSqFoot;
  }

  static String formatLength(double meters, UnitSystem system) {
    if (system == UnitSystem.metric) {
      return '${meters.toStringAsFixed(2)} m';
    }
    return inchesToFtInFrac(meters / metersPerFoot * 12.0);
  }

  static String formatArea(double sqMeters, UnitSystem system) {
    if (system == UnitSystem.metric) {
      return '${sqMeters.toStringAsFixed(2)} m²';
    }
    return '${(sqMeters / sqMetersPerSqFoot).toStringAsFixed(1)} ft²';
  }

  static String formatVolume(double cubicMeters, UnitSystem system) {
    if (system == UnitSystem.metric) {
      return '${cubicMeters.toStringAsFixed(2)} m³';
    }
    return '${(cubicMeters / cubicMetersPerCubicYard).toStringAsFixed(2)} yd³';
  }

  static String formatWeight(double kg, UnitSystem system) {
    if (system == UnitSystem.metric) {
      return '${kg.toStringAsFixed(1)} kg';
    }
    return '${(kg / kgPerPound).toStringAsFixed(1)} lbs';
  }

  static String inchesToFtInFrac(double totalInches, {int denom = 16}) {
    if (!totalInches.isFinite) return '—';
    final sign = totalInches < 0 ? '-' : '';
    final sixteenths = (totalInches.abs() * denom).round();
    final wholeIn = sixteenths ~/ denom;
    final rem = sixteenths % denom;
    final ft = wholeIn ~/ 12;
    final inches = wholeIn % 12;

    String fracStr = '';
    if (rem > 0) {
      final g = _gcd(rem, denom);
      fracStr = '${rem ~/ g}/${denom ~/ g}';
    }

    final inPart = fracStr.isNotEmpty
        ? (inches > 0 ? '$inches-$fracStr"' : '$fracStr"')
        : '$inches"';
    if (ft == 0) return '$sign$inPart';
    return "$sign$ft' $inPart";
  }

  static int _gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = y;
      y = x % y;
      x = t;
    }
    return x == 0 ? 1 : x;
  }

  static String formatNumber(double value, {int decimals = 2}) {
    if (!value.isFinite) return '—';
    final fixed = value.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    final isNeg = intPart.startsWith('-');
    final digits = isNeg ? intPart.substring(1) : intPart;
    for (int i = 0; i < digits.length; i++) {
      final posFromRight = digits.length - i;
      if (i > 0 && posFromRight % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    final formattedInt = isNeg ? '-${buf.toString()}' : buf.toString();
    return parts.length > 1 ? '$formattedInt.${parts[1]}' : formattedInt;
  }
}
