import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Yardım (screenshot IMG_7528).
/// Список: Rehber / Çağrı merkezi / Özellikler / Hizmet merkezleri / Acil servisler.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Yardım',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: const [
                _Row(icon: Icons.help_outline, title: 'Yoldayım Rehberi'),
                _Sep(),
                _Row(icon: Icons.phone_outlined, title: 'Çağrı merkezi'),
                _Sep(),
                _Row(icon: Icons.info_outline,
                    title: 'Yoldayım uygulamasının özellikleri'),
                _Sep(),
                _Row(icon: Icons.map_outlined, title: 'Hizmet merkezleri'),
                _Sep(),
                _Row(icon: Icons.warning_amber_outlined,
                    title: 'Acil servisler'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  const _Row({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 14),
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
        padding: EdgeInsets.only(left: 50),
        child: Divider(height: 1, color: AppColors.divider),
      );
}
