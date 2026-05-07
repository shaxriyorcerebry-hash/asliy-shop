import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/theme/theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/mock/stores_data.dart';
import '../../../data/models/store.dart';
import 'dart:ui' as ui;
import 'package:go_router/go_router.dart';

class MarketsScreen extends StatefulWidget {
  const MarketsScreen({super.key});

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> {
  LatLng _center = const LatLng(41.3111, 69.2797);
  int? _selectedId; // null — boshlangʻichda hech narsa tanlanmagan
  bool _located = false;
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _getUserLocation(); // faqat shu qoladi
  }

  Future<void> _getUserLocation() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _center = LatLng(pos.latitude, pos.longitude);
          _located = true;
        });
        _mapController.move(_center, 14);
      }
    } catch (_) {
      setState(() => _located = true);
    }
  }

  double _distanceKm(LatLng a, LatLng b) {
    const d = Distance();
    return d.as(LengthUnit.Kilometer, a, b);
  }

  @override
  Widget build(BuildContext context) {
    final positioned = mockStores
        .map((s) => (
              store: s,
              pos: LatLng(
                _center.latitude + s.latOffset,
                _center.longitude + s.lngOffset,
              ),
            ))
        .toList();

    final selectedEntry = _selectedId == null
        ? null
        : positioned.firstWhere((e) => e.store.id == _selectedId);
    final selected = selectedEntry?.store;
    final selectedPos = selectedEntry?.pos;
    // ✅ else qismi qo'shildi — null bo'lsa 0.0
    final dist = selectedPos != null
        ? _distanceKm(_center, selectedPos)
        : 0.0;

    return Scaffold(
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.asliy.shop',
              ),
              // User location marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // Store markers
              MarkerLayer(
                markers: positioned
                    .map(
                      (e) => Marker(
                        point: e.pos,
                        width: e.store.id == _selectedId ? 50 : 40,
                        height: e.store.id == _selectedId ? 60 : 50,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedId = e.store.id);
                            _mapController.move(e.pos, 14);
                          },
                          child: Column(
                            children: [
                              Container(
                                width: e.store.id == _selectedId ? 46 : 38,
                                height: e.store.id == _selectedId ? 46 : 38,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.gradientStart,
                                      AppColors.gradientEnd,
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: e.store.id == _selectedId
                                        ? Colors.white
                                        : Colors.white54,
                                    width: e.store.id == _selectedId ? 3 : 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(
                                        e.store.id == _selectedId ? 0.7 : 0.3,
                                      ),
                                      blurRadius:
                                          e.store.id == _selectedId ? 16 : 8,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    e.store.logo,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: e.store.id == _selectedId
                                          ? 18
                                          : 14,
                                    ),
                                  ),
                                ),
                              ),
                              CustomPaint(
                                size: const Size(10, 6),
                                painter: _TrianglePainter(
                                  selected: e.store.id == _selectedId,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingL),
              child: Row(
                children: [
                  _MapButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withOpacity(0.95),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusXL),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowColor,
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.store_mall_directory_rounded,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            '${mockStores.length} ta market topildi',
                            style: AppTextStyles.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Locate button
          Positioned(
            bottom: selected != null ? 260 : 16, // ✅ card yo'q bo'lsa pastroq
            right: 16,
            child: _MapButton(
              icon: Icons.my_location_rounded,
              iconColor: _located ? AppColors.primary : AppColors.textMuted,
              onTap: _getUserLocation,
            ),
          ),

          // ✅ Bottom store card — faqat selected bo'lganda ko'rsatiladi
          if (selected != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface.withOpacity(0.97),
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppConstants.radiusXXL)),
                  border: const Border(
                      top: BorderSide(color: AppColors.border, width: 0.5)),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowColor,
                      blurRadius: 20,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusXL),
                          child: Image.network(
                            selected.imageUrl,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 80,
                              height: 80,
                              color: AppColors.surfaceVariant,
                              child: Center(
                                child: Text(
                                  selected.logo,
                                  style: AppTextStyles.displayMedium
                                      .copyWith(color: AppColors.primary),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(selected.name,
                                        style: AppTextStyles.titleLarge),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(
                                          AppConstants.radiusM),
                                    ),
                                    child: Text(
                                      selected.category,
                                      style: AppTextStyles.labelSmall
                                          .copyWith(color: AppColors.primary),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(selected.address,
                                  style: AppTextStyles.bodySmall),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded,
                                      size: 13, color: Color(0xFFFACC15)),
                                  Text(' ${selected.rating}  ',
                                      style: AppTextStyles.labelSmall.copyWith(
                                          color: AppColors.textPrimary)),
                                  const Icon(Icons.access_time_rounded,
                                      size: 12, color: AppColors.textMuted),
                                  Text(
                                    '  ${selected.hours}  ',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                  const Icon(Icons.place_rounded,
                                      size: 12, color: AppColors.textMuted),
                                  Text(
                                    '  ${dist < 1 ? '${(dist * 1000).round()} m' : '${dist.toStringAsFixed(1)} km'}',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.gradientStart,
                              AppColors.gradientEnd,
                            ],
                          ),
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusXL),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: MaterialButton(
                          onPressed: () =>
                              _showContactModal(context, selected),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusXL),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.phone_rounded,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                "Bog'lanish",
                                style: AppTextStyles.titleMedium
                                    .copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showContactModal(BuildContext context, Store store) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContactModal(store: store),
    );
  }
}

// _ContactModal, _InfoRow, _MapButton, _TrianglePainter — o'zgarishsiz qoladi
class _ContactModal extends StatelessWidget {
  final Store store;
  const _ContactModal({required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.radiusXXL)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(store.name, style: AppTextStyles.headlineLarge),
          const SizedBox(height: 4),
          Text("Menejer bilan to'g'ridan-to'g'ri bog'laning",
              style: AppTextStyles.bodyMedium),
          const SizedBox(height: 20),
          _InfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Menejer',
              value: store.manager),
          const SizedBox(height: 10),
          _InfoRow(
              icon: Icons.phone_rounded,
              label: 'Telefon',
              value: store.phone,
              isPhone: true),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: _InfoRow(
                      icon: Icons.access_time_rounded,
                      label: 'Ish vaqti',
                      value: store.hours)),
              const SizedBox(width: 10),
              Expanded(
                  child: _InfoRow(
                      icon: Icons.star_rounded,
                      label: 'Reyting',
                      value: '${store.rating}')),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isPhone;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isPhone = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isPhone ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Icon(icon,
                size: 16,
                color: isPhone ? Colors.white : AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), style: AppTextStyles.labelSmall),
                Text(value,
                    style: AppTextStyles.titleMedium,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _MapButton({required this.icon, this.iconColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface.withOpacity(0.95),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 12,
            ),
          ],
        ),
        child: Icon(icon,
            size: 20, color: iconColor ?? AppColors.textSecondary),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final bool selected;

  const _TrianglePainter({this.selected = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = selected ? AppColors.primary : Colors.white
      ..style = PaintingStyle.fill;

    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.selected != selected;
}