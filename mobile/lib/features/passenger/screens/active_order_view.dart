import 'package:angren_taxi/core/config/app_haptics.dart';
import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_motion.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/core/di/service_locator.dart';
import 'package:angren_taxi/core/location/location_service.dart';
import 'package:angren_taxi/core/location/route_service.dart';
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/network/api_error.dart';
import 'package:angren_taxi/core/platform/system_share.dart';
import 'package:angren_taxi/core/safety/sos_service.dart';
import 'package:angren_taxi/features/auth/auth_provider.dart';
import 'package:angren_taxi/features/incidents/screens/report_incident_screen.dart';
import 'package:angren_taxi/features/passenger/map_camera_insets.dart';
import 'package:angren_taxi/features/passenger/pickup_eta_tracker.dart';
import 'package:angren_taxi/features/passenger/widgets/parcel_pin_card.dart';
import 'package:angren_taxi/features/passenger/widgets/parcel_return_card.dart';
import 'package:angren_taxi/features/passenger/widgets/safety_check_sheet.dart';
import 'package:angren_taxi/features/passenger/widgets/searching_status.dart';
import 'package:angren_taxi/features/safety/call_relay.dart';
import 'package:angren_taxi/features/trip/meter/live_meter_card.dart';
import 'package:angren_taxi/features/trip/meter/meter_service.dart';
import 'package:angren_taxi/features/trip/screens/trip_chat_screen.dart';
import 'package:angren_taxi/features/trip_rules/cancel_fee_service.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/models/incident.dart';
import 'package:angren_taxi/shared/models/order.dart';
import 'package:angren_taxi/shared/utils/formatters.dart';
import 'package:angren_taxi/shared/utils/waiting_charge.dart';
import 'package:angren_taxi/shared/widgets/adaptive_map_panel.dart';
import 'package:angren_taxi/shared/widgets/ag_action_row.dart';
import 'package:angren_taxi/shared/widgets/ag_map_fab.dart';
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:angren_taxi/shared/widgets/app_pressable.dart';
import 'package:angren_taxi/shared/widgets/app_status_badge.dart';
import 'package:angren_taxi/shared/widgets/app_vector_map.dart';
import 'package:angren_taxi/shared/widgets/cancel_order_sheet.dart';
import 'package:angren_taxi/shared/widgets/waiting_charge_ticker.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
// Xarita kamerasi MapLibre'ning o'z LatLng turini kutadi; ilovaning qolgan
// qismi latlong2 ni ishlatadi, shuning uchun bu yerda prefiks bilan.
import 'package:maplibre_gl/maplibre_gl.dart' as ml
    show MapLibreMapController, CameraUpdate, LatLng, LatLngBounds;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

// ============================================================================
// FAOL SAFAR KO'RINISHI.
//
// ⚠️ NEGA ALOHIDA FAYL. Bu klaster ilgari `home_screen.dart` ichida yashardi
// va o'sha faylni 1200+ qatorga cho'zib yuborgan edi. Bosh ekranda ikki
// mustaqil rejim bor: QIDIRUV (manzil tanlash) va FAOL SAFAR (kuzatuv).
// Ular bir-biriga hech narsa bermaydi — na holat, na yordamchi. Bitta faylda
// turgani uchun esa har ikkalasini o'qish uchun ikkinchisini ham varaqlash
// kerak bo'lardi va SOS oqimi (xavfsizlik funksiyasi) favoritlar bilan bir
// joyda yotardi.
//
// ⚠️ MANTIQ O'ZGARMAGAN. Bu ko'chirish: SOS oqimi, ETA hisobi, bekor qilish
// sababi, chat va qo'ng'iroq — hammasi bir xilligicha qoldi. O'zgargani
// faqat KOMPOZITSIYA (qatlamli yuza, amal qatori) va kamera paddingi.
//
// Holat va yon ta'sirlar tashqaridan beriladi (`onCancel`, `sosService`,
// `driverLocation`), shuning uchun bu ko'rinish `OrderProvider` ni bilmaydi
// va uni testda soxta provider'siz ham qurish mumkin.
// ============================================================================

/// Faol buyurtma kuzatuvi: xarita + qatlamli sheet.
///
/// ```dart
/// ActiveOrderView(
///   order: orderProvider.activeOrder!,
///   driverLocation: orderProvider.driverLocationListenable,
///   isBusy: orderProvider.state == OrderProviderState.loading,
///   onCancel: (reason) => orderProvider.cancelOrder(reason: reason),
///   sosService: sosService,
///   fallbackLocation: currentLocation,
///   topBar: buildTopBar(),
/// )
/// ```
class ActiveOrderView extends StatefulWidget {
  const ActiveOrderView({
    super.key,
    required this.order,
    required this.driverLocation,
    required this.isBusy,
    required this.onCancel,
    this.quoteCancelFee,
    required this.sosService,
    this.meterService,
    required this.fallbackLocation,
    this.topBar,
    this.searchStartedAt,
    this.nearbyFreeDrivers,
    this.onRefreshNearby,
    this.onConfirmReturned,
    this.returnFeePercent = 50,
  });

  /// Posilka qaytarilmoqda — yuboruvchi "Posilka qaytib keldi" ni bosadi
  /// (docs/INCIDENT-POLICY.md §2). `null` — tugma yo'q.
  final VoidCallback? onConfirmReturned;

  /// Qaytarish haqi foizi (`/settings/public` → `returnFeePercent`).
  final int returnFeePercent;

  final Order order;

  /// Qidiruv kartasi uchun (`SearchingStatusCard`) — faqat `searching` da.
  final DateTime? searchStartedAt;
  final int? nearbyFreeDrivers;
  final VoidCallback? onRefreshNearby;

  /// Haydovchi joylashuvi alohida kanal orqali keladi: uni `ValueListenable`
  /// sifatida olamiz, shunda har yangilanishda butun ko'rinish emas, faqat
  /// xarita qatlami qayta quriladi.
  final ValueListenable<LatLng?> driverLocation;

