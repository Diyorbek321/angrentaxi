import 'dart:convert';

import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/di/service_locator.dart';
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/network/api_endpoints.dart';
import 'package:angren_taxi/core/payments/payment_service.dart' show OnlinePaymentProviderWire, preferredOnlineProvider;
import 'package:angren_taxi/features/intercity/data/intercity_repository.dart';
import 'package:angren_taxi/features/intercity/models/intercity_models.dart';
import 'package:angren_taxi/features/superapp/models/cart_item.dart';
import 'package:angren_taxi/features/superapp/models/wallet_debt.dart';
import 'package:angren_taxi/features/superapp/models/wallet_transaction.dart';
import 'package:angren_taxi/shared/models/payment_initiate_result.dart';
import 'package:angren_taxi/shared/models/wallet_topup.dart' show PublicSettings;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:shared_preferences/shared_preferences.dart';

/// Holds cross-vertical super-app state: the unified cart, wallet balance and
/// the active bottom-navigation tab. Food/Market order placement itself goes
/// through [FoodProvider]/[MarketProvider] against the real backend; the cart
/// below is client-side until a server-side cart exists.
///
/// [walletBalance] is read from the live `GET /payments/wallet` endpoint. It is
/// nullable on purpose: `null` means "not loaded yet / failed to load", and the
/// UI must render a neutral placeholder in that case rather than invent a
/// number the passenger might act on.
class SuperappProvider extends ChangeNotifier {
  SuperappProvider({required ApiClient apiClient, SharedPreferences? prefs})
      : _apiClient = apiClient,
        _prefs = prefs {
    _restoreCart();
  }

  /// Savat telefonda saqlanadi — ilova yopilib ochilsa yo'qolmasin.
  /// `null` (testlar) — faqat xotirada.
  final SharedPreferences? _prefs;
  static const String _cartKey = 'superapp.cart.v1';

  /// Bundan eski savat tiklanmaydi: narx va menyu o'zgargan bo'lishi mumkin.
  static const Duration _cartMaxAge = Duration(hours: 24);

  void _restoreCart() {
    final raw = _prefs?.getString(_cartKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final savedAt = DateTime.fromMillisecondsSinceEpoch(data['t'] as int);
      if (DateTime.now().difference(savedAt) > _cartMaxAge) {
        _prefs?.remove(_cartKey);
        return;
      }
      final kind = data['kind'] as String?;
      _activeKind = kind;
      _activeEntityId = data['entityId'] as String?;
      for (final item in (data['items'] as List).cast<Map<String, dynamic>>()) {
        _cart.add(
          CartItem(
            id: item['id'] as String,
            name: item['name'] as String,
            price: (item['price'] as num).toDouble(),
            qty: item['qty'] as int,
            // Ikonka faqat rasm yo'q bo'lsa ko'rinadi; IconData'ni kod
            // nuqtasidan qayta qurish release'dagi ikonka qisqartirishni
            // buzadi, shuning uchun tur bo'yicha umumiy ikonka.
            icon: kind == 'food' ? AppIcons.food : AppIcons.basket,
            color: Color(item['color'] as int),
            imageUrl: item['imageUrl'] as String?,
          ),
        );
      }
    } catch (_) {
      _prefs?.remove(_cartKey);
      _cart.clear();
    }
  }

  void _persistCart() {
    final prefs = _prefs;
    if (prefs == null) return;
    if (_cart.isEmpty) {
      prefs.remove(_cartKey);
      return;
    }
    prefs.setString(
      _cartKey,
      jsonEncode({
        't': DateTime.now().millisecondsSinceEpoch,
        'kind': _activeKind,
        'entityId': _activeEntityId,
        'items': [
          for (final c in _cart)
            {
              'id': c.id,
              'name': c.name,
              'price': c.price,
              'qty': c.qty,
              'color': c.color.toARGB32(),
              'imageUrl': c.imageUrl,
            },
        ],
      }),
    );
  }

  @override
  void notifyListeners() {
    _persistCart();
    super.notifyListeners();
  }

  /// Fallback used only until [loadPlatformSettings] answers — the server
  /// is the source of truth. This was previously a hardcoded constant that
  /// the checkout total was built from, so the passenger saw a figure the
  /// order row never contained.
  static const double _deliveryFeeFallback = 7000;

  double _deliveryFee = _deliveryFeeFallback;

  final ApiClient _apiClient;

  /// Checkout'dagi promokod tekshiruvi uchun (`PromoCodeController`).
  ApiClient get apiClient => _apiClient;

