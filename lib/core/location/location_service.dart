import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Сервис для работы с GPS.
/// Один на всё приложение — не дублируем логику разрешений.
class LocationService {
  /// Получить текущее положение пользователя.
  /// Возвращает null если: GPS выключен, отказано в разрешении, ошибка.
  Future<LatLng?> getCurrentLocation() async {
    // Шаг 1: Проверяем включён ли GPS на устройстве.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null; // GPS выключен в настройках телефона
    }

    // Шаг 2: Проверяем разрешение приложения.
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      // Запрашиваем — iOS покажет диалог "Allow / Don't Allow".
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null; // Юзер отказал
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Юзер запретил навсегда — надо отправить в Настройки.
      return null;
    }

    // Шаг 3: Получаем положение.
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, // высокая точность (медленнее)
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      return null;
    }
  }
}