  /// Buyurtma ustida so'rov uchayapti — bekor qilish tugmasi shu paytda
  /// bosilmaydi (ikki marta bekor qilish so'rovi yuborilmasligi uchun).
  final bool isBusy;

  /// Bekor qilish tasdiqlangandan keyin chaqiriladi. Sabab `null` bo'lishi
  /// mumkin (foydalanuvchi "Boshqa sabab" ni bo'sh qoldirgan).
  /// `expectedFee` — tasdiq varag'ida ko'rsatilgan jarima (INCIDENT-POLICY §5);
  /// narx olinmagan bo'lsa `null`.
  final void Function(String? reason, int? expectedFee) onCancel;

  /// Bekor qilish narxi — varaq ochilishidan OLDIN so'raladi. `null` — so'ralmaydi.
  final Future<CancelFeeQuote?> Function(String orderId)? quoteCancelFee;

  /// Injectable for tests. `null` bo'lsa xizmat KERAK BO'LGANDA
  /// (SOS bosilganda) service locator'dan quriladi.
  ///
  /// ⚠️ Dangasa qurish ATAYLAB: `build` paytida qurilsa, SOS umuman
  /// ishlatilmaydigan testlarda ham `ApiClient` ro'yxatdan o'tgan bo'lishi
  /// talab qilinardi va bekor qilish testi shu sababdan yiqilardi.
  final SosService? sosService;

  /// Taksometr kartasi uchun — testlarda almashtiriladi; `null` bo'lsa
  /// kerak bo'lganda service locator'dan (SOS bilan bir xil sabab).
  final MeterService? meterService;

  /// SOS xabarida ishlatiladigan zaxira koordinata — jonli fiks olinmasa
  /// shu yuboriladi (bosh ekran allaqachon bilgan eng yaxshi taxmin).
  final LatLng fallbackLocation;

  /// Xarita ustidagi yuqori panel. Bosh ekranda qoladi, chunki u menyu va
  /// `AuthProvider` bilan ishlaydi — bu ko'rinishning ishi emas.
  final Widget? topBar;

  @override
  State<ActiveOrderView> createState() => _ActiveOrderViewState();
}

class _ActiveOrderViewState extends State<ActiveOrderView> {
  SosService get _sosService =>
      widget.sosService ?? SosService(apiClient: sl<ApiClient>());

  MeterService get _meterService =>
      widget.meterService ?? MeterService(sl<ApiClient>());

  /// Sheet kontentining balandligini o'lchash uchun. Kamera paddingi shundan
  /// hisoblanadi — `map_camera_insets.dart` dagi izohga qarang.
  final GlobalKey _panelContentKey = GlobalKey();

  ml.MapLibreMapController? _mapController;

  /// Haqiqiy yo'l bo'yicha ETA va haydovchi→olish chizig'i. `RouteService`
  /// ro'yxatdan o'tmagan muhitda (vidjet testlari) `null` — unda ETA
  /// to'g'ri chiziq bo'yicha taxmin qilinadi.
  PickupEtaTracker? _pickupEta;

  @override
  void initState() {
    super.initState();
    if (sl.isRegistered<RouteService>()) {
      _pickupEta = PickupEtaTracker(routes: sl<RouteService>());
    }
    widget.driverLocation.addListener(_onDriverMoved);
    _onDriverMoved();
  }

