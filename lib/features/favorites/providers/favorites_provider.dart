import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository();
});

/// Notifier — управляет состоянием избранного.
/// Держим Set<String> (коды маршрутов) для O(1) проверки contains.
class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final repo = ref.read(favoritesRepositoryProvider);
    final list = await repo.load();
    return list.toSet();
  }

  /// Тоггл — если есть, удаляем. Если нет, добавляем.
  Future<void> toggle(String code) async {
    // .valueOrNull даёт текущее значение если уже загружено, иначе null
    final current = state.valueOrNull ?? <String>{};
    final updated = Set<String>.from(current);
    if (updated.contains(code)) {
      updated.remove(code);
    } else {
      updated.add(code);
    }
    // Оптимистично обновляем UI до записи на диск
    state = AsyncValue.data(updated);
    await ref.read(favoritesRepositoryProvider).save(updated.toList());
  }

  bool isFavorite(String code) {
    return state.valueOrNull?.contains(code) ?? false;
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, Set<String>>(() {
  return FavoritesNotifier();
});
