import 'package:material_ui/material_ui.dart';
import 'package:pictotap/l10n/app_localizations.dart';
import 'package:pictotap/screens/pictotap_screen.dart';
import 'package:pictotap/utils/locale_resolution.dart';

void main() => runApp(const PictoTapApp());

class PictoTapApp extends StatelessWidget {
  const PictoTapApp({super.key});

  // AppLocalizations.localizationsDelegates registers flutter_localizations'
  // MaterialLocalizations, a different type from the one material_ui looks up.
  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PictoTapScreen(),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveLocale,
    );
  }
}
