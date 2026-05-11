import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Страница İstanbulkart — копирует UX как у ONAY (Cards).
/// — табы "Kartım" / "Diğer kartlar"
/// — большая карта-баланс (gradient blue, как настоящая İstanbulkart)
/// — 3 быстрых действия (Yükle / Aktar / Geçmiş)
/// — промо-баннер
/// — сетка сервисов (Kodla öde / Biletlerim / Metro / Aylık abonman)
class KartPage extends StatefulWidget {
  const KartPage({super.key});

  @override
  State<KartPage> createState() => _KartPageState();
}

class _KartPageState extends State<KartPage> {
  // 0 = Kartım, 1 = Diğer kartlar
  int _tabIndex = 0;

  // Настоящая İstanbulkart — flat, без градиента.
  // Стандартная анонимная карта — красная (90% людей юзают).
  // Варианты: красный (стандарт) / бирюзовый (студент) / синий (корп) / жёлтый (free-pass).
  static const Color _cardRed = Color(0xFFE63946);
  static const Color _cardRedDark = Color(0xFFB8202E); // полусердечко темнее на тон

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopTabs(),
            Expanded(
              child: _tabIndex == 0 ? _buildMyCard() : _buildOtherCards(),
            ),
          ],
        ),
      ),
    );
  }

  // === ВЕРХНИЕ ТАБЫ + bell ===
  Widget _buildTopTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  _tabBtn('Kartım', 0),
                  _tabBtn('Diğer kartlar', 1),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Иконка-колокольчик (notifications) — как в ONAY
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.notifications_outlined, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _tabBtn(String label, int index) {
    final active = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  // === TAB 1: KARTIM ===
  Widget _buildMyCard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        _IstanbulCard(
          balance: '45,50',
          trips: 0,
          location: 'İstanbul',
          cardColor: _cardRed,
          heartColor: _cardRedDark,
        ),
        const SizedBox(height: 12),
        _buildDots(),
        const SizedBox(height: 20),
        _buildActionRow(),
        const SizedBox(height: 20),
        _buildPromoBanner(),
        const SizedBox(height: 16),
        _buildServicesGrid(),
      ],
    );
  }

  /// Точки-индикаторы внизу карты (если несколько карт — несколько точек).
  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.border,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  // === Три быстрых действия: Yükle / Aktar / Geçmiş ===
  Widget _buildActionRow() {
    return Row(
      children: const [
        Expanded(child: _ActionTile(icon: Icons.add, label: 'Yükle')),
        SizedBox(width: 10),
        Expanded(child: _ActionTile(icon: Icons.swap_horiz, label: 'Aktar')),
        SizedBox(width: 10),
        Expanded(child: _ActionTile(icon: Icons.history, label: 'Geçmiş')),
      ],
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFFA855F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'İNDİRİMLİ ÖĞRENCİ\nKARTI NASIL AÇILIR?',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ),
          // Декоративная иконка справа
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }

  // === Сетка из 4 сервисов 2×2 ===
  Widget _buildServicesGrid() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: const [
        _ServiceTile(
          icon: Icons.qr_code,
          label: 'Kodla öde',
          color: Color(0xFFFF7A45),
        ),
        _ServiceTile(
          icon: Icons.confirmation_number,
          label: 'Biletlerim',
          color: Color(0xFF00B894),
        ),
        _ServiceTile(
          icon: Icons.subway,
          label: 'Metro ödeme',
          color: Color(0xFF0091D4),
        ),
        _ServiceTile(
          icon: Icons.calendar_month,
          label: 'Aylık abonman',
          color: Color(0xFF7C3AED),
        ),
      ],
    );
  }

  // === TAB 2: DİĞER KARTLAR ===
  Widget _buildOtherCards() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        const _OtherCardItem(name: 'Kart 1', balance: '458,09', trips: 3),
        const SizedBox(height: 10),
        const _OtherCardItem(name: 'Kart 2', balance: '528,55', trips: 4),
        const SizedBox(height: 10),
        const _OtherCardItem(name: 'Kart 3', balance: '0,00', trips: 0),
        const SizedBox(height: 16),
        // Кнопка добавить карту
        Material(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Kart Ekle',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.help_outline, size: 18),
            label: const Text('Nasıl çalışır?'),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// КАРТОЧКА İSTANBULKART
// Аутентичный дизайн post-2021 Monroe rebrand:
// — flat цвет (НЕ градиент)
// — большая полу-сердечко в тёмном тоне справа (бренд-элемент)
// — wordmark "istanbul♥" белым в верхнем левом
// ============================================================
class _IstanbulCard extends StatelessWidget {
  final String balance;
  final int trips;
  final String location;
  final Color cardColor;
  final Color heartColor;

  const _IstanbulCard({
    required this.balance,
    required this.trips,
    required this.location,
    required this.cardColor,
    required this.heartColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          color: cardColor, // flat — без градиента
          boxShadow: [
            BoxShadow(
              color: cardColor.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // === Большое полу-сердце справа (выходит за края) ===
            // CustomPaint рисует Path — фигуру сердечка bezier'ами.
            Positioned(
              right: -40,
              bottom: -30,
              child: SizedBox(
                width: 220,
                height: 220,
                child: CustomPaint(
                  painter: _HeartPainter(color: heartColor),
                ),
              ),
            ),
            // === Контент карты ===
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Wordmark "istanbul♥" (бренд)
                  Row(
                    children: [
                      const Text(
                        'istanbul',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 2),
                      // Half-heart глиф в логотипе
                      Icon(
                        Icons.favorite,
                        color: Colors.white.withValues(alpha: 0.95),
                        size: 16,
                      ),
                      const Spacer(),
                      // "Sanal" pill (виртуальная карта)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Sanal',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Баланс + "+" кнопка
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        balance,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 36,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text(
                          '₺',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$trips yolculuk, $location',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  // Нижняя строка: QR Göster + Kart detayları
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.qr_code, color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'QR Göster',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Kart detayları',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.keyboard_arrow_down,
                                color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Painter для большого сердечка-watermark на карте.
/// Использует Path с двумя bezier-кривыми — стандартный способ рисования сердца.
class _HeartPainter extends CustomPainter {
  final Color color;
  _HeartPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    final w = size.width;
    final h = size.height;
    // Начинаем снизу — острие сердца
    path.moveTo(w / 2, h * 0.9);
    // Левая половина (3 cubic безье повторяющие форму сердца)
    path.cubicTo(w * 0.2, h * 0.7, 0, h * 0.4, w * 0.25, h * 0.2);
    path.cubicTo(w * 0.4, h * 0.05, w * 0.5, h * 0.15, w / 2, h * 0.3);
    // Правая половина (симметрично)
    path.cubicTo(w * 0.5, h * 0.15, w * 0.6, h * 0.05, w * 0.75, h * 0.2);
    path.cubicTo(w, h * 0.4, w * 0.8, h * 0.7, w / 2, h * 0.9);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HeartPainter old) => old.color != color;
}

// ============================================================
// Один сервис в сетке (Kodla öde, Biletlerim, Metro и т.д.)
// ============================================================
class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _ServiceTile({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width - 40 - 10) / 2;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Container(
          width: width,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Один из 3 action-кнопок (Yükle / Aktar / Geçmiş)
// ============================================================
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ActionTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: AppColors.textPrimary),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Маленькая карточка в "Diğer kartlar"
// ============================================================
class _OtherCardItem extends StatelessWidget {
  final String name;
  final String balance;
  final int trips;
  const _OtherCardItem({
    required this.name,
    required this.balance,
    required this.trips,
  });

  @override
  Widget build(BuildContext context) {
    // Жёлтый цвет физической İstanbulkart (как в ONAY жёлтый)
    const yellow = Color(0xFFFFC048);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: yellow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'İstanbulkart',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Text(
                    balance,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '₺',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$trips yolculuk, İstanbul',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Detaylar',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down, size: 14),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
