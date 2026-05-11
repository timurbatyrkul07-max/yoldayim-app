import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/map_style.dart';

/// Notifier — управляет состоянием выбранного стиля.
/// Persistent — сохраняет в shared_preferences (диск).
class MapStyleNotifier extends Notifier<MapStyle> {
  static const _key = 'map_style';

  @override
  MapStyle build() {
    // Загружаем сохранённый стиль при старте (асинхронно).
    _loadPersisted();
    return MapStyle.voyager; // дефолт пока не загрузилось
  }

  Future<void> _loadPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      // Найти enum по имени, без падения если не существует.
      final style = MapStyle.values.firstWhere(
        (s) => s.name == saved,
        orElse: () => MapStyle.voyager,
      );
      state = style;
    }
  }

  Future<void> setStyle(MapStyle style) async {
    state = style; // обновляем UI мгновенно
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, style.name);
  }
}

/// Provider экспортирующий MapStyleNotifier.
final mapStyleProvider = NotifierProvider<MapStyleNotifier, MapStyle>(() {
  return MapStyleNotifier();
});
