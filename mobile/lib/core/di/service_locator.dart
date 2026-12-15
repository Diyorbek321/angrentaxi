import 'package:angren_taxi/core/analytics/funnel_tracker.dart';
import 'package:angren_taxi/core/location/location_service.dart';
import 'package:angren_taxi/core/location/place_search_service.dart';
import 'package:angren_taxi/core/location/route_service.dart';
import 'package:angren_taxi/core/location/voice_guide.dart';
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/socket/socket_service.dart';
import 'package:angren_taxi/core/storage/json_cache.dart';
import 'package:angren_taxi/core/storage/local_storage.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Navigator key (singleton)
  sl.registerLazySingleton<GlobalKey<NavigatorState>>(
    () => GlobalKey<NavigatorState>(),
  );

  // SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<JsonCache>(JsonCache(prefs));

  // Core services
  // LocalStorage is eager (not lazy) because its tokens must be loaded from
  // the keystore — and migrated off legacy SharedPreferences — before any
  // authenticated request can be built.
  final localStorage = LocalStorage(prefs);
  await localStorage.initTokens();
  sl.registerSingleton<LocalStorage>(localStorage);

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      sl<LocalStorage>(),
      sl<GlobalKey<NavigatorState>>(),
      // Majburiy chiqishda socket ham uziladi — aks holda keyingi
      // foydalanuvchi oldingi akkauntning socketida qolib ketishi mumkin.
      onForceLogout: () => sl<SocketService>().disconnect(),
    ),
  );

  // Anonim voronka (faqat yo'lovchi ilovasi ishga tushiradi — main_passenger).
  sl.registerLazySingleton<FunnelTracker>(() => FunnelTracker(api: sl<ApiClient>()));

  sl.registerLazySingleton<SocketService>(
    () => SocketService()
      ..configureAuth(
        readToken: sl<LocalStorage>().getToken,
        refreshTokens: () => sl<ApiClient>().refreshSession(),
      ),
  );

  sl.registerLazySingleton<LocationService>(() => LocationService());

  sl.registerLazySingleton<RouteService>(() => RouteService(sl<ApiClient>()));
  sl.registerLazySingleton<PlaceSearchService>(() => PlaceSearchService(sl<ApiClient>()));

  // Ovozli navigatsiya. Lazy singleton ATAYLAB: `init()` qurilmadagi
  // tillar ro'yxatini so'raydi (sekin platforma chaqiruvi), navigatsiya
  // ekraniga har kirganda uni qaytadan so'rash ortiqcha.
  sl.registerLazySingleton<VoiceGuide>(() => VoiceGuide());
}
