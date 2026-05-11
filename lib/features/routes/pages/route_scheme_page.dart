import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/transport_line.dart';
import '../data/route_stops_repository.dart';
import '../providers/transport_lines_provider.dart';

/// Схема маршрута — вертикальный список остановок с временем прибытия.
///
/// Данные остановок реальные (из Metro İstanbul API + İETT GTFS bundle),
/// preprocessed в assets/data/route_stops.json.
///
/// Времена прибытия пока mock — рассчитываются от текущего времени с шагом 2 мин.
/// Когда подключим real-time SOAP API İETT, заменим _generateBusPositions
/// на провайдер с реальными координатами автобусов.
class RouteSchemePage extends ConsumerStatefulWidget {
  final TransportLine line;

  const RouteSchemePage({super.key, required this.line});

  @override
  ConsumerState<RouteSchemePage> createState() => _RouteSchemePageState();
}

class _RouteSchemePageState extends ConsumerState<RouteSchemePage> {
  int _direction = 0; // 0 = прямое, 1 = обратное

  @override
  Widget build(BuildContext context) {
    final stopsAsync = ref.watch(routeStopsProvider(widget.line.code));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildDirectionSwitcher(stopsAsync.valueOrNull),
            _buildUpdatedBar(),
            Expanded(
              child: stopsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(child: Text('Hata: $e')),
                data: (stops) {
                  if (stops == null || stops.isEmpty) {
                    return _buildEmpty();
                  }
                  final ordered =
                      _direction == 0 ? stops : stops.reversed.toList();
                  final busIndices = _generateBusPositions(ordered.length);
                  return _buildTimeline(ordered, busIndices);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === HEADER: ← / Şema / 🗺 ===
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          const Text(
            'Şema',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.of(context).pop('map'),
          ),
        ],
      ),
    );
  }

  // === Badge маршрута + From/To с swap кнопкой ===
  Widget _buildDirectionSwitcher(List<RouteStop>? stops) {
    // Если есть реальные остановки — используем первую/последнюю как from/to
    final hasStops = stops != null && stops.isNotEmpty;
    final start = hasStops ? stops.first.name : (widget.line.startStop ?? '—');
    final end = hasStops ? stops.last.name : (widget.line.endStop ?? '—');
    final from = _direction == 0 ? start : end;
    final to = _direction == 0 ? end : start;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RouteBadge(line: widget.line),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    from,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => setState(() => _direction = 1 - _direction),
                ),
                Expanded(
                  child: Text(
                    to,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // === Status bar: "Обновлено... — Varış:" ===
  Widget _buildUpdatedBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          const Icon(Icons.wifi, size: 14, color: AppColors.success),
          const SizedBox(width: 6),
          const Text(
            'Yeni güncellendi',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const Spacer(),
          const Text(
            'Varış:',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.warning_amber, size: 64, color: AppColors.textTertiary),
          SizedBox(height: 12),
          Text('Bu hat için durak verisi yok',
              style: TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text(
            'Veriler yakında güncellenecek',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(List<RouteStop> stops, Set<int> busIndices) {
    final now = DateTime.now();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: stops.length,
      itemBuilder: (context, index) {
        final stop = stops[index];
        // Каждая следующая остановка +2 минуты (моковое время)
        final arrival = now.add(Duration(minutes: index * 2));
        final timeStr =
            '${arrival.hour.toString().padLeft(2, '0')}:${arrival.minute.toString().padLeft(2, '0')}';

        return _TimelineStop(
          name: stop.name,
          time: timeStr,
          isFirst: index == 0,
          isLast: index == stops.length - 1,
          hasBus: busIndices.contains(index),
        );
      },
    );
  }

  /// Mock позиции автобусов — на 25%/60% маршрута.
  /// TODO: заменить на real-time data из İETT SOAP API.
  Set<int> _generateBusPositions(int totalStops) {
    if (totalStops < 4) return {};
    return {(totalStops * 0.25).round(), (totalStops * 0.6).round()};
  }
}

/// Одна точка timeline — точка-кружочек + название + время.
class _TimelineStop extends StatelessWidget {
  final String name;
  final String time;
  final bool isFirst;
  final bool isLast;
  final bool hasBus;

  const _TimelineStop({
    required this.name,
    required this.time,
    required this.isFirst,
    required this.isLast,
    required this.hasBus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Левая колонка: чёрная линия + точка остановки + опц. пин автобуса
            SizedBox(
              width: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: 3,
                          color: isFirst ? Colors.transparent : Colors.black87,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 3,
                          color: isLast ? Colors.transparent : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.black87, width: 3),
                    ),
                  ),
                  if (hasBus)
                    Positioned(
                      left: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.error.withValues(alpha: 0.4),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.directions_bus,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: isLast
                        ? BorderSide.none
                        : const BorderSide(color: AppColors.divider),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontWeight:
                              isFirst || isLast ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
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

class _RouteBadge extends StatelessWidget {
  final TransportLine line;
  const _RouteBadge({required this.line});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: line.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(line.type.icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(
            line.code,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
