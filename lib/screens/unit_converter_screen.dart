import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../calculators/unit_converter.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  ConversionCategory _category = ConversionCategory.length;
  late UnitDefinition _fromUnit;
  late UnitDefinition _toUnit;
  final TextEditingController _inputController = TextEditingController(text: '10');
  double _inputValue = 10.0;

  static const _presets = ['1', '10', '25', '100', '1000'];

  @override
  void initState() {
    super.initState();
    _selectCategory(ConversionCategory.length);
  }

  void _selectCategory(ConversionCategory cat) {
    final list = UnitConverterEngine.units[cat]!;
    _category = cat;
    _fromUnit = list[2 < list.length ? 2 : 0];
    _toUnit = list[5 < list.length ? 5 : (list.length > 1 ? 1 : 0)];
  }

  void _swapUnits() {
    setState(() {
      final tmp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = tmp;
    });
  }

  void _applyPreset(String value) {
    _inputController.text = value;
    setState(() => _inputValue = double.tryParse(value) ?? 0.0);
  }

  void _copyValue(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "$text"'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  IconData _iconFor(ConversionCategory cat) {
    switch (cat) {
      case ConversionCategory.length:
        return Icons.straighten_rounded;
      case ConversionCategory.area:
        return Icons.crop_square_rounded;
      case ConversionCategory.volume:
        return Icons.view_in_ar_rounded;
      case ConversionCategory.weight:
        return Icons.scale_rounded;
      case ConversionCategory.pressure:
        return Icons.compress_rounded;
      case ConversionCategory.temperature:
        return Icons.thermostat_rounded;
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final units = UnitConverterEngine.units[_category]!;
    final result = UnitConverterEngine.convert(
      category: _category,
      value: _inputValue,
      from: _fromUnit,
      to: _toUnit,
    );
    final formattedResult = '${UnitConverterEngine.formatConverted(result)} ${_toUnit.symbol}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converter'),
        actions: [
          IconButton(
            tooltip: 'Copy Result',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () => _copyValue(formattedResult),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
        // Category pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ConversionCategory.values.map((cat) {
              final selected = cat == _category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: Icon(
                    _iconFor(cat),
                    size: 15,
                    color: selected
                        ? (isDark ? const Color(0xFF1A0D07) : Colors.white)
                        : cs.primary,
                  ),
                  label: Text(cat.label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectCategory(cat)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Highlighted Blueprint Result Card
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [AppTheme.blueprintNavy, Color(0xFF1B4358)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: CustomPaint(
            painter: BlueprintGridPainter(
              lineColor: Colors.white.withValues(alpha: 0.06),
              spacing: 20,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${UnitConverterEngine.formatConverted(_inputValue)} ${_fromUnit.name} =',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _copyValue(formattedResult),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.copy_rounded, size: 13, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'Copy',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formattedResult,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Converter Input Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _inputController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
                  ],
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    labelText: 'Input Value',
                    suffixText: _fromUnit.symbol,
                  ),
                  onChanged: (v) => setState(() => _inputValue = double.tryParse(v) ?? 0.0),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _presets.map((p) {
                    return ActionChip(
                      label: Text(p),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _applyPreset(p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final fromDropdown = DropdownButtonFormField<UnitDefinition>(
                      key: ValueKey('from_${_category.name}_${_fromUnit.symbol}'),
                      initialValue: _fromUnit,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'From'),
                      items: units
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(
                                '${u.name} (${u.symbol})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (u) {
                        if (u != null) setState(() => _fromUnit = u);
                      },
                    );

                    final toDropdown = DropdownButtonFormField<UnitDefinition>(
                      key: ValueKey('to_${_category.name}_${_toUnit.symbol}'),
                      initialValue: _toUnit,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'To'),
                      items: units
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(
                                '${u.name} (${u.symbol})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (u) {
                        if (u != null) setState(() => _toUnit = u);
                      },
                    );

                    if (constraints.maxWidth < 360) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          fromDropdown,
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Center(
                              child: IconButton.filledTonal(
                                tooltip: 'Swap Units',
                                onPressed: _swapUnits,
                                icon: const Icon(Icons.swap_vert_rounded),
                              ),
                            ),
                          ),
                          toDropdown,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: fromDropdown),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: IconButton.filledTonal(
                            tooltip: 'Swap Units',
                            onPressed: _swapUnits,
                            icon: const Icon(Icons.swap_horiz_rounded),
                          ),
                        ),
                        Expanded(child: toDropdown),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              width: 4,
              height: 14,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'ALL ${_category.label.toUpperCase()} EQUIVALENTS (TAP TO COPY)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: List.generate(units.length, (i) {
              final u = units[i];
              final converted = UnitConverterEngine.convert(
                category: _category,
                value: _inputValue,
                from: _fromUnit,
                to: u,
              );
              final valueText = '${UnitConverterEngine.formatConverted(converted)} ${u.symbol}';
              final isTarget = u.symbol == _toUnit.symbol;
              return Column(
                children: [
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    dense: true,
                    onTap: () => _copyValue(valueText),
                    title: Text(
                      u.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: isTarget ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 165),
                      child: Text(
                        valueText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: isTarget ? FontWeight.w800 : FontWeight.w600,
                          color: isTarget ? cs.primary : null,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    ),
      ),
      ),
    );
  }
}
