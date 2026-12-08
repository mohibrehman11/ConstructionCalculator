import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/calculator_models.dart';
import '../models/unit_system.dart';
import '../widgets/calculator_diagram.dart';

class CalculatorDetailScreen extends StatefulWidget {
  const CalculatorDetailScreen({
    super.key,
    required this.spec,
    required this.unitSystem,
    required this.onUnitSystemChanged,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onSaveHistory,
  });

  final CalculatorSpec spec;
  final UnitSystem unitSystem;
  final ValueChanged<UnitSystem> onUnitSystemChanged;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final ValueChanged<HistoryEntry> onSaveHistory;

  @override
  State<CalculatorDetailScreen> createState() => _CalculatorDetailScreenState();
}

class _CalculatorDetailScreenState extends State<CalculatorDetailScreen> {
  late UnitSystem _unitSystem;
  late bool _isFavorite;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _inputs = {};
  late CalculationOutput _output;

  @override
  void initState() {
    super.initState();
    _unitSystem = widget.unitSystem;
    _isFavorite = widget.isFavorite;
    _initDefaults();
    _recalculate();
  }

  void _initDefaults() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
    _inputs.clear();

    for (final field in widget.spec.fields) {
      if (field.isDropdown) {
        _inputs[field.key] = field.defaultOption ?? field.options!.first.value;
      } else {
        final def = field.defaultFor(_unitSystem);
        final text = field.isInteger
            ? def.round().toString()
            : (def == def.roundToDouble() ? def.toStringAsFixed(0) : def.toString());
        _inputs[field.key] = def;
        _controllers[field.key] = TextEditingController(text: text);
      }
    }
  }

  void _recalculate() {
    _output = widget.spec.calculate(_inputs, _unitSystem);
  }

  void _switchUnitSystem(UnitSystem next) {
    if (next == _unitSystem) return;
    setState(() {
      _unitSystem = next;
      _initDefaults();
      _recalculate();
    });
    widget.onUnitSystemChanged(next);
  }

  void _saveToHistory() {
    widget.onSaveHistory(
      HistoryEntry(
        timestamp: DateTime.now(),
        calculatorId: widget.spec.id,
        calculatorTitle: widget.spec.title,
        primaryTitle: _output.primaryTitle,
        primaryValue: _output.primaryValue,
        unitSystem: _unitSystem,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Calculation saved to history'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copySummary() {
    final buf = StringBuffer()
      ..writeln('${widget.spec.title} (${_unitSystem.label})')
      ..writeln('${_output.primaryTitle}: ${_output.primaryValue}');
    if (_output.primarySubtitle != null) {
      buf.writeln(_output.primarySubtitle);
    }
    buf.writeln('---');
    for (final m in _output.metrics) {
      buf.writeln('${m.label}: ${m.value}');
    }
    Clipboard.setData(ClipboardData(text: buf.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Result summary copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.spec.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove Bookmark' : 'Bookmark Calculator',
            icon: Icon(_isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              widget.onToggleFavorite();
            },
          ),
          IconButton(
            tooltip: 'Copy Report',
            icon: const Icon(Icons.copy_rounded),
            onPressed: _copySummary,
          ),
          IconButton(
            tooltip: 'Reset Defaults',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => setState(() {
              _initDefaults();
              _recalculate();
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // Responsive Unit Switcher & Save Button
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 360;
                final segmented = SegmentedButton<UnitSystem>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: UnitSystem.metric,
                      label: Text(
                        isCompact ? 'Metric' : 'Metric (m)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment(
                      value: UnitSystem.imperial,
                      label: Text(
                        isCompact ? 'Imperial' : 'Imperial (ft)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  selected: {_unitSystem},
                  onSelectionChanged: (s) => _switchUnitSystem(s.first),
                );

                final saveBtn = FilledButton.tonalIcon(
                  onPressed: _saveToHistory,
                  icon: const Icon(Icons.save_alt_rounded, size: 18),
                  label: const Text('Save'),
                );

                if (constraints.maxWidth < 310) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      segmented,
                      const SizedBox(height: 8),
                      saveBtn,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: segmented),
                    const SizedBox(width: 10),
                    saveBtn,
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            // Primary Result Hero Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    widget.spec.category.accentColor.withValues(alpha: 0.92),
                    widget.spec.category.accentColor.withValues(alpha: 0.72),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _output.primaryTitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _output.primaryValue,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  if (_output.primarySubtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _output.primarySubtitle!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            if (_output.diagramType != null) ...[
              const SizedBox(height: 12),
              CalculatorDiagram(
                type: _output.diagramType!,
                data: _output.diagramData,
              ),
            ],

            const SizedBox(height: 14),
            Text(
              'INPUT PARAMETERS',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),

            // Input Form Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: _buildFieldWidgets(),
                ),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'DETAILED BREAKDOWN',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),

            // Intrinsic-height responsive metrics grid (zero vertical overflow on any font scale)
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 600
                    ? 3
                    : (constraints.maxWidth >= 290 ? 2 : 1);
                const spacing = 10.0;
                final rows = <Widget>[];
                for (int i = 0; i < _output.metrics.length; i += cols) {
                  if (i > 0) rows.add(const SizedBox(height: spacing));
                  final rowItems = <Widget>[];
                  for (int c = 0; c < cols; c++) {
                    if (c > 0) rowItems.add(const SizedBox(width: spacing));
                    final idx = i + c;
                    if (idx < _output.metrics.length) {
                      rowItems.add(
                        Expanded(
                          child: _MetricCard(metric: _output.metrics[idx]),
                        ),
                      );
                    } else {
                      rowItems.add(const Expanded(child: SizedBox.shrink()));
                    }
                  }
                  rows.add(
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: rowItems,
                      ),
                    ),
                  );
                }
                return Column(children: rows);
              },
            ),

            if (_output.breakdown.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Proportion Visual',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          height: 12,
                          child: Row(
                            children: _output.breakdown
                                .map(
                                  (item) => Expanded(
                                    flex: (item.fraction * 1000).round().clamp(1, 1000),
                                    child: Container(color: item.color),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: _output.breakdown.map((item) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${item.label}: ${item.value}',
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (_output.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _output.notes.map((note) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, size: 15, color: cs.onSurfaceVariant),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                note,
                                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFieldWidgets() {
    final widgets = <Widget>[];
    final fields = widget.spec.fields;

    for (int i = 0; i < fields.length; i++) {
      final field = fields[i];
      if (i > 0) widgets.add(const SizedBox(height: 12));

      if (field.isDropdown) {
        widgets.add(
          DropdownButtonFormField<String>(
            initialValue: _inputs[field.key]?.toString(),
            isExpanded: true,
            decoration: InputDecoration(labelText: field.label),
            items: field.options!
                .map(
                  (opt) => DropdownMenuItem(
                    value: opt.value,
                    child: Text(
                      opt.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                _inputs[field.key] = val;
                _recalculate();
              });
            },
          ),
        );
      } else {
        final unit = field.unitFor(_unitSystem);
        widgets.add(
          TextField(
            controller: _controllers[field.key],
            keyboardType: TextInputType.numberWithOptions(decimal: !field.isInteger),
            decoration: InputDecoration(
              labelText: field.label,
              suffixText: unit.isNotEmpty ? unit : null,
            ),
            onChanged: (text) {
              setState(() {
                _inputs[field.key] = double.tryParse(text) ?? 0.0;
                _recalculate();
              });
            },
          ),
        );
      }
    }
    return widgets;
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final ResultMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              metric.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              metric.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (metric.subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                metric.subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
