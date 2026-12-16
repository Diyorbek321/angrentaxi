import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_motion.dart';
import 'package:angren_taxi/features/intercity/models/intercity_models.dart';
import 'package:angren_taxi/features/superapp/widgets/ag_design.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sedan o'rindiqlari, yuqoridan ko'rinish (migr 058).
///
///        ╭──────────────╮
///        │  ▔▔ oyna ▔▔  │
///        │ [rul]  [ F ] │   F — old (ustamasi bo'lsa "+5 000")
///        │ [BL][BM][BR] │
///        ╰──────────────╯
///
/// Holatlar: bo'sh (oq), tanlangan (sariq, ✓, yengil "sakrash"),
/// band (kulrang, odam belgisi), sotilmaydi (xira, chiziqli).
///
/// Ikkala oqim ishlatadi: yo'lovchi BAND qiladi ([taken] bilan), haydovchi
/// e'londa qaysi joylarni SOTISHINI belgilaydi ([offered] = hammasi).
class IntercitySeatMap extends StatelessWidget {
  const IntercitySeatMap({
    super.key,
    required this.offered,
    required this.selected,
    required this.onToggle,
    this.taken = const [],
    this.frontSurcharge = 0,
    this.enabled = true,
  });

  /// Sotuvdagi joylar; qolganlari "sotilmaydi".
  final List<String> offered;
  final List<String> taken;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final double frontSurcharge;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget seat(String code) => _SeatTile(
          key: ValueKey('intercity_seat_$code'),
          label: _seatName(l10n, code),
          code: code,
          state: _stateOf(code),
          surcharge: code == IntercitySeat.front && frontSurcharge > 0
              ? l10n.icSeatSurcharge(Formatters.formatPrice(frontSurcharge))
              : null,
          onTap: enabled ? () => onToggle(code) : null,
        );

    return Column(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: _CarBody(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _DriverSeat(label: l10n.icSeatDriver)),
                      const SizedBox(width: kSpace3),
                      Expanded(child: seat(IntercitySeat.front)),
                    ],
                  ),
                  const SizedBox(height: kSpace4),
                  Row(
                    children: [
                      Expanded(child: seat(IntercitySeat.backLeft)),
                      const SizedBox(width: kSpace2),
                      Expanded(child: seat(IntercitySeat.backMiddle)),
                      const SizedBox(width: kSpace2),
                      Expanded(child: seat(IntercitySeat.backRight)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: kSpace3),
        _Legend(),
      ],
    );
  }

  _SeatState _stateOf(String code) {
    if (!offered.contains(code)) return _SeatState.notOffered;
    if (taken.contains(code)) return _SeatState.taken;
    return selected.contains(code) ? _SeatState.selected : _SeatState.free;
  }
}

String intercitySeatName(AppLocalizations l10n, String code) => _seatName(l10n, code);

String _seatName(AppLocalizations l10n, String code) => switch (code) {
      IntercitySeat.front => l10n.icSeatFront,
      IntercitySeat.backLeft => l10n.icSeatBackLeft,
      IntercitySeat.backMiddle => l10n.icSeatBackMiddle,
      IntercitySeat.backRight => l10n.icSeatBackRight,
      _ => code,
    };

/// "Old o'rindiq, Orqa chap" — band tafsilotlari va haydovchi ro'yxati uchun.
String intercitySeatList(AppLocalizations l10n, List<String> codes) =>
    IntercitySeat.sort(codes).map((code) => _seatName(l10n, code)).join(', ');

enum _SeatState { free, selected, taken, notOffered }

