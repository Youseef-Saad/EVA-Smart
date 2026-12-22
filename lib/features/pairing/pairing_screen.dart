import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/network_scanner.dart';
import '../../core/services/permission_service.dart';
import '../../l10n/app_localizations.dart';
import '../../models/device.dart';
import '../../shared/providers.dart';
import '../../widgets/app_background.dart';
import '../../widgets/eva_orb.dart';

// ─────────────────────────────────────────────
// Entry Screen — COSMOS
// ─────────────────────────────────────────────
class PairingScreen extends ConsumerWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: Stack(
          children: [
            Positioned(
              top: -100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accent.withOpacity(0.11),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accent.withOpacity(0.07),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accent.withOpacity(0.05),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _CosmosBackBtn(onTap: () => Navigator.pop(context)),
                    const SizedBox(height: 28),
                    const Center(child: EvaOrb(size: 72, animate: false)),
                    const SizedBox(height: 22),
                    Center(
                      child: Text(
                        l10n.pairingTitle,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        l10n.pairingSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.55,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    _CosmosChoiceCard(
                      icon: '🏠',
                      accentColor: AppColors.accent,
                      title: l10n.pairingFirstTimeTitle,
                      subtitle: l10n.pairingFirstTimeSub,
                      isRtl: isRtl,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FirstTimeSetupScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _CosmosChoiceCard(
                      icon: '➕',
                      accentColor: AppColors.purple,
                      title: l10n.pairingAddDeviceTitle,
                      subtitle: l10n.pairingAddDeviceSub,
                      isRtl: isRtl,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddDeviceScreen(),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Text(
                          l10n.pairingSameWifiHint,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Channel Info Model
// ─────────────────────────────────────────────
class _ChannelInfo {
  final TextEditingController nameCtrl;
  String room;
  String icon;

  _ChannelInfo({required String defaultRoom})
      : nameCtrl = TextEditingController(),
        room = defaultRoom,
        icon = '🔌';

  void dispose() => nameCtrl.dispose();
}

// ─────────────────────────────────────────────
// First Time Setup — COSMOS
// ─────────────────────────────────────────────
class FirstTimeSetupScreen extends ConsumerStatefulWidget {
  const FirstTimeSetupScreen({super.key});
  @override
  ConsumerState<FirstTimeSetupScreen> createState() => _FirstTimeSetupState();
}

class _FirstTimeSetupState extends ConsumerState<FirstTimeSetupScreen> {
  _SetupPhase _phase = _SetupPhase.scanning;
  List<_EvaNetwork> _found = [];
  _EvaNetwork? _selected;

  // WiFi credentials
  final _ssidCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  // Channel config
  int _channelCount = 1;
  List<_ChannelInfo> _channels = [];
  bool _roomInit = false;
  String _defaultRoom = '';

  String? _originalSsid;
  String? _foundIp;

  String _statusMsg = '';
  double _progress = 0;

  void _log(String msg) => debugPrint('[EVA] $msg');

final _icons = ['🔌', '💡', '❄️', '🚿', '📺', '🔒', '🌡️', '🎵'];
  final _channelOptions = [1, 2, 3, 4];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_roomInit) {
      _defaultRoom = AppLocalizations.of(context)!.pairingRoomLiving;
      _roomInit = true;
      _rebuildChannels(_channelCount);
    }
  }

  void _rebuildChannels(int count) {
    for (final c in _channels) c.dispose();
    _channels = List.generate(count, (_) => _ChannelInfo(defaultRoom: _defaultRoom));
  }

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  @override
  void dispose() {
    _ssidCtrl.dispose();
    _passCtrl.dispose();
    for (final c in _channels) c.dispose();
    super.dispose();
  }

  // ── Tasmota Rules per channel count ─────────

  String _buildRule(int channelCount) {
    final cmds = <String>[
      'on System#Boot do Backlog Baudrate 115200; SerialSend5 0 endon',
      'on Power1#State=1 do SerialSend5 A00101A2 endon',
      'on Power1#State=0 do SerialSend5 A00100A1 endon',
    ];
    if (channelCount >= 2) {
      cmds.addAll([
        'on Power2#State=1 do SerialSend5 A00201A3 endon',
        'on Power2#State=0 do SerialSend5 A00200A2 endon',
      ]);
    }
    if (channelCount >= 3) {
      cmds.addAll([
        'on Power3#State=1 do SerialSend5 A00301A4 endon',
        'on Power3#State=0 do SerialSend5 A00300A3 endon',
      ]);
    }
    if (channelCount >= 4) {
      cmds.addAll([
        'on Power4#State=1 do SerialSend5 A00401A5 endon',
        'on Power4#State=0 do SerialSend5 A00400A4 endon',
      ]);
    }
    return 'Rule1 ${cmds.join(' ')}';
  }

  // ── Scan ────────────────────────────────────

  Future<void> _startScan() async {
    final granted = await PermissionService.ensureLocation(context);
    if (!granted) {
      setState(() => _phase = _SetupPhase.noDevice);
      return;
    }

    setState(() {
      _phase = _SetupPhase.scanning;
      _found = [];

    });
    _log('بدأ السكان...');

    try {
      final networks = await WiFiForIoTPlugin.loadWifiList();
      _log('كل الشبكات: ${networks?.length ?? 0}');

      if (networks == null) {
        setState(() => _phase = _SetupPhase.noDevice);
        return;
      }

      final evaNetworks = networks
          .where(
            (n) =>
                (n.ssid ?? '').startsWith('EVA-Smart-') ||
                (n.ssid ?? '').startsWith('tasmota-'),
          )
          .map((n) => _EvaNetwork(ssid: n.ssid!, bssid: n.bssid ?? ''))
          .toList();

      _log('EVA/Tasmota networks: ${evaNetworks.length}');

      if (evaNetworks.isEmpty) {
        setState(() => _phase = _SetupPhase.noDevice);
        return;
      }

      setState(() {
        _found = evaNetworks;
        _phase = _SetupPhase.selectDevice;
      });
    } catch (e) {
      _log('ERROR في السكان: $e');
      setState(() => _phase = _SetupPhase.noDevice);
    }
  }

  // ── Connect ─────────────────────────────────

  Future<void> _connectToDevice(_EvaNetwork network) async {
    setState(() {
      _selected = network;
      _phase = _SetupPhase.connecting;
      _progress = 0.1;

    });

    _originalSsid = await WiFiForIoTPlugin.getSSID();

    String password;
    if (network.ssid.startsWith('tasmota-')) {
      password = '';
    } else {
      password = 'EVA-${network.ssid.split('-').last}';
    }

    setState(() {
      _statusMsg = 'جاري الاتصال بـ ${network.ssid}...';
      _progress = 0.2;
    });

    final connected = await WiFiForIoTPlugin.connect(
      network.ssid,
      password: password,
      security: password.isEmpty ? NetworkSecurity.NONE : NetworkSecurity.WPA,
      joinOnce: true,
      withInternet: false,
    );
    _log('نتيجة الاتصال: $connected');

    setState(() {
      _statusMsg = 'انتظار الاتصال...';
      _progress = 0.3;
    });
    await Future.delayed(const Duration(seconds: 3));
    await WiFiForIoTPlugin.forceWifiUsage(true);

    final currentSsid = await WiFiForIoTPlugin.getSSID();
    final actuallyConnected =
        currentSsid != null &&
        currentSsid.replaceAll('"', '').contains(network.ssid.replaceAll('"', ''));

    if (!actuallyConnected) {
      setState(() => _phase = _SetupPhase.manualConnect);
      return;
    }

    await _discoverDevice(network);
  }

  Future<void> _discoverDevice(_EvaNetwork network) async {
    setState(() {
      _statusMsg = 'جاري اكتشاف الجهاز على 192.168.4.1...';
      _progress = 0.4;
    });

    final isTasmota = await _checkIfTasmota('192.168.4.1');

    if (isTasmota) {
      _selected = _EvaNetwork(
        ssid: network.ssid,
        bssid: network.bssid,
        pairingToken: 'TASMOTA',
      );
      setState(() {
        _progress = 0.6;
        _statusMsg = 'تم اكتشاف جهاز Tasmota ✓';
        _phase = _SetupPhase.enterInfo;
      });
    } else {
      setState(() => _phase = _SetupPhase.manualConnect);
    }
  }

  Future<bool> _checkIfTasmota(String ip) async {
    try {
      final response = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['Status'] != null;
      }
      return false;
    } catch (e) {
      _log('Tasmota check error: $e');
      return false;
    }
  }

  Future<void> _continueAfterManual() async {
    setState(() {
      _phase = _SetupPhase.connecting;
      _statusMsg = 'جاري التحقق...';
      _progress = 0.3;
    });

    final currentSsid = await WiFiForIoTPlugin.getSSID();
    final connected =
        currentSsid != null &&
        currentSsid.replaceAll('"', '').contains(_selected!.ssid.replaceAll('"', ''));

    if (!connected) {
      setState(() => _phase = _SetupPhase.manualConnect);
      return;
    }

    await _discoverDevice(_selected!);
  }

  // ── Configure ────────────────────────────────

  Future<void> _configure() async {
    final l10n = AppLocalizations.of(context)!;
    if (_ssidCtrl.text.trim().isEmpty) {
      _showError(l10n.pairingSsidRequired);
      return;
    }

    setState(() {
      _phase = _SetupPhase.configuring;
      _statusMsg = 'جاري إعداد الجهاز...';
      _progress = 0.6;

    });

    _log('🚀 Starting configuration... channels=$_channelCount');

    final targetSsid = _ssidCtrl.text.trim();
    final targetPassword = _passCtrl.text.trim();

    // Step 1: Send all settings to AP (192.168.4.1) before WiFi config + restart
    setState(() {
      _statusMsg = 'جاري إرسال إعدادات الـ Template...';
      _progress = 0.62;
    });
    await _sendTasmotaCommand(
      '192.168.4.1',
      'Template {"NAME":"LC-Tech_4CH","GPIO":[52,255,17,255,0,0,0,0,21,22,23,24,0],"FLAG":0,"BASE":18}',
    );
    _log('✅ Template sent to AP');

    setState(() => _progress = 0.64);
    await _sendTasmotaCommand('192.168.4.1', 'Module 0');
    _log('✅ Module 0 sent to AP');

    setState(() => _progress = 0.66);
    await _sendTasmotaCommand('192.168.4.1', 'SerialLog 0');
    _log('✅ SerialLog 0 sent to AP');

    setState(() {
      _statusMsg = 'جاري إرسال الـ Rules...';
      _progress = 0.68;
    });
    final rule = _buildRule(_channelCount);
    await _sendTasmotaCommand('192.168.4.1', rule);
    _log('✅ Rule set for $_channelCount channel(s)');

    setState(() => _progress = 0.70);
    await _sendTasmotaCommand('192.168.4.1', 'Rule1 1');
    _log('✅ Rule1 activated');

    // Step 2: Send WiFi config + restart (last command to AP)
    final setupCmd =
        'Backlog '
        'SSID1 $targetSsid; '
        'Password1 $targetPassword; '
        'DeviceName EVA Smart; '
        'FriendlyName1 EVA Smart; '
        'Restart 1';

    setState(() {
      _statusMsg = 'جاري إرسال إعدادات الـ WiFi والـ Restart...';
      _progress = 0.73;
    });
    await _sendTasmotaCommand('192.168.4.1', setupCmd);
    _log('✅ WiFi config + Restart sent to AP');

    setState(() {
      _statusMsg = 'جاري إعادة التشغيل...';
      _progress = 0.75;
    });
    await Future.delayed(const Duration(seconds: 3));

    await WiFiForIoTPlugin.forceWifiUsage(false);
    await WiFiForIoTPlugin.disconnect();
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _statusMsg = 'يرجى الاتصال بشبكة $targetSsid يدوياً';
      _progress = 0.78;
    });

    await _showManualWiFiDialog();
    await WiFiForIoTPlugin.forceWifiUsage(false);

    setState(() {
      _progress = 0.80;
      _statusMsg = 'انتظار اتصال الجهاز...';
    });
    await Future.delayed(const Duration(seconds: 3));

    // Step 3: Find device on network
    final subnet = await _getSubnet();
    _log('📍 Subnet: $subnet');

    if (subnet != null) {
      setState(() {
        _statusMsg = 'جاري البحث عن الجهاز...';
        _progress = 0.82;
      });

      int attempts = 0;
      const maxAttempts = 3;
      while (_foundIp == null && attempts < maxAttempts) {
        setState(() => _statusMsg = 'محاولة ${attempts + 1}/$maxAttempts...');
        _foundIp = await _findTasmotaDevice(subnet);
        if (_foundIp != null) break;
        if (attempts < maxAttempts - 1) await Future.delayed(const Duration(seconds: 2));
        attempts++;
        setState(() => _progress = 0.82 + (attempts / maxAttempts) * 0.16);
      }
    }

    setState(() {
      _progress = 1.0;
      _statusMsg = _foundIp != null ? 'تم! IP: $_foundIp ✓' : 'تم الإعداد';
    });

    _log('✅ Configuration completed!');

    // Fetch MAC once — shared by all channels on this physical device
    String? mac;
    if (_foundIp != null) {
      mac = await _getTasmotaDeviceKeyWithRetry(_foundIp!);
      _log('🔑 MAC: $mac');
    }

    // Step 4: Save all channels as devices
    for (int i = 0; i < _channelCount; i++) {
      final ch = _channels[i];
      final name = ch.nameCtrl.text.trim().isEmpty
          ? 'Channel ${i + 1}'
          : ch.nameCtrl.text.trim();

      final deviceKey = mac != null ? '${mac}_ch${i + 1}' : '';

      await ref.read(devicesProvider.notifier).addDevice(
        Device(
          id: const Uuid().v4(),
          name: name,
          ip: _foundIp ?? '',
          room: ch.room,
          icon: ch.icon,
          deviceKey: deviceKey,
        ),
      );
      _log('✅ Saved device: $name (${ch.room})');
    }

    setState(() => _phase = _SetupPhase.done);
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: AppColors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<Map<String, dynamic>?> _sendTasmotaCommand(String ip, String command) async {
    try {
      final encodedCmd = Uri.encodeComponent(command);
      final uri = Uri.parse('http://$ip/cm?cmnd=$encodedCmd');
      _log('📤 Sending: $command');
      final response = await http.get(uri).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _log('📥 Response: $data');
        return data;
      }
      return null;
    } catch (e) {
      _log('❌ Command error: $e');
      return null;
    }
  }

  Future<String?> _getTasmotaDeviceKey(String ip) async {
    try {
      final response = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status%205'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final mac = data['StatusNET']?['Mac'];
        if (mac != null) return mac.toString().replaceAll(':', '');
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<String?> _getTasmotaDeviceKeyWithRetry(String ip) async {
    for (int i = 0; i < 3; i++) {
      final mac = await _getTasmotaDeviceKey(ip);
      if (mac != null) return mac;
      await Future.delayed(const Duration(seconds: 1));
    }
    return null;
  }

  Future<String?> _findTasmotaDevice(String subnet) async {
    const concurrency = 30;
    const timeout = Duration(milliseconds: 1200);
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
        if (mounted) {
          setState(() {
            _progress = 0.85 + (scanned / total) * 0.08;
            _statusMsg = 'جاري البحث... $scanned/$total';
          });
        }
        if (ip != null) return ip;
      }
    }
    return null;
  }

  Future<String?> _checkTasmota(String ip, Duration timeout) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/cm?cmnd=Status'))
          .timeout(timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['Status'] != null) return ip;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _showManualWiFiDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final targetSsid = _ssidCtrl.text.trim();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.pairingManualDialogTitle,
          style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.pairingManualDialogBody,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.accent.withOpacity(0.08),
                border: Border.all(color: AppColors.accent.withOpacity(0.4)),
              ),
              child: Text(
                targetSsid,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.pairingManualDialogReturn,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                final uri = Uri.parse('app-settings:wifi');
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              } catch (_) {}
            },
            child: Text(l10n.pairingOpenSettings,
                style: const TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final currentSsid = await WiFiForIoTPlugin.getSSID();
              if (currentSsid != null &&
                  currentSsid.replaceAll('"', '').toLowerCase().contains(targetSsid.toLowerCase())) {
                if (ctx.mounted) Navigator.pop(ctx);
              } else {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(l10n.pairingWifiRequired(targetSsid), textAlign: TextAlign.center),
                      backgroundColor: AppColors.red,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              }
            },
            child: Text(l10n.pairingContinue,
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<String?> _getSubnet() async {
    try {
      return await NetworkScanner.getSubnet();
    } catch (_) {
      return null;
    }
  }

  // ── Build ────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLocked =
        _phase == _SetupPhase.connecting || _phase == _SetupPhase.configuring;
    final glowColor = _phase == _SetupPhase.done ? AppColors.green : AppColors.accent;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: Stack(
          children: [
            Positioned(
              top: -80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [glowColor.withOpacity(0.10), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        if (!isLocked)
                          _CosmosBackBtn(onTap: () => Navigator.pop(context))
                        else
                          const SizedBox(width: 36),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pairingFirstTimeTitle,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              _phaseSubtitle(l10n),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: _buildPhase(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _phaseSubtitle(AppLocalizations l10n) {
    return switch (_phase) {
      _SetupPhase.scanning => l10n.pairingScanInProgress,
      _SetupPhase.noDevice => l10n.pairingNoDeviceTitle,
      _SetupPhase.selectDevice => l10n.pairingSelectTitle,
      _SetupPhase.connecting => l10n.pairingConnecting,
      _SetupPhase.manualConnect => l10n.pairingManualTitle,
      _SetupPhase.enterInfo => l10n.pairingEnterInfoTitle,
      _SetupPhase.configuring => l10n.pairingConfiguring,
      _SetupPhase.done => '✓',
    };
  }

  Widget _buildPhase() {
    return switch (_phase) {
      _SetupPhase.scanning => _buildScanning(),
      _SetupPhase.noDevice => _buildNoDevice(),
      _SetupPhase.selectDevice => _buildSelectDevice(),
      _SetupPhase.connecting => _buildProgress(),
      _SetupPhase.manualConnect => _buildManualConnect(),
      _SetupPhase.enterInfo => _buildEnterInfo(),
      _SetupPhase.configuring => _buildProgress(),
      _SetupPhase.done => _buildDone(),
    };
  }

  // ── Phase UIs ────────────────────────────────

  Widget _buildScanning() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      key: const ValueKey('scanning'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _PulseRings(emoji: '📡', color: AppColors.accent),
            const SizedBox(height: 28),
            Text(l10n.pairingScanTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            Text(l10n.pairingScanSub,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 40),
            const SizedBox(width: 24, height: 24,
                child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDevice() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      key: const ValueKey('noDevice'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: AppColors.accent.withOpacity(0.08),
                border: Border.all(color: AppColors.accent.withOpacity(0.25)),
              ),
              child: const Center(child: Text('🔍', style: TextStyle(fontSize: 36))),
            ),
            const SizedBox(height: 24),
            Text(l10n.pairingNoDeviceTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            Text(l10n.pairingNoDeviceSub,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),

            const SizedBox(height: 32),
            _CosmosBtn(label: l10n.pairingScanAgain, onTap: _startScan),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectDevice() {
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      key: const ValueKey('selectDevice'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.pairingSelectSub(_found.length),
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _found.length,
              itemBuilder: (_, i) {
                final n = _found[i];
                return _CosmosDeviceRow(
                  ssid: n.ssid,
                  subtitle: l10n.pairingTapToConnect,
                  isRtl: isRtl,
                  onTap: () => _connectToDevice(n),
                );
              },
            ),
          ),
          _CosmosOutlineBtn(label: l10n.pairingScanAgain, onTap: _startScan),
        ],
      ),
    );
  }

  Widget _buildProgress() {
    final l10n = AppLocalizations.of(context)!;
    final isConnecting = _phase == _SetupPhase.connecting;
    return Center(
      key: ValueKey(_phase.name),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PulseRings(emoji: isConnecting ? '🔗' : '⚙️', color: AppColors.accent),
            const SizedBox(height: 28),
            Text(
              isConnecting ? l10n.pairingConnectingTitle : l10n.pairingConfiguringTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text),
            ),
            const SizedBox(height: 8),
            Text(_statusMsg, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 28),
            _CosmosProgressBar(value: _progress),
            const SizedBox(height: 6),
            Text('${(_progress * 100).toInt()}%',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),

          ],
        ),
      ),
    );
  }

  Widget _buildManualConnect() {
    final l10n = AppLocalizations.of(context)!;
    final ssid = _selected?.ssid ?? 'tasmota-XXXX';
    return Padding(
      key: const ValueKey('manualConnect'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.purple.withOpacity(0.10),
                border: Border.all(color: AppColors.purple.withOpacity(0.3)),
              ),
              child: const Center(child: Text('📶', style: TextStyle(fontSize: 32))),
            ),
            const SizedBox(height: 20),
            Text(l10n.pairingManualTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            Text(l10n.pairingManualSub(ssid), textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 20),
            _buildStepsCard(l10n, ssid),

            const SizedBox(height: 20),
            _CosmosBtn(
              label: l10n.pairingOpenWifi,
              onTap: () async {
                final uri = Uri.parse('intent:#Intent;action=android.settings.WIFI_SETTINGS;end');
                if (await canLaunchUrl(uri)) await launchUrl(uri);
                else await launchUrl(Uri.parse('app-settings:'));
              },
            ),
            const SizedBox(height: 10),
            _CosmosBtn(label: l10n.pairingConfirmedBtn, onTap: _continueAfterManual, accentColor: AppColors.green),
            const SizedBox(height: 8),
            _CosmosOutlineBtn(
              label: '← ${l10n.pairingScanAgain}',
              onTap: () => setState(() { _phase = _SetupPhase.selectDevice; }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepsCard(AppLocalizations l10n, String ssid) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.glassBackground,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              _CosmoStepRow('1', l10n.pairingStep1),
              _CosmoStepRow('2', l10n.pairingStep2(ssid)),
              _CosmoStepRow('3', l10n.pairingStep3),
              _CosmoStepRow('4', l10n.pairingStep4),
            ],
          ),
        ),
      ),
    );
  }

  // ── Enter Info — channel count + per-channel form ──

  Widget _buildEnterInfo() {
    final l10n = AppLocalizations.of(context)!;
    final rooms = [
      l10n.pairingRoomLiving,
      l10n.pairingRoomBedroom,
      l10n.pairingRoomKitchen,
      l10n.pairingRoomBathroom,
      l10n.pairingRoomKids,
    ];

    return Padding(
      key: const ValueKey('enterInfo'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── WiFi Section ──
            _CosmosFieldLabel(l10n.pairingSsidLabel),
            _CosmosField(ctrl: _ssidCtrl, hint: l10n.pairingSsidHint),
            _CosmosFieldLabel(l10n.pairingPasswordLabel),
            _CosmosField(ctrl: _passCtrl, hint: l10n.pairingPasswordHint, obscure: true),

            const SizedBox(height: 8),

            // ── Channel Count Selector ──
            const _CosmosFieldLabel('عدد القنوات (Channels)'),
            const SizedBox(height: 8),
            Row(
              children: _channelOptions.map((count) {
                final selected = _channelCount == count;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _channelCount = count;
                        _rebuildChannels(count);
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: selected
                            ? AppColors.accent.withOpacity(0.12)
                            : AppColors.glassBackground,
                        border: Border.all(
                          color: selected ? AppColors.accent : AppColors.glassBorder,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppColors.accent : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            'CH',
                            style: TextStyle(
                              fontSize: 9,
                              color: selected ? AppColors.accent : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // ── Per-Channel Cards ──
            ..._channels.asMap().entries.map((entry) {
              final i = entry.key;
              final ch = entry.value;
              return _buildChannelCard(i, ch, rooms);
            }),

            const SizedBox(height: 28),
            _CosmosBtn(label: l10n.pairingConfigureBtn, onTap: _configure),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelCard(int index, _ChannelInfo ch, List<String> rooms) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.glassBackground,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Channel header
          Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withOpacity(0.12),
                  border: Border.all(color: AppColors.accent.withOpacity(0.4)),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Channel ${index + 1}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Device name
          const _CosmosFieldLabel('اسم الجهاز'),
          _CosmosField(ctrl: ch.nameCtrl, hint: 'مثال: نور الصالة'),

          // Room chips
          const _CosmosFieldLabel('الغرفة'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rooms.map((r) => _CosmosChip(
              label: r,
              selected: ch.room == r,
              onTap: () => setState(() => ch.room = r),
            )).toList(),
          ),
          const SizedBox(height: 14),

          // Icon chips
          const _CosmosFieldLabel('الأيقونة'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _icons.map((ic) => _CosmosIconChip(
              icon: ic,
              selected: ch.icon == ic,
              onTap: () => setState(() => ch.icon = ic),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDone() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      key: const ValueKey('done'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 86, height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  center: Alignment(-0.35, -0.4),
                  radius: 1.1,
                  colors: [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF064E3B)],
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.green.withOpacity(0.40), blurRadius: 32, spreadRadius: 2),
                ],
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 38),
            ),
            const SizedBox(height: 22),
            Text(l10n.pairingDoneTitle,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            Text(
              'تم إضافة $_channelCount ${_channelCount == 1 ? "جهاز" : "أجهزة"} بنجاح!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.55),
            ),
            const SizedBox(height: 20),
            // Show each channel
            ..._channels.asMap().entries.map((entry) {
              final i = entry.key;
              final ch = entry.value;
              final name = ch.nameCtrl.text.trim().isEmpty ? 'Channel ${i + 1}' : ch.nameCtrl.text.trim();
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.green.withOpacity(0.06),
                  border: Border.all(color: AppColors.green.withOpacity(0.25)),
                ),
                child: Row(
                  children: [
                    Text(ch.icon, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
                          Text(ch.room,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.green),
                    ),
                  ],
                ),
              );
            }),
            if (_foundIp != null) ...[
              const SizedBox(height: 8),
              Text('IP: $_foundIp',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],

            const SizedBox(height: 28),
            _CosmosBtn(
              label: l10n.pairingAddAnother,
              onTap: () => setState(() {
                _phase = _SetupPhase.scanning;
                _found = [];
                _selected = null;
                _foundIp = null;

                _ssidCtrl.clear();
                _passCtrl.clear();
                _channelCount = 1;
                _rebuildChannels(1);
                _startScan();
              }),
            ),
            const SizedBox(height: 10),
            _CosmosOutlineBtn(
              label: l10n.pairingGoHome,
              onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
            ),
          ],
        ),
      ),
    );
  }

}

// ─────────────────────────────────────────────
// Add Device Screen — COSMOS (unchanged)
// ─────────────────────────────────────────────
class AddDeviceScreen extends ConsumerStatefulWidget {
  const AddDeviceScreen({super.key});
  @override
  ConsumerState<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends ConsumerState<AddDeviceScreen> {
  List<DiscoveredDevice> _discovered = [];
  bool _scanning = false;
  int _scanProgress = 0;
  DiscoveredDevice? _selectedDevice;
  final _nameCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  String _selectedIcon = '🔌';
  late String _selectedRoom;
  bool _roomInit = false;
  bool _loading = false;
  bool _done = false;

  final _icons = ['🔌', '💡', '❄️', '🚿', '📺', '🔒', '🌡️', '🎵'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_roomInit) {
      _selectedRoom = AppLocalizations.of(context)!.pairingRoomLiving;
      _roomInit = true;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScan());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() { _scanning = true; _discovered = []; _scanProgress = 0; _selectedDevice = null; });
    await for (final device in NetworkScanner.smartScan(
      onProgress: (s, t) => setState(() => _scanProgress = s),
    )) {
      setState(() => _discovered.add(device));
    }
    setState(() => _scanning = false);
  }

  Future<void> _addDevice() async {
    if (_selectedDevice == null || _keyCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    await ref.read(devicesProvider.notifier).addDevice(Device(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim().isEmpty ? _selectedDevice!.name : _nameCtrl.text.trim(),
      ip: _selectedDevice!.ip,
      room: _selectedRoom,
      icon: _selectedIcon,
      deviceKey: _keyCtrl.text.trim(),
    ));
    setState(() { _loading = false; _done = true; });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final rooms = [
      l10n.pairingRoomLiving, l10n.pairingRoomBedroom,
      l10n.pairingRoomKitchen, l10n.pairingRoomBathroom, l10n.pairingRoomKids,
    ];
    if (_done) return _buildSuccess(l10n);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: Stack(
          children: [
            Positioned(
              top: -80, left: 0, right: 0,
              child: Center(
                child: Container(
                  width: 320, height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                        colors: [AppColors.accent.withOpacity(0.10), Colors.transparent]),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        _CosmosBackBtn(onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 12),
                        Text(l10n.pairingAddScreenTitle,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text)),
                        const Spacer(),
                        if (!_scanning)
                          GestureDetector(
                            onTap: _startScan,
                            child: Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.glassBackground,
                                border: Border.all(color: AppColors.glassBorder),
                              ),
                              child: const Icon(Icons.refresh, size: 16, color: AppColors.accent),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_scanning) _buildScanProgress(l10n),
                          if (_discovered.isNotEmpty) ...[
                            if (_scanning) const SizedBox(height: 16),
                            Text(l10n.pairingDiscoveredDevices,
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, letterSpacing: 1.2)),
                            const SizedBox(height: 10),
                            ..._discovered.map((d) => _DiscoveredDeviceRow(
                              device: d,
                              selected: _selectedDevice?.ip == d.ip,
                              isRtl: isRtl, l10n: l10n,
                              onSelect: () => setState(() => _selectedDevice = d),
                            )),
                          ],
                          if (!_scanning && _discovered.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 40),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 72, height: 72,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.accent.withOpacity(0.08),
                                        border: Border.all(color: AppColors.accent.withOpacity(0.2)),
                                      ),
                                      child: const Center(child: Text('🔍', style: TextStyle(fontSize: 30))),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(l10n.pairingNoDevicesFound,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text)),
                                    const SizedBox(height: 6),
                                    Text(l10n.pairingNoDevicesFoundSub,
                                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        textAlign: TextAlign.center),
                                    const SizedBox(height: 24),
                                    _CosmosBtn(label: l10n.pairingScanAgain, onTap: _startScan),
                                  ],
                                ),
                              ),
                            ),
                          if (_selectedDevice != null) ...[
                            const SizedBox(height: 20),
                            Container(height: 1, color: AppColors.border),
                            const SizedBox(height: 20),
                            _CosmosFieldLabel(l10n.pairingDeviceNameLabel),
                            _CosmosField(ctrl: _nameCtrl, hint: _selectedDevice!.name),
                            _CosmosFieldLabel(l10n.pairingDeviceKeyLabel),
                            _CosmosField(ctrl: _keyCtrl, hint: l10n.pairingDeviceKeyHint),
                            _CosmosFieldLabel(l10n.pairingRoomLabel),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8, runSpacing: 8,
                              children: rooms.map((r) => _CosmosChip(
                                label: r, selected: _selectedRoom == r,
                                onTap: () => setState(() => _selectedRoom = r),
                              )).toList(),
                            ),
                            const SizedBox(height: 16),
                            _CosmosFieldLabel(l10n.pairingIconLabel),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8, runSpacing: 8,
                              children: _icons.map((ic) => _CosmosIconChip(
                                icon: ic, selected: _selectedIcon == ic,
                                onTap: () => setState(() => _selectedIcon = ic),
                              )).toList(),
                            ),
                            const SizedBox(height: 28),
                            _CosmosBtn(label: _loading ? '...' : l10n.pairingAddBtn, onTap: _loading ? null : _addDevice),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanProgress(AppLocalizations l10n) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.glassBackground,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
                  const SizedBox(width: 12),
                  Text(l10n.pairingScanInProgress,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const Spacer(),
                  Text('$_scanProgress / 254',
                      style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              _CosmosProgressBar(value: _scanProgress / 254),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccess(AppLocalizations l10n) {
    final deviceName = _nameCtrl.text.isEmpty ? _selectedDevice!.name : _nameCtrl.text;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AppBackground(
        child: Stack(
          children: [
            Positioned(
              top: -80, left: 0, right: 0,
              child: Center(
                child: Container(
                  width: 300, height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                        colors: [AppColors.green.withOpacity(0.12), Colors.transparent]),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 86, height: 86,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.35, -0.4), radius: 1.1,
                            colors: [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF064E3B)],
                          ),
                          boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.40), blurRadius: 32, spreadRadius: 2)],
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 38),
                      ),
                      const SizedBox(height: 22),
                      Text(deviceName,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.text)),
                      const SizedBox(height: 8),
                      Text(l10n.pairingAddSuccess,
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 44),
                      _CosmosBtn(
                        label: l10n.pairingAddAnother,
                        onTap: () => setState(() {
                          _done = false; _selectedDevice = null; _discovered = [];
                          _nameCtrl.clear(); _keyCtrl.clear(); _startScan();
                        }),
                      ),
                      const SizedBox(height: 10),
                      _CosmosOutlineBtn(
                        label: l10n.pairingGoHome,
                        onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Models & Enums
// ─────────────────────────────────────────────
enum _SetupPhase { scanning, noDevice, selectDevice, connecting, manualConnect, enterInfo, configuring, done }

class _EvaNetwork {
  final String ssid, bssid;
  final String? pairingToken;
  const _EvaNetwork({required this.ssid, required this.bssid, this.pairingToken});
}

// ─────────────────────────────────────────────
// COSMOS Widgets (unchanged)
// ─────────────────────────────────────────────

class _CosmosChoiceCard extends StatelessWidget {
  final String icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final bool isRtl;
  final VoidCallback onTap;
  const _CosmosChoiceCard({required this.icon, required this.accentColor, required this.title, required this.subtitle, required this.isRtl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppColors.glassBackground,
              border: Border(
                left: isRtl ? const BorderSide(color: AppColors.glassBorder) : BorderSide(color: accentColor, width: 3),
                right: isRtl ? BorderSide(color: accentColor, width: 3) : const BorderSide(color: AppColors.glassBorder),
                top: const BorderSide(color: AppColors.glassBorder),
                bottom: const BorderSide(color: AppColors.glassBorder),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: accentColor.withOpacity(0.12),
                    border: Border.all(color: accentColor.withOpacity(0.30)),
                  ),
                  child: Center(child: Text(icon, style: const TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                      const SizedBox(height: 3),
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(isRtl ? Icons.arrow_back_ios_new : Icons.arrow_forward_ios, size: 13, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CosmosBackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _CosmosBackBtn({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.glassBackground, border: Border.all(color: AppColors.glassBorder)),
        child: Icon(isRtl ? Icons.arrow_forward_ios : Icons.arrow_back_ios_new, size: 13, color: AppColors.textSecondary),
      ),
    );
  }
}

class _CosmosBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color accentColor;
  const _CosmosBtn({required this.label, required this.onTap, this.accentColor = AppColors.accent});
  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: active ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [accentColor, Color.lerp(accentColor, Colors.black, 0.28)!]) : null,
          color: active ? null : AppColors.border,
          boxShadow: active ? [BoxShadow(color: accentColor.withOpacity(0.28), blurRadius: 18, offset: const Offset(0, 5))] : null,
        ),
        child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                color: active ? const Color(0xFF0A0F1E) : AppColors.textSecondary, letterSpacing: 0.3)),
      ),
    );
  }
}