  final List<CartItem> _cart = [];
  double? _walletBalance;
  bool _walletLoading = false;
  String? _walletError;
  List<WalletTransaction> _transactions = const [];
  bool _txnsLoading = false;
  String? _txnsError;
  int _tabIndex = 0;

  // Which real-backend vertical the current cart belongs to ('food' or
  // 'market') and which store/restaurant id, so checkout knows which
  // provider's createOrder to call. Switching context clears the cart —
  // items from two different stores can't be combined into one order.
  String? _activeKind;
  String? _activeEntityId;

  List<CartItem> get cart => List.unmodifiable(_cart);
  bool get isCartEmpty => _cart.isEmpty;
  int get cartCount => _cart.fold(0, (sum, c) => sum + c.qty);
  double get cartSubtotal => _cart.fold(0, (sum, c) => sum + c.lineTotal);
  double get deliveryFee {
    if (_cart.isEmpty || isFreeDelivery) return 0;
    return _deliveryFee;
  }

  /// Bepul yetkazish chegarasi bo'lmasa ham yetkazish narxi (vitrina uchun).
  double get baseDeliveryFee => _deliveryFee;

  /// Server `freeDeliveryFrom` (so'm). `null` yoki 0 — bepul yetkazish yo'q.
  /// Qoida server bilan bir xil: tovar summasi (aksiyadan keyin, promokodsiz)
  /// chegaraga TENG yoki undan katta bo'lsa yetkazish 0.
  double? _freeDeliveryFrom;
  double? get freeDeliveryFrom =>
      (_freeDeliveryFrom ?? 0) > 0 ? _freeDeliveryFrom : null;

  bool get isFreeDelivery {
    final from = freeDeliveryFrom;
    return from != null && _cart.isNotEmpty && cartSubtotal >= from;
  }

  /// Bepul yetkazishgacha qolgan summa; chegara yo'q yoki yetgan — `null`.
  double? get freeDeliveryRemaining {
    final from = freeDeliveryFrom;
    if (from == null || _cart.isEmpty || cartSubtotal >= from) return null;
    return from - cartSubtotal;
  }

  /// Taxminiy yetkazish vaqti, daqiqa (server `deliveryEtaMin/MaxMinutes`).
  /// Eski server bermaydi — `null`, ilova vaqtni ko'rsatmaydi.
  ({int min, int max})? _deliveryEta;
  ({int min, int max})? get deliveryEta => _deliveryEta;

  /// Naqd ovqat/market buyurtmasi chegarasi (server `max_cash_vendor_order`).
  /// Kuryer tovarni do'kondan o'z pulidan oladi — katta summa faqat karta.
  /// `null` — hali noma'lum: ilova cheklamaydi, server baribir tekshiradi.
  double? _maxCashVendorOrder;
  double? get maxCashVendorOrder => _maxCashVendorOrder;

  /// Joriy savat naqd to'lanishi mumkinmi.
  bool get cashAllowed {
    final limit = _maxCashVendorOrder;
    return limit == null || limit <= 0 || cartTotal <= limit;
  }

  /// Karta to'lovi mavjudmi (server `cardPaymentsAvailable` — kamida bitta
  /// provayder sozlangan, docs/INCIDENT-POLICY.md §1). Server javob bermaguncha
  /// (yoki eski server) — YO'Q: karta tanlovi ko'rinmaydi, chunki to'lovsiz
  /// kartali buyurtma sotuvchiga bepul tovar bo'lib ketardi.
  bool _cardPaymentsAvailable = false;
  bool get cardPaymentsAvailable => _cardPaymentsAvailable;

  /// Sozlangan provayderlar (`payme`/`click`/`uzcard`) — checkout birinchisi bilan.
  List<String> _cardPaymentProviders = const [];
  List<String> get cardPaymentProviders => _cardPaymentProviders;

  /// Savat naqd chegarasidan oshgan, karta esa yo'q — buyurtma berib bo'lmaydi.
  bool get checkoutBlockedByPayment => !cashAllowed && !_cardPaymentsAvailable;

  @visibleForTesting
  void debugSetCardPaymentsForTest({required bool available, List<String> providers = const ['payme']}) {
    _cardPaymentsAvailable = available;
    _cardPaymentProviders = available ? providers : const [];
    notifyListeners();
  }

