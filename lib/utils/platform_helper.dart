// lib/utils/platform_helper.dart
import 'package:flutter/foundation.dart';

class PlatformHelper {
  // Platform checks
  static bool get isWeb => kIsWeb;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows);

  /// Check apakah platform adalah mobile native
  static bool get isMobileNative => isAndroid || isIOS;

  /// Mendapatkan platform type untuk dikirim ke backend
  static String getPlatformType() {
    if (isWeb) return 'web';
    if (isAndroid) return 'android';
    if (isIOS) return 'ios';
    if (isDesktop) return 'desktop';
    return 'unknown';
  }

  /// Get device info untuk logging
  static String getDeviceInfo() {
    if (isWeb) return 'Web Browser';
    if (isAndroid) return 'Android Device';
    if (isIOS) return 'iOS Device';
    if (isDesktop) return 'Desktop Device';
    return 'Unknown Device';
  }
}
