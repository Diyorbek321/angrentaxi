import 'dart:async';

import 'package:angren_taxi/core/config/app_haptics.dart';
import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/core/di/service_locator.dart';
import 'package:angren_taxi/core/location/location_service.dart';
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/safety/safety_check.dart';
import 'package:angren_taxi/core/socket/socket_service.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/models/order.dart';
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Yo'lovchining joriy joylashuvi ("Yordam kerak" uchun). `null` — fiks yo'q.
typedef SafetyLocate = Future<LatLng?> Function();

/// Faol safar ustida "Hammasi joyidami?" varag'ini boshqaradi
/// (`lib/core/safety/safety_check.dart` dagi izohga qarang).
///
/// Bog'liqliklar berilmasa service locator'dan olinadi; ro'yxatdan
/// o'tmagan bo'lsa (vidjet testlari) o'sha manba shunchaki o'chadi.
class SafetyCheckHost extends StatefulWidget {
  const SafetyCheckHost({
    super.key,
    required this.order,
    required this.fallbackLocation,
    required this.child,
    this.service,
    this.socket,
    this.hub,
    this.locate,
    this.clock,
  });

  final Order order;
  final LatLng fallbackLocation;
  final Widget child;
  final SafetyCheckService? service;
  final SocketService? socket;
  final SafetyCheckHub? hub;
  final SafetyLocate? locate;
  final DateTime Function()? clock;

  @override
  State<SafetyCheckHost> createState() => _SafetyCheckHostState();
}

class _SafetyCheckHostState extends State<SafetyCheckHost> with WidgetsBindingObserver {
  late final SafetyCheckService? _service =
      widget.service ?? (sl.isRegistered<ApiClient>() ? SafetyCheckService(apiClient: sl<ApiClient>()) : null);
  late final SocketService? _socket = widget.socket ?? (sl.isRegistered<SocketService>() ? sl<SocketService>() : null);
  late final SafetyCheckHub _hub = widget.hub ?? SafetyCheckHub.instance;
  StreamSubscription<SafetyCheck>? _hubSub;

  /// Ko'rsatilgan tekshiruvlar — takroriy event/push qayta ochmaydi.
  final Set<String> _seen = {};
  String? _openCheckId;
  ValueNotifier<bool>? _openClosed;

