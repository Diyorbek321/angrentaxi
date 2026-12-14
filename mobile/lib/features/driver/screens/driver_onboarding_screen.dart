import 'dart:io';

import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/features/auth/auth_provider.dart';
import 'package:angren_taxi/features/driver/driver_provider.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:angren_taxi/shared/models/courier_transport.dart';
import 'package:angren_taxi/shared/models/driver_document.dart';
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:angren_taxi/shared/widgets/app_skeleton.dart';
import 'package:angren_taxi/shared/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

// ⚠️ ESKI NAQSH — QATTIQ KODLANGAN RO'YXAT. YANGI KOD BUNDAY QILMAYDI.
//
// Yangi, serverdan boshqariladigan naqsh:
//   features/driver/screens/verification_screen.dart
//   shared/models/driver_verification.dart
// U yerda ro'yxat ham, nomlar ham, izohlar ham serverdan keladi — yangi
// talab qo'shish uchun APK chiqarish shart emas.
//
// NEGA BU RO'YXAT SHU YERDA QOLDIRILDI (ataylab, "yarim ko'chirish" emas):
// bu ekran — HISOB YARATISHNING yagona yo'li. `GET /drivers/me/verification`
// hali yangi endpoint bo'lib, ariza `pending` holatda turgan haydovchi uchun
// aynan shu to'rtta boshlang'ich KYC hujjatini qaytarishi KAFOLATLANMAGAN.
// Agar u bo'sh ro'yxat qaytarsa, yangi haydovchi hujjat yuklay olmaydi va
// hisobi butunlay tiqilib qoladi — tuzatib bo'lmaydigan regressiya.
//
// KO'CHIRISH SHARTI: server `pending` haydovchi uchun ham to'liq ro'yxat
// qaytarishi tasdiqlangach, `_DriverDocumentsSection` ni tekshiruv ekrani
// bilan almashtirish kifoya; POST manzili `/drivers/documents` dan
// `/drivers/me/verification/:code` ga o'tadi.
List<(DriverDocumentType, String, IconData)> get _kDriverDocumentTypes => [
      (
        DriverDocumentType.licenseFront,
        AppL10n.current.drvDocLicenseFront,
        Icons.badge_outlined,
      ),
      (
        DriverDocumentType.licenseBack,
        AppL10n.current.drvDocLicenseBack,
        Icons.badge_outlined,
      ),
      (
        DriverDocumentType.passport,
        AppL10n.current.drvDocPassport,
        Icons.perm_identity_outlined,
      ),
      (
        DriverDocumentType.vehicleRegistration,
        AppL10n.current.drvDocVehicleRegistration,
        Icons.directions_car_filled_outlined,
      ),
    ];

/// Piyoda va velosiped kuryerdan faqat pasport (guvohnoma/texpasport yo'q);
/// selfi va velosiped rasmi tasdiqlangach tekshiruv ekranida so'raladi.
List<(DriverDocumentType, String, IconData)> _documentTypesFor(
  CourierTransport? transport,
) {
  if (transport == null || transport.needsLicence) return _kDriverDocumentTypes;
  return _kDriverDocumentTypes
      .where((entry) => entry.$1 == DriverDocumentType.passport)
      .toList();
}

// Gatekeeper shown right after a driver-flavor login, before the map/home
// screen. A fresh account has no driver profile yet, so this decides between:
// - application form (no profile / role isn't driver yet)
// - "awaiting approval" screen (profile exists, admin hasn't approved it)
// - straight through to /driver/home (already approved)
class DriverOnboardingScreen extends StatefulWidget {
  const DriverOnboardingScreen({super.key});

  @override
  State<DriverOnboardingScreen> createState() =>
      _DriverOnboardingScreenState();
}

