import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../calculators/construction_calculators.dart';
import '../models/calculator_models.dart';
import '../models/currency_catalog.dart';
import '../models/unit_system.dart';
import '../services/ad_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_widgets.dart';
import '../widgets/brand_widgets.dart';
import 'calculator_detail_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'unit_converter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.unitSystem,
    required this.onUnitSystemChanged,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.currency,
    required this.onCurrencyChanged,
    required this.onResetCurrencyToDevice,
    required this.favorites,
    required this.onToggleFavorite,
    required this.history,
    required this.onAddHistory,
    required this.onRemoveHistoryAt,
    required this.onClearHistory,
  });

  final UnitSystem unitSystem;
  final ValueChanged<UnitSystem> onUnitSystemChanged;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final CurrencyInfo currency;
  final ValueChanged<CurrencyInfo> onCurrencyChanged;
  final Future<CurrencyInfo> Function() onResetCurrencyToDevice;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final List<HistoryEntry> history;
  final bool Function(HistoryEntry) onAddHistory;
  final ValueChanged<int> onRemoveHistoryAt;
  final VoidCallback onClearHistory;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CalculatorCategory? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  Set<String> get _favorites => widget.favorites;
  List<HistoryEntry> get _history => widget.history;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CalculatorSpec> get _filteredCalculators {
    final q = _searchQuery.trim().toLowerCase();
    return ConstructionCalculators.all.where((calc) {
      if (_selectedCategory != null && calc.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return calc.title.toLowerCase().contains(q) ||
          calc.subtitle.toLowerCase().contains(q) ||
          calc.category.label.toLowerCase().contains(q);
    }).toList();
  }

  void _toggleFavorite(String id) {
    widget.onToggleFavorite(id);
  }

  Future<void> _openCalculator(
    CalculatorSpec spec, {
    Map<String, dynamic>? initialInputs,
    UnitSystem? overrideUnitSystem,
    String? initialLabel,
  }) {
    final completer = Completer<void>();
    AdService.instance.maybeShowInterstitial(() {
      if (!mounted) {
        completer.complete();
        return;
      }
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              builder: (_) => CalculatorDetailScreen(
                spec: spec,
                unitSystem: overrideUnitSystem ?? widget.unitSystem,
                onUnitSystemChanged: widget.onUnitSystemChanged,
                currencySymbol: widget.currency.symbol,
                isFavorite: _favorites.contains(spec.id),
                onToggleFavorite: () => _toggleFavorite(spec.id),
                onSaveHistory: widget.onAddHistory,
                initialInputs: initialInputs,
                initialLabel: initialLabel,
              ),
            ),
          )
          .whenComplete(() {
            if (!completer.isCompleted) completer.complete();
          });
    });
    return completer.future;
  }

  Future<void> _openHistoryEntry(HistoryEntry entry) {
    final spec = ConstructionCalculators.byId(entry.calculatorId);
    if (spec == null) return Future.value();
    return _openCalculator(
      spec,
      initialInputs: entry.inputs.isEmpty ? null : entry.inputs,
      overrideUnitSystem: entry.unitSystem,
      initialLabel: entry.label,
    );
  }

  void _openUnitConverter() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const UnitConverterScreen()),
    );
  }

  Future<void> _openSavedWorkspace() {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HistoryScreen(
          favorites: _favorites,
          history: _history,
          onOpenCalculator: _openCalculator,
          onOpenHistoryEntry: _openHistoryEntry,
          onRemoveFavorite: _toggleFavorite,
          onRemoveHistoryAt: widget.onRemoveHistoryAt,
          onClearHistory: widget.onClearHistory,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          unitSystem: widget.unitSystem,
          onUnitSystemChanged: widget.onUnitSystemChanged,
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
          currency: widget.currency,
          onCurrencyChanged: widget.onCurrencyChanged,
          onResetCurrencyToDevice: widget.onResetCurrencyToDevice,
          getPinnedCount: () => _favorites.length,
          getSavedCount: () => _history.length,
          onOpenSaved: _openSavedWorkspace,
          onClearHistory: widget.onClearHistory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        flexibleSpace: CustomPaint(
          painter: BlueprintGridPainter(
            lineColor: Colors.white.withValues(alpha: 0.055),
            spacing: 20,
          ),
          child: const SizedBox.expand(),
        ),
        title: Row(
          children: [
            const PrimeBuildLogo(size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'PrimeBuild',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Construction Calculator',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          _UnitTogglePill(
            unitSystem: widget.unitSystem,
            onToggle: () {
              widget.onUnitSystemChanged(
                widget.unitSystem == UnitSystem.metric
                    ? UnitSystem.imperial
                    : UnitSystem.metric,
              );
            },
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_rounded, size: 22),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: _buildHomeBody(context),
      ),
    );
  }

  Widget _buildHomeBody(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final items = _filteredCalculators;
    final pinnedSpecs = _favorites
        .map(ConstructionCalculators.byId)
        .whereType<CalculatorSpec>()
        .toList();
    final isDefaultView = _selectedCategory == null && _searchQuery.trim().isEmpty;

    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14.0;
    final cardExtent = math.max(152.0, 86.0 + textScale * 74.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 32) {
          return const SizedBox.shrink();
        }
        final crossAxisCount = constraints.maxWidth < 300
            ? 1
            : (constraints.maxWidth / 215).floor().clamp(2, 5);

        final slivers = <Widget>[
          // Search Bar
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText:
                      'Search ${ConstructionCalculators.all.length} tools (concrete, brick, rebar, roof...)',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  fillColor: cs.surface,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
          ),

          // Primary Home Feature Cards (Unit Converter & Saved Workspace)
          if (isDefaultView)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
              sliver: SliverToBoxAdapter(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _FeatureShortcutCard(
                          icon: Icons.swap_horiz_rounded,
                          title: 'Unit Converter',
                          subtitle: '6 categories',
                          accent: const Color(0xFF1C7C8C),
                          onTap: _openUnitConverter,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FeatureShortcutCard(
                          icon: Icons.folder_special_rounded,
                          title: 'Saved Workspace',
                          subtitle: '${_favorites.length} pinned • ${_history.length} saved',
                          accent: AppTheme.copperPrimary,
                          onTap: _openSavedWorkspace,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Pinned Quick Access Carousel
          if (isDefaultView && pinnedSpecs.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.push_pin_rounded, size: 14, color: cs.primary),
                        const SizedBox(width: 6),
                        Text(
                          'PINNED CALCULATORS',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: math.max(82.0, 54.0 + textScale * 28.0),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: pinnedSpecs.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final spec = pinnedSpecs[index];
                          return _QuickAccessPillCard(
                            spec: spec,
                            onTap: () => _openCalculator(spec),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Native Ad Card (single standard placement on Home Dashboard)
          if (isDefaultView)
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: HomeNativeAdWidget(),
              ),
            ),

          // Category Filter Rail
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            sliver: SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('All (${ConstructionCalculators.all.length})'),
                        selected: _selectedCategory == null,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _selectedCategory = null),
                      ),
                    ),
                    ...CalculatorCategory.values.map((cat) {
                      final selected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(
                            cat.icon,
                            size: 15,
                            color: selected
                                ? (widget.isDarkMode
                                    ? const Color(0xFF1A0D07)
                                    : Colors.white)
                                : cat.accentColor,
                          ),
                          label: Text(cat.label),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) => setState(
                            () => _selectedCategory = selected ? null : cat,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ];

        if (items.isEmpty) {
          slivers.add(
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off_rounded, size: 44, color: cs.onSurfaceVariant),
                      const SizedBox(height: 10),
                      Text(
                        'No tools match "$_searchQuery"',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        } else if (isDefaultView) {
          for (final cat in CalculatorCategory.values) {
            final catItems = items.where((c) => c.category == cat).toList();
            if (catItems.isEmpty) continue;

            slivers.add(
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: cat.accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cat.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: cat.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${catItems.length}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cat.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );

            slivers.add(
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    mainAxisExtent: cardExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final spec = catItems[index];
                      return _ToolCard(
                        spec: spec,
                        isFavorite: _favorites.contains(spec.id),
                        onTap: () => _openCalculator(spec),
                        onToggleFavorite: () => _toggleFavorite(spec.id),
                      );
                    },
                    childCount: catItems.length,
                  ),
                ),
              ),
            );
          }
          slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 28)));
        } else {
          slivers.add(
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: cardExtent,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final spec = items[index];
                    return _ToolCard(
                      spec: spec,
                      isFavorite: _favorites.contains(spec.id),
                      onTap: () => _openCalculator(spec),
                      onToggleFavorite: () => _toggleFavorite(spec.id),
                    );
                  },
                  childCount: items.length,
                ),
              ),
            ),
          );
        }

        return CustomScrollView(slivers: slivers);
      },
    );
  }
}

class _UnitTogglePill extends StatelessWidget {
  const _UnitTogglePill({
    required this.unitSystem,
    required this.onToggle,
  });

  final UnitSystem unitSystem;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.copperPrimary.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.copperLight.withValues(alpha: 0.55)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.straighten_rounded, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                unitSystem == UnitSystem.metric ? 'm/mm' : 'ft/in',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureShortcutCard extends StatelessWidget {
  const _FeatureShortcutCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAccessPillCard extends StatelessWidget {
  const _QuickAccessPillCard({
    required this.spec,
    required this.onTap,
  });

  final CalculatorSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final accent = spec.category.accentColor;

    return SizedBox(
      width: 178,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(spec.icon, color: accent, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        spec.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        spec.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.spec,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final CalculatorSpec spec;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final accent = spec.category.accentColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 3.5, color: accent.withValues(alpha: 0.85)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(spec.icon, color: accent, size: 21),
                        ),
                        InkWell(
                          onTap: onToggleFavorite,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isFavorite
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 18,
                              color: isFavorite
                                  ? cs.primary
                                  : cs.onSurfaceVariant.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      spec.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Expanded(
                      child: Text(
                        spec.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.28,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