  @override
  void didUpdateWidget(ActiveOrderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.driverLocation, widget.driverLocation)) {
      oldWidget.driverLocation.removeListener(_onDriverMoved);
      widget.driverLocation.addListener(_onDriverMoved);
    }
    final previous = oldWidget.order.status;
    final current = widget.order.status;
    if (previous != current) _onStatusChanged(previous, current);
  }

  /// Safarning katta lahzalari telefon orqali ham SEZILADI — yo'lovchi
  /// ekranga qaramay turgan bo'lishi mumkin (cho'ntakda, stol ustida).
  ///
  /// Faqat ijobiy, oldinga siljish o'tishlari: bekor qilish va xatolar
  /// o'z joyida (bekor qilish oynasi, `AppHaptics.warning`) ishlanadi.
  void _onStatusChanged(OrderStatus previous, OrderStatus current) {
    final foundDriver = previous == OrderStatus.searching &&
        (current == OrderStatus.driverAssigned ||
            current == OrderStatus.driverEnRoute);
    if (foundDriver) {
      AppHaptics.success();
    } else if (current == OrderStatus.driverArrived) {
      // "Chiqing" — eng muhim signal, eng sezilarli zarba.
      AppHaptics.heavy();
    } else if (current == OrderStatus.inProgress) {
      AppHaptics.impact();
    }
  }

  @override
  void dispose() {
    widget.driverLocation.removeListener(_onDriverMoved);
    _pickupEta?.dispose();
    super.dispose();
  }

  bool get _headingToPickup =>
      widget.order.status == OrderStatus.driverAssigned ||
      widget.order.status == OrderStatus.driverEnRoute;

  void _onDriverMoved() {
    final driver = widget.driverLocation.value;
    final tracker = _pickupEta;
    if (driver == null || tracker == null || !_headingToPickup) return;
    tracker.update(
      driver,
      LatLng(widget.order.pickup.lat, widget.order.pickup.lng),
      // Mashinasiz kuryer (posilka): masofa ÷ tezlik, OSRM mashina vaqti emas.
      speedKmh: widget.order.driver?.courierSpeedKmh,
    );
  }

  /// Oxirgi o'lchangan sheet kontenti balandligi. Faqat kameraga ta'sir
  /// qiladi, vidjet daraxtiga emas — shuning uchun `setState` chaqirilmaydi.
  double? _panelContentHeight;

  @override
  Widget build(BuildContext context) {
    // Sheet balandligi kontentga qarab o'zgaradi (haydovchi tayinlandi,
    // ETA banneri chiqdi, bekor qilish tugmasi yo'qoldi), kamera esa shu
    // balandlikka bog'liq. Har kadrdan keyin o'lchaymiz va O'ZGARGANDA
    // kamerani qayta moslaymiz.
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncPanelHeight());

    // "Hammasi joyidami?" — server so'rasa safar ustida varaq chiqadi.
    return SafetyCheckHost(
      order: widget.order,
      fallbackLocation: widget.fallbackLocation,
      child: Stack(
        children: [
          _buildTrackingMap(),
          if (widget.topBar != null) widget.topBar!,
          _buildBottomCard(),
        ],
      ),
    );
  }

  void _syncPanelHeight() {
    if (!mounted) return;
    final renderObject = _panelContentKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final height = renderObject.size.height;
    // 1dp dan kichik farq kameraga sezilmaydi — har kadrda kamerani
    // qo'zg'atmaslik uchun shu chegara.
    if (_panelContentHeight != null &&
        (_panelContentHeight! - height).abs() < 1) {
      return;
    }
    _panelContentHeight = height;
    _fitCamera();
  }

  void _onMapCreated(ml.MapLibreMapController controller) {
    _mapController = controller;
    _fitCamera();
  }

  /// Marshrut uchlarini OCHIQ maydonga (sheet ostida qolmagan qismga)
  /// moslaydi.
  ///
  /// `AppVectorMap.fitToContent` ATAYLAB ishlatilmaydi: u paddingni
  /// ichkarida qat'iy saqlaydi va sheet balandligini bilmaydi. Nuqtalar
  /// to'plami esa o'sha kodnikiga aynan teng (olish + tushish markerlari),
  /// ya'ni o'zgargani faqat chetlar.
  void _fitCamera() {
    final controller = _mapController;
    if (controller == null || !mounted) return;

    final pickup = LatLng(widget.order.pickup.lat, widget.order.pickup.lng);
    // Taksometrda `dropoff` = olish nuqtasi (manzil yo'q) — olish atrofidagi
    // ~800 m kvadrat ko'rsatiladi; bitta nuqtaga chegara qurib bo'lmaydi.
    const pad = 0.004;
    final points = widget.order.isMetered
        ? <LatLng>[
            LatLng(pickup.latitude - pad, pickup.longitude - pad),
            LatLng(pickup.latitude + pad, pickup.longitude + pad),
          ]
        : <LatLng>[
            pickup,
            LatLng(widget.order.dropoff.lat, widget.order.dropoff.lng),
          ];

    var minLat = points.first.latitude, maxLat = minLat;
    var minLng = points.first.longitude, maxLng = minLng;
    for (final p in points) {
      minLat = p.latitude < minLat ? p.latitude : minLat;
      maxLat = p.latitude > maxLat ? p.latitude : maxLat;
      minLng = p.longitude < minLng ? p.longitude : minLng;
      maxLng = p.longitude > maxLng ? p.longitude : maxLng;
    }

    final insets = MapCameraInsets.forPanel(
      context,
      panelContentHeight: _panelContentHeight,
    );

    controller.animateCamera(
      ml.CameraUpdate.newLatLngBounds(
        ml.LatLngBounds(
          southwest: ml.LatLng(minLat, minLng),
          northeast: ml.LatLng(maxLat, maxLng),
        ),
        left: insets.left,
        top: insets.top,
        right: insets.right,
        bottom: insets.bottom,
      ),
    );
  }

  Widget _buildTrackingMap() {
    final markers = <AppMapMarker>[
      AppMapMarker(
        point: LatLng(widget.order.pickup.lat, widget.order.pickup.lng),
        icon: AppMapIcon.pickup,
      ),
      if (!widget.order.isMetered)
        AppMapMarker(
          point: LatLng(widget.order.dropoff.lat, widget.order.dropoff.lng),
          icon: AppMapIcon.dropoff,
        ),
    ];

    final pickupEta = _pickupEta;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.driverLocation, if (pickupEta != null) pickupEta]),
      builder: (context, _) {
        final driverLocation = widget.driverLocation.value;
        return AppVectorMap(
          initialCenter:
              LatLng(widget.order.pickup.lat, widget.order.pickup.lng),
          initialZoom: 14,
          markers: markers,
          // Haydovchi markeri alohida: xarita uni ichkarida interpolyatsiya
          // qiladi, shuning uchun mashina sakramaydi va yo'nalish bo'yicha
          // buriladi. Vidjet daraxti bunda qayta qurilmaydi.
          carLocation: driverLocation,
          // Haydovchi qidirilayotganda olish nuqtasi atrofida sariq radar
          // to'lqinlari — kutish "jonli" ko'rinadi.
          radarAt: widget.order.status == OrderStatus.searching
              ? LatLng(widget.order.pickup.lat, widget.order.pickup.lng)
              : null,
          // Haydovchi kelayotganda — uning olish nuqtasigacha yo'li.
          route: _headingToPickup && pickupEta != null
              ? pickupEta.routePoints
              : const [],
          // Kamerani O'ZIMIZ boshqaramiz — `_fitCamera` izohiga qarang.
          fitToContent: false,
          onMapCreated: _onMapCreated,
        );
      },
    );
  }

  // --------------------------------------------------------------------
  // QATLAMLI SHEET
  //
  // Panel foni `kSurface2` (`layered: true`), ichidagi bloklar esa oq
  // `AgSurfaceCard`. Chuqurlik ikki yuza FARQIDAN keladi, chegaradan emas —
  // shuning uchun kartalar chegarasiz. Ikkalasi birga ishlatilishi SHART:
  // oq panel ustidagi oq karta ajralmaydi.
  // --------------------------------------------------------------------
  Widget _buildBottomCard() {
    final order = widget.order;

    return AdaptiveMapPanel(
      layered: true,
      // Kontent o'zgarsa (qidiruv → haydovchi kartasi → kutish bloki) panel
      // sakramaydi, yumshoq o'sadi/qisqaradi. O'lchanadigan `Column`
      // (`_panelContentKey`) ichkarida darhol haqiqiy balandligini oladi —
      // kamera hisobi animatsiyani kutmaydi.
      child: AnimatedSize(
        duration: AppMotion.duration(context, AppMotion.slow),
        curve: AppMotion.emphasized,
        alignment: Alignment.topCenter,
        child: Column(
          key: _panelContentKey,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Holat nishoni qisqarishi mumkin, SOS tugmasi esa YO'Q —
                // u qat'iy 48dp tegish maydoniga ega bo'lishi shart.
                // (Tor yon panelda — 360dp — bu qator toshib ketardi.)
                Flexible(child: _buildStatusChip(order.status)),
                const SizedBox(width: kSpace2),
                _buildSosButton(order),
              ],
            ),
            // Qidiruv — o'z SHAKLIGA ega holat (radar, vaqt, bo'sh haydovchilar),
            // haydovchi kartasi yoki ETA bilan adashtirilmaydi.
            if (order.status == OrderStatus.searching) ...[
              const SizedBox(height: kSpace3),
              AgSurfaceCard(
                padding: const EdgeInsets.all(kSpace3),
                child: SearchingStatusCard(
                  startedAt: widget.searchStartedAt,
                  nearbyFreeDrivers: widget.nearbyFreeDrivers,
                  onRefreshNearby: widget.onRefreshNearby,
                ),
              ),
            ],
            _buildEtaBanner(order),
            // ⚠️ ETA BANNERI O'RNIGA TUSHADI. Haydovchi yetib kelgach ETA
            // yo'qoladi (sanaydigan narsa qolmaydi) va aynan o'sha joyda
            // kutish bloki paydo bo'ladi — yo'lovchining ko'zi allaqachon
            // shu nuqtada.
            _buildWaitingBlock(order),
            _buildMeterBlock(order),
            const SizedBox(height: kSpace3),
            // Posilka: qabul qiluvchiga aytiladigan topshirish kodi — haydovchi
            // usiz yakunlay olmaydi, shuning uchun haydovchi kartasidan yuqorida.
            // Qaytarish yo'lida kod endi kerak emas — o'rnida qaytarish kartasi.
            if (order.isParcel && order.isReturning) ...[
              ParcelReturnCard(
                order: order,
                returnFeePercent: widget.returnFeePercent,
                busy: widget.isBusy,
                onConfirm: widget.onConfirmReturned,
              ),
              const SizedBox(height: kSpace2),
            ] else if (order.isParcel && order.deliveryPin != null) ...[
              ParcelPinCard(pin: order.deliveryPin!),
              const SizedBox(height: kSpace2),
            ],
            if (order.driver != null) ...[
              _DriverCardEntrance(
                // Haydovchi almashsa (qayta tayinlash) — lahza yana o'ynaydi.
                key: ValueKey('driver-card-${order.driver!.id}'),
                child: AgSurfaceCard(child: _buildDriverInfo(order)),
              ),
              const SizedBox(height: kSpace2),
            ],
            AgSurfaceCard(
              padding: const EdgeInsets.all(kSpace3),
              child: _buildRouteInfo(order),
            ),
            const SizedBox(height: kSpace3),
            _buildActions(order),
            const SizedBox(height: kSpace2),
            _buildCancelButton(order),
          ],
        ),
      ),
    );
  }

  /// Safar holati faqat RANG bilan berilmaydi — `AppStatusBadge` ikonka,
  /// matn va rangni birga tashiydi (WCAG 1.4.1).
  Widget _buildStatusChip(OrderStatus status) {
    final tone = switch (status) {
      // Qidiruv — oddiy, kutilgan holat; ogohlantirish (⚠) belgisi
      // yo'lovchini bekorga xavotirga solardi.
      // Jarayondagi holatlar — brend sarig'i (ko'k "info" ilovaning
      // sariq-qora tilidan begona edi).
      OrderStatus.searching => AppStatusTone.brand,
      OrderStatus.driverAssigned ||
      OrderStatus.driverEnRoute =>
        AppStatusTone.brand,
      OrderStatus.driverArrived ||
      OrderStatus.inProgress ||
      OrderStatus.completed =>
        AppStatusTone.success,
      OrderStatus.cancelled => AppStatusTone.danger,
      _ => AppStatusTone.neutral,
    };
    // Holat almashganda nishon "sakrab" emas, yangi holat ko'tarilib
    // chiqadi — ko'z o'zgarishni sezadi, lekin diqqat o'g'irlanmaydi.
    return Align(
      alignment: Alignment.centerLeft,
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, AppMotion.base),
        switchInCurve: AppMotion.spring,
        switchOutCurve: AppMotion.exit,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, if (current != null) current],
        ),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1).animate(animation),
            alignment: Alignment.centerLeft,
            child: child,
          ),
        ),
        child: AppStatusBadge(
          key: ValueKey(status),
          label: status.label,
          tone: tone,
        ),
      ),
    );
  }

  // --------------------------------------------------------------------
  // AMALLAR
  //
  // Ilgari qo'ng'iroq va chat haydovchi kartasining ichida kichik ikonka
  // tugmalar edi, bekor qilish esa to'liq kenglikdagi QIZIL tugma — ya'ni
  // eng buzg'unchi amal ekrandagi eng og'ir element bo'lib turardi.
  //
  // Endi to'rttasi ham bir xil vaznda, teng kenglikda: bu "bularning
  // hammasi bir darajadagi ikkilamchi tanlov" degan ma'noni kompozitsiya
  // orqali beradi. Bekor qilish oxirgi o'rinda va `destructive` — u
  // qo'ng'iroq bilan yonma-yon TURMAYDI (`AgActionRow` hujjatidagi
  // ogohlantirish).
  //
  // Amal mavjud bo'lmasa tugma yo'qolmaydi, `onTap: null` bo'ladi: qator
  // elementlari joyini o'zgartirsa foydalanuvchi mushak xotirasiga tayanib
  // noto'g'ri tugmani bosardi.
  // --------------------------------------------------------------------
  Widget _buildActions(Order order) {
    final driver = order.driver;
    return AgActionRow(
      items: [
        AgActionItem(
          icon: AppIcons.phone,
          label: context.l10n.paxCall,
          // Raqam javobda kelmaydi — server faol safarda beradi (§4).
          onTap: driver == null || !order.callRelayOpen
              ? null
              : () => callViaRelay(context, order.id),
        ),
        AgActionItem(
          icon: AppIcons.chat,
          label: context.l10n.paxMessage,
          onTap: driver == null ? null : () => _openChat(order),
        ),
        AgActionItem(
          icon: AppIcons.share,
          label: context.l10n.paxReferralShare,
          onTap: () => _shareTrip(order),
        ),
      ],
    );
  }

  /// Bekor qilish holatlari backend bilan bir xil
  /// (`orders-dispatch.service.ts` → created/searching/accepted/arrived).
  static bool isCancellable(OrderStatus status) => const {
        OrderStatus.pending,
        OrderStatus.searching,
        OrderStatus.driverAssigned,
        OrderStatus.driverEnRoute,
        OrderStatus.driverArrived,
      }.contains(status);

  // ⚠️ "Bekor qilishni topa olmadim" (2026-10-16 sinovi). Ilgari bekor
  // qilish amallar qatoridagi to'rtinchi kichik ikonka edi — ko'pchilik uni
  // "ulashish" yonidagi bezak deb o'tkazib yuborardi. Endi u yozuvli,
  // to'liq kenglikdagi IKKILAMCHI tugma (konturli, to'ldirilmagan — eng
  // buzg'unchi amal ekrandagi eng og'ir element bo'lmasin). Mumkin bo'lmasa
  // yo'qolmaydi: o'chiq holda sababi bilan turadi.
  Widget _buildCancelButton(Order order) {
    final allowed = isCancellable(order.status);
    final enabled = allowed && !widget.isBusy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('taxi-cancel-button'),
          style: OutlinedButton.styleFrom(
            foregroundColor: kErrorDeep,
            side: BorderSide(color: enabled ? kErrorBorder : kLine),
            minimumSize: const Size.fromHeight(kControlHeightSm),
          ),
          onPressed: enabled ? _confirmCancel : null,
          icon: const Icon(AppIcons.close, size: 20),
          label: Text(context.l10n.paxCancelTrip),
        ),
        if (!allowed)
          Padding(
            padding: const EdgeInsets.only(top: kSpace1),
            child: Text(
              context.l10n.paxCancelTripUnavailable,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: kFontCaption, color: kInkMuted),
            ),
          ),
      ],
    );
  }

  /// Small red circular SOS button shown in the active-order status row.
  /// Opens [_showSosSheet] with emergency-call and dispatcher-alert options.
  Widget _buildSosButton(Order order) {
    return Semantics(
      button: true,
      label: context.l10n.paxSosSemantics,
      excludeSemantics: true,
      child: AppPressable(
        haptic: AppHapticLevel.none,
        pressedScale: 0.92,
        minTapTarget: false,
        onTap: () {
          // Xavfsizlik harakati — boshqa tugmalardan farqli, aniqroq javob.
          AppHaptics.warning();
          _showSosSheet(order);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinTapTarget,
            minWidth: kMinTapTarget,
          ),
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: kError,
                shape: BoxShape.circle,
                // Qizil "halo" — kShadowCta yashil, bu yerga mos emas.
                boxShadow: [
                  BoxShadow(
                    color: kError.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(AppIcons.sos, color: kOnPrimary, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  // Emergency services number (Uzbekistan combined police/fire line). The
  // sheet also mentions 103 (ambulance) in its label, but tel: only accepts
  // a single number to dial.
  static const String _emergencyPhoneNumber = '102';

  Future<void> _callEmergency() async {
    final uri = Uri(scheme: 'tel', path: _emergencyPhoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.paxCallFailed)),
      );
    }
  }

  Future<void> _alertDispatchers(String orderId) async {
    final locationService = sl<LocationService>();
    final position = await locationService.getCurrentPosition();
    final lat = position?.latitude ?? widget.fallbackLocation.latitude;
    final lng = position?.longitude ?? widget.fallbackLocation.longitude;
    try {
      await _sosService.reportSos(orderId: orderId, lat: lat, lng: lng);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.paxSosDispatchersAlerted),
            backgroundColor: kPrimary,
          ),
        );
      }
    } on SosException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  void _showSosSheet(Order order) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusXl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.fromLTRB(kSpace5, kSpace5, kSpace5, kSpace6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.paxSosTitle,
                style: const TextStyle(
                  fontSize: kFontH2,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
              const SizedBox(height: kSpace1 + 2),
              Text(
                context.l10n.paxSosBody,
                style: const TextStyle(color: kInkMuted, fontSize: kFontLabel),
              ),
              const SizedBox(height: kSpace5),
              AppButton(
                label: context.l10n.paxSosEmergencyCall,
                backgroundColor: kError,
                foregroundColor: kOnPrimary,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _callEmergency();
                },
              ),
              const SizedBox(height: kSpace3),
              AppButton(
                label: context.l10n.paxSosAlertDispatchers,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _alertDispatchers(order.id);
                },
              ),
              const SizedBox(height: kSpace3),
              // Safar davomida — faqat xavfsizlik shikoyati (INCIDENT-POLICY §3).
              AppOutlinedButton(
                key: const ValueKey('sos-incident-button'),
                label: context.l10n.incReportSafetyTitle,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  openIncidentReport(
                    context,
                    IncidentReportArgs(
                      vertical: IncidentVertical.taxi,
                      orderId: order.id,
                      side: IncidentReporterSide.customer,
                      safetyOnly: true,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ETA (daqiqa) haydovchidan olish nuqtasigacha. Faqat haydovchi
  /// kelayotganda ma'noli — `driverArrived` dan keyin sanaydigan narsa yo'q.
  ///
  /// Asosiy manba — [PickupEtaTracker] (haqiqiy yo'l). Marshrut hali
  /// kelmagan bo'lsa — to'g'ri chiziq × yo'l koeffitsiyenti, o'rtacha
  /// shahar tezligida.
  int? _etaMinutesToPickup(Order order) {
    if (!_headingToPickup) return null;
    final driverLocation = widget.driverLocation.value;
    if (driverLocation == null) return null;

    final tracked = _pickupEta?.etaMinutes;
    if (tracked != null) return tracked;

    const distanceCalculator = Distance();
    final distanceMeters = distanceCalculator.as(
      LengthUnit.Meter,
      driverLocation,
      LatLng(order.pickup.lat, order.pickup.lng),
    );
    return PickupEtaTracker.straightLineMinutes(
      distanceMeters,
      speedKmh: order.driver?.courierSpeedKmh,
    ).round();
  }

  /// ⚠️ ETA O'ZI OBUNA BO'LADI. Haydovchi joylashuvi `notifyListeners()`
  /// CHAQIRMAYDI — `OrderProvider._setDriverLocation` faqat
  /// `driverLocationListenable` ni yangilaydi (ataylab: har ping butun
  /// ekranni, xarita bilan birga, qayta qurmasligi uchun). Shuning uchun
  /// banner ham o'sha kanalga obuna bo'lishi SHART; aks holda "5 daqiqada
  /// yetib keladi" haydovchi yaqinlashsa ham qotib turardi va faqat
  /// holat o'zgarganda (masalan "yetib keldi") yangilanardi.
  Widget _buildEtaBanner(Order order) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.driverLocation, if (_pickupEta != null) _pickupEta!]),
      builder: (context, _) {
        // Banner paydo bo'lganda/yo'qolganda sheet balandligi o'zgaradi,
        // kamera paddingi esa shundan hisoblanadi — qayta o'lchaymiz.
        // (`_syncPanelHeight` balandlik o'zgarmagan bo'lsa hech narsa
        // qilmaydi, ya'ni har ping kamerani qo'zg'atmaydi.)
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _syncPanelHeight());
        return _buildEtaContent(order);
      },
    );
  }

  /// Haydovchi kelayotganda panelning MARKAZI: katta "N daq" va qaysi
  /// mashinani kutish kerakligi. Yo'lovchi bu ekranga eng ko'p qaraydi —
  /// va unga kerak bo'lgan yagona savol "qachon?". Ilgari bu kichik
  /// nishondagi oddiy jumla edi.
  Widget _buildEtaContent(Order order) {
    final etaMinutes = _etaMinutesToPickup(order);
    if (etaMinutes == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final almost = etaMinutes < 1;
    final value = almost ? l10n.paxEtaHeroAlmost : l10n.paxEtaHeroMinutes(etaMinutes);
    final caption = almost ? l10n.paxEtaHeroAlmostCaption : l10n.paxEtaHeroCaption;
    final driver = order.driver;
    final car = driver == null
        ? ''
        : '${driver.carColor} ${driver.carModel}'.trim();

    return Padding(
      padding: const EdgeInsets.only(top: kSpace3),
      child: Semantics(
        container: true,
        liveRegion: true,
        label: almost ? l10n.paxDriverAlmostThere : l10n.paxDriverEta(etaMinutes),
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(kSpace4, kSpace3, kSpace4, kSpace3),
          decoration: BoxDecoration(
            gradient: kGradientMint,
            borderRadius: BorderRadius.circular(kRadiusLg),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Daqiqa o'zgarganda raqam pastdan "aylanib" keladi —
                    // ko'z yangilanganini sezadi.
                    AnimatedSwitcher(
                      duration: AppMotion.duration(context, AppMotion.slow),
                      switchInCurve: AppMotion.emphasized,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, if (current != null) current],
                      ),
                      child: Text(
                        value,
                        key: ValueKey(value),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: kFontDisplay,
                          fontWeight: FontWeight.w800,
                          color: kOnMint,
                          height: 1.1,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: kFontLabel,
                        fontWeight: FontWeight.w600,
                        color: kOnMint,
                      ),
                    ),
                  ],
                ),
              ),
              if (car.isNotEmpty) ...[
                const SizedBox(width: kSpace3),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Icon(AppIcons.taxi, size: 28, color: kOnMint),
                      const SizedBox(height: 2),
                      Text(
                        car,
                        maxLines: 2,
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: kFontLabel,
                          fontWeight: FontWeight.w600,
                          color: kOnMint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }


  // --------------------------------------------------------------------
  // KUTISH BLOKI — YO'LOVCHI TOMONI.
  //
  // ⚠️ NEGA UMUMAN BOR. Kutish haqi yo'lovchi ilovasida UMUMAN
  // ko'rsatilmasdi: hisoblagich faqat haydovchi ekranida, lokal edi.
  // Endi kutish PUL undiradi, ya'ni ko'rinmay yig'ilgan summa chekda
  // paydo bo'lardi — bu toifadagi eng nizoli raqam va unga albatta
  // e'tiroz bildirilardi.
  //
  // ⚠️ HAYDOVCHI BILAN BIR XIL RAQAM. Ikkalasi ham `order.arrivedAt` dan
  // (SERVER vaqti) hisoblaydi, o'z soatidan emas, va yaxlitlash ham
  // bir xil — har BOSHLANGAN daqiqa to'liq
  // (lib/shared/utils/waiting_charge.dart). Ikki ekranda ikki xil son
  // chiqishi hisoblagichni butunlay ishonchsiz qilib qo'yardi.
  //
  // ⚠️ "SAFAR NARXIGA QO'SHILADI" — MAJBURIY JUMLA. Yo'lovchiga
  // buyurtma berayotganda qat'iy narx ko'rsatilgan; kutish esa o'sha
  // kafolatdan TASHQARIDA (backend `waiting-charge.ts`). Agar blok buni
  // aytmasa, yo'lovchi yig'ilayotgan summani "shunchaki ma'lumot" deb
  // o'qib, chekda uni ko'rganda aldanganday his qilardi.
  // --------------------------------------------------------------------
  /// TAKSOMETR — safar davomida jonli summa. Haydovchi ham AYNAN shu
  /// kartani ko'radi (hisob serverda), ya'ni ikki ekranda bir xil raqam.
  Widget _buildMeterBlock(Order order) {
    if (!order.isMetered || order.status != OrderStatus.inProgress) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: kSpace3),
      child: LiveMeterCard(
        orderId: order.id,
        service: _meterService,
        minFare: order.estimatedPrice,
      ),
    );
  }

  Widget _buildWaitingBlock(Order order) {
    // Kutish oynasi FAQAT "yetib keldi" holatida ochiq. Safar boshlangach
    // (`inProgress`) hisoblagich TO'XTAYDI: undan keyingi vaqt server
    // tomonda `timeFare` ga o'tadi, ya'ni ikki marta undirilmaydi.
    if (order.status != OrderStatus.driverArrived) {
      return const SizedBox.shrink();
    }
    // `arrivedAt` yo'q — eski buyurtma yoki soket paketi hali yetib
    // kelmagan. Hisoblagich UMUMAN ko'rsatilmaydi; nol turgan hisoblagich
    // "kutish boshlandi" degan yolg'on ma'no berardi.
    if (order.arrivedAt == null) return const SizedBox.shrink();

    return WaitingChargeTicker(
      arrivedAt: order.waitingStartsAt,
      freeWaitMinutes: order.freeWaitMinutes,
      waitingPricePerMinute: order.waitingPricePerMinute,
      builder: (context, charge) {
        // Blok paydo bo'lganda va bepul→hisoblanmoqda o'tishida sheet
        // balandligi o'zgaradi, kamera paddingi esa shundan hisoblanadi.
        // (`_syncPanelHeight` balandlik o'zgarmagan bo'lsa hech narsa
        // qilmaydi, ya'ni har soniya kamerani qo'zg'atmaydi.)
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _syncPanelHeight());
        return _buildWaitingContent(order, charge);
      },
    );
  }

  Widget _buildWaitingContent(Order order, WaitingCharge charge) {
    final perMinute = Formatters.formatSom(
      order.waitingPricePerMinute.toDouble(),
    );

    final billing = charge.isBilling;
    final headline = billing
        ? '+${Formatters.formatSom(charge.fare.toDouble())}'
        : formatWaitClock(charge.freeRemaining);
    final title =
        billing ? context.l10n.paxWaitingPaid : context.l10n.paxWaitingFree;
    final caption = billing
        ? context.l10n.paxWaitingPaidCaption(formatWaitElapsed(charge.elapsed))
        : context.l10n.paxWaitingFreeCaption(perMinute);

    final accent = billing ? kWarningDeep : kPrimary;

    final semanticsLabel = billing
        ? context.l10n.paxWaitingPaidSemantics(
            Formatters.formatSom(charge.fare.toDouble()),
            formatWaitElapsed(charge.elapsed),
          )
        : context.l10n.paxWaitingFreeSemantics(
            formatWaitClock(charge.freeRemaining),
            perMinute,
          );

    return Padding(
      padding: const EdgeInsets.only(top: kSpace2),
      child: Semantics(
        label: semanticsLabel,
        // Raqam sekundiga o'zgaradi — jonli soha bo'lsa ekran o'quvchi uni
        // har soniyada qayta o'qib, qolgan hamma narsani bosib ketardi.
        liveRegion: false,
        excludeSemantics: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: kSpace3,
            vertical: kSpace3,
          ),
          decoration: BoxDecoration(
            // Mint tint ustida kPrimary 5.38:1, amber tint ustida
            // kWarningDeep ~4.9:1 — ikkalasi ham AA.
            color: billing ? kWarningLight : kMintTint,
            borderRadius: BorderRadius.circular(kRadiusSm),
            // Holat FAQAT rang bilan berilmaydi (WCAG 1.4.1): fon, ikona,
            // yorliq matni va raqam turi (soat → pul) birga o'zgaradi.
            // Chegara — to'rtinchi belgi.
            border: billing ? Border.all(color: kWarning) : null,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  billing ? AppIcons.timer : AppIcons.timer,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: kSpace2),
              // ⚠️ MATN EGILADI, SUMMA EGILMAYDI: uzun summa yoki
              // kattalashtirilgan tizim shrifti bilan qator toshmasligi
              // uchun avval yorliq qisqaradi. Kesilgan PUL raqami — bu
              // blokdagi eng yomon xato.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: kFontLabel,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: kFontMicro,
                        // `kInkSubtle` EMAS — yozuvda AA'dan past.
                        color: kInkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: kSpace3),
              Text(
                headline,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: kFontH2,
                  color: kInk,
                  // Raqam sekundiga o'zgaradi; qat'iy balandlik qatorning
                  // "sakrashini" oldini oladi.
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openChat(Order order) {
    final currentUserId = context.read<AuthProvider>().currentUser?.id;
    if (currentUserId == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripChatScreen(
          orderId: order.id,
          currentUserId: currentUserId,
        ),
      ),
    );
  }

  /// Yaqin kishiga JONLI kuzatuv havolasi (INCIDENT-POLICY §4): server
  /// tokenli ommaviy sahifa yaratadi (haydovchi ismi, mashina, joylashuv,
  /// holat; telefon raqamlari yo'q), safar tugagach 30 daqiqada yopiladi.
  /// Tizim "Ulashish" oynasi; u bo'lmasa — havola buferga.
  Future<void> _shareTrip(Order order) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final link = await CallRelay.service().shareLink(order.id);
      final shown = await SystemShare.instance.shareText(
        l10n.safetyShareMessage(link.toString()),
        title: l10n.safetyShareTitle,
      );
      if (!shown) messenger.showSnackBar(SnackBar(content: Text(l10n.safetyShareCopied)));
    } catch (error) {
      final message = ApiError.from(error)?.message;
      messenger.showSnackBar(
        SnackBar(content: Text(message == null || message.isEmpty ? l10n.safetyShareFailed : message)),
      );
    }
  }

  Widget _buildDriverInfo(Order order) {
    final driver = order.driver!;
    return Row(
      children: [
        // Avatar: brend sarig'i ustida ism harfi (baho ekrani bilan bir xil).
        // Ilgari kulrang "odamcha" ikonasi turardi va gradient halqa
        // avatar bilan bir o'lchamda bo'lgani uchun ko'rinmasdi.
        ExcludeSemantics(
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: kGradientMint,
            ),
            alignment: Alignment.center,
            child: Text(
              driver.name.trim().isEmpty
                  ? '?'
                  : driver.name.trim()[0].toUpperCase(),
              style: const TextStyle(
                fontSize: kFontH2,
                fontWeight: FontWeight.w800,
                color: kOnMint,
              ),
            ),
          ),
        ),
        const SizedBox(width: kSpace3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driver.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: kFontTitle,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${driver.carColor} ${driver.carModel}'.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kInkMuted, fontSize: kFontLabel),
              ),
              const SizedBox(height: kSpace1),
              Row(
                children: [
                  // DAVLAT RAQAMI — yo'lovchi mashinani ko'chada AYNAN shu
                  // bilan topadi (bir xil oq Cobalt'lar ko'p). Ilgari u
                  // kulrang mayda matn ichida edi; endi raqam lavhasiga
                  // o'xshash, eng ko'zga tashlanadigan element.
                  //
                  // Tor ekranda (360dp, katta shrift) uzun raqam reyting bilan
                  // sig'masdi — lavha kesilmaydi, butunligicha kichrayadi.
                  if (driver.carNumber.isNotEmpty) ...[
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _PlateBadge(number: driver.carNumber),
                      ),
                    ),
                    const SizedBox(width: kSpace3),
                  ],
                  const ExcludeSemantics(
                    child:
                        Icon(AppIcons.starFill, color: kWarningDeep, size: 16),
                  ),
                  const SizedBox(width: kSpace1),
                  Text(
                    Formatters.formatRating(driver.rating),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: kFontLabel,
                      color: kInk,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Qo'ng'iroq va chat tugmalari bu kartadan CHIQARILDI — ular endi
        // pastdagi `AgActionRow` da yashaydi. Ikki joyda takrorlansa
        // foydalanuvchi qaysi biri "asl" ekanini o'ylab qolardi.
      ],
    );
  }

  Widget _buildRouteInfo(Order order) {
    return Column(
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(AppIcons.pin, color: kPrimary, size: 18),
            ),
            const SizedBox(width: kSpace2),
            Expanded(
              child: Text(
                order.pickup.address,
                style: const TextStyle(fontSize: kFontLabel, color: kInk),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: kSpace1),
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(AppIcons.flagFill, color: kError, size: 18),
            ),
            const SizedBox(width: kSpace2),
            Expanded(
              child: Text(
                order.dropoffLabel,
                style: const TextStyle(fontSize: kFontLabel, color: kInk),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              // Taksometrda bu yakuniy narx emas, tarif minimumi.
              order.isMetered
                  ? context.l10n.shMeterAtLeast(
                      Formatters.formatPrice(order.estimatedPrice))
                  : Formatters.formatPrice(order.estimatedPrice),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: kInk,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static List<String> get _cancelReasons => [
        AppL10n.current.paxCancelReasonLongWait,
        AppL10n.current.paxCancelReasonChangedMind,
        AppL10n.current.paxCancelReasonTooExpensive,
        AppL10n.current.paxCancelReasonOther,
      ];
  static String get _otherCancelReason => AppL10n.current.paxCancelReasonOther;

  Future<void> _confirmCancel() async {
    // Jarima tasdiqdan OLDIN ko'rinadi (§5): bepul bo'lsa — qachongacha.
    final quote = await widget.quoteCancelFee?.call(widget.order.id);
    if (!mounted) return;
    final l10n = context.l10n;
    final feeText = quote == null || quote.isFree ? null : Formatters.formatSom(quote.fee.toDouble());
    final freeUntil = quote?.freeUntil;
    final prompt = feeText != null
        ? l10n.paxCancelFeeWarning(feeText)
        : freeUntil != null
            ? '${l10n.paxCancelReasonPrompt}\n${l10n.paxCancelFreeUntil(Formatters.formatTime(freeUntil))}'
            : l10n.paxCancelReasonPrompt;
    final choice = await showCancelOrderSheet(
      context,
      title: l10n.paxCancelReasonTitle,
      prompt: prompt,
      reasons: _cancelReasons,
      otherReason: _otherCancelReason,
      confirmLabel: feeText != null ? l10n.paxCancelWithFee(feeText) : l10n.paxCancelConfirmYes,
      keepLabel: l10n.paxNo,
    );
    if (choice == null || !mounted) return;
    widget.onCancel(choice.reason, quote?.fee);
  }
}

/// Davlat raqami lavhasi: oq fon, qora qalin raqam, ingichka chegara.
class _PlateBadge extends StatelessWidget {
  const _PlateBadge({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: kSpace2, vertical: 2),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadiusXs),
        border: Border.all(color: kInk, width: 1.5),
      ),
      child: Text(
        number,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: kFontBody,
          color: kInk,
          letterSpacing: 0.5,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}


/// "Haydovchi topildi" lahzasi: karta pastdan ko'tarilib, yengil prujina
/// bilan joyiga tushadi. Yo'lovchi kutgan eng muhim xabar — u oddiy qator
/// bo'lib paydo bo'lmasligi kerak.
///
/// Faqat BIR MARTA o'ynaydi (birinchi qurilishda); keyingi qayta qurishlar
/// (ETA, joylashuv yangilanishi) uni qayta boshlamaydi. Harakat kamaytirilgan
/// bo'lsa — animatsiyasiz.
class _DriverCardEntrance extends StatefulWidget {
  const _DriverCardEntrance({super.key, required this.child});

  final Widget child;

  @override
  State<_DriverCardEntrance> createState() => _DriverCardEntranceState();
}

class _DriverCardEntranceState extends State<_DriverCardEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );

  late final Animation<double> _scale = Tween<double>(begin: 0.92, end: 1)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.25),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.emphasized));

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}
