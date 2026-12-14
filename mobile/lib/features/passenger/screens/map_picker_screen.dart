import 'package:angren_taxi/core/config/app_config.dart';
import 'package:angren_taxi/core/config/app_motion.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/models/order.dart';
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:angren_taxi/shared/widgets/app_vector_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

/// Pin-drop location picker: a fixed marker sits at the screen center while
/// the map moves underneath it. Used for both pickup and dropoff, since
/// neither could previously be set from the map — pickup was hard-locked to
/// raw GPS, dropoff only came from text search.
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({
    super.key,
    required this.title,
    this.initialLocation,
  });

  /// Shown above the address preview, e.g. "Qayerdan" or "Qayerga".
  final String title;

  /// Where to center the map initially (e.g. current GPS position, or the
  /// previously chosen pickup/dropoff). Defaults to Angren's center.
  final LatLng? initialLocation;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  late LatLng _center = widget.initialLocation ??
      const LatLng(AppConfig.defaultLat, AppConfig.defaultLng);
  String? _address;
  bool _resolving = true;

  /// Xarita surilyapti — pin ko'tarilgan, manzil hali noma'lum.
  bool _lifted = false;

  @override
  void initState() {
    super.initState();
    _resolveAddress(_center);
  }

  Future<void> _resolveAddress(LatLng point) async {
    setState(() => _resolving = true);
    try {
      final placemarks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      ).timeout(const Duration(seconds: 6));

      if (!mounted) return;
      if (placemarks.isEmpty) {
        setState(() {
          _address = AppL10n.current.paxUnknownAddress;
          _resolving = false;
        });
        return;
      }

      final p = placemarks.first;
      final addr = [p.street, p.subLocality, p.locality]
          .where((e) => e != null && e.isNotEmpty)
          .join(', ');
      setState(() {
        _address = addr.isEmpty ? AppL10n.current.paxUnknownAddress : addr;
        _resolving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _address = AppL10n.current.paxAddressResolveFailed;
        _resolving = false;
      });
    }
  }

  void _confirm() {
    Navigator.of(context).pop(
      OrderLocation(
        address: _address ?? context.l10n.paxUnknownAddress,
        lat: _center.latitude,
        lng: _center.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Stack(
        alignment: Alignment.center,
        children: [
          AppVectorMap(
            initialCenter: _center,
            initialZoom: 16,
            // Xarita to'xtaganda markazdagi nuqta manzilga aylantiriladi —
            // pin qimirlamaydi, xarita uning ostida suriladi.
            onCameraMoveStarted: () {
              if (!_lifted) setState(() => _lifted = true);
            },
            onCameraIdle: (center) {
              _center = center;
              if (_lifted) {
                // Pin qo'ndi — barmoq ostida yengil "chiq".
                HapticFeedback.selectionClick();
                setState(() => _lifted = false);
              }
              _resolveAddress(center);
            },
          ),
          // Fixed pin — the map moves under it, not the other way around.
          // Pastki padding pin balandligiga teng: pin uchi aynan ekran
          // markazida (xarita markazida) turadi.
          Padding(
            padding: const EdgeInsets.only(bottom: _PickerPin.height),
            child: IgnorePointer(
              child: ExcludeSemantics(child: _PickerPin(lifted: _lifted)),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(kSpace4),
                child: _CircleButton(
                  icon: Icons.arrow_back_rounded,
                  semanticsLabel: context.l10n.paxBack,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(kSpace5, kSpace5, kSpace5, kSpace8),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(kRadiusXl),
        ),
        boxShadow: kShadowPop,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: kFontLabel,
              fontWeight: FontWeight.w600,
              color: kInkMuted,
            ),
          ),
          const SizedBox(height: kSpace2),
          Row(
            children: [
              const ExcludeSemantics(
                child:
                    Icon(Icons.location_on_outlined, color: kPrimary, size: 20),
              ),
              const SizedBox(width: kSpace3),
              Expanded(
                // Manzil almashganda eski matn yuqoriga so'nadi, yangisi
                // pastdan chiqadi — "qayta hisoblandi" signali.
                child: AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.base),
                  switchInCurve: AppMotion.enter,
                  switchOutCurve: AppMotion.exit,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, if (current != null) current],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    _lifted || _resolving
                        ? context.l10n.paxResolvingAddress
                        : (_address ?? ''),
                    key: ValueKey(_lifted || _resolving ? null : _address),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: kFontTitle,
                      fontWeight: FontWeight.w700,
                      color: _lifted || _resolving ? kInkMuted : kInk,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: kSpace5),
          AppButton(
            label: context.l10n.paxPickThisPlace,
            isEnabled: !_resolving && !_lifted,
            onPressed: _resolving || _lifted ? null : _confirm,
          ),
        ],
      ),
    );
  }
}

/// Xarita ustidagi dumaloq ikona-tugma — 48x48 tegish maydoni va ekran
/// o'quvchi uchun matnli yorliq bilan.
class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    required this.semanticsLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinTapTarget,
            minWidth: kMinTapTarget,
          ),
          child: Container(
            width: kMinTapTarget,
            height: kMinTapTarget,
            decoration: BoxDecoration(
              color: kSurface,
              shape: BoxShape.circle,
              boxShadow: kShadowPop,
            ),
            child: Icon(icon, color: kInk),
          ),
        ),
      ),
    );
  }
}

/// Markazdagi pin: qora bosh, sariq "ko'z", ingichka oyoq va yerdagi soya.
///
/// Xarita surilganda pin [_lift] ga ko'tariladi va soyasi kichrayib
/// xiralashadi (pin "havoda"); to'xtaganda biroz sakrab qo'nadi. Bu
/// foydalanuvchiga "hali tanlanmadi / endi tanlandi" ni so'zsiz aytadi.
class _PickerPin extends StatelessWidget {
  const _PickerPin({required this.lifted});

  final bool lifted;

  static const double _head = 40;
  static const double _stem = 14;
  static const double _shadowH = 8;
  static const double _lift = 14;

  /// Uchi (oyoq oxiri) shu balandlikda — pastki chekkadan [_shadowH] / 2.
  static const double height = _head + _stem + _shadowH / 2;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.duration(
      context,
      lifted ? AppMotion.fast : AppMotion.slow,
    );
    final curve = lifted ? AppMotion.enter : AppMotion.spring;
    return SizedBox(
      width: _head + 16,
      height: height + _shadowH / 2,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: duration,
            curve: curve,
            width: lifted ? 12 : 22,
            height: _shadowH,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: lifted ? 0.12 : 0.28),
              borderRadius: const BorderRadius.all(Radius.elliptical(11, 4)),
            ),
          ),
          AnimatedContainer(
            duration: duration,
            curve: curve,
            margin: const EdgeInsets.only(bottom: _shadowH / 2),
            transform: Matrix4.translationValues(0, lifted ? -_lift : 0, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _head,
                  height: _head,
                  decoration: BoxDecoration(
                    color: kInk,
                    shape: BoxShape.circle,
                    border: Border.all(color: kSurface, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: curve,
                    width: lifted ? 10 : 14,
                    height: lifted ? 10 : 14,
                    decoration: const BoxDecoration(
                      color: kMint,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Container(
                  width: 3,
                  height: _stem,
                  decoration: const BoxDecoration(
                    color: kInk,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
