import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:multicast_dns/multicast_dns.dart';
import 'package:network_info_plus/network_info_plus.dart';

class DiscoveredDevice {
  final String ip;
  final String name;
  final String firmwareVersion;
  final bool isOn;

  DiscoveredDevice({
    required this.ip,
    required this.name,
    required this.firmwareVersion,
    required this.isOn,
  });
}

class NetworkScanner {
  static const _timeout = Duration(milliseconds: 800);
  static const _concurrency = 50;

  // ─── mDNS Discovery ──────────────────────────────────────────
  static Stream<DiscoveredDevice> discoverMdns() async* {
    final client = MDnsClient();
    await client.start();
    final found = <String>{};

    try {
      await for (final ptr
          in client
              .lookup<PtrResourceRecord>(
                ResourceRecordQuery.serverPointer('_http._tcp.local'),
              )
              .timeout(
                const Duration(seconds: 5),
                onTimeout: (s) => s.close(),
              )) {
        await for (final ip
            in client
                .lookup<IPAddressResourceRecord>(
                  ResourceRecordQuery.addressIPv4(ptr.domainName),
                )
                .timeout(
                  const Duration(seconds: 2),
                  onTimeout: (s) => s.close(),
                )) {
          final ipStr = ip.address.address;
          if (found.contains(ipStr)) continue;
          final device = await _checkDevice(ipStr);
          if (device != null) {
            found.add(ipStr);
            yield device;
          }
        }
      }
    } catch (_) {}

    client.stop();
  }

  // ─── Subnet Scan ─────────────────────────────────────────────
  static Future<String?> getSubnet() async {
    try {
      final ip = await NetworkInfo().getWifiIP();
      if (ip == null) return null;
      final parts = ip.split('.');
      if (parts.length < 3) return null;
      return '${parts[0]}.${parts[1]}.${parts[2]}';
    } catch (_) {
      return null;
    }
  }

  static Stream<DiscoveredDevice> scan({
    String? subnet,
    void Function(int scanned, int total)? onProgress,
  }) async* {
    final actualSubnet = subnet ?? await getSubnet();
    if (actualSubnet == null) return;
    const total = 254;
    int scanned = 0;

    for (int batch = 0; batch < total; batch += _concurrency) {
      final end = (batch + _concurrency).clamp(0, total);
      final futures = <Future<DiscoveredDevice?>>[];
      for (int i = batch + 1; i <= end; i++) {
        futures.add(_checkDevice('$actualSubnet.$i'));
      }
      final results = await Future.wait(futures);
      for (final device in results) {
        scanned++;
        onProgress?.call(scanned, total);
        if (device != null) yield device;
      }
    }
  }

  // ─── Smart Scan ──────────────────────────────────────────────
  static Stream<DiscoveredDevice> smartScan({
    void Function(int scanned, int total)? onProgress,
  }) async* {
    final found = <String>{};

    await for (final device in discoverMdns()) {
      if (!found.contains(device.ip)) {
        found.add(device.ip);
        yield device;
      }
    }

    if (found.isEmpty) {
      await for (final device in scan(onProgress: onProgress)) {
        if (!found.contains(device.ip)) {
          found.add(device.ip);
          yield device;
        }
      }
    }
  }

  // ─── Manual IP ───────────────────────────────────────────────
  static Future<DiscoveredDevice?> checkManual(String ip) => _checkDevice(ip);

  // ─── Check Single Device ─────────────────────────────────────
  // بيتحقق من EVA firmware أو Tasmota
  static Future<DiscoveredDevice?> _checkDevice(String ip) async {
    // جرب EVA أولاً
    final eva = await _checkEva(ip);
    if (eva != null) return eva;

    // لو مش EVA، جرب Tasmota
    final tasmota = await _checkTasmota(ip);
    if (tasmota != null) return tasmota;

    return null;
  }

  static Future<DiscoveredDevice?> _checkEva(String ip) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/version'))
          .timeout(_timeout);
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body);
      // EVA firmware بيرجع version + chip_id
      if (data['version'] == null) return null;
      return DiscoveredDevice(
        ip: ip,
        name: 'EVA-Smart',
        firmwareVersion: data['version'].toString(),
        isOn: false,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<DiscoveredDevice?> _checkTasmota(String ip) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status'))
          .timeout(_timeout);
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body);

      // Tasmota بيرجع {"Status": {...}}
      if (data['Status'] == null) return null;

      // جيب اسم الجهاز و version
      final deviceName = data['Status']['DeviceName'] ?? 'Tasmota';
      final version =
          data['StatusFWR']?['Version'] ??
          data['Status']?['Version'] ??
          'Unknown';

      // جيب حالة الـ relay
      bool isOn = false;
      try {
        final powerRes = await http
            .get(Uri.parse('http://$ip/cm?cmnd=Power1'))
            .timeout(const Duration(milliseconds: 500));
        if (powerRes.statusCode == 200) {
          final powerData = jsonDecode(powerRes.body);
          isOn = powerData['POWER1'] == 'ON' || powerData['POWER'] == 'ON';
        }
      } catch (_) {}

      return DiscoveredDevice(
        ip: ip,
        name: deviceName,
        firmwareVersion: version.toString(),
        isOn: isOn,
      );
    } catch (_) {
      return null;
    }
  }
}
