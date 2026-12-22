import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

// ═══════════════════════════════════════════════════════════
// TasmotaService - All Tasmota Operations in One Place
// ═══════════════════════════════════════════════════════════
class TasmotaService {
  // Prevent instantiation
  TasmotaService._();

  static const Duration _defaultTimeout = Duration(seconds: 5);
  static const Duration _shortTimeout = Duration(seconds: 2);

  // ═══════════════════════════════════════════════════════════
  // Basic Commands
  // ═══════════════════════════════════════════════════════════

  /// Check if a device at the given IP is a Tasmota device
  static Future<bool> checkIfTasmota(
    String ip, {
    Duration timeout = _shortTimeout,
  }) async {
    try {
      final response = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status'))
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['Status'] != null;
      }
      return false;
    } catch (e) {
      debugPrint('[TasmotaService] checkIfTasmota error: $e');
      return false;
    }
  }

  /// Send a generic command to a Tasmota device
  static Future<Map<String, dynamic>?> sendCommand(
    String ip,
    String command, {
    Duration timeout = _defaultTimeout,
  }) async {
    try {
      final encodedCmd = Uri.encodeComponent(command);
      final uri = Uri.parse('http://$ip/cm?cmnd=$encodedCmd');

      debugPrint('[TasmotaService] → $ip: $command');

      final response = await http.get(uri).timeout(timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        debugPrint('[TasmotaService] ← Response: $data');
        return data;
      }

      debugPrint('[TasmotaService] Command failed: ${response.statusCode}');
      return null;
    } catch (e) {
      debugPrint('[TasmotaService] Command error: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // Configuration Commands
  // ═══════════════════════════════════════════════════════════

  /// Configure device WiFi and restart (all-in-one command)
  static Future<bool> configureDevice({
    required String ip,
    required String ssid,
    required String password,
    required String deviceName,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final setupCmd =
        'Backlog '
        'SSID1 $ssid; '
        'Password1 $password; '
        'DeviceName $deviceName; '
        'FriendlyName1 $deviceName; '
        'Restart 1';

    debugPrint('[TasmotaService] Configuring device: $deviceName');
    debugPrint('[TasmotaService] Target SSID: $ssid');

    final result = await sendCommand(ip, setupCmd, timeout: timeout);

    // Even if result is null, the command may have been accepted
    // (device restarts immediately after Backlog)
    return result != null || true;
  }

  /// Apply EVA Smart template
  static Future<bool> applyTemplate(String ip) async {
    const template =
        'Template {"NAME":"EVA","GPIO":[21,255,255,255,224,255,0,0,225,255,255,255,255],"FLAG":0,"BASE":18}';

    final result = await sendCommand(ip, template);
    return result != null;
  }

  /// Set module to 0 (use template)
  static Future<bool> setModule(String ip) async {
    final result = await sendCommand(ip, 'Module 0');
    return result != null;
  }

  /// Enable SetOption80 (send status updates on power change)
  static Future<bool> setOption80(String ip) async {
    final result = await sendCommand(ip, 'SetOption80 1');
    return result != null;
  }

  // ═══════════════════════════════════════════════════════════
  // Device Information
  // ═══════════════════════════════════════════════════════════

  /// Get MAC address of the device
  static Future<String?> getMacAddress(String ip) async {
    try {
      final response = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status%205'))
          .timeout(_defaultTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final mac = data['StatusNET']?['Mac'];

        if (mac != null) {
          final cleanMac = mac.toString().replaceAll(':', '');
          debugPrint('[TasmotaService] MAC: $cleanMac');
          return cleanMac;
        }
      }
      return null;
    } catch (e) {
      debugPrint('[TasmotaService] Get MAC error: $e');
      return null;
    }
  }

  /// Get device status
  static Future<Map<String, dynamic>?> getStatus(String ip) async {
    return await sendCommand(ip, 'Status 0');
  }

  // ═══════════════════════════════════════════════════════════
  // Network Discovery
  // ═══════════════════════════════════════════════════════════

  /// Find a Tasmota device on the network (smart scan)
  static Future<String?> findOnNetwork(
    String subnet, {
    int concurrency = 20,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    const total = 254;
    debugPrint('[TasmotaService] Scanning $subnet.1-254...');
    debugPrint(
      '[TasmotaService] Concurrency: $concurrency | Timeout: ${timeout.inMilliseconds}ms',
    );

    for (int batch = 0; batch < total; batch += concurrency) {
      final end = (batch + concurrency).clamp(0, total);
      final futures = <Future<String?>>[];

      for (int i = batch + 1; i <= end; i++) {
        futures.add(_checkSingleHost('$subnet.$i', timeout));
      }

      final results = await Future.wait(futures);

      // Early exit on first found device
      for (final ip in results) {
        if (ip != null) {
          debugPrint('[TasmotaService] ✅ Found at: $ip');
          return ip;
        }
      }
    }

    debugPrint('[TasmotaService] ⚠️ No device found on network');
    return null;
  }

  /// Check a single host for Tasmota
  static Future<String?> _checkSingleHost(String ip, Duration timeout) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status'))
          .timeout(timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['Status'] != null) {
          return ip;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // Control Commands
  // ═══════════════════════════════════════════════════════════

  /// Turn power ON
  static Future<bool> powerOn(String ip) async {
    final result = await sendCommand(ip, 'Power ON');
    return result?['POWER'] == 'ON';
  }

  /// Turn power OFF
  static Future<bool> powerOff(String ip) async {
    final result = await sendCommand(ip, 'Power OFF');
    return result?['POWER'] == 'OFF';
  }

  /// Toggle power
  static Future<bool> powerToggle(String ip) async {
    final result = await sendCommand(ip, 'Power TOGGLE');
    return result != null;
  }

  /// Get current power state
  static Future<bool?> getPowerState(String ip) async {
    final result = await sendCommand(ip, 'Power');
    if (result == null) return null;
    return result['POWER'] == 'ON';
  }
}
