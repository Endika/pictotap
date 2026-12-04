import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/utils/locale_resolution.dart';

void main() {
  const supported = [Locale('en'), Locale('es'), Locale('eu')];

  test('matches the device language whatever its region', () {
    expect(
        resolveLocale(const Locale('es', 'MX'), supported), const Locale('es'));
  });

  test('takes the first supported locale of that language', () {
    expect(
      resolveLocale(
        const Locale('pt', 'BR'),
        const [Locale('en'), Locale('pt', 'PT'), Locale('pt', 'BR')],
      ),
      const Locale('pt', 'PT'),
    );
  });

  test('falls back to English for an unsupported language', () {
    expect(resolveLocale(const Locale('de'), supported), const Locale('en'));
  });

  test('falls back to English without a device locale', () {
    expect(resolveLocale(null, supported), const Locale('en'));
  });
}