class _DriverOnboardingScreenState extends State<DriverOnboardingScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final driver = context.read<DriverProvider>();
    final status = await driver.checkOnboarding();
    if (!mounted) return;
    if (status == DriverOnboardingStatus.approved) {
      Navigator.of(context).pushReplacementNamed('/driver/home');
      return;
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<DriverProvider>(
          builder: (context, driverProvider, _) {
            if (_checking) {
              // Yuklanishda spinner emas, skeleton.
              return const SingleChildScrollView(
                padding: EdgeInsets.all(kSpace4),
                child: AppSkeletonGroup(
                  child: Column(
                    children: [
                      AppSkeleton(width: 180, height: 24),
                      SizedBox(height: kSpace4),
                      AppSkeleton(width: double.infinity, height: 14),
                      SizedBox(height: kSpace6),
                      AppSkeletonTile(),
                      SizedBox(height: kSpace3),
                      AppSkeletonTile(),
                      SizedBox(height: kSpace3),
                      AppSkeletonTile(),
                    ],
                  ),
                ),
              );
            }
            if (driverProvider.onboardingStatus ==
                DriverOnboardingStatus.pendingApproval) {
              return _PendingApprovalView(onRefresh: _check);
            }
            return _ApplicationForm(onSubmitted: _check);
          },
        ),
      ),
    );
  }
}

class _ApplicationForm extends StatefulWidget {
  const _ApplicationForm({required this.onSubmitted});

  final Future<void> Function() onSubmitted;

