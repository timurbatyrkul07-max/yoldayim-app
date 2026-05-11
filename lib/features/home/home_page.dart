import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../routes/routes_page.dart';
import '../kart/kart_page.dart';
import '../favorites/favorites_page.dart';
import '../profile/profile_page.dart';

/// Главный экран приложения.
/// Содержит 4 таба + центральную QR-кнопку.
///
/// Здесь мы используем StatefulWidget, потому что текущий таб (currentIndex)
/// — это состояние, которое меняется по клику пользователя.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Индекс текущего таба (0 = Routes, 1 = Kart, 2 = Favorites, 3 = Profile)
  int _currentIndex = 0;

  // Список наших 4 экранов.
  // const — потому что они не меняются.
  static const List<Widget> _pages = [
    RoutesPage(),
    KartPage(),
    FavoritesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack показывает один из children по индексу.
      // Главное отличие от обычного if: ВСЕ экраны остаются в памяти,
      // и при переключении сохраняется их состояние (скролл, ввод и т.д.).
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // === Центральная QR-кнопка (плавает над bar) ===
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent, // оранжевая для контраста
        onPressed: () => _showQRSheet(context),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
      ),
      // Позиция FAB — в центре, "влитая" в bottomBar.
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // === Нижняя панель навигации ===
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: AppColors.surface,
        elevation: 12,
        height: 68, // фиксированная высота — чтоб не было overflow
        padding: EdgeInsets.zero, // убираем дефолтные отступы BottomAppBar
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(icon: Icons.directions_bus, label: 'Hatlar', index: 0),
            _navItem(icon: Icons.credit_card, label: 'Kartım', index: 1),
            const SizedBox(width: 48), // место под FAB
            _navItem(icon: Icons.bookmark, label: 'Favoriler', index: 2),
            _navItem(icon: Icons.person, label: 'Profil', index: 3),
          ],
        ),
      ),
    );
  }

  /// Один элемент нижней навигации.
  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isActive = _currentIndex == index;
    final color = isActive ? AppColors.primary : AppColors.textTertiary;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                color: color,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Всплывающее окно для QR-сканера (потом подключим реальный сканер).
  void _showQRSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            const Icon(Icons.qr_code_scanner, size: 80, color: AppColors.accent),
            const SizedBox(height: 16),
            const Text(
              'QR Tarayıcı',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Durağı tarayarak otobüs bilgilerini gör',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
