import 'package:flutter/material.dart';
import '../calculators/unit_converter.dart';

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

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final units = UnitConverterEngine.units[_category]!;
    final result = UnitConverterEngine.convert(
      category: _category,
      value: _inputValue,
      from: _fromUnit,
      to: _toUnit,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ConversionCategory.values.map((cat) {
              final selected = cat == _category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectCategory(cat)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _inputController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    labelText: 'Enter Value',
                    suffixText: _fromUnit.symbol,
                  ),
                  onChanged: (v) => setState(() => _inputValue = double.tryParse(v) ?? 0.0),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final fromDropdown = DropdownButtonFormField<UnitDefinition>(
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${UnitConverterEngine.formatConverted(_inputValue)} ${_fromUnit.symbol} =',
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${UnitConverterEngine.formatConverted(result)} ${_toUnit.symbol}',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'ALL ${_category.label.toUpperCase()} EQUIVALENTS',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: units.map((u) {
              final converted = UnitConverterEngine.convert(
                category: _category,
                value: _inputValue,
                from: _fromUnit,
                to: u,
              );
              final isTarget = u.symbol == _toUnit.symbol;
              return ListTile(
                dense: true,
                title: Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    '${UnitConverterEngine.formatConverted(converted)} ${u.symbol}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: isTarget ? FontWeight.w800 : FontWeight.w600,
                      color: isTarget ? cs.primary : null,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
