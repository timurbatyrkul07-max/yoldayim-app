import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

/// Репозиторий геометрии маршрутов (LineString'и для рисования на карте).
/// Один маршрут может иметь несколько направлений (GIDIS / DÖNÜŞ),
/// поэтому возвращаем List<List<LatLng>>.
class RouteGeometryRepository {
  // Кэш: code -> список направлений (каждое — список точек)
  Map<String, List<List<LatLng>>>? _cached;

  Future<List<List<LatLng>>?> getGeometry(String code) async {
    final all = await _loadAll();
    return all[code];
  }

  Future<Map<String, List<List<LatLng>>>> _loadAll() async {
    if (_cached != null) return _cached!;

    // Загружаем оба файла параллельно: автобусы и rail
    final results = await Future.wait([
      rootBundle.loadString('assets/data/routes_geometry.json'),
      rootBundle.loadString('assets/data/rail_geometry.json'),
    ]);

    final result = <String, List<List<LatLng>>>{};

    // Парсим оба JSON одинаково (структура совпадает)
    for (final raw in results) {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      json.forEach((code, dirs) {
        final directionsList = dirs as List<dynamic>;
        result[code] = directionsList.map((dir) {
          final points = dir as List<dynamic>;
          return points.map((p) {
            final coords = p as List<dynamic>;
            return LatLng(
              (coords[1] as num).toDouble(),
              (coords[0] as num).toDouble(),
            );
          }).toList();
        }).toList();
      });
    }

    _cached = result;
    return result;
  }
}
