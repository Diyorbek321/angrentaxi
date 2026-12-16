import 'dart:async';

import 'package:angren_taxi/core/config/app_config.dart';
import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_responsive.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/core/config/map_style.dart';
import 'package:angren_taxi/core/di/service_locator.dart';
import 'package:angren_taxi/core/location/location_service.dart';
import 'package:angren_taxi/core/location/route_service.dart';
import 'package:angren_taxi/core/location/voice_guide.dart';
import 'package:angren_taxi/features/driver/driver_provider.dart';
import 'package:angren_taxi/features/driver/navigation/follow_camera.dart';
import 'package:angren_taxi/features/driver/navigation/speed_camera_controller.dart';
import 'package:angren_taxi/features/driver/navigation/turn_by_turn_guidance.dart';
import 'package:angren_taxi/features/driver/service_wording.dart';
import 'package:angren_taxi/features/driver/widgets/maneuver_banner.dart';
import 'package:angren_taxi/features/driver/widgets/passenger_contact_card.dart';
// `MapCameraInsets` yo'lovchi papkasida yashaydi, lekin u ekranga emas
// TARTIBGA bog'liq — izoh `trip_screen.dart` dagi import ustida.
import 'package:angren_taxi/features/driver/widgets/speed_camera_banner.dart';
import 'package:angren_taxi/features/passenger/map_camera_insets.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/models/order.dart';
import 'package:angren_taxi/shared/utils/formatters.dart';
import 'package:angren_taxi/shared/widgets/adaptive_map_panel.dart';
import 'package:angren_taxi/shared/widgets/ag_map_fab.dart' show AgSurfaceCard;
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:angren_taxi/shared/widgets/app_vector_map.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
// Xarita kamerasi MapLibre'ning o'z LatLng turini kutadi; ilovaning
// qolgan qismi latlong2 ni ishlatadi, shuning uchun prefiks bilan.
import 'package:maplibre_gl/maplibre_gl.dart' as ml
    show CameraUpdate, LatLng, LatLngBounds, MapLibreMapController;
import 'package:provider/provider.dart';

