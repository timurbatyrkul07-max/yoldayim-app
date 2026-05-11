import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/models/transport_line.dart';
import 'pages/route_details_page.dart';
import 'pages/route_scheme_page.dart';
import 'providers/transport_lines_provider.dart';

/// Hatlar страница в стиле ONAY:
/// — табы "Transport / Build a route"
/// — поиск с chip выбранного маршрута
/// — фильтры по типу транспорта
/// — quick chips "Home / Work"
/// — сетка карточек с номерами (выделение выбранного оранжевым)
/// — снизу две кнопки "Scheme" / "Map" появляются когда маршрут выбран
class RoutesPage extends ConsumerStatefulWidget {
  const RoutesPage({super.key});

  @override
  ConsumerState<RoutesPage> createState() => _RoutesPageState();
}

class _RoutesPageState extends ConsumerState<RoutesPage> {
  TransportType? _selectedType = TransportType.bus;
  String _query = '';
  final _searchController = TextEditingController();
  // Какая вкладка активна: Transport / Build a route
  int _topTab = 0;
  // Выбранный маршрут (null = ничего не выбрано)
  TransportLine? _selectedLine;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final linesAsync = ref.watch(transportLinesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // Stack — чтобы поверх контента нависала bottom-кнопочная панель
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                _buildTopTabs(),
                if (_topTab == 0) ...[
                  _buildSearchBar(),
                  const SizedBox(height: 8),
                  _buildTypeFilter(),
                  const SizedBox(height: 10),
                  Expanded(
                    child: linesAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, s) => Center(
                        child: Text('Hata: $e',
                            style: const TextStyle(color: AppColors.error)),
                      ),
                      data: (lines) => _buildBody(lines),
                    ),
                  ),
                ] else
                  Expanded(child: _buildBuildRoute()),
              ],
            ),
            // Bottom action bar (Scheme/Map) — только если есть выбранный маршрут
            if (_selectedLine != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildBottomActions(),
              ),
          ],
        ),
      ),
    );
  }

  // === HEADER: İstanbul + bookmark ===
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: AppColors.primary, size: 20),
          const SizedBox(width: 6),
          const Text(
            'İstanbul',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // === TOP TABS: Transport / Build a route ===
  Widget _buildTopTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            _topTabButton('Hatlar', 0),
            _topTabButton('Rota oluştur', 1),
          ],
        ),
      ),
    );
  }

  Widget _topTabButton(String label, int index) {
    final active = _topTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _topTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  // === ПОИСК. Если выбран маршрут — слева висит chip с номером ===
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 6),
            if (_selectedLine != null) _buildSelectedChip(),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Hat ara...',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Chip выбранного маршрута внутри поисковой строки.
  /// Кликабельный — закрывает выбор.
  Widget _buildSelectedChip() {
    final line = _selectedLine!;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: line.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _selectedLine = null),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(line.type.icon, color: line.color, size: 14),
                const SizedBox(width: 4),
                Text(
                  line.code,
                  style: TextStyle(
                    color: line.color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.close, size: 14, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // === ФИЛЬТРЫ ПО ТИПУ ТРАНСПОРТА (Hepsi + Otobüs + Metro + ...) ===
  Widget _buildTypeFilter() {
    final types = TransportType.values;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: types.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _TypeChip(
              label: 'Hepsi',
              icon: Icons.apps,
              color: AppColors.primary,
              isSelected: _selectedType == null,
              onTap: () => setState(() => _selectedType = null),
            );
          }
          final type = types[index - 1];
          return _TypeChip(
            label: type.label,
            icon: type.icon,
            color: type.color,
            isSelected: _selectedType == type,
            onTap: () => setState(() => _selectedType = type),
          );
        },
      ),
    );
  }

  // === ТЕЛО: quick chips (Home/Work) + сетка карточек ===
  Widget _buildBody(List<TransportLine> lines) {
    final filtered = lines.where((l) {
      if (_selectedType != null && l.type != _selectedType) return false;
      if (_query.isEmpty) return true;
      return l.code.toLowerCase().contains(_query) ||
          l.name.toLowerCase().contains(_query);
    }).toList();

    return ListView(
      // Падинг снизу учитывает место для bottom-action-bar
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, _selectedLine != null ? 120 : 24),
      children: [
        _buildQuickChips(),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          _buildEmpty()
        else
          GridView.builder(
            // shrinkWrap+NeverScrollable — чтобы grid жил внутри ListView
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final line = filtered[index];
              final isSelected = _selectedLine?.code == line.code;
              return _RouteCard(
                line: line,
                isSelected: isSelected,
                onTap: () => setState(() {
                  // Тап на тот же = снять выбор. На другой = выбрать
                  _selectedLine = isSelected ? null : line;
                }),
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 12),
          const Text('Sonuç yok',
              style: TextStyle(fontWeight: FontWeight.w600)),
          if (_query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '"${_searchController.text}" için',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  // === Quick chips (Home/Work как в ONAY) ===
  Widget _buildQuickChips() {
    return Row(
      children: [
        _QuickChip(
          icon: Icons.bookmark_border,
          label: '',
          onTap: () {},
        ),
        const SizedBox(width: 10),
        _QuickChip(
          icon: Icons.home_outlined,
          label: 'Ev',
          onTap: () {},
        ),
        const SizedBox(width: 10),
        _QuickChip(
          icon: Icons.work_outline,
          label: 'İş',
          onTap: () {},
        ),
      ],
    );
  }

  // === BOTTOM ACTIONS — Scheme + Map когда маршрут выбран ===
  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Icons.format_list_bulleted,
              label: 'Şema',
              onTap: () => _openScheme(_selectedLine!),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionButton(
              icon: Icons.map_outlined,
              label: 'Harita',
              onTap: () => _openMap(_selectedLine!),
            ),
          ),
        ],
      ),
    );
  }

  // === Placeholder для второй вкладки ===
  Widget _buildBuildRoute() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.alt_route, size: 64, color: AppColors.textTertiary),
            SizedBox(height: 16),
            Text(
              'Rota oluşturma yakında',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              'A → B noktaları arası en iyi rotayı bulacağız',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _openScheme(TransportLine line) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RouteSchemePage(line: line)),
    );
  }

  void _openMap(TransportLine line) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RouteDetailsPage(line: line)),
    );
  }
}

/// Chip с типом транспорта.
class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? color : AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isSelected ? Colors.white : color, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Карточка одного маршрута в сетке (как ONAY).
class _RouteCard extends StatelessWidget {
  final TransportLine line;
  final bool isSelected;
  final VoidCallback onTap;

  const _RouteCard({
    required this.line,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Когда выбрано — оранжевый акцент (как у ONAY жёлтый)
    final bg = isSelected ? AppColors.accent : AppColors.surface;
    final textColor = isSelected ? Colors.white : AppColors.textPrimary;
    final dotColor = isSelected ? Colors.white : line.color;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      elevation: isSelected ? 4 : 0,
      shadowColor: isSelected ? AppColors.accent.withValues(alpha: 0.4) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.accent : AppColors.border,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      line.code,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: textColor,
                      ),
                      maxLines: 1,
                    ),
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

/// Иконка-чип для быстрого доступа (Home/Work/bookmark).
class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: label.isEmpty ? 10 : 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.textPrimary),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Большая кнопка в bottom action bar (Scheme/Map).
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.accent, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.textPrimary, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
