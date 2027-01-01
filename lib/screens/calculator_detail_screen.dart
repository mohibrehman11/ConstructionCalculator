import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/calculator_models.dart';
import '../models/unit_system.dart';
import '../services/app_actions_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_widgets.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/calculator_diagram.dart';

class CalculatorDetailScreen extends StatefulWidget {
  const CalculatorDetailScreen({
    super.key,
    required this.spec,
    required this.unitSystem,
    required this.onUnitSystemChanged,
    required this.currencySymbol,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onSaveHistory,
    this.initialInputs,
    this.initialLabel,
  });

  final CalculatorSpec spec;
  final UnitSystem unitSystem;
  final ValueChanged<UnitSystem> onUnitSystemChanged;
  final String currencySymbol;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final bool Function(HistoryEntry) onSaveHistory;
  final Map<String, dynamic>? initialInputs;
  final String? initialLabel;

  @override
  State<CalculatorDetailScreen> createState() => _CalculatorDetailScreenState();
}

class _CalculatorDetailScreenState extends State<CalculatorDetailScreen> {
  late UnitSystem _unitSystem;
  late bool _isFavorite;
  int _resetCounter = 0;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _inputs = {};
  late CalculationOutput _output;

  @override
  void initState() {
    super.initState();
    _unitSystem = widget.unitSystem;
    _isFavorite = widget.isFavorite;
    _initDefaults(savedInputs: widget.initialInputs);
    _recalculate();
  }

  void _initDefaults({Map<String, dynamic>? savedInputs}) {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
    _inputs.clear();

    for (final field in widget.spec.fields) {
      final restored = savedInputs?[field.key];
      if (field.isDropdown) {
        final fallback = field.defaultOption ?? field.options!.first.value;
        final valid = restored != null &&
            field.options!.any((o) => o.value == restored.toString());
        _inputs[field.key] = valid ? restored.toString() : fallback;
      } else {
        final val = restored is num
            ? restored.toDouble()
            : (restored is String ? double.tryParse(restored) : null) ??
                field.defaultFor(_unitSystem);
        _inputs[field.key] = val;
        _controllers[field.key] = TextEditingController(
          text: _formatFieldNumber(val, field.isInteger),
        );
      }
    }
  }

  void _recalculate() {
    _inputs['_currency'] = widget.currencySymbol;
    _output = widget.spec.calculate(_inputs, _unitSystem);
  }

