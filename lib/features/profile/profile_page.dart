import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'pages/about_page.dart';
import 'pages/discounts_page.dart';
import 'pages/edit_profile_page.dart';
import 'pages/help_page.dart';
import 'pages/security_page.dart';
import 'pages/service_points_page.dart';

/// Меню профиля — точная копия "Menu" таба ONAY:
/// — карточка с аватаром / телефоном / Edit profile
/// — секция My city / Security / Service points
/// — Discounts
/// — Help / About / Exit
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                children: [
                  _ProfileCard(
                    phone: '+90 555 *** ** 51',
                    emailMissing: true,
                    onEditTap: () => _push(context, const EditProfilePage()),
                  ),
                  const SizedBox(height: 16),
                  // Группа 1: город + безопасность + точки
                  _MenuGroup(
                    items: [
                      _MenuItem(
                        icon: Icons.location_on_outlined,
                        color: AppColors.primary,
                        title: 'Şehrim',
                        trailing: 'İstanbul',
                        onTap: () {},
                      ),
                      _MenuItem(
                        icon: Icons.shield_outlined,
                        color: AppColors.primary,
                        title: 'Güvenlik',
                        onTap: () => _push(context, const SecurityPage()),
                      ),
                      _MenuItem(
                        icon: Icons.location_searching,
                        color: AppColors.primary,
                        title: 'Hizmet noktaları',
                        onTap: () => _push(context, const ServicePointsPage()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Группа 2: discounts
                  _MenuGroup(
                    items: [
                      _MenuItem(
                        icon: Icons.local_offer_outlined,
                        color: AppColors.accent,
                        title: 'İndirimler',
                        onTap: () => _push(context, const DiscountsPage()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Группа 3: help + about
                  _MenuGroup(
                    items: [
                      _MenuItem(
                        icon: Icons.help_outline,
                        color: AppColors.primary,
                        title: 'Yardım',
                        onTap: () => _push(context, const HelpPage()),
                      ),
                      _MenuItem(
                        icon: Icons.info_outline,
                        color: AppColors.primary,
                        title: 'Uygulama hakkında',
                        trailing: 'v 1.0.0',
                        onTap: () => _push(context, const AboutPage()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Группа 4: exit
                  _MenuGroup(
                    items: [
                      _MenuItem(
                        icon: Icons.logout,
                        color: AppColors.error,
                        title: 'Çıkış',
                        titleColor: AppColors.error,
                        onTap: () {},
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Menü',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.settings_outlined, size: 20),
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

/// Карточка профиля сверху — аватар, телефон, кнопка Edit.
class _ProfileCard extends StatelessWidget {
  final String phone;
  final bool emailMissing;
  final VoidCallback onEditTap;

  const _ProfileCard({
    required this.phone,
    required this.emailMissing,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Аватар — оранжевый круг с иконкой
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          phone,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified,
                            color: Color(0xFF1DA1F2), size: 16),
                      ],
                    ),
                    if (emailMissing)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'E-posta eksik',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Кнопка Edit profile
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onEditTap,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Profili düzenle'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Группа меню — белая карточка с несколькими _MenuItem внутри.
class _MenuGroup extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final last = i == items.length - 1;
          return Column(
            children: [
              items[i],
              if (!last)
                const Padding(
                  padding: EdgeInsets.only(left: 56),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
            ],
          );
        }),
      ),
    );
  }
}

/// Один пункт меню — иконка + название + опц. trailing-текст + chevron.
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? trailing;
  final Color? titleColor;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.title,
    this.trailing,
    this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: titleColor ?? AppColors.textPrimary,
                ),
              ),
            ),
            if (trailing != null) ...[
              Text(
                trailing!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
