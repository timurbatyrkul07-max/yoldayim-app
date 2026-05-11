import 'package:shared_preferences/shared_preferences.dart';

/// Репозиторий избранного — хранит коды маршрутов на диске.
///
/// SharedPreferences — это key-value storage для маленьких данных (как localStorage в браузере).
/// Список строк сохраняется через setStringList/getStringList.
class FavoritesRepository {
  static const _key = 'favorite_route_codes';

  /// Загружает все коды (например ['34BZ', 'M4', '15F']).
  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  /// Перезаписывает весь список.
  Future<void> save(List<String> codes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, codes);
  }
}
