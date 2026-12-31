import 'package:flutter/material.dart';

/// All S Net brand values live here. Everything is a placeholder until the
/// client sends the final logo, colors, domain and privacy policy.
///
/// Native values can't be read from Dart, so change these separately:
///   - Android package: android/app/build.gradle.kts (namespace, applicationId)
///     and the package line in MainActivity.kt
///   - Android name:    android/app/src/main/AndroidManifest.xml (android:label)
///   - iOS bundle ID:   ios/Runner.xcodeproj (PRODUCT_BUNDLE_IDENTIFIER)
///   - iOS name:        ios/Runner/Info.plist (CFBundleDisplayName, CFBundleName)
///   - App icons:       android mipmap-* folders and iOS AppIcon.appiconset
class BrandConfig {
  BrandConfig._();

  static const String appName = "S Net";

  // Colors
  static const Color primaryColor = Color(0xFF085998);
  static const Color primaryDarkColor = Color(0xFF053A66);
  static const Color secondaryColor = Color(0xFF09A4D9);
  static const Color navyColor = Color(0xFF122C55);

  // Logos: light = shown on light background, dark = shown on dark background
  static const String logoLight = "assets/LogoApp.png";
  static const String logoDark = "assets/LogoApp_dark.png";

  static String logo(bool isDark) => isDark ? logoDark : logoLight;

  /// Server root. Must end with "/".
  static const String baseUrl = "https://dev2.janitornetwork.in:8091/";

  /// Show "Login with Mobile / Email" when the server has no site settings for
  /// our domain (dev2 answers "Invalid domain"). Once the domain is registered,
  /// the server's own setting is used instead.
  static const bool showOtpLoginByDefault = true;

  /// Empty until the client provides it.
  static const String privacyPolicyUrl = "";

  // Push / local notification channel (Android)
  static const String notificationChannelId = "snet_channel";
}
