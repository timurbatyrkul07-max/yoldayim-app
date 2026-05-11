import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/models/transport_line.dart';
import '../routes/pages/route_details_page.dart';
import '../routes/pages/route_scheme_page.dart';
import '../routes/providers/transport_lines_provider.dart';
import 'providers/favorites_provider.dart';

/// Избранные маршруты.
/// — пусто: красивый empty state
/// — есть: список с тапом → детали + кнопкой удалить
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favsAsync = ref.watch(favoritesProvider);
    final linesAsync = ref.watch(transportLinesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Favoriler',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: favsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (favs) {
          if (favs.isEmpty) return _buildEmpty();
          return linesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Hata: $e')),
            data: (lines) {
              final favLines = lines.where((l) => favs.contains(l.code)).toList();
              return _buildList(context, ref, favLines);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bookmark_border,
                size: 48, color: AppColors.accent),
          ),
          const SizedBox(height: 20),
          const Text(
            'Favori hatların',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Bir hattın detay sayfasında ⭐ butonuna basarak buraya kaydet',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<TransportLine> lines) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      itemCount: lines.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final line = lines[i];
        return _FavoriteCard(
          line: line,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => RouteSchemePage(line: line)),
          ),
          onMapTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => RouteDetailsPage(line: line)),
          ),
          onRemove: () =>
              ref.read(favoritesProvider.notifier).toggle(line.code),
        );
      },
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final TransportLine line;
  final VoidCallback onTap;
  final VoidCallback onMapTap;
  final VoidCallback onRemove;

  const _FavoriteCard({
    required this.line,
    required this.onTap,
    required this.onMapTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Бейдж маршрута (цвет линии)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: line.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        line.code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(line.type.icon,
                            size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          line.type.label,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.map_outlined,
                    color: AppColors.primary, size: 22),
                tooltip: 'Harita',
                onPressed: onMapTap,
              ),
              IconButton(
                icon: const Icon(Icons.bookmark, color: AppColors.accent),
                tooltip: 'Favoriden kaldır',
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
