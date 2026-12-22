import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

enum DeviceError { offline, timeout, invalidResponse, unknown }

class EvaResult<T> {
  final T? data;
  final DeviceError? error;
  final bool success;

  EvaResult.ok(this.data) : success = true, error = null;
  EvaResult.err(this.error) : success = false, data = null;
}

class ConfigureResult {
  final bool success;
  final bool restarted;
  ConfigureResult({required this.success, this.restarted = false});
}

class EvaApi {
  static const _timeout = Duration(seconds: 5);

  // ─── Channel helpers ─────────────────────────────────────────────

  /// Extracts channel number from deviceKey.
  /// 'AABBCCDDEE_ch2' → 2, '' or 'AABBCCDDEE_ch1' → 1
  static int channelFromKey(String deviceKey) {
    final match = RegExp(r'_ch(\d+)$').firstMatch(deviceKey);
    return match != null ? int.parse(match.group(1)!) : 1;
  }

  /// Parses Tasmota power response for a specific channel.
  /// Handles: {"POWER":"ON"}, {"Power1":"ON"}, {"POWER1":"ON"}, {"Power2":"OFF"}, etc.
  /// Case-insensitive — Tasmota versions differ in key casing.
  static bool? _parsePower(Map<String, dynamic> data, int channel) {
    final target = 'POWER$channel';
    for (final entry in data.entries) {
      final upper = entry.key.toUpperCase();
      if (upper == target) return entry.value == 'ON';
    }
    // Fallback: single-relay "POWER" key (no digit) for channel 1
    if (channel == 1) {
      for (final entry in data.entries) {
        if (entry.key.toUpperCase() == 'POWER') return entry.value == 'ON';
      }
    }
    return null;
  }

  // ─── Power Control ───────────────────────────────────────────────

  static Future<EvaResult<bool>> setPower(
    String ip,
    bool on, {
    String deviceKey = '',
  }) async {
    final ch = channelFromKey(deviceKey);
    final cmd = on ? 'Power$ch On' : 'Power$ch Off';

    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=${Uri.encodeComponent(cmd)}'))
          .timeout(_timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final state = _parsePower(data, ch);
        if (state != null) return EvaResult.ok(state);
        return EvaResult.err(DeviceError.invalidResponse);
      }
      return EvaResult.err(DeviceError.invalidResponse);
    } on SocketException {
      return EvaResult.err(DeviceError.offline);
    } on TimeoutException {
      return EvaResult.err(DeviceError.timeout);
    } catch (_) {
      return EvaResult.err(DeviceError.unknown);
    }
  }

  static Future<EvaResult<bool>> toggle(
    String ip, {
    String deviceKey = '',
  }) async {
    final ch = channelFromKey(deviceKey);
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=${Uri.encodeComponent('Power$ch Toggle')}'))
          .timeout(_timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final state = _parsePower(data, ch);
        if (state != null) return EvaResult.ok(state);
        return EvaResult.err(DeviceError.invalidResponse);
      }
      return EvaResult.err(DeviceError.invalidResponse);
    } on SocketException {
      return EvaResult.err(DeviceError.offline);
    } on TimeoutException {
      return EvaResult.err(DeviceError.timeout);
    } catch (_) {
      return EvaResult.err(DeviceError.unknown);
    }
  }

  // ─── Get Status ──────────────────────────────────────────────────

  static Future<EvaResult<bool>> getStatus(
    String ip, {
    String deviceKey = '',
  }) async {
    final ch = channelFromKey(deviceKey);
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Power$ch'))
          .timeout(_timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final state = _parsePower(data, ch);
        if (state != null) return EvaResult.ok(state);
        return EvaResult.err(DeviceError.invalidResponse);
      }
      return EvaResult.err(DeviceError.invalidResponse);
    } on SocketException {
      return EvaResult.err(DeviceError.offline);
    } on TimeoutException {
      return EvaResult.err(DeviceError.timeout);
    } catch (_) {
      return EvaResult.err(DeviceError.unknown);
    }
  }

  /// Fetches all channel states in one request using Power0.
  /// Returns Map of channelNumber→isOn — e.g. {1: true, 2: false, 3: false}
  static Future<EvaResult<Map<int, bool>>> getAllStates(String ip) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Power0'))
          .timeout(_timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final result = <int, bool>{};

        for (final entry in data.entries) {
          final match = RegExp(r'^Power(\d+)$', caseSensitive: false)
              .firstMatch(entry.key);
          if (match != null) {
            result[int.parse(match.group(1)!)] = entry.value == 'ON';
          }
        }

        // Single-relay fallback: {"POWER":"ON"}
        if (result.isEmpty && data.containsKey('POWER')) {
          result[1] = data['POWER'] == 'ON';
        }

        return EvaResult.ok(result);
      }
      return EvaResult.err(DeviceError.invalidResponse);
    } on SocketException {
      return EvaResult.err(DeviceError.offline);
    } on TimeoutException {
      return EvaResult.err(DeviceError.timeout);
    } catch (_) {
      return EvaResult.err(DeviceError.unknown);
    }
  }

  // ─── Configure WiFi (AP Mode) ────────────────────────────────────

  static Future<ConfigureResult> configure({
    required String ssid,
    required String password,
  }) async {
    try {
      final cmd = 'Backlog SSID1 $ssid;Password1 $password;Restart 1';
      await http
          .get(Uri.parse('http://192.168.4.1/cm?cmnd=${Uri.encodeComponent(cmd)}'))
          .timeout(const Duration(seconds: 10));
      return ConfigureResult(success: true, restarted: true);
    } on SocketException {
      return ConfigureResult(success: true, restarted: true);
    } on TimeoutException {
      return ConfigureResult(success: false);
    } catch (_) {
      return ConfigureResult(success: false);
    }
  }

  // ─── Discover Device ─────────────────────────────────────────────

  static Future<String?> findDeviceIp({
    required String subnet,
    void Function(int scanned, int total)? onProgress,
  }) async {
    const concurrency = 50;
    const timeout = Duration(milliseconds: 800);
    const total = 254;
    int scanned = 0;

    for (int batch = 0; batch < total; batch += concurrency) {
      final end = (batch + concurrency).clamp(0, total);
      final futures = <Future<String?>>[];
      for (int i = batch + 1; i <= end; i++) {
        futures.add(_checkTasmota('$subnet.$i', timeout));
      }
      final results = await Future.wait(futures);
      for (final ip in results) {
        scanned++;
        onProgress?.call(scanned, total);
        if (ip != null) return ip;
      }
    }
    return null;
  }

  static Future<String?> _checkTasmota(String ip, Duration timeout) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status%200'))
          .timeout(timeout);
      if (res.statusCode == 200) return ip;
      return null;
    } catch (_) {
      return null;
    }
  }

  // ─── Error Message ───────────────────────────────────────────────

  static String errorMessage(DeviceError error) {
    switch (error) {
      case DeviceError.offline:
        return 'الجهاز غير متصل';
      case DeviceError.timeout:
        return 'انتهت مهلة الاتصال';
      case DeviceError.invalidResponse:
        return 'استجابة غير متوقعة';
      case DeviceError.unknown:
        return 'خطأ غير معروف';
    }
  }
}