class _CosmosOutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _CosmosOutlineBtn({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: Colors.transparent, border: Border.all(color: AppColors.border)),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _CosmosField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final bool obscure;
  const _CosmosField({required this.ctrl, required this.hint, this.obscure = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl, obscureText: obscure,
        style: const TextStyle(color: AppColors.text, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          filled: true, fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
        ),
      ),
    );
  }
}

class _CosmosFieldLabel extends StatelessWidget {
  final String label;
  const _CosmosFieldLabel(this.label);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 2),
      child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, letterSpacing: 0.5, fontWeight: FontWeight.w500)),
    );
  }
}

class _CosmosIconChip extends StatelessWidget {
  final String icon;
  final bool selected;
  final VoidCallback onTap;
  const _CosmosIconChip({required this.icon, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44, height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          color: selected ? AppColors.accent.withOpacity(0.12) : AppColors.glassBackground,
          border: Border.all(color: selected ? AppColors.accent : AppColors.glassBorder, width: selected ? 1.5 : 1),
        ),
        child: Center(child: Text(icon, style: const TextStyle(fontSize: 20))),
      ),
    );
  }
}

class _CosmosChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CosmosChip({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? AppColors.accent.withOpacity(0.12) : AppColors.glassBackground,
          border: Border.all(color: selected ? AppColors.accent : AppColors.glassBorder),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: selected ? AppColors.accent : AppColors.textSecondary, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
      ),
    );
  }
}

