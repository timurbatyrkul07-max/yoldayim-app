import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'location_service.dart';

/// Глобальный сервис локации — singleton через Riverpod.
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

/// Текущее положение пользователя (асинхронно загружается на старте).
///
/// Riverpod NotifierProvider даёт нам:
/// — `state` — текущее значение (LatLng? — может быть null если не получили)
/// — методы для перезагрузки
///
/// AsyncNotifier — версия для async-операций. Виджеты, которые watch'ат
/// этот провайдер, автоматически получают AsyncValue (loading/error/data).
class UserLocationNotifier extends AsyncNotifier<LatLng?> {
  @override
  Future<LatLng?> build() async {
    // Первая загрузка при создании
    final service = ref.read(locationServiceProvider);
    return service.getCurrentLocation();
  }

  /// Перезапросить локацию (например, юзер тапнул "find me").
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final service = ref.read(locationServiceProvider);
      return service.getCurrentLocation();
    });
  }
}

final userLocationProvider =
    AsyncNotifierProvider<UserLocationNotifier, LatLng?>(() {
  return UserLocationNotifier();
});
