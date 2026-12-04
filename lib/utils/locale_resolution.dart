import 'package:flutter/widgets.dart';

const Locale fallbackLocale = Locale('en');

/// Picks the supported locale that shares the device's language, ignoring
/// its region, or English when none does.
Locale resolveLocale(Locale? device, Iterable<Locale> supported) {
  if (device == null) return fallbackLocale;
  return supported.firstWhere(
    (locale) => locale.languageCode == device.languageCode,
    orElse: () => fallbackLocale,
  );
}
