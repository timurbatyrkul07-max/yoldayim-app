import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Güvenlik — настройки безопасности (screenshot IMG_7524).
/// Face ID toggle + Change access code / Security word / Elevated access.
class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  bool _faceId = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Güvenlik',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Face ID карточка — отдельно, со свитчем
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Face ID',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              value: _faceId,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _faceId = v),
            ),
          ),
          const SizedBox(height: 14),
          // Остальные пункты сгруппированы
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _row('Erişim kodunu değiştir'),
                const _Divider(),
                _row('Güvenlik sözcüğü'),
                const _Divider(),
                _row('Yükseltilmiş erişim'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String title) {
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
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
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

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Divider(height: 1, color: AppColors.divider),
      );
}
