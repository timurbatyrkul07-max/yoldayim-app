import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/transport_line.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../map/data/map_style.dart';
import '../../map/providers/map_style_provider.dart';
import '../data/route_stops_repository.dart';
import '../providers/transport_lines_provider.dart';

/// Страница детали маршрута.
/// Показывает: карта + линия маршрута + ВСЕ остановки + автобусы (mock).
class RouteDetailsPage extends ConsumerWidget {
  final TransportLine line;

  const RouteDetailsPage({super.key, required this.line});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Параллельно подгружаем геометрию И остановки маршрута.
    // Riverpod сам управляет кэшированием — повторный заход моментальный.
    final geoAsync = ref.watch(routeGeometryProvider(line.code));
    final stopsAsync = ref.watch(routeStopsProvider(line.code));
    final mapStyle = ref.watch(mapStyleProvider);

    return Scaffold(
      body: geoAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Hata: $e')),
        data: (geometry) => _buildContent(
          context,
          geometry,
          stopsAsync.valueOrNull ?? const [],
          mapStyle,
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<List<LatLng>>? geometry,
    List<RouteStop> stops,
    MapStyle mapStyle,
  ) {
    // Считаем bounds (рамку) маршрута чтобы вписать карту в неё.
    final bounds = _calculateBounds(geometry);

    return Stack(
      children: [
        // === Карта ===
        FlutterMap(
          options: MapOptions(
            initialCameraFit: bounds != null
                ? CameraFit.bounds(
                    bounds: bounds,
                    padding: const EdgeInsets.all(60),
                  )
                : null,
            initialCenter: bounds == null
                ? const LatLng(41.0082, 28.9784)
                : bounds.center,
            initialZoom: 11,
          ),
          children: [
            TileLayer(
              urlTemplate: mapStyle.urlTemplate,
              subdomains: List<String>.from(mapStyle.subdomains),
              userAgentPackageName: 'co.ggtech.yoldayim_app',
              key: ValueKey(mapStyle.name),
            ),
            // === Линия маршрута ===
            if (geometry != null && geometry.isNotEmpty)
              PolylineLayer(
                polylines: geometry
                    .map((points) => Polyline(
                          points: points,
                          color: line.color,
                          strokeWidth: 4,
                          // Белая тень для контраста с картой
                          borderColor: Colors.white,
                          borderStrokeWidth: 2,
                        ))
                    .toList(),
              ),
            // === ОСТАНОВКИ маршрута — белые кружочки с цветной обводкой ===
            // Отдельный слой ПОД автобусами чтобы автобусы рисовались поверх.
            // Берём только остановки С координатами (метро без координат пропускаем).
            if (stops.isNotEmpty)
              MarkerLayer(
                markers: stops
                    .where((s) => s.hasLocation)
                    .map((s) => Marker(
                          point: s.location!,
                          width: 16,
                          height: 16,
                          child: _StopMarker(
                            name: s.name,
                            color: line.color,
                          ),
                        ))
                    .toList(),
              ),
            // === Маркеры начала/конца ===
            if (geometry != null && geometry.isNotEmpty)
              MarkerLayer(
                markers: [
                  // Начало (зелёная)
                  Marker(
                    point: geometry.first.first,
                    width: 32,
                    height: 32,
                    child: _EndpointMarker(color: AppColors.success, icon: Icons.play_arrow),
                  ),
                  // Конец (красная)
                  Marker(
                    point: geometry.first.last,
                    width: 32,
                    height: 32,
                    child: _EndpointMarker(color: AppColors.error, icon: Icons.flag),
                  ),
                ],
              ),
            // === Автобусы — пины вдоль маршрута (mock, без real-time) ===
            if (geometry != null && geometry.isNotEmpty)
              MarkerLayer(
                markers: _generateBusMarkers(geometry, line.color),
              ),
          ],
        ),

        // === Кнопка назад ===
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          child: _RoundBtn(
            icon: Icons.arrow_back,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),

        // === Info card сверху ===
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 72,
          right: 72,
          child: _RouteInfoCard(line: line),
        ),

        // === Кнопка избранного (правый верх) ===
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          right: 16,
          child: _FavoriteButton(code: line.code),
        ),

        // === Bottom sheet с инфо ===
        Align(
          alignment: Alignment.bottomCenter,
          child: _RouteBottomPanel(line: line, geometry: geometry),
        ),
      ],
    );
  }

  /// Генерирует mock пины автобусов вдоль маршрута.
  /// Берёт 25%, 50%, 75% точки полилинии и ставит туда пин.
  /// Когда подключим SOAP API İETT, заменим на реальные координаты.
  List<Marker> _generateBusMarkers(List<List<LatLng>> geometry, Color color) {
    final result = <Marker>[];
    for (final dir in geometry) {
      if (dir.length < 5) continue;
      // 3 mock автобуса на каждом направлении
      for (final ratio in [0.25, 0.5, 0.75]) {
        final idx = (dir.length * ratio).round().clamp(0, dir.length - 1);
        result.add(
          Marker(
            point: dir[idx],
            width: 32,
            height: 32,
            child: _BusMarker(color: color),
          ),
        );
      }
    }
    return result;
  }

  /// Считает bounds всех точек маршрута — чтоб карта показала весь маршрут.
  LatLngBounds? _calculateBounds(List<List<LatLng>>? geometry) {
    if (geometry == null || geometry.isEmpty) return null;
    final allPoints = geometry.expand((dir) => dir).toList();
    if (allPoints.isEmpty) return null;
    return LatLngBounds.fromPoints(allPoints);
  }
}