  String _formatFieldNumber(double value, bool isInteger) {
    if (isInteger) return value.round().toString();
    if ((value - value.roundToDouble()).abs() < 0.005) {
      return value.round().toString();
    }
    final fixed = value.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _switchUnitSystem(UnitSystem next) {
    if (next == _unitSystem) return;
    final prev = _unitSystem;
    setState(() {
      _unitSystem = next;
      for (final field in widget.spec.fields) {
        if (field.isDropdown) continue;
        final cur = (_inputs[field.key] as num?)?.toDouble() ?? field.defaultFor(prev);
        final converted = field.convertValue(cur, prev, next);
        _inputs[field.key] = converted;
        final ctrl = _controllers[field.key];
        if (ctrl != null) {
          ctrl.text = _formatFieldNumber(converted, field.isInteger);
        }
      }
      _recalculate();
    });
    widget.onUnitSystemChanged(next);
  }

  Future<void> _saveToHistory() async {
    final labelCtrl = TextEditingController(text: widget.initialLabel ?? '');
    final chosenLabel = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Estimate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.spec.title}: ${_output.primaryValue}',
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: labelCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Project / Room Name (optional)',
                hintText: 'e.g. Garage Slab, Master Bedroom',
              ),
              onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(labelCtrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    labelCtrl.dispose();
    if (chosenLabel == null || !mounted) return;

    final savedInputs = <String, dynamic>{};
    for (final f in widget.spec.fields) {
      if (_inputs.containsKey(f.key)) {
        savedInputs[f.key] = _inputs[f.key];
      }
    }

    final shouldPromptReview = widget.onSaveHistory(
      HistoryEntry(
        timestamp: DateTime.now(),
        calculatorId: widget.spec.id,
        calculatorTitle: widget.spec.title,
        primaryTitle: _output.primaryTitle,
        primaryValue: _output.primaryValue,
        unitSystem: _unitSystem,
        label: chosenLabel.isEmpty ? null : chosenLabel,
        inputs: savedInputs,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          chosenLabel.isEmpty
              ? 'Saved to Workspace history'
              : 'Saved "$chosenLabel" to Workspace',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    if (shouldPromptReview) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (mounted) _showPoliteReviewDialog();
    }
  }

  void _showPoliteReviewDialog() {
    int selectedStars = 5;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  PrimeBuildLogo(size: 30),
                  SizedBox(width: 10),
                  Expanded(child: Text('Enjoying PrimeBuild?')),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Glad our calculators are helping on your projects! A quick rating helps fellow builders discover PrimeBuild on Google Play.',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      final active = star <= selectedStars;
                      return IconButton(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          active ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 34,
                          color: active ? const Color(0xFFE59A1A) : Colors.grey,
                        ),
                        onPressed: () => setDialogState(() => selectedStars = star),
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Not Now'),
                ),
                FilledButton(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    if (selectedStars >= 4) {
                      await AppActionsService.openPlayStore();
                    } else {
                      await AppActionsService.sendFeedback(
                        category: 'Improvement',
                        message: 'Rated $selectedStars/5 — feedback:',
                      );
                    }
                  },
                  child: Text(selectedStars >= 4 ? 'Rate on Play Store' : 'Send Feedback'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _buildReportText() {
    final buf = StringBuffer()
      ..writeln('PrimeBuild Estimate — ${widget.spec.title} (${_unitSystem.label})')
      ..writeln('${_output.primaryTitle}: ${_output.primaryValue}');
    if (_output.primarySubtitle != null) {
      buf.writeln(_output.primarySubtitle);
    }
    buf.writeln('');
    buf.writeln('Inputs:');
    for (final f in widget.spec.fields.where((f) => f.isVisible(_inputs))) {
      if (f.isDropdown) {
        final raw = _inputs[f.key]?.toString();
        final opt = f.options?.where((o) => o.value == raw).firstOrNull;
        buf.writeln('• ${f.labelFor(_inputs)}: ${opt?.label ?? raw}');
      } else {
        final val = (_inputs[f.key] as num?)?.toDouble() ?? 0.0;
        final unit = f.unitFor(_unitSystem, currency: widget.currencySymbol);
        final uStr = unit.isNotEmpty ? ' $unit' : '';
        buf.writeln('• ${f.labelFor(_inputs)}: ${_formatFieldNumber(val, f.isInteger)}$uStr');
      }
    }
    buf.writeln('');
    buf.writeln('Breakdown:');
    for (final m in _output.metrics) {
      final sub = m.subtitle != null ? ' (${m.subtitle})' : '';
      buf.writeln('• ${m.label}: ${m.value}$sub');
    }
    return buf.toString().trim();
  }

  void _copySummary() {
    Clipboard.setData(ClipboardData(text: _buildReportText()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Estimate summary copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareSummary() async {
    final launched = await AppActionsService.shareReport(
      title: 'PrimeBuild — ${widget.spec.title}',
      body: _buildReportText(),
    );
    if (!mounted || launched) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Estimate report copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  bool get _hasZeroDimension {
    const primaryKeys = {
      'length',
      'width',
      'height',
      'span',
      'totalRise',
      'area',
      'principal',
      'a',
      'dia',
      'dim1',
      'depth',
    };
    for (final f in widget.spec.fields.where((f) => !f.isDropdown && f.isVisible(_inputs))) {
      if (primaryKeys.contains(f.key)) {
        final v = (_inputs[f.key] as num?)?.toDouble() ?? 0.0;
        if (v <= 0) return true;
      }
    }
    return false;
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
    final accent = widget.spec.category.accentColor;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.spec.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              widget.spec.category.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.72)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Unpin Tool' : 'Pin Tool',
            icon: Icon(_isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              widget.onToggleFavorite();
            },
          ),
          IconButton(
            tooltip: 'Reset Inputs',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => setState(() {
              _resetCounter++;
              _initDefaults();
              _recalculate();
            }),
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
            // Blueprint Hero Result Card
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    AppTheme.blueprintNavy,
                    Color.lerp(AppTheme.blueprintNavy, accent, 0.42)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.blueprintNavy.withValues(alpha: 0.16),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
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
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _unitSystem.label.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _output.primaryTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        child: FittedBox(
                          key: ValueKey(_output.primaryValue),
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _output.primaryValue,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                      if (_output.primarySubtitle != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          _output.primarySubtitle!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      // Quick Action Strip inside Hero Card
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeroActionPill(
                            icon: Icons.straighten_rounded,
                            label: _unitSystem == UnitSystem.metric
                                ? 'Switch to Imperial'
                                : 'Switch to Metric',
                            onTap: () => _switchUnitSystem(
                              _unitSystem == UnitSystem.metric
                                  ? UnitSystem.imperial
                                  : UnitSystem.metric,
                            ),
                          ),
                          _HeroActionPill(
                            icon: Icons.save_alt_rounded,
                            label: 'Save',
                            onTap: _saveToHistory,
                          ),
                          _HeroActionPill(
                            icon: Icons.copy_rounded,
                            label: 'Copy',
                            onTap: _copySummary,
                          ),
                          _HeroActionPill(
                            icon: Icons.share_rounded,
                            label: 'Share',
                            onTap: _shareSummary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (_output.diagramType != null) ...[
              const SizedBox(height: 12),
              CalculatorDiagram(
                type: _output.diagramType!,
                data: _output.diagramData,
                accentColor: accent,
              ),
            ],

            const SizedBox(height: 16),
            _SectionLabel(label: 'DIMENSIONS & PARAMETERS', accent: accent),
            const SizedBox(height: 8),

            // Compact 2-column responsive input form
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      children: [
                        ..._buildCompactFieldWidgets(constraints.maxWidth),
                        if (_hasZeroDimension) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: cs.errorContainer.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 16, color: cs.error),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Enter positive dimensions above to compute an estimate.',
                                    style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 18),
            _SectionLabel(label: 'ESTIMATED QUANTITIES', accent: accent),
            const SizedBox(height: 8),

            // Intrinsic-height responsive metrics grid (zero vertical overflow)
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
                          child: _QuantityCard(
                            metric: _output.metrics[idx],
                            accent: accent,
                          ),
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
                        'Material / Cost Split',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 14,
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
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: _output.breakdown.map((item) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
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
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 14),
            // Engineering notes + estimation disclaimer
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._output.notes.map((note) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.engineering_outlined, size: 15, color: accent),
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
                    }),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 15, color: cs.onSurfaceVariant),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'For planning & quantity estimation only. Verify structural specifications with a qualified engineer.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
      bottomNavigationBar: const AdaptiveBannerAdWidget(),
    );
  }

  List<Widget> _buildCompactFieldWidgets(double availableWidth) {
    final widgets = <Widget>[];
    final fields = widget.spec.fields.where((f) => f.isVisible(_inputs)).toList();
    final useTwoColumns = availableWidth >= 300;
    int i = 0;

    while (i < fields.length) {
      if (widgets.isNotEmpty) widgets.add(const SizedBox(height: 12));
      final f1 = fields[i];

      if (f1.isDropdown || !useTwoColumns) {
        widgets.add(_buildSingleField(f1, isLast: i == fields.length - 1));
        i += 1;
      } else if (i + 1 < fields.length && !fields[i + 1].isDropdown) {
        final f2 = fields[i + 1];
        widgets.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildSingleField(f1, isLast: false)),
              const SizedBox(width: 10),
              Expanded(child: _buildSingleField(f2, isLast: i + 1 == fields.length - 1)),
            ],
          ),
        );
        i += 2;
      } else {
        widgets.add(_buildSingleField(f1, isLast: i == fields.length - 1));
        i += 1;
      }
    }
    return widgets;
  }

  Widget _buildSingleField(CalculatorField field, {bool isLast = false}) {
    if (field.isDropdown) {
      return DropdownButtonFormField<String>(
        key: ValueKey('${field.key}_${_resetCounter}_${_inputs[field.key]}'),
        initialValue: _inputs[field.key]?.toString(),
        isExpanded: true,
        decoration: InputDecoration(labelText: field.labelFor(_inputs)),
        items: field.options!
            .map(
              (opt) => DropdownMenuItem(
                value: opt.value,
                child: Text(opt.label, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      );
    }

    final unit = field.unitFor(_unitSystem, currency: widget.currencySymbol);
    return TextField(
      controller: _controllers[field.key],
      keyboardType: TextInputType.numberWithOptions(decimal: !field.isInteger),
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      inputFormatters: [
        field.isInteger
            ? FilteringTextInputFormatter.digitsOnly
            : FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        labelText: field.labelFor(_inputs),
        suffixText: unit.isNotEmpty ? unit : null,
      ),
      onChanged: (text) {
        setState(() {
          _inputs[field.key] = double.tryParse(text) ?? 0.0;
          _recalculate();
        });
      },
    );
  }
}

class _HeroActionPill extends StatelessWidget {
  const _HeroActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 4,
          height: 14,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
          ),
        ),
      ],
    );
  }
}

class _QuantityCard extends StatelessWidget {
  const _QuantityCard({required this.metric, required this.accent});

  final ResultMetric metric;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 3.5, color: accent.withValues(alpha: 0.75)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metric.value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
          ),
        ],
      ),
    );
  }
}