class _CosmosProgressBar extends StatelessWidget {
  final double value;
  const _CosmosProgressBar({required this.value});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 6,
        child: LinearProgressIndicator(value: value.clamp(0.0, 1.0), backgroundColor: AppColors.border, valueColor: const AlwaysStoppedAnimation(AppColors.accent)),
      ),
    );
  }
}

class _PulseRings extends StatefulWidget {
  final String emoji;
  final Color color;
  const _PulseRings({required this.emoji, required this.color});
  @override
  State<_PulseRings> createState() => _PulseRingsState();
}

class _PulseRingsState extends State<_PulseRings> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  double _ringOpacity(double t, double delay) { final s = (t + delay) % 1.0; return s < 0.75 ? (1.0 - s / 0.75) * 0.45 : 0.0; }
  double _ringScale(double t, double delay) => 0.65 + (((t + delay) % 1.0) * 0.35);
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => SizedBox(
        width: 140, height: 140,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(scale: _ringScale(_ctrl.value, 0.0),
                child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: widget.color.withOpacity(_ringOpacity(_ctrl.value, 0.0)), width: 1.5)))),
            Transform.scale(scale: _ringScale(_ctrl.value, 0.35),
                child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: widget.color.withOpacity(_ringOpacity(_ctrl.value, 0.35)), width: 1.5)))),
            Transform.scale(scale: _ringScale(_ctrl.value, 0.65),
                child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: widget.color.withOpacity(_ringOpacity(_ctrl.value, 0.65)), width: 1.5)))),
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.glassBackground,
                  border: Border.all(color: widget.color.withOpacity(0.35)),
                  boxShadow: [BoxShadow(color: widget.color.withOpacity(0.18), blurRadius: 20)]),
              child: Center(child: Text(widget.emoji, style: const TextStyle(fontSize: 28))),
            ),
          ],
        ),
      ),
    );
  }
}