  bool get _inProgress => widget.order.status == OrderStatus.inProgress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _socket?.on(SafetyCheckEvents.check, _onSocketCheck);
    _socket?.on(SafetyCheckEvents.closed, _onSocketClosed);
    _hubSub = _hub.checks.listen(_offer);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pending = _hub.takePending();
      if (pending != null) _offer(pending);
      if (_inProgress) unawaited(_fetchActive());
    });
  }

  @override
  void didUpdateWidget(SafetyCheckHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sameOrder = oldWidget.order.id == widget.order.id;
    if (!sameOrder || widget.order.status == OrderStatus.completed || widget.order.status == OrderStatus.cancelled) {
      _closeOpen();
    }
    if (_inProgress && (!sameOrder || oldWidget.order.status != OrderStatus.inProgress)) {
      unawaited(_fetchActive());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _inProgress) unawaited(_fetchActive());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _socket?.off(SafetyCheckEvents.check, _onSocketCheck);
    _socket?.off(SafetyCheckEvents.closed, _onSocketClosed);
    _hubSub?.cancel();
    _closeOpen();
    super.dispose();
  }

  Future<void> _fetchActive() async {
    final service = _service;
    if (service == null) return;
    try {
      final check = await service.active(widget.order.id);
      if (check != null && mounted) _offer(check);
    } catch (e) {
      debugPrint('[SafetyCheck] active: $e');
    }
  }

  void _onSocketCheck(dynamic data) {
    final check = SafetyCheck.tryParse(data);
    if (check != null && mounted) _offer(check);
  }

  void _onSocketClosed(dynamic data) {
    if (data is! Map) return;
    final checkId = data['checkId']?.toString();
    if (checkId == null) return;
    // Ko'rsatilmagan bo'lsa ham — keyin kelgan eski push uni ochmasin.
    _seen.add(checkId);
    if (checkId == _openCheckId) _closeOpen();
  }

  void _closeOpen() {
    final closed = _openClosed;
    if (closed != null && !closed.value) closed.value = true;
  }

  void _offer(SafetyCheck check) {
    if (check.orderId != widget.order.id) return;
    if (_openCheckId != null || _seen.contains(check.checkId)) return;
    _seen.add(check.checkId);
    unawaited(_show(check));
  }

  Future<LatLng?> _defaultLocate() async {
    if (!sl.isRegistered<LocationService>()) return null;
    final position = await sl<LocationService>().getCurrentPosition();
    return position == null ? null : LatLng(position.latitude, position.longitude);
  }

  Future<void> _show(SafetyCheck check) async {
    final service = _service;
    if (service == null) return;
    final closed = ValueNotifier<bool>(false);
    _openCheckId = check.checkId;
    _openClosed = closed;
    AppHaptics.warning();
    final result = await showModalBottomSheet<SafetyCheckResult>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusXl)),
      ),
      builder: (_) => PopScope(
        canPop: false,
        child: SafetyCheckSheet(
          check: check,
          service: service,
          closed: closed,
          locate: widget.locate ?? _defaultLocate,
          fallbackLocation: widget.fallbackLocation,
          clock: widget.clock,
        ),
      ),
    );
    _openCheckId = null;
    _openClosed = null;
    closed.dispose();
    if (result == SafetyCheckResult.helpSent && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(context.l10n.paxSosDispatchersAlerted),
          backgroundColor: kPrimary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

enum SafetyCheckResult { ok, helpSent, closed }

/// "Hammasi joyidami?" varag'i. Tashqaridan [closed] `true` bo'lsa
/// (server tekshiruvni yopdi) o'zi yopiladi.
class SafetyCheckSheet extends StatefulWidget {
  const SafetyCheckSheet({
    super.key,
    required this.check,
    required this.service,
    required this.closed,
    required this.locate,
    required this.fallbackLocation,
    this.clock,
  });

  final SafetyCheck check;
  final SafetyCheckService service;
  final ValueListenable<bool> closed;
  final SafetyLocate locate;
  final LatLng fallbackLocation;
  final DateTime Function()? clock;

  @override
  State<SafetyCheckSheet> createState() => _SafetyCheckSheetState();
}

class _SafetyCheckSheetState extends State<SafetyCheckSheet> {
  Timer? _ticker;
  late Duration _remaining;

  /// Qaysi tugma so'rovda — `null` bo'lsa hech biri.
  bool? _busyHelp;
  bool _popped = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _remaining = _computeRemaining();
    if (_remaining > Duration.zero) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
    widget.closed.addListener(_onClosed);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    widget.closed.removeListener(_onClosed);
    super.dispose();
  }

  Duration _computeRemaining() {
    final left = widget.check.respondBy.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  void _tick() {
    if (!mounted) return;
    final left = _computeRemaining();
    setState(() => _remaining = left);
    if (left == Duration.zero) _ticker?.cancel();
  }

  void _onClosed() {
    // Kechiktirib: yopish signali daraxt yig'ilayotganda (host `dispose`)
    // ham kelishi mumkin — o'sha paytda Navigator'ga murojaat qilib bo'lmaydi.
    if (widget.closed.value) scheduleMicrotask(() => _pop(SafetyCheckResult.closed));
  }

  void _pop(SafetyCheckResult result) {
    if (_popped || !mounted) return;
    _popped = true;
    Navigator.of(context).pop(result);
  }

  Future<void> _respond({required bool help}) async {
    if (_busyHelp != null) return;
    setState(() => _busyHelp = help);
    try {
      double? lat;
      double? lng;
      if (help) {
        LatLng? here;
        try {
          here = await widget.locate();
        } catch (_) {
          here = null;
        }
        final point = here ?? widget.fallbackLocation;
        lat = point.latitude;
        lng = point.longitude;
      }
      await widget.service.respond(widget.check.checkId, help: help, lat: lat, lng: lng);
      _pop(help ? SafetyCheckResult.helpSent : SafetyCheckResult.ok);
    } on SafetyCheckClosedException {
      _pop(SafetyCheckResult.closed);
    } on SafetyCheckException catch (e) {
      if (!mounted) return;
      setState(() => _busyHelp = null);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyHelp = null);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(extractErrorMessage(e))));
    }
  }

  static String _format(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kindText = switch (widget.check.kind) {
      SafetyCheckKind.longStop => l10n.paxSafetyCheckLongStop,
      SafetyCheckKind.routeDeviation => l10n.paxSafetyCheckRouteDeviation,
      SafetyCheckKind.signalLost => l10n.paxSafetyCheckSignalLost,
    };
    final escalated = _remaining == Duration.zero;
    final busy = _busyHelp != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(kSpace5, kSpace6, kSpace5, kSpace6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: kWarningLight, shape: BoxShape.circle),
              child: const Icon(AppIcons.shieldCheck, color: kWarningDeep, size: 26),
            ),
          ),
          const SizedBox(height: kSpace3),
          Text(
            l10n.paxSafetyCheckTitle,
            style: const TextStyle(fontSize: kFontH2, fontWeight: FontWeight.w800, color: kInk),
          ),
          const SizedBox(height: kSpace2),
          Text(
            kindText,
            style: const TextStyle(fontSize: kFontBody, color: kInkMuted),
          ),
          const SizedBox(height: kSpace4),
          Container(
            key: const ValueKey('safety-check-countdown'),
            padding: const EdgeInsets.symmetric(horizontal: kSpace3, vertical: kSpace3),
            decoration: BoxDecoration(
              color: escalated ? kErrorLight : kWarningLight,
              borderRadius: BorderRadius.circular(kRadiusMd),
            ),
            child: Row(
              children: [
                Icon(
                  escalated ? AppIcons.alert : AppIcons.timer,
                  size: 20,
                  color: escalated ? kErrorDeep : kWarningDeep,
                ),
                const SizedBox(width: kSpace2),
                Expanded(
                  child: Text(
                    escalated ? l10n.paxSafetyCheckEscalated : l10n.paxSafetyCheckCountdown(_format(_remaining)),
                    style: TextStyle(
                      fontSize: kFontLabel,
                      fontWeight: FontWeight.w600,
                      color: escalated ? kErrorDeep : kInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: kSpace5),
          AppButton(
            key: const ValueKey('safety-check-ok'),
            label: l10n.paxSafetyCheckOk,
            isLoading: _busyHelp == false,
            isEnabled: !busy,
            icon: const Icon(AppIcons.check, size: 20),
            onPressed: () => _respond(help: false),
          ),
          const SizedBox(height: kSpace3),
          AppButton(
            key: const ValueKey('safety-check-help'),
            label: l10n.paxSafetyCheckHelp,
            isLoading: _busyHelp == true,
            isEnabled: !busy,
            backgroundColor: kError,
            foregroundColor: kOnPrimary,
            icon: const Icon(AppIcons.sos, size: 20, color: kOnPrimary),
            onPressed: () => _respond(help: true),
          ),
        ],
      ),
    );
  }
}
