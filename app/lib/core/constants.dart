import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  // Android emulator uses 10.0.2.2 to reach host localhost; web and other platforms use localhost directly.
  static String get apiBaseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }
}
