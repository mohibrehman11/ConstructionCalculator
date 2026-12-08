import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../calculators/construction_calculators.dart';
import '../models/calculator_models.dart';
import '../models/unit_system.dart';
import 'calculator_detail_screen.dart';
import 'history_screen.dart';
import 'unit_converter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.unitSystem,
    required this.onUnitSystemChanged,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final UnitSystem unitSystem;
  final ValueChanged<UnitSystem> onUnitSystemChanged;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  CalculatorCategory? _selectedCategory;
  String _searchQuery = '';
  final Set<String> _favorites = {'concrete_slab', 'brick_wall', 'rebar_weight'};
  final List<HistoryEntry> _history = [];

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

  void _openCalculator(CalculatorSpec spec) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CalculatorDetailScreen(
          spec: spec,
          unitSystem: widget.unitSystem,
          onUnitSystemChanged: widget.onUnitSystemChanged,
          isFavorite: _favorites.contains(spec.id),
          onToggleFavorite: () {
            setState(() {
              if (!_favorites.remove(spec.id)) {
                _favorites.add(spec.id);
              }
            });
          },
          onSaveHistory: (entry) {
            setState(() => _history.insert(0, entry));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Construction Calculator', 'Unit Converter', 'Saved & History'];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.engineering_rounded, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                titles[_navIndex],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: const Size(0, 32),
              ),
              onPressed: () {
                widget.onUnitSystemChanged(
                  widget.unitSystem == UnitSystem.metric
                      ? UnitSystem.imperial
                      : UnitSystem.metric,
                );
              },
              child: Text(
                widget.unitSystem.shortLabel,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            tooltip: widget.isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _navIndex,
          children: [
            _buildCalculatorsTab(context),
            const UnitConverterScreen(),
            HistoryScreen(
              favorites: _favorites,
              history: _history,
              onOpenCalculator: _openCalculator,
              onClearHistory: () => setState(() => _history.clear()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate_rounded),
            label: 'Calculators',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_rounded),
            selectedIcon: Icon(Icons.swap_horizontal_circle_rounded),
            label: 'Converter',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorsTab(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final items = _filteredCalculators;
    // Scale card height with system text scale so cards never overflow on large font settings.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14.0;
    final cardExtent = math.max(148.0, 82.0 + textScale * 74.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 32) {
          return const SizedBox.shrink();
        }
        final crossAxisCount = constraints.maxWidth < 300
            ? 1
            : (constraints.maxWidth / 220).floor().clamp(2, 5);

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search concrete, brick, rebar, roof, EMI...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text('All (${ConstructionCalculators.all.length})'),
                              selected: _selectedCategory == null,
                              onSelected: (_) => setState(() => _selectedCategory = null),
                            ),
                          ),
                          ...CalculatorCategory.values.map((cat) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                avatar: Icon(cat.icon, size: 16, color: cat.accentColor),
                                label: Text(cat.label),
                                selected: _selectedCategory == cat,
                                onSelected: (_) => setState(
                                  () => _selectedCategory = _selectedCategory == cat ? null : cat,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No calculators match "$_searchQuery"',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: cardExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final spec = items[index];
                      final isFav = _favorites.contains(spec.id);
                      return _CalculatorCard(
                        spec: spec,
                        isFavorite: isFav,
                        onTap: () => _openCalculator(spec),
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CalculatorCard extends StatelessWidget {
  const _CalculatorCard({
    required this.spec,
    required this.isFavorite,
    required this.onTap,
  });

  final CalculatorSpec spec;
  final bool isFavorite;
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
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: spec.category.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(spec.icon, color: spec.category.accentColor, size: 22),
                  ),
                  if (isFavorite)
                    Icon(Icons.bookmark_rounded, size: 18, color: cs.primary),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                spec.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Expanded(
                child: Text(
                  spec.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