  @override
  State<_ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<_ApplicationForm> {
  final _carModelController = TextEditingController();
  final _carNumberController = TextEditingController();
  final _carYearController = TextEditingController();

  // Taksi haydovchi (false) yoki kuryer (true).
  bool _courier = false;
  CourierTransport? _transport;
  DateTime? _birthDate;
  String? _localError;

  static const int _minCourierAge = 18;

  @override
  void dispose() {
    _carModelController.dispose();
    _carNumberController.dispose();
    _carYearController.dispose();
    super.dispose();
  }

  /// Mashina maydonlari: taksi haydovchi yoki mashinadagi kuryer.
  bool get _showCarFields =>
      !_courier || _transport == CourierTransport.car;

  bool get _showMotoFields => _courier && _transport == CourierTransport.moto;

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(now.year - 80),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: context.l10n.courierBirthDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _localError = null;
    });
  }

  String? _validateCourier() {
    final l10n = context.l10n;
    if (_transport == null) return l10n.courierChooseTransport;
    if (_birthDate == null) return l10n.courierBirthDateRequired;
    if (fullYearsSince(_birthDate!, DateTime.now()) < _minCourierAge) {
      return l10n.courierTooYoung;
    }
    return null;
  }

  Future<void> _submit(DriverProvider driverProvider) async {
    if (_courier) {
      final problem = _validateCourier();
      if (problem != null) {
        HapticFeedback.mediumImpact();
        setState(() => _localError = problem);
        return;
      }
    }
    setState(() => _localError = null);
    final withVehicle = _showCarFields || _showMotoFields;
    final ok = await driverProvider.applyAsDriver(
      carModel: withVehicle ? _carModelController.text.trim() : null,
      carNumber: withVehicle ? _carNumberController.text.trim() : null,
      carYear: _showCarFields
          ? int.tryParse(_carYearController.text.trim())
          : null,
      courierTransport: _courier ? _transport : null,
      birthDate: _courier ? _birthDate : null,
    );
    if (!ok || !mounted) return;
    await widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<DriverProvider, AuthProvider>(
      builder: (context, driverProvider, auth, _) {
        final isLoading = driverProvider.state == DriverProviderState.loading;
        final l10n = context.l10n;
        final phone = auth.currentUser?.phone ?? '';
        final error = _localError ??
            (driverProvider.state == DriverProviderState.error
                ? driverProvider.error
                : null);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(kSpace4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: kSpace4),
              ExcludeSemantics(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    _courier
                        ? (_transport?.icon ?? Icons.delivery_dining_rounded)
                        : Icons.local_taxi,
                    key: ValueKey(_courier ? _transport : 'taxi'),
                    color: kPrimary,
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: kSpace4),
              Text(
                _courier
                    ? l10n.courierApplicationTitle
                    : l10n.drvApplicationTitle,
                style: const TextStyle(
                  fontSize: kFontH1,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
              const SizedBox(height: kSpace2),
              Text(
                _courier
                    ? l10n.courierApplicationIntro(phone)
                    : l10n.drvApplicationIntro(phone),
                style: const TextStyle(color: kInkMuted, fontSize: kFontBody),
              ),
              const SizedBox(height: kSpace5),
              _RoleToggle(
                courier: _courier,
                onChanged: (courier) => setState(() {
                  _courier = courier;
                  _localError = null;
                }),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _courier
                    ? _CourierSection(
                        transport: _transport,
                        birthDate: _birthDate,
                        onTransport: (t) => setState(() {
                          _transport = t;
                          _localError = null;
                        }),
                        onPickBirthDate: _pickBirthDate,
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: kSpace5),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    if (_showCarFields) ...[
                      TextField(
                        controller: _carModelController,
                        decoration: InputDecoration(
                          labelText: l10n.drvCarModelField,
                          hintText: l10n.drvCarModelHint,
                          prefixIcon: const Icon(Icons.directions_car_outlined),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: kSpace4),
                    ],
                    if (_showMotoFields) ...[
                      TextField(
                        key: const ValueKey('courier_moto_model'),
                        controller: _carModelController,
                        decoration: InputDecoration(
                          labelText: l10n.courierMotoModel,
                          hintText: l10n.courierMotoModelHint,
                          prefixIcon: const Icon(Icons.two_wheeler_outlined),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: kSpace4),
                    ],
                    if (_showCarFields || _showMotoFields) ...[
                      TextField(
                        controller: _carNumberController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: l10n.drvPlateNumber,
                          hintText: l10n.drvPlateHint,
                          prefixIcon: const Icon(Icons.pin_outlined),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: kSpace4),
                    ],
                    if (_showCarFields)
                      TextField(
                        controller: _carYearController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.drvCarYearField,
                          hintText: l10n.drvCarYearHint,
                          prefixIcon:
                              const Icon(Icons.calendar_today_outlined),
                          border: const OutlineInputBorder(),
                          helperText: l10n.drvCarYearHelper,
                        ),
                      ),
                    if (_courier &&
                        (_transport == CourierTransport.foot ||
                            _transport == CourierTransport.bicycle))
                      _InfoNote(
                        text: _transport == CourierTransport.foot
                            ? l10n.courierFootDocsInfo
                            : l10n.courierBicycleDocsInfo,
                      ),
                  ],
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: kSpace3),
                  child: InlineErrorWidget(message: error),
                ),
              const SizedBox(height: kSpace6),
              // Ariza akkauntni QAYTARIB BO'LMAS darajada haydovchiga
              // aylantiradi (backend `createProfile`) — yo'lovchi ilovasi
              // shu raqam bilan endi ishlamaydi. Tugma yonida aytiladi.
              const _RoleChangeWarning(),
              const SizedBox(height: kSpace4),
              AppButton(
                label: l10n.drvSubmitApplication,
                isLoading: isLoading,
                onPressed: () => _submit(driverProvider),
              ),
              const SizedBox(height: kSpace3),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kMinTapTarget,
                  minWidth: kMinTapTarget,
                ),
                child: TextButton(
                  onPressed: () => context.read<AuthProvider>().logout(),
                  child: Text(
                    l10n.drvLogout,
                    style: const TextStyle(
                      color: kErrorDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "Taksi haydovchi" / "Kuryer" — ikki katta karta, bittasi tanlangan.
class _RoleToggle extends StatelessWidget {
  const _RoleToggle({required this.courier, required this.onChanged});

  final bool courier;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _ChoiceCard(
            key: const ValueKey('drv_role_taxi'),
            icon: Icons.local_taxi_rounded,
            title: l10n.drvRoleTaxi,
            subtitle: l10n.drvRoleTaxiHint,
            selected: !courier,
            onTap: () => onChanged(false),
          ),
        ),
        const SizedBox(width: kSpace3),
        Expanded(
          child: _ChoiceCard(
            key: const ValueKey('drv_role_courier'),
            icon: Icons.delivery_dining_rounded,
            title: l10n.drvRoleCourier,
            subtitle: l10n.drvRoleCourierHint,
            selected: courier,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    );
  }
}

/// Kuryer: transport (2×2) va tug'ilgan sana.
class _CourierSection extends StatelessWidget {
  const _CourierSection({
    required this.transport,
    required this.birthDate,
    required this.onTransport,
    required this.onPickBirthDate,
  });

  final CourierTransport? transport;
  final DateTime? birthDate;
  final ValueChanged<CourierTransport> onTransport;
  final VoidCallback onPickBirthDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      for (final t in CourierTransport.values)
        _ChoiceCard(
          key: ValueKey('courier_transport_${t.apiValue}'),
          icon: t.icon,
          title: t.label(l10n),
          subtitle: t.hint(l10n),
          selected: transport == t,
          compact: true,
          onTap: () => onTransport(t),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: kSpace5),
        Text(
          l10n.courierChooseTransport,
          style: const TextStyle(
            fontSize: kFontTitle,
            fontWeight: FontWeight.w800,
            color: kInk,
          ),
        ),
        const SizedBox(height: kSpace3),
        for (var row = 0; row < tiles.length; row += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[row]),
                const SizedBox(width: kSpace3),
                Expanded(child: tiles[row + 1]),
              ],
            ),
          ),
          if (row + 2 < tiles.length) const SizedBox(height: kSpace3),
        ],
        const SizedBox(height: kSpace5),
        Semantics(
          button: true,
          label: l10n.courierBirthDate,
          child: InkWell(
            key: const ValueKey('courier_birth_date'),
            borderRadius: BorderRadius.circular(kRadiusSm),
            onTap: onPickBirthDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.courierBirthDate,
                helperText: l10n.courierBirthDateHint,
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: const Icon(Icons.expand_more_rounded),
                border: const OutlineInputBorder(),
              ),
              child: Text(
                birthDate == null
                    ? l10n.courierBirthDatePick
                    : MaterialLocalizations.of(context)
                        .formatMediumDate(birthDate!),
                style: TextStyle(
                  color: birthDate == null ? kInkSubtle : kInk,
                  fontSize: kFontBody,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(kRadiusMd),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: kMinTapTarget),
            padding: EdgeInsets.all(compact ? kSpace3 : kSpace4),
            decoration: BoxDecoration(
              color: selected ? kMintTint : kSurface,
              borderRadius: BorderRadius.circular(kRadiusMd),
              border: Border.all(
                color: selected ? kPrimary : kLine,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: AnimatedScale(
                        scale: selected ? 1.12 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(icon, color: kPrimary, size: 26),
                      ),
                    ),
                    const Spacer(),
                    ExcludeSemantics(
                      child: AnimatedOpacity(
                        opacity: selected ? 1 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: kPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kSpace2),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: kFontBody,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: kInkMuted,
                    fontSize: kFontCaption,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(kSpace3),
      decoration: BoxDecoration(
        color: kInfoLight,
        borderRadius: BorderRadius.circular(kRadiusSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(Icons.verified_user_outlined,
                color: kInfoDeep, size: 20),
          ),
          const SizedBox(width: kSpace2),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: kInk,
                fontSize: kFontCaption + 1,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Shown right after a successful application (car model/plate already
// submitted, role already promoted to `driver` server-side — see
// DriversService.createProfile). KYC document upload lives here rather than
// in `_ApplicationForm` above because POST/GET /drivers/documents require
// role `driver`, which only exists once the application form has been
// submitted; this is the first point in onboarding where those calls work.
class _PendingApprovalView extends StatelessWidget {
  const _PendingApprovalView({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(kSpace4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ExcludeSemantics(
            child: SizedBox(
              width: 88,
              height: 88,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: kMintTint,
                  shape: BoxShape.circle,
                ),
                // Mint tint ustida mint ikona ko'rinmasdi — kPrimary.
                child: Icon(
                  Icons.hourglass_top,
                  color: kPrimary,
                  size: 40,
                ),
              ),
            ),
          ),
          const SizedBox(height: kSpace5),
          Text(
            context.l10n.drvApplicationPending,
            style: const TextStyle(
              fontSize: kFontH2,
              fontWeight: FontWeight.w800,
              color: kInk,
            ),
          ),
          const SizedBox(height: kSpace2),
          Text(
            context.l10n.drvApplicationPendingBody,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kInkMuted, fontSize: kFontBody),
          ),
          const SizedBox(height: kSpace8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.drvUploadDocuments,
              style: const TextStyle(
                fontSize: kFontTitle,
                fontWeight: FontWeight.w800,
                color: kInk,
              ),
            ),
          ),
          const SizedBox(height: kSpace1),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.drvUploadDocumentsHint,
              style: const TextStyle(color: kInkMuted, fontSize: kFontLabel),
            ),
          ),
          const SizedBox(height: kSpace3),
          const _DriverDocumentsSection(),
          const SizedBox(height: kSpace6),
          AppOutlinedButton(
            label: context.l10n.drvCheckStatus,
            onPressed: () => onRefresh(),
          ),
          const SizedBox(height: kSpace3),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinTapTarget,
              minWidth: kMinTapTarget,
            ),
            child: TextButton(
              onPressed: () => context.read<AuthProvider>().logout(),
              child: Text(
                context.l10n.drvLogout,
                style: const TextStyle(
                  color: kErrorDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Lists all required KYC document types with per-document pick/upload
// controls, wired to DriverProvider.uploadDriverDocument. Fetches the
// driver's already-uploaded documents once on mount so review statuses
// (pending/approved/rejected) show up after returning to this screen.
class _DriverDocumentsSection extends StatefulWidget {
  const _DriverDocumentsSection();

  @override
  State<_DriverDocumentsSection> createState() =>
      _DriverDocumentsSectionState();
}

class _DriverDocumentsSectionState extends State<_DriverDocumentsSection> {
  // Tests stub the picked file by overriding `ImagePickerPlatform.instance`
  // (the officially supported way to fake image_picker in widget tests)
  // rather than injecting a picker here, so this stays a plain ImagePicker.
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<DriverProvider>().loadDriverDocuments(),
    );
  }

  Future<void> _pickAndUpload(DriverDocumentType type) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.drvCamera),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.drvGallery),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null || !mounted) return;

    await context
        .read<DriverProvider>()
        .uploadDriverDocument(type, File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DriverProvider>(
      builder: (context, driverProvider, _) {
        return Column(
          children: [
            for (final entry in _documentTypesFor(
                driverProvider.driver?.courierTransport))
              Padding(
                padding: const EdgeInsets.only(bottom: kSpace3),
                child: _DriverDocumentRow(
                  documentType: entry.$1,
                  label: entry.$2,
                  icon: entry.$3,
                  document: driverProvider.documentFor(entry.$1),
                  uploadState: driverProvider.uploadStateFor(entry.$1),
                  onTap: () => _pickAndUpload(entry.$1),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DriverDocumentRow extends StatelessWidget {
  const _DriverDocumentRow({
    required this.documentType,
    required this.label,
    required this.icon,
    required this.document,
    required this.uploadState,
    required this.onTap,
  });

  final DriverDocumentType documentType;
  final String label;
  final IconData icon;
  final DriverDocument? document;
  final DriverDocumentUploadState uploadState;
  final VoidCallback onTap;

  bool get _isUploading =>
      uploadState.status == DriverDocumentUploadStatus.uploading;
  bool get _isFailed =>
      uploadState.status == DriverDocumentUploadStatus.failed;

  String _statusTextFor(AppLocalizations l10n) {
    if (_isUploading) {
      final pct = (uploadState.progress * 100).clamp(0, 100).toStringAsFixed(0);
      return l10n.drvUploadingPercent(pct);
    }
    if (_isFailed) {
      return uploadState.error ?? l10n.drvUploadError;
    }
    if (document == null) {
      return l10n.drvNotUploaded;
    }
    switch (document!.reviewStatus) {
      case DriverDocumentReviewStatus.pending:
        return l10n.drvDocUnderReview;
      case DriverDocumentReviewStatus.approved:
        return l10n.drvDocApproved;
      case DriverDocumentReviewStatus.rejected:
        return l10n.drvDocRejectedReupload;
    }
  }

  // Yorug' fonda AA'dan o'tadigan MATN ranglari (`*Deep`); `kError`/`kWarning`
  // faqat to'ldirish/ikona uchun, `kSuccess` (mint) esa oq fonda 2.12:1.
  Color get _statusColor {
    if (_isFailed) return kErrorDeep;
    if (_isUploading) return kInkMuted;
    if (document == null) return kInkMuted;
    switch (document!.reviewStatus) {
      case DriverDocumentReviewStatus.pending:
        return kWarningDeep;
      case DriverDocumentReviewStatus.approved:
        return kPrimary;
      case DriverDocumentReviewStatus.rejected:
        return kErrorDeep;
    }
  }

  /// Rangni ko'rmaydigan foydalanuvchi uchun ZAXIRA signal — holat hech qachon
  /// faqat rang bilan berilmaydi (ikonka + matn + rang).
  IconData get _statusIcon {
    if (_isFailed) return Icons.error_outline_rounded;
    if (_isUploading) return Icons.upload_rounded;
    if (document == null) return Icons.remove_circle_outline_rounded;
    switch (document!.reviewStatus) {
      case DriverDocumentReviewStatus.pending:
        return Icons.schedule_rounded;
      case DriverDocumentReviewStatus.approved:
        return Icons.check_circle_rounded;
      case DriverDocumentReviewStatus.rejected:
        return Icons.cancel_rounded;
    }
  }

  String _actionLabelFor(AppLocalizations l10n) {
    if (_isFailed) return l10n.drvRetry;
    if (_isUploading) return '';
    if (document == null) return l10n.drvUpload;
    return l10n.drvReupload;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kSpace4),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadiusMd),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(icon, color: kInkMuted)),
          const SizedBox(width: kSpace3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: kFontBody,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: kSpace1),
                if (_isUploading)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: kSpace1),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(kRadiusXs),
                      child: LinearProgressIndicator(
                        value: uploadState.progress > 0
                            ? uploadState.progress
                            : null,
                        minHeight: 4,
                        backgroundColor: kSurface2,
                        color: kPrimary,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(_statusIcon, size: 14, color: _statusColor),
                    ),
                    const SizedBox(width: kSpace1 + 2),
                    Flexible(
                      child: Text(
                        _statusTextFor(context.l10n),
                        key: ValueKey('doc_status_${documentType.name}'),
                        style: TextStyle(
                          color: _statusColor,
                          fontSize: kFontCaption,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (document?.reviewStatus ==
                        DriverDocumentReviewStatus.rejected &&
                    (document?.rejectionReason?.trim().isNotEmpty ?? false))
                  Padding(
                    padding: const EdgeInsets.only(top: kSpace1),
                    child: Text(
                      document!.rejectionReason!,
                      key: ValueKey('doc_rejection_reason_${documentType.name}'),
                      style: const TextStyle(
                        color: kErrorDeep,
                        fontSize: kFontCaption,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: kSpace2),
          if (_isUploading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinTapTarget,
                minWidth: kMinTapTarget,
              ),
              child: TextButton(
                key: ValueKey(
                  _isFailed
                      ? 'doc_retry_${documentType.name}'
                      : 'doc_upload_${documentType.name}',
                ),
                onPressed: onTap,
                child: Text(
                  _actionLabelFor(context.l10n),
                  style: const TextStyle(
                    fontSize: kFontLabel,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoleChangeWarning extends StatelessWidget {
  const _RoleChangeWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kSpace3),
      decoration: BoxDecoration(
        color: kWarningLight,
        borderRadius: BorderRadius.circular(kRadiusSm),
        border: Border.all(color: kWarning.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(Icons.info_outline_rounded, color: kWarningDeep, size: 20),
          ),
          const SizedBox(width: kSpace2),
          Expanded(
            child: Text(
              context.l10n.drvApplicationRoleWarning,
              style: const TextStyle(color: kInk, fontSize: kFontCaption + 1, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
