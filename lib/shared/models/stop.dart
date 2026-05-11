import 'package:latlong2/latlong.dart';

/// Модель одной автобусной остановки İETT.
///
/// Принцип: одна модель = один реальный объект мира.
/// Здесь: один Stop = одна реальная остановка в İstanbul.
class Stop {
  final String id; // внутренний ID İETT
  final String code; // DURAK_KODU — то что на самой остановке
  final String name; // название (например "MERCAN YUVASI")
  final String direction; // YON_BILGISI (направление)
  final LatLng location; // координаты [lat, lng]
  final bool isActive;

  const Stop({
    required this.id,
    required this.code,
    required this.name,
    required this.direction,
    required this.location,
    required this.isActive,
  });

  /// Конструктор-фабрика из JSON (одна "feature" GeoJSON).
  /// factory — означает что метод может вернуть существующий объект или новый.
  factory Stop.fromGeoJson(Map<String, dynamic> feature) {
    final props = feature['properties'] as Map<String, dynamic>;
    final coords = feature['geometry']['coordinates'] as List<dynamic>;

    // GeoJSON хранит координаты как [longitude, latitude] — НЕ как Google!
    final lng = (coords[0] as num).toDouble();
    final lat = (coords[1] as num).toDouble();

    return Stop(
      id: props['ID']?.toString() ?? '',
      code: props['DURAK_KODU']?.toString() ?? '',
      name: props['ADI']?.toString() ?? 'Bilinmiyor',
      direction: props['YON_BILGISI']?.toString() ?? '',
      location: LatLng(lat, lng),
      isActive: props['DURUMU']?.toString() == '1',
    );
  }
}
