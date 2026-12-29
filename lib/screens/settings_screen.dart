import 'package:flutter/material.dart';
import '../models/unit_system.dart';
import '../services/app_actions_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.unitSystem,
    required this.onUnitSystemChanged,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.currencySymbol,
    required this.onCurrencyChanged,
    required this.pinnedCount,
    required this.savedCount,
    required this.onOpenSaved,
    required this.onClearHistory,
  });

  final UnitSystem unitSystem;
  final ValueChanged<UnitSystem> onUnitSystemChanged;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final String currencySymbol;
  final ValueChanged<String> onCurrencyChanged;
  final int pinnedCount;
  final int savedCount;
  final VoidCallback onOpenSaved;
  final VoidCallback onClearHistory;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<String> _currencies = ['\$', '£', '€', '₹', 'Rs', 'AED', 'SAR', 'A\$', 'C\$'];

  late UnitSystem _unitSystem;
  late bool _isDarkMode;
  late String _currencySymbol;
  late int _savedCount;

  @override
  void initState() {
    super.initState();
    _unitSystem = widget.unitSystem;
    _isDarkMode = widget.isDarkMode;
    _currencySymbol = widget.currencySymbol;
    _savedCount = widget.savedCount;
  }

  Future<void> _handleShare() async {
    final launched = await AppActionsService.shareApp();
    if (!mounted || launched) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App share link copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleMoreApps() async {
    final launched = await AppActionsService.openMoreApps();
    if (!mounted || launched) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Developer store link copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showRateUsDialog() {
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
                    'Your rating helps fellow engineers, contractors, and builders discover PrimeBuild on Google Play.',
                  ),
                  const SizedBox(height: 16),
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
                      final opened = await AppActionsService.openPlayStore();
                      if (!mounted || opened) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Play Store link copied to clipboard'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      _showFeedbackSheet(initialCategory: 'Improvement');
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

  void _showFeedbackSheet({String initialCategory = 'Feature Request'}) {
    final categories = ['Feature Request', 'Formula Idea', 'Bug Report', 'Improvement'];
    String selectedCategory = categories.contains(initialCategory)
        ? initialCategory
        : categories.first;
    final msgController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Send Feedback',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Suggest a new calculator, report an issue, or share ideas.',
                      style: Theme.of(ctx)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        return ChoiceChip(
                          label: Text(cat),
                          selected: selectedCategory == cat,
                          showCheckmark: false,
                          onSelected: (_) => setSheetState(() => selectedCategory = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: msgController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Write your feedback here...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () async {
                        final text = msgController.text.trim();
                        if (text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter a short message first'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        Navigator.of(ctx).pop();
                        final opened = await AppActionsService.sendFeedback(
                          category: selectedCategory,
                          message: text,
                        );
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              opened
                                  ? 'Opening your email app...'
                                  : 'Feedback copied to clipboard (${AppActionsService.supportEmail})',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Send via Email'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPrivacyPolicySheet() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Policy',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  'PrimeBuild operates 100% offline on your device.\n\n'
                  '• Data Collection: We do not collect, store, transmit, or share any personal information, location data, or calculation inputs.\n'
                  '• Permissions: The app requests no sensitive device permissions.\n'
                  '• External Actions: Tapping "Rate Us", "Share App", or "Send Feedback" simply hands off to your device\'s Google Play, Share, or Email app at your request.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmClearSaved() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Saved Estimates?'),
        content: const Text('This removes all saved calculation history from the current session.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onClearHistory();
              setState(() => _savedCount = 0);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Saved estimates cleared'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // Brand Banner Card
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [AppTheme.blueprintNavy, Color(0xFF1A3E52)],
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
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const PrimeBuildLogo(size: 46),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PrimeBuild',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Construction Calculator • v1.0.0',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),
            _SectionHeading(title: 'PREFERENCES', color: cs.primary),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Default Unit System',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<UnitSystem>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: UnitSystem.metric,
                                label: Text('Metric (m / mm)', maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              ButtonSegment(
                                value: UnitSystem.imperial,
                                label: Text('Imperial (ft / in)', maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ],
                            selected: {_unitSystem},
                            onSelectionChanged: (selection) {
                              final next = selection.first;
                              setState(() => _unitSystem = next);
                              widget.onUnitSystemChanged(next);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Currency Symbol',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _currencies.map((sym) {
                            final selected = _currencySymbol == sym;
                            return ChoiceChip(
                              label: Text(sym),
                              selected: selected,
                              showCheckmark: false,
                              onSelected: (_) {
                                setState(() => _currencySymbol = sym);
                                widget.onCurrencyChanged(sym);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: Icon(
                      _isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: cs.primary,
                    ),
                    title: const Text('Dark Theme', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('High-contrast dark blueprint mode'),
                    value: _isDarkMode,
                    onChanged: (_) {
                      setState(() => _isDarkMode = !_isDarkMode);
                      widget.onToggleTheme();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            const _SectionHeading(title: 'WORKSPACE', color: Color(0xFF2B5B84)),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.folder_special_rounded, color: Color(0xFF2B5B84)),
                    title: const Text('Saved & Pinned Tools',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${widget.pinnedCount} pinned • $_savedCount saved'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: widget.onOpenSaved,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.delete_sweep_rounded,
                        color: _savedCount > 0 ? cs.error : cs.onSurfaceVariant),
                    title: const Text('Clear Saved Estimates',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(_savedCount > 0
                        ? 'Remove $_savedCount saved calculation(s)'
                        : 'No saved calculations'),
                    enabled: _savedCount > 0,
                    onTap: _savedCount > 0 ? _confirmClearSaved : null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            const _SectionHeading(title: 'SUPPORT & COMMUNITY', color: Color(0xFF2D7A5E)),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star_rate_rounded, color: Color(0xFFE59A1A)),
                    title: const Text('Rate Us', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Leave a review on Google Play'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _showRateUsDialog,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.share_rounded, color: Color(0xFF2D7A5E)),
                    title: const Text('Share App', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Share PrimeBuild with your team'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _handleShare,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.feedback_outlined, color: Color(0xFF1C7C8C)),
                    title: const Text('Send Feedback', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Report a bug or request a new calculator'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showFeedbackSheet(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.apps_rounded, color: Color(0xFFC85A2B)),
                    title: const Text('More Apps', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Explore our other apps on Google Play'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _handleMoreApps,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            const _SectionHeading(title: 'LEGAL & ABOUT', color: Color(0xFF5A6B76)),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('100% offline • Zero data collected'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _showPrivacyPolicySheet,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: const Text('Engineering Disclaimer & About',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text(AppActionsService.packageId),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showAboutDisclaimerSheet(context),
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.color});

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