/// Маркер остановки — белый кружочек с цветной обводкой.
/// Tap показывает название в SnackBar (короткое всплывающее уведомление).
class _StopMarker extends StatelessWidget {
  final String name;
  final Color color;

  const _StopMarker({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(name),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              backgroundColor: color,
            ),
          );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Пин автобуса на карте (красный круг с иконкой 🚌).
class _BusMarker extends StatelessWidget {
  final Color color;
  const _BusMarker({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.directions_bus, color: Colors.white, size: 16),
    );
  }
}

class _EndpointMarker extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _EndpointMarker({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 16),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

/// Кнопка bookmark — слушает favoritesProvider, тоггл по клику.
class _FavoriteButton extends ConsumerWidget {
  final String code;
  const _FavoriteButton({required this.code});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider).valueOrNull ?? <String>{};
    final isFav = favs.contains(code);

    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => ref.read(favoritesProvider.notifier).toggle(code),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            isFav ? Icons.bookmark : Icons.bookmark_border,
            color: isFav ? AppColors.accent : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _RouteInfoCard extends StatelessWidget {
  final TransportLine line;
  const _RouteInfoCard({required this.line});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: line.color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      line.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    line.type.label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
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

class _RouteBottomPanel extends StatelessWidget {
  final TransportLine line;
  final List<List<LatLng>>? geometry;

  const _RouteBottomPanel({required this.line, required this.geometry});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final hasDirections = geometry != null && geometry!.length > 1;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (line.startStop != null && line.endStop != null) ...[
            Row(
              children: [
                const Icon(Icons.trip_origin, color: AppColors.success, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    line.startStop!,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(left: 6, top: 2, bottom: 2),
              child: SizedBox(width: 2, height: 16,
                  child: VerticalDivider(color: AppColors.border, thickness: 2)),
            ),
            Row(
              children: [
                const Icon(Icons.place, color: AppColors.error, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    line.endStop!,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              if (line.lengthKm != null) ...[
                const Icon(Icons.straighten, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${line.lengthKm!.toStringAsFixed(1)} km',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(width: 16),
              ],
              if (line.durationMin != null) ...[
                const Icon(Icons.timer, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${line.durationMin} dk',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(width: 16),
              ],
              if (hasDirections) ...[
                const Icon(Icons.swap_horiz, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${geometry!.length} yön',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
