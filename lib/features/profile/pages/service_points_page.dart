import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';
import '../../map/data/map_style.dart';
import '../../map/providers/map_style_provider.dart';

/// Hizmet noktaları (Service points) — карта с точками продажи/пополнения
/// İstanbulkart (screenshots IMG_7525, IMG_7526).
///
/// Точки mock'овые — реального API Belbim публично нет. Когда будет —
/// заменим _topUpPoints / _distributionPoints на провайдеры.
class ServicePointsPage extends ConsumerStatefulWidget {
  const ServicePointsPage({super.key});

  @override
  ConsumerState<ServicePointsPage> createState() => _ServicePointsPageState();
}

class _ServicePointsPageState extends ConsumerState<ServicePointsPage> {
  // 0 = Dağıtım (Distribution), 1 = Yükleme (Top up)
  int _tab = 0;

  // Mock-точки распространения карт. Известные районы İstanbul.
  final List<_ServicePoint> _distributionPoints = const [
    _ServicePoint('Belbim Genel Müdürlüğü', LatLng(41.0648, 28.9869), 1),
    _ServicePoint('Mecidiyeköy Hizmet Merkezi', LatLng(41.0671, 28.9876), 2),
    _ServicePoint('Taksim', LatLng(41.0370, 28.9850), 3),
    _ServicePoint('Kadıköy İskele', LatLng(40.9923, 29.0245), 4),
    _ServicePoint('Eminönü', LatLng(41.0173, 28.9711), 5),
    _ServicePoint('Üsküdar', LatLng(41.0234, 29.0148), 6),
    _ServicePoint('Bakırköy', LatLng(40.9810, 28.8730), 7),
    _ServicePoint('Levent', LatLng(41.0817, 29.0091), 8),
  ];

  // Mock-точки пополнения. Те же районы + больше точек (число на пине = кол-во).
  final List<_ServicePoint> _topUpPoints = const [
    _ServicePoint('Mecidiyeköy Bölgesi', LatLng(41.0671, 28.9876), 97),
    _ServicePoint('Şişli Bölgesi', LatLng(41.0606, 28.9876), 150),
    _ServicePoint('Beşiktaş', LatLng(41.0428, 29.0079), 55),
    _ServicePoint('Beyoğlu', LatLng(41.0370, 28.9778), 187),
    _ServicePoint('Kadıköy', LatLng(40.9923, 29.0245), 100),
    _ServicePoint('Eminönü', LatLng(41.0173, 28.9711), 141),
    _ServicePoint('Üsküdar', LatLng(41.0234, 29.0148), 36),
    _ServicePoint('Bakırköy', LatLng(40.9810, 28.8730), 28),
    _ServicePoint('Levent', LatLng(41.0817, 29.0091), 42),
    _ServicePoint('Pendik', LatLng(40.8783, 29.2521), 8),
    _ServicePoint('Kartal', LatLng(40.9078, 29.1888), 26),
    _ServicePoint('Maltepe', LatLng(40.9355, 29.1310), 216),
    _ServicePoint('Sancaktepe', LatLng(41.0030, 29.2300), 47),
  ];

  @override
  Widget build(BuildContext context) {
    final mapStyle = ref.watch(mapStyleProvider);
    final points = _tab == 0 ? _distributionPoints : _topUpPoints;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Hizmet noktaları',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildTabSwitcher(),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: const MapOptions(
                    initialCenter: LatLng(41.0082, 28.9784),
                    initialZoom: 11,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: mapStyle.urlTemplate,
                      subdomains: List<String>.from(mapStyle.subdomains),
                      userAgentPackageName: 'co.ggtech.yoldayim_app',
                      key: ValueKey(mapStyle.name),
                    ),
                    MarkerLayer(
                      markers: points
                          .map(
                            (p) => Marker(
                              point: p.location,
                              width: 48,
                              height: 48,
                              child: _PointPin(
                                count: p.count,
                                name: p.name,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
                // FAB "find me" в правом нижнем углу
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Material(
                    color: AppColors.surface,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {},
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(Icons.my_location, size: 22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            _tabBtn('Dağıtım', 0),
            _tabBtn('Yükleme', 1),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(String label, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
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
}

class _ServicePoint {
  final String name;
  final LatLng location;
  final int count;
  const _ServicePoint(this.name, this.location, this.count);
}

/// Жёлтый пин с числом (как в ONAY).
class _PointPin extends StatelessWidget {
  final int count;
  final String name;
  const _PointPin({required this.count, required this.name});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(name),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              backgroundColor: AppColors.warning,
            ),
          );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warning, // жёлтый
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '$count',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}
