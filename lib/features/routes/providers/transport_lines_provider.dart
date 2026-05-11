import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../shared/models/transport_line.dart';
import '../data/transport_lines_repository.dart';
import '../data/route_geometry_repository.dart';
import '../data/route_stops_repository.dart';

final transportLinesRepositoryProvider = Provider<TransportLinesRepository>((ref) {
  return TransportLinesRepository();
});

final transportLinesProvider = FutureProvider<List<TransportLine>>((ref) async {
  final repo = ref.read(transportLinesRepositoryProvider);
  return repo.getAllLines();
});

final routeGeometryRepositoryProvider = Provider<RouteGeometryRepository>((ref) {
  return RouteGeometryRepository();
});

/// Family Provider — параметризованный. Передаём code маршрута.
/// Тогда Riverpod кэширует геометрию ПО КОДУ — повторный запрос мгновенный.
final routeGeometryProvider =
    FutureProvider.family<List<List<LatLng>>?, String>((ref, code) async {
  final repo = ref.read(routeGeometryRepositoryProvider);
  return repo.getGeometry(code);
});

final routeStopsRepositoryProvider = Provider<RouteStopsRepository>((ref) {
  return RouteStopsRepository();
});

/// Provider остановок маршрута. Family — параметризован кодом маршрута.
final routeStopsProvider =
    FutureProvider.family<List<RouteStop>?, String>((ref, code) async {
  final repo = ref.read(routeStopsRepositoryProvider);
  return repo.getStops(code);
});
