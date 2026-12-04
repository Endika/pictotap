import 'package:pictotap/models/pictogram.dart';

String displayNameForIcon(String icon) => Pictogram.fromId(icon).displayName;

String? assetPathForIcon(String icon) => Pictogram.fromId(icon).assetPath;
