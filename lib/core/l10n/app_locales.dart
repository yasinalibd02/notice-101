import 'package:flutter/widgets.dart';

/// Locales the app ships with. Translation files live in [path].
abstract final class AppLocales {
  static const String path = 'assets/translations';

  static const Locale english = Locale('en');
  static const Locale bangla = Locale('bn');

  static const List<Locale> supported = [english, bangla];
  static const Locale fallback = english;
}
