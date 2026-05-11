import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Логотип-иконка Yoldayım — rounded square (как iOS app icon).
///
/// Концепция:
/// — Bosphorus Blue градиент фон
/// — Большая курсивная "Y" белым (продолжает стиль splash "yoldayım")
/// — Маленькое оранжевое сердечко в правом верхнем углу (бренд-акцент)
/// — Волна снизу (намёк на Босфор)
///
/// Использование:
///   YoldayimLogo(size: 80)      — компактная иконка
///   YoldayimLogo(size: 160)     — большая для splash/about
class YoldayimLogo extends StatelessWidget {
  final double size;
  final bool withWordmark; // показывать ли "yoldayım" текст снизу

  const YoldayimLogo({
    super.key,
    this.size = 80,
    this.withWordmark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(),
        if (withWordmark) ...[
          SizedBox(height: size * 0.16),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'yoldayım',
                style: GoogleFonts.poppins(
                  fontSize: size * 0.32,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.8,
                  height: 1,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 3),
              Padding(
                padding: EdgeInsets.only(bottom: size * 0.05),
                child: Icon(
                  Icons.favorite,
                  color: AppColors.accent,
                  size: size * 0.18,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildIcon() {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // === Rounded square фон (как iOS app icon) ===
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              // iOS app icon — squircle с радиусом ~22%
              borderRadius: BorderRadius.circular(size * 0.22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: size * 0.2,
                  offset: Offset(0, size * 0.08),
                ),
              ],
            ),
          ),
          // === Волна снизу (Bosphorus) ===
          ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.22),
            child: SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _WavePainter(
                  color: Colors.white.withValues(alpha: 0.18),
                ),
              ),
            ),
          ),
          // === Стилизованная "Y" в центре ===
          Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: size * 0.06),
              child: Text(
                'Y',
                style: GoogleFonts.poppins(
                  fontSize: size * 0.7,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  color: Colors.white,
                  height: 1,
                  letterSpacing: -2,
                ),
              ),
            ),
          ),
          // === Сердечко-акцент в правом верхнем углу ===
          Positioned(
            top: size * 0.10,
            right: size * 0.10,
            child: Container(
              width: size * 0.22,
              height: size * 0.22,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.5),
                    blurRadius: size * 0.08,
                  ),
                ],
              ),
              child: Icon(
                Icons.favorite,
                color: Colors.white,
                size: size * 0.13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Рисует волну в нижней трети — намёк на Босфор.
/// Используется внутри ClipRRect чтобы не вылезала за rounded углы.
class _WavePainter extends CustomPainter {
  final Color color;
  _WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    final w = size.width;
    final h = size.height;
    // Волна начинается на 70% высоты слева, поднимается до 60% посередине,
    // опускается до 75% справа.
    path.moveTo(0, h * 0.70);
    path.quadraticBezierTo(w * 0.25, h * 0.60, w * 0.5, h * 0.68);
    path.quadraticBezierTo(w * 0.75, h * 0.76, w, h * 0.62);
    // Закрываем форму вниз
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
