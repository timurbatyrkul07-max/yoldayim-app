import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

/// Одна остановка маршрута: имя + координаты.
/// `lat`/`lon` могут быть 0.0 если API не отдал координаты (для метро).
class RouteStop {
  final String name;
  final double lat;
  final double lon;

  const RouteStop({required this.name, required this.lat, required this.lon});

  /// Удобный геттер — есть ли реальные координаты.
  bool get hasLocation => lat != 0.0 && lon != 0.0;

  /// Конвертация в LatLng для отображения на карте.
  LatLng? get location => hasLocation ? LatLng(lat, lon) : null;
}

/// Репозиторий упорядоченных остановок по маршрутам.
///
/// Данные собраны Python-скриптом `scripts/build_route_stops.py` из:
/// — Metro İstanbul API (metro/tram/funicular)
/// — İETT GTFS bundle (автобусы)
///
/// При первом обращении парсит JSON и кэширует в памяти.
class RouteStopsRepository {
  Map<String, List<RouteStop>>? _cached;

  Future<List<RouteStop>?> getStops(String routeCode) async {
    final all = await _loadAll();
    return all[routeCode];
  }

  Future<Map<String, List<RouteStop>>> _loadAll() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString('assets/data/route_stops.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final result = <String, List<RouteStop>>{};
    json.forEach((code, list) {
      final stops = (list as List<dynamic>).map((s) {
        final m = s as Map<String, dynamic>;
        return RouteStop(
          name: m['name'] as String,
          lat: (m['lat'] as num).toDouble(),
          lon: (m['lon'] as num).toDouble(),
        );
      }).toList();
      result[code] = stops;
    });
    _cached = result;
    return result;
  }
}