  @visibleForTesting
  void debugSetDeliveryPricingForTest({
    double? deliveryFee,
    double? freeDeliveryFrom,
    ({int min, int max})? eta,
  }) {
    if (deliveryFee != null) _deliveryFee = deliveryFee;
    _freeDeliveryFrom = freeDeliveryFrom;
    _deliveryEta = eta;
    notifyListeners();
  }

  /// Shaharlararo sozlamalari (`intercityEnabled` va h.k.). Server javob
  /// bermaguncha — O'CHIQ: plitka ko'rinmaydi, ya'ni flag yoqilmagan
  /// serverga hech qachon so'rov ketmaydi.
  IntercityPublicSettings _intercity = IntercityPublicSettings.disabled;
  IntercityPublicSettings get intercity => _intercity;

  @visibleForTesting
  void debugSetIntercityForTest(IntercityPublicSettings value) {
    _intercity = value;
    notifyListeners();
  }

  @visibleForTesting
  void debugSetMaxCashVendorOrderForTest(double? value) {
    _maxCashVendorOrder = value;
    notifyListeners();
  }
  double get cartTotal => cartSubtotal + deliveryFee;
  String? get activeKind => _activeKind;
  String? get activeEntityId => _activeEntityId;

  void setActiveContext(String kind, String entityId) {
    if (_activeKind != kind || _activeEntityId != entityId) {
      if (_cart.isNotEmpty) _cart.clear();
      _activeKind = kind;
      _activeEntityId = entityId;
      notifyListeners();
    }
  }

  /// `null` until [loadWalletBalance] succeeds — never a placeholder figure.
  double? get walletBalance => _walletBalance;
  bool get isWalletLoading => _walletLoading;
  String? get walletError => _walletError;

  List<WalletTransaction> get transactions => _transactions;
  bool get isTransactionsLoading => _txnsLoading;
  String? get transactionsError => _txnsError;

  /// Fetches the signed-in user's wallet balance from `GET /payments/wallet`.
  ///
  /// Backend shape (ResponseInterceptor envelope):
  /// `{ "success": true, "data": { "userId": "...", "balance": 12500 } }`.
  ///
  /// A failure leaves [walletBalance] untouched (so a transient error does not
  /// blank out an already-loaded balance) and records [walletError].
  Future<void> loadWalletBalance() async {
    if (_walletLoading) return;
    _walletLoading = true;
    _walletError = null;
    notifyListeners();
    try {
      final response = await _apiClient.get(ApiEndpoints.paymentsWallet);
      final envelope = response.data as Map<String, dynamic>;
      final payload = envelope['data'] as Map<String, dynamic>;
      final balance = (payload['balance'] as num?)?.toDouble();
      if (balance == null) {
        throw const FormatException('wallet response has no numeric balance');
      }
      _walletBalance = balance;
    } catch (e) {
      debugPrint('[SuperappProvider] loadWalletBalance error: $e');
      _walletError = extractErrorMessage(e);
    } finally {
      _walletLoading = false;
      notifyListeners();
    }
  }

  WalletDebt? _walletDebt;

  /// `null` — hali yuklanmagan yoki server qarz bo'limini bilmaydi.
  WalletDebt? get walletDebt => _walletDebt;

  WalletDebt _rememberDebt(dynamic body) {
    final debt = WalletDebt.fromJson((body as Map<String, dynamic>)['data'] as Map<String, dynamic>);
    _walletDebt = debt;
    notifyListeners();
    return debt;
  }

  /// `GET /payments/wallet/debt`. Xato — `null`, oxirgi ma'lum qiymat qoladi.
  Future<WalletDebt?> loadWalletDebt() async {
    try {
      return _rememberDebt((await _apiClient.get(ApiEndpoints.walletDebt)).data);
    } catch (e) {
      debugPrint('[SuperappProvider] loadWalletDebt error: $e');
      return null;
    }
  }

  /// Hamyondagi haqiqiy pul bilan yopish (qaytarim, kompensatsiya tushgan bo'lsa).
  Future<WalletDebt?> settleWalletDebt() async {
    return _rememberDebt((await _apiClient.post(ApiEndpoints.walletDebtSettle)).data);
  }

