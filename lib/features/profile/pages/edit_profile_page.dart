import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// "Profilim" — редактирование (как screenshot IMG_7530).
/// 4 ряда: Phone / E-mail / Change password / Delete account.
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Profilim',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Group([
            _Row(
              title: 'Telefon numarası',
              trailing: '+90 555 *** ** 51',
              onTap: () {},
            ),
            _Row(title: 'E-posta', onTap: () {}),
            _Row(title: 'Şifre değiştir', onTap: () {}),
          ]),
          const SizedBox(height: 14),
          _Group([
            _Row(
              title: 'Hesabı sil',
              trailingIcon: Icons.delete_outline,
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final List<_Row> rows;
  const _Group(this.rows);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(rows.length, (i) {
          final last = i == rows.length - 1;
          return Column(
            children: [
              rows[i],
              if (!last)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final String? trailing;
  final IconData? trailingIcon;
  final VoidCallback onTap;

  const _Row({
    required this.title,
    this.trailing,
    this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null) ...[
              Text(
                trailing!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textTertiary),
            ] else if (trailingIcon != null)
              Icon(trailingIcon, size: 20, color: AppColors.textTertiary)
            else
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
