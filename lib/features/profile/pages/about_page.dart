import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// "Uygulama hakkında" (screenshot IMG_7529).
/// Логотип + версия + User Agreement / Consent / Rate + соцсети.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Uygulama hakkında',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 40),
          // Логотип-иконка приложения
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.directions_bus,
                  color: Colors.white, size: 60),
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Yoldayım',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Uygulama sürümü v 1.0.0',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const Center(
            child: Text(
              'Cihaz: iPhone',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: const [
                _Row(title: 'Kullanıcı Sözleşmesi'),
                _Sep(),
                _Row(title: 'Veri toplama ve işleme onayı'),
                _Sep(),
                _Row(title: 'Uygulamayı değerlendir'),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Center(
            child: Text(
              'Haberler ve faydalı bilgiler:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(height: 12),
          // Соцсети
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SocialIcon(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFC107),
                    Color(0xFFE91E63),
                    Color(0xFF9C27B0)
                  ],
                ),
                icon: Icons.camera_alt,
              ),
              const SizedBox(width: 16),
              _SocialIcon(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2AABEE), Color(0xFF229ED9)],
                ),
                icon: Icons.send,
              ),
              const SizedBox(width: 16),
              _SocialIcon(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
                icon: Icons.directions_bus,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  const _Row({required this.title});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _Sep extends StatelessWidget {
  const _Sep();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Divider(height: 1, color: AppColors.divider),
      );
}

class _SocialIcon extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  const _SocialIcon({required this.gradient, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: gradient,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }
}
