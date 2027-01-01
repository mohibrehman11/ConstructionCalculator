import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../calculators/construction_calculators.dart';
import '../models/calculator_models.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.favorites,
    required this.history,
    required this.onOpenCalculator,
    required this.onOpenHistoryEntry,
    required this.onRemoveFavorite,
    required this.onRemoveHistoryAt,
    required this.onClearHistory,
  });

  final Set<String> favorites;
  final List<HistoryEntry> history;
  final Future<void> Function(CalculatorSpec) onOpenCalculator;
  final Future<void> Function(HistoryEntry) onOpenHistoryEntry;
  final ValueChanged<String> onRemoveFavorite;
  final ValueChanged<int> onRemoveHistoryAt;
  final VoidCallback onClearHistory;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final diffDays = today.difference(day).inDays;

    if (diffDays == 0) return 'Today, $hh:$mm';
    if (diffDays == 1) return 'Yesterday, $hh:$mm';
    if (dt.year == now.year) return '${_months[dt.month - 1]} ${dt.day}, $hh:$mm';
    return '${_months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  void _confirmClear() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Saved Estimates?'),
        content: const Text('This permanently removes all saved calculation entries from your device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onClearHistory();
              setState(() {});
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final favSpecs = widget.favorites
        .map(ConstructionCalculators.byId)
        .whereType<CalculatorSpec>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Workspace'),
        actions: [
          if (widget.history.isNotEmpty)
            IconButton(
              tooltip: 'Clear Saved Estimates',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _StatTile(
                      icon: Icons.bookmark_rounded,
                      label: 'Pinned Tools',
                      value: '${favSpecs.length}',
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      icon: Icons.history_rounded,
                      label: 'Saved Estimates',
                      value: '${widget.history.length}',
                      color: const Color(0xFF2B5B84),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            _HeaderRow(title: 'PINNED TOOLS', color: cs.primary),
            const SizedBox(height: 8),
            if (favSpecs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(Icons.bookmark_border_rounded, color: cs.onSurfaceVariant),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tap the bookmark icon on any tool card to pin it here for instant access.',
                          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: List.generate(favSpecs.length, (i) {
                    final spec = favSpecs[i];
                    final accent = spec.category.accentColor;
                    return Column(
                      children: [
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(spec.icon, color: accent, size: 20),
                          ),
                          title: Text(
                            spec.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            spec.category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'Unpin',
                            icon: Icon(Icons.bookmark_remove_outlined,
                                color: cs.onSurfaceVariant, size: 20),
                            onPressed: () {
                              widget.onRemoveFavorite(spec.id);
                              setState(() {});
                            },
                          ),
                          onTap: () async {
                            await widget.onOpenCalculator(spec);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    );
                  }),
                ),
              ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: _HeaderRow(
                    title: 'SAVED ESTIMATES',
                    color: Color(0xFF2B5B84),
                  ),
                ),
                if (widget.history.isNotEmpty)
                  TextButton.icon(
                    onPressed: _confirmClear,
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    label: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.history.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(Icons.save_alt_rounded, color: cs.onSurfaceVariant),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No saved estimates yet. Tap "Save" inside any calculator to keep results here.',
                          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: List.generate(widget.history.length, (index) {
                    final entry = widget.history[index];
                    final spec = ConstructionCalculators.byId(entry.calculatorId);
                    final accent = spec?.category.accentColor ?? cs.primary;
                    final timeText = _formatTimestamp(entry.timestamp);

                    return Column(
                      children: [
                        if (index > 0) const Divider(height: 1),
                        Dismissible(
                          key: ValueKey(
                              '${entry.calculatorId}_${entry.timestamp.microsecondsSinceEpoch}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: cs.errorContainer,
                            child: Icon(Icons.delete_rounded, color: cs.onErrorContainer),
                          ),
                          onDismissed: (_) {
                            widget.onRemoveHistoryAt(index);
                            setState(() {});
                          },
                          child: ListTile(
                            leading: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            title: Text(
                              entry.label != null && entry.label!.isNotEmpty
                                  ? entry.label!
                                  : entry.calculatorTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              entry.label != null && entry.label!.isNotEmpty
                                  ? '${entry.calculatorTitle} • ${entry.unitSystem.label} • $timeText'
                                  : '${entry.primaryTitle} • ${entry.unitSystem.label} • $timeText',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 112),
                                  child: Text(
                                    entry.primaryValue,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copy result',
                                  icon: const Icon(Icons.copy_rounded, size: 17),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(
                                        text: '${entry.calculatorTitle}: ${entry.primaryValue}',
                                      ),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Copied to clipboard'),
                                        behavior: SnackBarBehavior.floating,
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            onTap: spec == null
                                ? null
                                : () async {
                                    await widget.onOpenHistoryEntry(entry);
                                    if (mounted) setState(() {});
                                  },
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
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
          ),
        ),
      ],
    );
  }
}
