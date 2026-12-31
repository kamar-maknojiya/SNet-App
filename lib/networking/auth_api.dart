import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_broadband/config/brand_config.dart';
import 'package:vision_broadband/networking/api_url.dart';

/// Helper for the public (no-token) auth endpoints:
/// forgot password and login with email / mobile OTP.
///
/// Unlike BaseClient.authPost, this returns the server's JSON for every
/// status code (400, 404, 422, 429 ...), so the user sees the real message
/// such as "Invalid OTP" instead of a generic error.
class AuthApi {
  static Future<Map<String, dynamic>?> post(
    String url,
    Map<String, dynamic> payload,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse(url),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 30));

      print("URL :: $url");
      print("PAYLOAD :: $payload");
      print("STATUS CODE :: ${res.statusCode}");
      print("RESPONSE :: ${res.body}");

      if (res.body.trim().isEmpty) {
        return {
          'status': false,
          'message': 'Server returned an empty response (${res.statusCode})',
        };
      }

      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'status': false, 'message': 'Unexpected server response'};
    } catch (e) {
      print("AuthApi error :: $e");
      return null;
    }
  }

  /// "1", 1, true, "true", "yes", "on" -> true
  static bool isOn(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    final s = v.toString().trim().toLowerCase();
    return s == '1' || s == 'true' || s == 'yes' || s == 'on';
  }

  static bool ok(Map<String, dynamic>? res) =>
      res != null && res['status'] == true;

  /// Best user-facing message: first validation error, then "message".
  static String message(
    Map<String, dynamic>? res, [
    String fallback = "Error! Something went wrong",
  ]) {
    if (res == null) {
      return "Unable to connect. Please check your internet connection.";
    }
    final errors = res['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      if (first != null) return first.toString();
    }
    final msg = res['message'];
    if (msg != null && msg.toString().trim().isNotEmpty) return msg.toString();
    return fallback;
  }

  /// Reads a key from the top level or from "data".
  static dynamic find(Map<String, dynamic>? res, String key) {
    if (res == null) return null;
    if (res[key] != null) return res[key];
    final data = res['data'];
    if (data is Map && data[key] != null) return data[key];
    return null;
  }
}

/// Login screen mode, from the public site details API (no login needed):
/// GET {baseUrl}/site-details-with-domain?domain=<host of mainUrl>
///   -> data.login_with_mobile_no_or_email_only
///
/// Refreshed on every app open (splash). If the call fails the last saved
/// value is kept; never saved -> BrandConfig.showOtpLoginByDefault.
/// All other permissions still come from the permissions API after login.
class LoginMode {
  static const permissionKey = 'login_with_mobile_no_or_email_only';
  static const _prefsKey = 'login_mode_otp_only';

  /// Domain of this app's ISP, taken from the base URL constant.
  static String get domain => Uri.parse(mainUrl).host;

  /// 1, "1", true -> 1; anything else (missing, 0, null ...) -> 0.
  static bool _parseFlag(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v == 1;
    final s = v.toString().trim().toLowerCase();
    return s == '1' || s == 'true';
  }

  /// Call on every app open, before login. Never throws.
  static Future<void> refreshFromSiteDetails() async {
    try {
      final uri = Uri.parse(SITE_DETAILS_WITH_DOMAIN)
          .replace(queryParameters: {'domain': domain});
      final res = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      print("SITE DETAILS URL :: $uri");
      print("SITE DETAILS STATUS :: ${res.statusCode}");

      if (res.statusCode != 200 && res.statusCode != 201) return;
      final decoded = jsonDecode(res.body);
      if (decoded is! Map) return;
      if (decoded['status'] == false) return;
      final data = decoded['data'];
      if (data is! Map) return;

      // Call succeeded: a missing flag means 0.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, _parseFlag(data[permissionKey]));
    } catch (e) {
      // Keep the last saved value.
      print("Site details error :: $e");
    }
  }

  static Future<bool> isOtpOnly() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsKey) ?? BrandConfig.showOtpLoginByDefault;
  }

  /// prefs.clear() for logout, but keeps the login mode.
  static Future<void> clearPrefsKeepLoginMode() async {
    final prefs = await SharedPreferences.getInstance();
    final otpOnly = prefs.getBool(_prefsKey);
    await prefs.clear();
    if (otpOnly != null) await prefs.setBool(_prefsKey, otpOnly);
  }
}