class _CosmosDeviceRow extends StatelessWidget {
  final String ssid, subtitle;
  final bool isRtl;
  final VoidCallback onTap;
  const _CosmosDeviceRow({required this.ssid, required this.subtitle, required this.isRtl, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: AppColors.glassBackground, border: Border.all(color: AppColors.glassBorder)),
        child: Row(
          children: [
            Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.green, boxShadow: [BoxShadow(color: AppColors.green, blurRadius: 6)])),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ssid, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ])),
            Icon(isRtl ? Icons.arrow_back_ios_new : Icons.arrow_forward_ios, size: 13, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

class _DiscoveredDeviceRow extends StatelessWidget {
  final DiscoveredDevice device;
  final bool selected, isRtl;
  final AppLocalizations l10n;
  final VoidCallback onSelect;
  const _DiscoveredDeviceRow({required this.device, required this.selected, required this.isRtl, required this.l10n, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? AppColors.accent.withOpacity(0.07) : AppColors.glassBackground,
          border: Border.all(color: selected ? AppColors.accent : AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.green.withOpacity(0.12)),
                child: const Icon(Icons.router, color: AppColors.green, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(device.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
              Text('${device.ip} · v${device.firmwareVersion}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ])),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.accent, size: 22)
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.accent.withOpacity(0.35))),
                child: Text(l10n.pairingSelectHint, style: const TextStyle(fontSize: 11, color: AppColors.accent)),
              ),
          ],
        ),
      ),
    );
  }
}

class _CosmoStepRow extends StatelessWidget {
  final String num, text;
  const _CosmoStepRow(this.num, this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24, height: 24,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.purple.withOpacity(0.12), border: Border.all(color: AppColors.purple.withOpacity(0.4))),
            child: Center(child: Text(num, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.purple))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.text, height: 1.5))),
        ],
      ),
    );
  }
}