/// Koordinatada 1e-6 daraja ≈ 10 sm, chetda 1dp — ikkalasi ham ekranda
/// ko'rinmaydi. Aniq tenglik tekshirilsa, o'lchovdagi piksel osti
/// chayqalishi kamerani HAR KADRDA qayta animatsiya qilardi.
const double _kFitCoordEpsilon = 1e-6;
const double _kFitInsetEpsilon = 1;

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  ml.MapLibreMapController? _mapController;
  /// Haydovchining joyi. ⚠️ `setState` EMAS: GPS 5 metrda bir keladi va
  /// ilgari har biri butun ekranni va barcha markerlarni qayta qurardi.
  /// Endi faqat xarita va manevr banneri tinglaydi (`ListenableBuilder`).
  final ValueNotifier<LatLng> _location = ValueNotifier(
    const LatLng(AppConfig.defaultLat, AppConfig.defaultLng),
  );
  LatLng get _currentLocation => _location.value;

  /// Haqiqiy GPS kelganmi. Kelmaguncha mashina CHIZILMAYDI — aks holda u
  /// shahar markazidagi standart nuqtada paydo bo'lib, keyin o'z joyiga
  /// "sirpanib" borardi.
  bool _hasFix = false;

  /// Marshrut so'rovi boshlanganmi (birinchi fiksdan keyin bir marta).
  bool _guidanceStarted = false;
  double? _distanceToPickup;

  /// Masofa shuncha o'zgarmaguncha panel qayta qurilmaydi (har 5 m ping'da
  /// `setState` butun ekranni chizardi).
  static const double _distanceRefreshMeters = 50;

  /// Pog'onali navigatsiya — marshrut, ko'rsatma, ovoz, qayta qurish.
  /// Marshrut yuklanmaguncha banner o'rnida oddiy sarlavha turadi.
  late final TurnByTurnGuidance _guidance = TurnByTurnGuidance(
    routes: sl<RouteService>(),
    voice: sl<VoiceGuide>(),
  );

  StreamSubscription<Position>? _positionSubscription;

  /// Tezlik kameralari haqida ogohlantirish. Birinchi GPS'da yaratiladi —
  /// ovoz servisi bo'lmagan muhitda (testlar) umuman ishlamaydi.
  SpeedCameraController? _speedCameras;

  void _feedSpeedCameras(Position position) {
    if (_speedCameras == null) {
      if (!sl.isRegistered<VoiceGuide>()) return;
      setState(() => _speedCameras = SpeedCameraController(voice: sl<VoiceGuide>()));
    }
    _speedCameras!.onPosition(position);
  }

  Widget _buildSpeedCameraBanner() {
    final cameras = _speedCameras;
    if (cameras == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: cameras,
      builder: (context, _) {
        final alert = cameras.alert;
        if (alert == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: kSpace2),
          child: SpeedCameraBanner(alert: alert),
        );
      },
    );
  }

  /// Sheet kontentining balandligi — kamera paddingi shundan hisoblanadi.
  final GlobalKey _panelContentKey = GlobalKey();
  double? _panelContentHeight;

  /// Ochiq maydonga moslashning oxirgi QO'LLANGAN holati.
  _CameraFit? _lastCameraFit;

  /// Birinchi GPS ping'idan keyin kamera umumiy ko'rinishdan haydovchiga
  /// ERGASHISHGA o'tadi va boshqa orqaga qaytmaydi.
  bool _followingDriver = false;

  /// Navigator kamerasi — yo'nalish bo'yicha, bitta animatsiya bilan
  /// (`follow_camera.dart` dagi izohga qarang).
  final FollowCamera _camera = FollowCamera();

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _speedCameras?.dispose();
    _location.dispose();
    // Ekran yopilganda gap o'rtasida qolgan ovoz to'xtatiladi — aks holda
    // haydovchi allaqachon boshqa ekranda turib burilish haqida eshitardi.
    _guidance.dispose();
    super.dispose();
  }

  /// GPS oqimi birinchi fiksni kutmasdan ulanadi. Ilgari u faqat boshlang'ich
  /// fiks kelsa VA marshrut yuklangandan keyin ulanardi — ikkalasidan biri
  /// yiqilsa mashina, kamera va masofa butunlay qotib qolardi.
  Future<void> _initLocation() async {
    final position = await sl<LocationService>().getCurrentPosition();
    if (!mounted) return;
    if (position != null) {
      _applyFix(LatLng(position.latitude, position.longitude));
      // Ilgari bu yerda `newLatLngZoom` bor edi — u mashinani ekran
      // MARKAZIGA qo'yardi, markaz esa sheet ostida qoladi.
      _fitCamera();
      _startGuidance();
    }
    _listenToPosition();
  }

  /// Joriy joyni va olish nuqtasigacha masofani yangilaydi.
  void _applyFix(LatLng here) {
    _hasFix = true;
    _location.value = here;

    final order = context.read<DriverProvider>().activeOrder;
    if (order == null) return;
    // Marshrut bor bo'lsa — YO'L bo'yicha; yo'q bo'lsa to'g'ri chiziq.
    final dist = _guidance.remainingMeters ??
        sl<LocationService>().calculateDistance(
          here.latitude,
          here.longitude,
          order.pickup.lat,
          order.pickup.lng,
        );
    final shown = _distanceToPickup;
    if (shown == null || (shown - dist).abs() >= _distanceRefreshMeters) {
      setState(() => _distanceToPickup = dist);
    }
  }

  /// Marshrutni yuklab, ovozni tayyorlaydi. Marshrut kelmasa
  /// [TurnByTurnGuidance] keyingi ping'larda o'zi qayta so'raydi.
  Future<void> _startGuidance() async {
    if (!mounted || _guidanceStarted) return;
    final order = context.read<DriverProvider>().activeOrder;
    if (order == null) return;
    _guidanceStarted = true;

    final destination = _nextDestination(order);
    await _guidance.start(_currentLocation, LatLng(destination.lat, destination.lng));
  }

  /// GPS oqimini navigatsiyaga ulaydi.
  ///
  /// `distanceFilter` ATAYLAB kichik: navigatsiyada har 5 metr ham muhim,
  /// standart 10 metr esa "hozir buriling" oynasini o'tkazib yuborishi
  /// mumkin. Takrorlanishdan himoya dvigatelda bo'lgani uchun tez-tez
  /// kelayotgan ping xavfsiz.
  void _listenToPosition() {
    try {
      _positionSubscription = sl<LocationService>()
          .getPositionStream(distanceFilter: 5)
          .listen(
            _onPosition,
            // Joylashuv oqimi uzilishi (ruxsat olib qo'yilishi, GPS
            // o'chirilishi) navigatsiyani yiqitmasligi kerak.
            onError: (Object _) {},
            cancelOnError: false,
          );
    } catch (_) {
      // Qurilmada joylashuv oqimi umuman ishlamasa — ekran statik holda
      // qoladi, bu yiqilishdan yaxshi.
    }
  }

  /// Bitta GPS ping'i.
  ///
  /// Marshrut bo'lmasa ham mashina va kamera yuradi — ilgari bu yerdagi
  /// `!hasRoute` sharti OSRM xatosida butun ekranni muzlatardi.
  void _onPosition(Position position) {
    if (!mounted) return;
    final here = LatLng(position.latitude, position.longitude);
    // Avval yo'l-yo'riq — `_applyFix` uning qolgan masofasini o'qiydi.
    if (_guidanceStarted) {
      _guidance.onPosition(here);
    } else {
      _startGuidance();
    }
    _applyFix(here);

    _camera.onPosition(position);
    _feedSpeedCameras(position);
    _followingDriver = true;
    _followDriver();
  }

  Future<void> _onArrived() async {
    final provider = context.read<DriverProvider>();
    await provider.arrivedAtPickup();
    if (!mounted) return;
    if (provider.state == DriverProviderState.success) {
      Navigator.of(context).pushReplacementNamed('/driver/arrived');
    }
  }

  // -------------------------------------------------------------------
  // KAMERA — TO'LDIRILGAN TO'RTBURCHAK (padded-fit)
  //
  // Sheet ekranning pastki qismini doim yopib turadi. Kamera to'liq
  // ekranga moslansa, mashina va oldindagi yo'l aynan sheet ostiga tushadi.
  //
  // Ikki rejim bor va ikkalasi ham yo'lovchi ekranlaridagi ISHLAYOTGAN
  // naqshdan ko'chirilgan:
  //   · GPS oqimi boshlanmaguncha — marshrutni ochiq maydonga sig'dirish
  //     (`newLatLngBounds` + chetlar), naqsh tariff_select_screen.dart;
  //   · birinchi ping'dan keyin — haydovchiga ergashish, mashina ekran
  //     markazida emas, OCHIQ maydon markazida turadi ([FollowCamera]).
  //
  // `AppVectorMap.fitToContent` shu sababdan ATAYLAB o'chirilgan: u
  // paddingni ichkarida qat'iy saqlaydi va sheet balandligini bilmaydi.
  // -------------------------------------------------------------------

  MapCameraInsets _insets() => MapCameraInsets.forPanel(
        context,
        panelContentHeight: _panelContentHeight,
      );

  void _onMapCreated(ml.MapLibreMapController controller) {
    _mapController = controller;
    _fitCamera();
  }

  /// Sheetni o'lchaydi va kerak bo'lsa kamerani qayta moslaydi.
  void _syncCamera() {
    if (!mounted) return;
    final renderObject = _panelContentKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      _panelContentHeight = renderObject.size.height;
    }

    if (!_followingDriver) {
      _fitCamera();
      return;
    }

    // Ergashish rejimida kamera ping'da yangilanadi; bu yerda faqat sheet
    // balandligi o'zgargan bo'lsa aralashamiz (masofa qatori paydo bo'ldi,
    // yuklanish holati kirdi).
    if (_camera.insetsChanged(_insets())) _followDriver();
  }

  /// Xaritada CHIZILGAN nuqtalar — kamera aynan shularni sig'diradi.
  /// Ro'yxat `_buildMap` chizadigan narsa bilan bir xil bo'lishi kerak.
  List<LatLng> _mapPoints(Order order) => <LatLng>[
        _currentLocation,
        ..._guidance.routePoints,
        LatLng(order.pickup.lat, order.pickup.lng),
      ];

  void _fitCamera() {
    final controller = _mapController;
    if (controller == null || !mounted) return;

    final order = context.read<DriverProvider>().activeOrder;
    if (order == null) return;

    final points = _mapPoints(order);
    if (points.length < 2) return;

    var minLat = points.first.latitude, maxLat = minLat;
    var minLng = points.first.longitude, maxLng = minLng;
    for (final p in points) {
      minLat = p.latitude < minLat ? p.latitude : minLat;
      maxLat = p.latitude > maxLat ? p.latitude : maxLat;
      minLng = p.longitude < minLng ? p.longitude : minLng;
      maxLng = p.longitude > maxLng ? p.longitude : maxLng;
    }

    final fit = _CameraFit(
      minLat: minLat,
      minLng: minLng,
      maxLat: maxLat,
      maxLng: maxLng,
      insets: _insets(),
    );
    final last = _lastCameraFit;
    if (last != null && !fit.differsFrom(last)) return;
    _lastCameraFit = fit;

    controller.animateCamera(
      ml.CameraUpdate.newLatLngBounds(
        ml.LatLngBounds(
          southwest: ml.LatLng(minLat, minLng),
          northeast: ml.LatLng(maxLat, maxLng),
        ),
        left: fit.insets.left,
        top: fit.insets.top,
        right: fit.insets.right,
        bottom: fit.insets.bottom,
      ),
    );
  }

  Future<void> _followDriver() async {
    final controller = _mapController;
    if (controller == null || !mounted) return;
    await _camera.follow(controller, _currentLocation, _insets());
  }

  /// This screen only shows before the passenger is picked up (see
  /// app.dart / home_screen.dart#_navigateToActiveOrder — driverAssigned and
  /// driverEnRoute route here, driverArrived/inProgress route to the
  /// arrived/trip screens instead). It still checks the order's status
  /// defensively so navigation always points at whichever leg is actually
  /// next if that assumption ever changes.
  OrderLocation _nextDestination(Order order) {
    return order.status == OrderStatus.inProgress
        ? order.dropoff
        : order.pickup;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Consumer<DriverProvider>(
        builder: (context, provider, _) {
          final order = provider.activeOrder;
          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // Ovqat buyurtmasida bu ekran restoranga olib boradi, taksida —
          // yo'lovchiga. Matn farqi bitta joydan keladi.
          final wording = order.wording;

          // Sheet balandligi kontentga qarab o'zgaradi (masofa qatori
          // keldi, yuklanish holati kirdi), kamera esa shunga bog'liq.
          WidgetsBinding.instance.addPostFrameCallback((_) => _syncCamera());

          return Stack(
            children: [
              _buildMap(order),
              _buildPanel(order, provider, wording),
              // Manevr banneri ENG USTIDA va TEPAGA QADALGAN: u sheetdan
              // keyin quriladi, ya'ni panel unga hech qachon chiqa olmaydi.
              _buildTopBar(wording),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMap(Order order) {
    // Markerlar o'zgarmaydi — GPS kelganda xarita ularni qayta chizmaydi
    // (`AppVectorMap._sameMarkers`), faqat mashina suriladi.
    final markers = [
      AppMapMarker(
        point: LatLng(order.pickup.lat, order.pickup.lng),
        icon: AppMapIcon.pickup,
      ),
    ];
    return ListenableBuilder(
      listenable: Listenable.merge([_location, _guidance]),
      builder: (context, _) => _buildMapView(markers),
    );
  }

  Widget _buildMapView(List<AppMapMarker> markers) {
    return AppVectorMap(
      initialCenter: _currentLocation,
      initialZoom: 15,
      onMapCreated: _onMapCreated,
      // O'z mashinasi — silliq suriladi va yo'nalish bo'yicha buriladi
      // (statik marker har GPS'da "sakrardi").
      carLocation: _hasFix ? _currentLocation : null,
      markers: markers,
      // Haqiqiy yo'l chizig'i — to'g'ri chiziq emas.
      route: _guidance.routePoints,
      // Kamerani O'ZIMIZ boshqaramiz — yuqoridagi "TO'LDIRILGAN
      // TO'RTBURCHAK" izohiga qarang.
      fitToContent: false,
      // Navigatsiyada egilgan kamera — oldinda yotgan yo'l ko'proq
      // ko'rinadi va uch o'lchamli his beradi (Yandex/Google navigatoridagi
      // kabi). Boshqa ekranlarda xarita tekis qoladi.
      tilt: 45,
      // Kechasi qora xarita. Faqat shu ekranda: haydovchi navigatsiyaga
      // uzoq qaraydi va qorong'ida oq ekran ko'zni qamashtirib, yo'lga
      // qarab qaytganda ko'rishni sekinlashtiradi. Joylashuv yangilanishi
      // xaritani qayta qurgani uchun uslub tun kirganda o'zi almashadi.
      style: MapStyleLoader.styleForNow(),
    );
  }

  Widget _buildTopBar(DriverServiceWording wording) {
    // ⚠️ 720dp dan keng ekranda `AdaptiveMapPanel` pastdagi sheet emas,
    // CHAPDAGI yon panel bo'ladi. Manevr banneri o'sha panel ustiga
    // tushmasligi kerak — shuning uchun chap chet panel kengligiga suriladi.
    // Telefonda panel pastda, banner tepada: ular kesishmaydi.
    final side = context.canSplitMapPanel;
    final left = side
        ? context.gutter * 2 + context.sidePanelWidth
        : kSpace4;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(left, kSpace4, kSpace4, kSpace4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              label: context.l10n.drvBack,
              child: Container(
                // Haydovchi ikkilamchi nishoni — `kMinTapTargetDriver` (56),
                // yo'lovchi 48dp emas: harakatdagi qo'l uchun pol shu.
                constraints: const BoxConstraints(
                  minHeight: kMinTapTargetDriver,
                  minWidth: kMinTapTargetDriver,
                ),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(kRadiusMd),
                  boxShadow: kShadowCard,
                ),
                child: IconButton(
                  icon: const Icon(AppIcons.arrowLeft, color: kInk),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            const SizedBox(width: kSpace3),
            Expanded(
              child: ListenableBuilder(
                listenable: _guidance,
                builder: (context, _) => _buildGuidanceHeader(wording),
              ),
            ),
          ],
        ),
            // Kamera — manevr ostida: burilish muhimroq, kamera esa
            // yuzlab metr oldindan ko'rinadi.
            _buildSpeedCameraBanner(),
          ],
        ),
      ),
    );
  }

  /// Manevr paneli, yoki marshrut hali yo'q bo'lsa oddiy sarlavha.
  ///
  /// Marshrut kelmasligi normal holat: OSRM javob bermasligi yoki `steps`
  /// yubormasligi mumkin. Bunday paytda ekran eski, ishonchli ko'rinishida
  /// qoladi — tashqi navigator tugmasi baribir joyida.
  Widget _buildGuidanceHeader(DriverServiceWording wording) {
    final progress = _guidance.progress;
    final step = progress?.step;

    if (progress == null || step == null) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: kSpace4,
          vertical: kSpace3,
        ),
        constraints: const BoxConstraints(minHeight: kMinTapTargetDriver),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(kRadiusMd),
          boxShadow: kShadowCard,
        ),
        child: Row(
          children: [
            const ExcludeSemantics(
              child: Icon(AppIcons.navigation, color: kPrimary, size: 20),
            ),
            const SizedBox(width: kSpace2),
            Expanded(
              child: Text(
                wording.routeHeader,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: kFontBodyLg,
                  color: kInk,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ManeuverBanner(
      step: step,
      instruction: progress.instruction,
      distanceMeters: progress.distanceToManeuverMeters,
    );
  }

  /// Qatlamli sheet: foni `kSurface2`, ichidagi bloklar oq `AgSurfaceCard`.
  ///
  /// Kontent ATAYLAB qisqa: olish nuqtasi, masofa va ikkita amal. Bu ekranda
  /// haydovchi nigohi bannerda bo'lishi kerak, sheet esa faqat "keyingi
  /// qadam" ni ushlab turadi — u qanchalik past bo'lsa, xarita va banner
  /// shuncha ko'p joy oladi.
  Widget _buildPanel(
    Order order,
    DriverProvider provider,
    DriverServiceWording wording,
  ) {
    return AdaptiveMapPanel(
      layered: true,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      child: Column(
        key: _panelContentKey,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Olib ketish nuqtasi noaniq bo'lsa haydovchi yo'lda qo'ng'iroq
          // qiladi — ilgari bu faqat safar boshlangach mumkin edi.
          PassengerContactCard(order: order, wording: wording),
          const SizedBox(height: kSpace3),
          _buildPickupInfo(order, wording),
          const SizedBox(height: kSpace4),
          // "Navigatorni ochish" (Yandex/Google) OLIB TASHLANDI: navigatsiya
          // shu ekranning o'zida — banner, ovoz, ergashuvchi kamera. Ilovadan
          // chiqib ketish haydovchini zakaz holatidan uzib qo'yardi.
          AppButton(
            label: context.l10n.drvArrivedTitle,
            onPressed: _onArrived,
            isLoading: provider.state == DriverProviderState.loading,
            // Haydovchi ASOSIY amali — 64dp.
            height: kControlHeightDriver,
            // Oldin kSuccess (mint) + oq matn = 2.12:1 edi.
            icon: const Icon(AppIcons.check, color: kOnPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildPickupInfo(Order order, DriverServiceWording wording) {
    return AgSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: kMintTint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      AppIcons.radioOn,
                      color: kPrimary,
                      size: 20,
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
                      wording.pickupTitle,
                      style: const TextStyle(
                        color: kInkMuted,
                        fontSize: kFontMicro,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      order.pickup.address,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        // Manzil — bu ekrandagi eng ko'p o'qiladigan matn.
                        fontSize: kFontBodyLg,
                        color: kInk,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Masofa AYNI shu karta ichida: u manzilning xossasi, alohida
          // blok emas — sheet bir qator pasayadi va xaritaga joy qoladi.
          if (_distanceToPickup != null) ...[
            const SizedBox(height: kSpace3),
            Row(
              children: [
                const ExcludeSemantics(
                  child: Icon(
                    AppIcons.car,
                    color: kInkMuted,
                    size: 18,
                  ),
                ),
                const SizedBox(width: kSpace2),
                Expanded(
                  child: Text(
                    '${wording.distanceToPickupLabel}: '
                    '${Formatters.formatDistance(_distanceToPickup!)}',
                    style: const TextStyle(
                      color: kInkMuted,
                      fontSize: kFontBody,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Kameraga qo'llangan moslash — chegara va chetlar birgalikda.
///
/// `tariff_select_screen.dart` va `trip_screen.dart` dagi bir xil nomli
/// yordamchining nusxasi: hammasi xususiy (`_`) va o'z ekranining ichki
/// hisobi. Umumiy haqiqat manbai — `map_camera_insets.dart`.
@immutable
class _CameraFit {
  const _CameraFit({
    required this.minLat,
    required this.minLng,
    required this.maxLat,
    required this.maxLng,
    required this.insets,
  });

  final double minLat;
  final double minLng;
  final double maxLat;
  final double maxLng;
  final MapCameraInsets insets;

  bool differsFrom(_CameraFit other) =>
      (minLat - other.minLat).abs() > _kFitCoordEpsilon ||
      (minLng - other.minLng).abs() > _kFitCoordEpsilon ||
      (maxLat - other.maxLat).abs() > _kFitCoordEpsilon ||
      (maxLng - other.maxLng).abs() > _kFitCoordEpsilon ||
      (insets.left - other.insets.left).abs() > _kFitInsetEpsilon ||
      (insets.top - other.insets.top).abs() > _kFitInsetEpsilon ||
      (insets.right - other.insets.right).abs() > _kFitInsetEpsilon ||
      (insets.bottom - other.insets.bottom).abs() > _kFitInsetEpsilon;
}