/// Mashina tanasi: yumaloq korpus, old oyna va ko'zgular.
class _CarBody extends StatelessWidget {
  const _CarBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CarPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kSpace5, 56, kSpace5, kSpace6),
        child: child,
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: const Radius.circular(64),
      topRight: const Radius.circular(64),
      bottomLeft: const Radius.circular(36),
      bottomRight: const Radius.circular(36),
    );
    canvas.drawRRect(body.shift(const Offset(0, 4)), Paint()..color = agInk.withValues(alpha: 0.06));
    canvas.drawRRect(body, Paint()..color = agSurface);
    canvas.drawRRect(
      body,
      Paint()
        ..color = agBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Old oyna — tepada egilgan tasma.
    final glass = Path()
      ..moveTo(size.width * 0.18, 40)
      ..quadraticBezierTo(size.width / 2, 14, size.width * 0.82, 40)
      ..lineTo(size.width * 0.78, 46)
      ..quadraticBezierTo(size.width / 2, 26, size.width * 0.22, 46)
      ..close();
    canvas.drawPath(glass, Paint()..color = agSurface2);

    // Yon ko'zgular.
    final mirror = Paint()..color = agBorder;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-8, 70, 10, 18), const Radius.circular(4)),
      mirror,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width - 2, 70, 10, 18), const Radius.circular(4)),
      mirror,
    );
  }

  @override
  bool shouldRepaint(covariant _CarPainter oldDelegate) => false;
}

class _DriverSeat extends StatelessWidget {
  const _DriverSeat({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        height: 76,
        decoration: BoxDecoration(
          color: agInk,
          borderRadius: BorderRadius.circular(agRadiusMd),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(AppIcons.originDot, color: agMint, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: kFontCaption, color: agOnPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({
    super.key,
    required this.label,
    required this.code,
    required this.state,
    required this.onTap,
    this.surcharge,
  });

  final String label;
  final String code;
  final _SeatState state;
  final VoidCallback? onTap;
  final String? surcharge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = state == _SeatState.selected;
    final tappable = onTap != null && (state == _SeatState.free || selected);
    final (fill, border, ink) = switch (state) {
      _SeatState.selected => (agMint, agInk, agInk),
      _SeatState.free => (agSurface, agBorder, agText),
      _SeatState.taken => (agSurface2, agSurface2, agMuted),
      _SeatState.notOffered => (agBg, agBorder, agMuted),
    };
    final stateLabel = switch (state) {
      _SeatState.free => l10n.icSeatFree,
      _SeatState.selected => l10n.icSeatSelected,
      _SeatState.taken => l10n.icSeatTaken,
      _SeatState.notOffered => l10n.icSeatNotOffered,
    };
    final duration = AppMotion.duration(context, AppMotion.base);

    return Semantics(
      button: tappable,
      selected: selected,
      enabled: tappable,
      label: l10n.icSeatSemantic(label, stateLabel),
      excludeSemantics: true,
      child: AnimatedScale(
        // Tanlanganda yengil "sakrash" — joy qo'lga olingandek.
        scale: selected ? 1.06 : 1,
        duration: duration,
        curve: AppMotion.spring,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: tappable
                ? () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  }
                : null,
            borderRadius: BorderRadius.circular(agRadiusMd),
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.standard,
              height: 76,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(agRadiusMd),
                border: Border.all(color: border, width: selected ? 2 : 1.5),
                boxShadow: selected ? agCtaShadow : null,
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: duration,
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Icon(
                            switch (state) {
                              _SeatState.selected => AppIcons.checkCircleFill,
                              _SeatState.taken => AppIcons.userFill,
                              _SeatState.notOffered => AppIcons.ban,
                              _SeatState.free => AppIcons.seat,
                            },
                            key: ValueKey(state),
                            color: ink,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state == _SeatState.taken ? l10n.icSeatTaken : code,
                          style: TextStyle(fontSize: kFontLabel, fontWeight: FontWeight.w800, color: ink),
                        ),
                      ],
                    ),
                  ),
                  if (surcharge != null && state != _SeatState.taken && state != _SeatState.notOffered)
                    PositionedDirectional(
                      top: 4,
                      end: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: selected ? agInk : agTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          surcharge!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: selected ? agMint : agInk,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Color fill, Color border, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: border, width: 1.5),
              ),
            ),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(fontSize: kFontCaption, color: agSubtle)),
          ],
        );
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: kSpace4,
        runSpacing: kSpace1,
        children: [
          item(agSurface, agBorder, l10n.icSeatFree),
          item(agMint, agInk, l10n.icSeatSelected),
          item(agSurface2, agSurface2, l10n.icSeatTaken),
        ],
      ),
    );
  }
}
