import 'package:flutter/material.dart';

abstract final class AppAssets {
  static const String logoLight = 'assets/images/giroz_logo.png';
  static const String logoDark = 'assets/images/giroz_logo_dark.png';

  static String logoForBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? logoDark : logoLight;
  }
}
