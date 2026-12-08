import 'package:flutter/material.dart';
import '../calculators/construction_calculators.dart';
import '../models/calculator_models.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.favorites,
    required this.history,
    required this.onOpenCalculator,
    required this.onClearHistory,
  });

  final Set<String> favorites;
  final List<HistoryEntry> history;
  final ValueChanged<CalculatorSpec> onOpenCalculator;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final favSpecs = favorites
        .map(ConstructionCalculators.byId)
        .whereType<CalculatorSpec>()
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          'BOOKMARKED CALCULATORS',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        if (favSpecs.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'No bookmarks yet. Tap the bookmark icon inside any calculator for quick access on the job site.',
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: favSpecs.map((spec) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: spec.category.accentColor.withValues(alpha: 0.14),
                    foregroundColor: spec.category.accentColor,
                    child: Icon(spec.icon, size: 20),
                  ),
                  title: Text(
                    spec.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    spec.category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onOpenCalculator(spec),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'SAVED CALCULATIONS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            if (history.isNotEmpty)
              TextButton.icon(
                onPressed: onClearHistory,
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Clear'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'No saved calculations yet. Tap "Save" on any calculator screen to keep a record here.',
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: history.map((entry) {
                final spec = ConstructionCalculators.byId(entry.calculatorId);
                final hh = entry.timestamp.hour.toString().padLeft(2, '0');
                final mm = entry.timestamp.minute.toString().padLeft(2, '0');
                return ListTile(
                  title: Text(
                    entry.calculatorTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${entry.primaryTitle} • ${entry.unitSystem.label} • $hh:$mm',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Text(
                      entry.primaryValue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onTap: spec == null ? null : () => onOpenCalculator(spec),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