  /// Qarz uchun karta orqali to'ldirishni ochadi. Pul callback'da tushadi va
  /// server qarzni o'zi yopadi; bu chaqiruv faqat to'lov sahifasini beradi.
  Future<PaymentInitiateResult> startDebtTopup(double amount) async {
    final provider = preferredOnlineProvider(cardPaymentProviders).wireValue;
    final response = await _apiClient.post(
      ApiEndpoints.walletTopup,
      data: {'amount': amount.ceil(), 'provider': provider},
    );
    final data = (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return PaymentInitiateResult(
      url: data['checkoutUrl'] as String,
      id: data['topupId'] as String,
      provider: provider,
    );
  }

  PublicSettings _publicSettings = PublicSettings.defaults;

  /// Yetkazish hodisalari sozlamalari (posilka qiymati chegarasi, manzilda
  /// bepul kutish, qaytarish foizi). Yuklanmaguncha — standart qiymatlar.
  PublicSettings get publicSettings => _publicSettings;

  /// Reads the platform delivery fee so the cart total matches what the
  /// server will record for the order.
  Future<void> loadPlatformSettings() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.settingsPublic);
      final envelope = response.data as Map<String, dynamic>;
      final payload = envelope['data'] as Map<String, dynamic>;
      final fee = (payload['deliveryFee'] as num?)?.toDouble();
      if (fee != null) _deliveryFee = fee;
      _freeDeliveryFrom =
          (payload['freeDeliveryFrom'] as num?)?.toDouble() ?? _freeDeliveryFrom;
      final etaMin = (payload['deliveryEtaMinMinutes'] as num?)?.toInt();
      final etaMax = (payload['deliveryEtaMaxMinutes'] as num?)?.toInt();
      if (etaMin != null && etaMax != null && etaMin > 0 && etaMax >= etaMin) {
        _deliveryEta = (min: etaMin, max: etaMax);
      }
      _maxCashVendorOrder =
          (payload['maxCashVendorOrder'] as num?)?.toDouble() ?? _maxCashVendorOrder;
      _intercity = await IntercityRepository(apiClient: _apiClient)
          .withBetaAccess(IntercityPublicSettings.fromJson(payload));
      _publicSettings = PublicSettings.fromJson(payload);
      _cardPaymentsAvailable = (payload['cardPaymentsAvailable'] as bool?) ?? false;
      _cardPaymentProviders = [
        for (final p in (payload['cardPaymentProviders'] as List<dynamic>?) ?? const [])
          if (p is String) p,
      ];
      notifyListeners();
    } catch (e) {
      // Keep the last known fee. A settings blip must not block checkout;
      // the server recomputes the authoritative total on order creation.
      debugPrint('[SuperappProvider] loadPlatformSettings error: $e');
    }
  }

  /// Real ledger history from `GET /payments/transactions`.
  ///
  /// Envelope: `{ success, data: { transactions: [...], total, page, limit } }`.
  Future<void> loadTransactions() async {
    if (_txnsLoading) return;
    _txnsLoading = true;
    _txnsError = null;
    notifyListeners();
    try {
      final response = await _apiClient.get(
        ApiEndpoints.paymentsTransactions,
        params: {'page': 1, 'limit': 20},
      );
      final envelope = response.data as Map<String, dynamic>;
      final payload = envelope['data'] as Map<String, dynamic>;
      final rows = (payload['transactions'] as List<dynamic>? ?? []);
      _transactions = rows
          .map((r) => WalletTransaction.fromJson(r as Map<String, dynamic>))
          .toList(growable: false);
    } catch (e) {
      debugPrint('[SuperappProvider] loadTransactions error: $e');
      _txnsError = extractErrorMessage(e);
    } finally {
      _txnsLoading = false;
      notifyListeners();
    }
  }

  int get tabIndex => _tabIndex;
  set tabIndex(int value) {
    if (value == _tabIndex) return;
    _tabIndex = value;
    notifyListeners();
  }

  void addToCart(CartItem item) {
    final index = _cart.indexWhere((c) => c.id == item.id);
    if (index >= 0) {
      _cart[index] = _cart[index].copyWith(qty: _cart[index].qty + item.qty);
    } else {
      _cart.add(item);
    }
    notifyListeners();
  }

  void increment(String id) {
    final index = _cart.indexWhere((c) => c.id == id);
    if (index < 0) return;
    _cart[index] = _cart[index].copyWith(qty: _cart[index].qty + 1);
    notifyListeners();
  }

  void decrement(String id) {
    final index = _cart.indexWhere((c) => c.id == id);
    if (index < 0) return;
    final next = _cart[index].qty - 1;
    if (next <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(qty: next);
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

}

SuperappProvider buildSuperappProvider() =>
    SuperappProvider(apiClient: sl<ApiClient>(), prefs: sl<SharedPreferences>());
