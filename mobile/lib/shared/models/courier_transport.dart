import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Kuryer transporti (backend `courier-transport.ts`, migratsiya 059).
/// `null` — taksi haydovchi (mashina).
enum CourierTransport {
  foot('foot', AppIcons.walk),
  bicycle('bicycle', AppIcons.bike),
  moto('moto', AppIcons.moto),
  car('car', AppIcons.car);

  const CourierTransport(this.apiValue, this.icon);

  final String apiValue;
  final IconData icon;

  static CourierTransport? fromApi(Object? value) {
    for (final t in values) {
      if (t.apiValue == value) return t;
    }
    return null;
  }

  /// Guvohnoma va texpasport kerakmi (mashina va moto).
  bool get needsLicence => this == car || this == moto;

  /// Transport modeli/raqami so'raladimi.
  bool get hasVehicle => this == car || this == moto;

  String label(AppLocalizations l10n) => switch (this) {
        foot => l10n.courierTransportFoot,
        bicycle => l10n.courierTransportBicycle,
        moto => l10n.courierTransportMoto,
        car => l10n.courierTransportCar,
      };

  String hint(AppLocalizations l10n) => switch (this) {
        foot => l10n.courierTransportFootHint,
        bicycle => l10n.courierTransportBicycleHint,
        moto => l10n.courierTransportMotoHint,
        car => l10n.courierTransportCarHint,
      };
}
