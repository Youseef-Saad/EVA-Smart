import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:porcupine_flutter/porcupine_manager.dart';
import 'package:porcupine_flutter/porcupine_error.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/eva_api.dart';
import '../../models/device.dart';
import '../../models/schedule.dart';
import '../../core/voice/voice_matcher.dart';
import '../../core/voice/eva_personality.dart';
import '../../models/command_log.dart';
import '../../core/database/hive_service.dart';
import '../../shared/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/eva_orb.dart';

// ─── State machine ────────────────────────────────────────────────
enum EvaState { idle, listening, processing, speaking }

// ─── Message model ────────────────────────────────────────────────
class _Msg {
  final String speaker; // 'user' | 'eva'
  final String text;
  _Msg(this.speaker, this.text);
}

class VoiceScreen extends ConsumerStatefulWidget {
  const VoiceScreen({super.key});
  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen>
    with TickerProviderStateMixin {
  // ─── Config ──────────────────────────────────────────────────
  static const _accessKey =
      'oe3KbO18LNXwe2+25DWMl6I7QdPNoYAnzYpUcJHpMPPjKta/80le2A==';
  static const _wakeWordPath = 'assets/wake_words/hi_eva_android.ppn';

  // ─── Services ────────────────────────────────────────────────
  PorcupineManager? _porcupineManager;
  final _tts = FlutterTts();
  final _player = AudioPlayer();
  static const _sttChannel = MethodChannel('eva.smart/stt');
  static const _sttEvents  = EventChannel('eva.smart/stt_events');
  StreamSubscription<dynamic>? _sttEventSub;

  // ─── State ───────────────────────────────────────────────────
  EvaState _evaState = EvaState.idle;
  bool _sttListening = false;
  final List<_Msg> _messages = [];
  final _scrollCtrl = ScrollController();
  late AnimationController _pulseCtrl;
  late AnimationController _ringCtrl;

  // ─── STT helpers ─────────────────────────────────────────────
  // Counts auto-retries after STT errors (max 1).
  int _sttRetries = 0;

  // ─── Scheduled timers ─────────────────────────────────────────
  // Key = device.id; one pending timer per device.
  final Map<String, Timer> _scheduledTimers = {};

  // ─── Locale helper ───────────────────────────────────────────
  String get _locale => ref.read(localeProvider).languageCode;

  // ─── Init ────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
    _initSttChannel();
    _initTts();
    _initWakeWord();
  }

  // ─── STT channel init ────────────────────────────────────────

  void _initSttChannel() {
    _sttEventSub = _sttEvents.receiveBroadcastStream().listen(
      (dynamic raw) {
        if (!mounted) return;
        final map  = Map<String, dynamic>.from(raw as Map);
        final type = map['type'] as String;

        if (type == 'ready') {
          debugPrint('[STT] Ready — mic open');

        } else if (type == 'result') {
          final text = (map['text'] as String?) ?? '';
          debugPrint('[STT] Result: "$text"');
          _sttListening = false;
          _processCommand(text);

        } else if (type == 'error') {
          final code = map['code'] as int;
          debugPrint('[STT] Error code=$code');
          // ERROR_CLIENT (5) fires when we call stopListening() manually — ignore.
          if (code == 5) return;
          if (_evaState != EvaState.listening) return;
          _sttListening = false;
          if (_sttRetries < 1) {
            _sttRetries++;
            debugPrint('[STT] Retry #$_sttRetries');
            _startListening();
          } else {
            _sttRetries = 0;
            debugPrint('[STT] Max retries — resuming wake word');
            _resumeWakeWord();
          }
        }
      },
      onError: (dynamic e) => debugPrint('[STT] Channel error: $e'),
    );
  }

  // ─── STT listening ───────────────────────────────────────────

  Future<void> _startListening() async {
    if (_sttListening) return;
    // Pass 'ar-EG' when the app is in Arabic so the STT engine receives
    // Arabic speech instead of falling back to the device system locale.
    // For English, pass no locale and let the device default apply.
    final sttLocale = _locale == 'ar' ? 'ar-EG' : null;
    debugPrint('[STT] Listen locale=${sttLocale ?? 'device-default'}');
    setState(() => _evaState = EvaState.listening);
    _sttListening = true;
    try {
      final args = sttLocale != null
          ? <String, dynamic>{'locale': sttLocale}
          : null;
      await _sttChannel.invokeMethod<void>('startListening', args);
    } catch (e) {
      debugPrint('[STT] Channel invoke error: $e');
      _sttListening = false;
      await _resumeWakeWord();
    }
  }

  Future<void> _stopStt() async {
    if (!_sttListening) return;
    _sttListening = false;
    try {
      await _sttChannel.invokeMethod<void>('stopListening');
    } catch (e) {
      debugPrint('[STT] stopListening error: $e');
    }
  }

  // ─── Command processing ──────────────────────────────────────

  Future<void> _processCommand(String text) async {
    await _stopStt();

    if (text.trim().isEmpty) {
      debugPrint('[STT] Empty — not heard');
      final msg = EvaPersonality.notHeard(_locale);
      _addEvaMsg(msg);
      setState(() => _evaState = EvaState.speaking);
      await _tts.setLanguage(_locale == 'ar' ? 'ar-SA' : 'en-US');
      await _tts.speak(msg);
      await _resumeWakeWord();
      return;
    }

    _addUserMsg(text);
    setState(() => _evaState = EvaState.processing);
    debugPrint('[STT] Processing: "$text"');

    final locale = _locale;
    final devices = ref.read(devicesProvider).devices;
    final rooms = ref.read(roomsProvider);
    final scenes = ref.read(scenesProvider).scenes;

    final intent = VoiceMatcher.parse(text, devices, rooms, scenes);
    debugPrint('[EVA] intent=${intent.runtimeType}');

    String response;

    switch (intent) {
      case NotHeardIntent():
        response = EvaPersonality.notHeard(locale);

      case UnrecognizedIntent():
        response = EvaPersonality.notUnderstood(locale);

      case StatusQueryIntent():
        final on = devices.where((d) => d.isOn).map((d) => d.name).toList();
        response = EvaPersonality.statusResponse(locale, on);

      case SceneActivateIntent(:final scene):
        final result = await ref
            .read(scenesProvider.notifier)
            .executeScene(scene, devices, rooms);
        ref.read(devicesProvider.notifier).reloadFromHive();
        await HiveService.addLog(CommandLog(
          id: const Uuid().v4(),
          deviceId: scene.id,
          deviceName: scene.name,
          action: 'VOICE',
          voiceText: text,
        ));
        ref.read(logsProvider.notifier).refresh();
        response = result.nothingToDo
            ? EvaPersonality.notUnderstood(locale)
            : result.hasErrors
                ? EvaPersonality.partialSuccess(
                    locale, result.success, result.success + result.failed)
                : EvaPersonality.sceneDone(locale, scene.name);

      case DeviceControlIntent(:final targets, :final turnOn):
        int success = 0;
        for (final device in targets) {
          final r = await EvaApi.setPower(device.ip, turnOn, deviceKey: device.deviceKey);
          if (r.success) {
            success++;
            device.isOn = turnOn;
            device.lastSeen = DateTime.now();
            device.lastStateChange = DateTime.now();
            await HiveService.updateDevice(device);
            await HiveService.addLog(CommandLog(
              id: const Uuid().v4(),
              deviceId: device.id,
              deviceName: device.name,
              action: turnOn ? 'ON' : 'OFF',
              voiceText: text,
            ));
          }
        }
        ref.read(devicesProvider.notifier).reloadFromHive();
        ref.read(logsProvider.notifier).refresh();
        if (success == 0) {
          response = EvaPersonality.commandFailed(locale);
        } else if (targets.length == 1) {
          response =
              EvaPersonality.deviceDone(locale, targets.first.name, turnOn);
        } else if (success < targets.length) {
          response =
              EvaPersonality.partialSuccess(locale, success, targets.length);
        } else {
          response = EvaPersonality.allDone(locale, turnOn);
        }

      case RoomControlIntent(
          room: final targetRoom,
          devices: final roomDevices,
          turnOn: final doTurnOn,
        ):
        int success = 0;
        for (final device in roomDevices) {
          final r = await EvaApi.setPower(device.ip, doTurnOn, deviceKey: device.deviceKey);
          if (r.success) {
            success++;
            device.isOn = doTurnOn;
            device.lastSeen = DateTime.now();
            device.lastStateChange = DateTime.now();
            await HiveService.updateDevice(device);
            await HiveService.addLog(CommandLog(
              id: const Uuid().v4(),
              deviceId: device.id,
              deviceName: device.name,
              action: doTurnOn ? 'ON' : 'OFF',
              voiceText: text,
            ));
          }
        }
        ref.read(devicesProvider.notifier).reloadFromHive();
        ref.read(logsProvider.notifier).refresh();
        response = success == 0
            ? EvaPersonality.commandFailed(locale)
            : EvaPersonality.roomDone(locale, targetRoom.name, doTurnOn);

      case ScheduleIntent(:final targets, :final turnOn, :final delay):
        for (final device in targets) {
          // Cancel any existing in-memory timer for this device.
          _scheduledTimers[device.id]?.cancel();
          _scheduledTimers.remove(device.id);

          if (delay.inSeconds < 60) {
            // Sub-minute delay: use in-memory timer (scheduler fires every minute).
            _scheduledTimers[device.id] = Timer(
              delay,
              () => _executeScheduledCommand([device], turnOn),
            );
          } else {
            // Persistent schedule — survives voice screen being closed.
            final fireAt = DateTime.now().add(delay);
            await ref.read(schedulesProvider.notifier).addSchedule(
              Schedule(
                id: const Uuid().v4(),
                name: turnOn ? 'تشغيل ${device.name}' : 'إطفاء ${device.name}',
                icon: '⏰',
                scheduleType: 0,
                action: turnOn ? 0 : 1,
                targetId: device.id,
                targetName: device.name,
                repeat: 0,
                nextRun: fireAt,
                isEnabled: true,
              ),
            );
          }
        }
        response = _scheduleConfirmation(locale, targets, turnOn, delay);

      case CancelScheduleIntent(:final targets):
        final targetIds = targets.map((d) => d.id).toSet();
        for (final device in targets) {
          _scheduledTimers[device.id]?.cancel();
          _scheduledTimers.remove(device.id);
        }
        // Also cancel any persistent schedules created by voice for these devices.
        final allSchedules = ref.read(schedulesProvider);
        for (final s in allSchedules) {
          if (s.targetId != null && targetIds.contains(s.targetId)) {
            await ref.read(schedulesProvider.notifier).deleteSchedule(s.id);
          }
        }
        response = locale == 'ar' ? 'تم إلغاء الجدولة' : 'Schedule cancelled';
    }

    _addEvaMsg(response);
    setState(() => _evaState = EvaState.speaking);
    await _tts.setLanguage(locale == 'ar' ? 'ar-SA' : 'en-US');
    await _tts.speak(response);
    await _resumeWakeWord();
  }

  Future<void> _initTts() async {
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.05);
    final locale = _locale;
    await _tts.setLanguage(locale == 'ar' ? 'ar-SA' : 'en-US');
  }

  // ─── Scheduled command execution ─────────────────────────────

  /// Called when a scheduled timer fires — executes the deferred command.
  Future<void> _executeScheduledCommand(
      List<Device> targets, bool turnOn) async {
    for (final device in targets) {
      _scheduledTimers.remove(device.id);
      final r = await EvaApi.setPower(device.ip, turnOn, deviceKey: device.deviceKey);
      if (r.success) {
        device.isOn = turnOn;
        device.lastSeen = DateTime.now();
        device.lastStateChange = DateTime.now();
        await HiveService.updateDevice(device);
        await HiveService.addLog(CommandLog(
          id: const Uuid().v4(),
          deviceId: device.id,
          deviceName: device.name,
          action: turnOn ? 'ON' : 'OFF',
          voiceText: 'scheduled',
        ));
      }
    }
    if (!mounted) return;
    ref.read(devicesProvider.notifier).reloadFromHive();
    ref.read(logsProvider.notifier).refresh();
  }

  // ─── Schedule confirmation helpers ───────────────────────────

  String _formatDelay(Duration d, String locale) {
    // Sub-minute durations → show seconds
    if (d.inMinutes == 0) {
      final secs = d.inSeconds;
      return locale == 'ar' ? '$secs ثانية' : '$secs seconds';
    }
    final mins = d.inMinutes;
    if (locale == 'ar') {
      if (mins == 30) return 'نص ساعة';
      if (mins == 60) return 'ساعة';
      if (mins == 120) return 'ساعتين';
      if (mins % 60 == 0) return '${mins ~/ 60} ساعات';
      return '$mins دقيقة';
    }
    if (mins == 30) return '30 minutes';
    if (mins == 60) return '1 hour';
    if (mins == 120) return '2 hours';
    if (mins % 60 == 0) return '${mins ~/ 60} hours';
    return '$mins minutes';
  }

  String _scheduleConfirmation(
    String locale,
    List<Device> targets,
    bool turnOn,
    Duration delay,
  ) {
    final timeStr = _formatDelay(delay, locale);
    final deviceStr = targets.length == 1
        ? targets.first.name
        : (locale == 'ar' ? 'الأجهزة' : 'the devices');
    if (locale == 'ar') {
      final verb = turnOn ? 'هاشغل' : 'هاطفي';
      return 'تمام، $verb $deviceStr بعد $timeStr';
    }
    final verb = turnOn ? 'turn on' : 'turn off';
    return "Sure, I'll $verb $deviceStr in $timeStr";
  }

  Future<void> _initWakeWord() async {
    try {
      _porcupineManager = await PorcupineManager.fromKeywordPaths(
        _accessKey,
        [_wakeWordPath],
        _onWakeWordDetected,
        sensitivities: [0.9],
      );
      await _porcupineManager!.start();
    } on PorcupineException catch (e) {
      _addEvaMsg('Wake word error: ${e.message}');
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _ringCtrl.dispose();
    _scrollCtrl.dispose();
    for (final t in _scheduledTimers.values) t.cancel();
    _scheduledTimers.clear();
    _sttEventSub?.cancel();
    _sttChannel.invokeMethod<void>('stopListening').catchError((_) {});
    _tts.stop();
    _player.dispose();
    _porcupineManager?.stop();
    _porcupineManager?.delete();
    super.dispose();
  }

  // ─── Conversation helpers ────────────────────────────────────
  void _addUserMsg(String text) {
    setState(() => _messages.add(_Msg('user', text)));
    _scrollToBottom();
  }

  void _addEvaMsg(String text) {
    setState(() => _messages.add(_Msg('eva', text)));
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ─── Wake word + resume ──────────────────────────────────────
  void _onWakeWordDetected(int _) async {
    if (_evaState != EvaState.idle) return;
    // Per Picovoice STT demo: stop() releases AudioRecord so SpeechRecognizer
    // can acquire the mic. Use stop() (not delete()) — manager stays alive
    // and can be resumed with start() in _resumeWakeWord().
    try {
      await _porcupineManager?.stop();
    } on PorcupineException catch (e) {
      debugPrint('[STT] Porcupine stop error: ${e.message}');
    }
    _sttRetries = 0;
    setState(() => _evaState = EvaState.listening);
    await _player.play(AssetSource('sounds/wake.wav'));
    await _player.onPlayerComplete.first;
    _addEvaMsg(EvaPersonality.greeting(_locale));
    if (mounted && _evaState == EvaState.listening) await _startListening();
  }

  /// Resumes wake-word listening after STT finishes.
  Future<void> _resumeWakeWord() async {
    await _stopStt();
    if (mounted) setState(() => _evaState = EvaState.idle);
    try {
      // Per Picovoice STT demo playback(): resume the stopped manager with
      // start() — no delete/reinitialize needed.
      await _porcupineManager?.start();
      debugPrint('[STT] Porcupine restarted');
    } on PorcupineException catch (e) {
      debugPrint('[STT] Porcupine resume error: ${e.message}');
      // Fall back to full reinit only if start() itself fails.
      try {
        _porcupineManager = await PorcupineManager.fromKeywordPaths(
          _accessKey,
          [_wakeWordPath],
          _onWakeWordDetected,
          sensitivities: [0.9],
        );
        await _porcupineManager!.start();
        debugPrint('[STT] Porcupine reinitialized');
      } on PorcupineException catch (e2) {
        debugPrint('[STT] Porcupine reinit error: ${e2.message}');
      }
    }
  }

  // ─── Manual toggle ───────────────────────────────────────────
  Future<void> _toggleListen() async {
    if (_evaState == EvaState.processing || _evaState == EvaState.speaking) return;

    if (_evaState == EvaState.listening) {
      await _stopStt();
      await _resumeWakeWord();
    } else {
      try {
        await _porcupineManager?.stop();
      } on PorcupineException catch (e) {
        debugPrint('[STT] Porcupine stop error: ${e.message}');
      }
      _sttRetries = 0;
      setState(() => _evaState = EvaState.listening);
      await _player.play(AssetSource('sounds/wake.wav'));
      await _player.onPlayerComplete.first;
      _addEvaMsg(EvaPersonality.greeting(_locale));
      if (mounted) await _startListening();
    }
  }


  // ─── Build ───────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userName = ref.watch(userNameProvider);
    final isListening = _evaState == EvaState.listening;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF06080C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _StarfieldBackground(),
          // Radial gradient overlay: deep blue center → near-black edges
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [Color(0x72142850), Color(0xFF06080E)],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: _messages.isEmpty
                      ? _buildOrbStage(userName, isListening)
                      : _buildConversation(l10n),
                ),
                _buildBottomControls(isListening),
                SizedBox(height: bottomPad + 8),
              ],
            ),
          ),

        ],
      ),
    );
  }

  // ─── Top bar ─────────────────────────────────────────────────
  Widget _buildTopBar() {
    final stateLabel = switch (_evaState) {
      EvaState.idle => 'IDLE',
      EvaState.listening => 'LISTENING',
      EvaState.processing => 'PROCESSING',
      EvaState.speaking => 'SPEAKING',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          _CircleIconButton(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(Icons.close, size: 16, color: Colors.white70),
          ),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                        parent: anim, curve: Curves.easeOutCubic)),
                    child: child,
                  ),
                ),
                child: Text(
                  'EVA · $stateLabel',
                  key: ValueKey(_evaState),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.5,
                    color: Colors.white,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
          ),
          _CircleIconButton(
            onTap: () {},
            child:
                const Icon(Icons.auto_awesome, size: 16, color: AppColors.accent),
          ),
        ],
      ),
    );
  }

  // ─── Idle orb stage ──────────────────────────────────────────
  Widget _buildOrbStage(String userName, bool isListening) {
    final isAr = _locale == 'ar';
    final suggestions = isAr
        ? ['اشغل كل الأضواء', 'تصبح على خير']
        : ['Turn on all lights', 'Good night mode'];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 328,
          height: 328,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _ringCtrl,
                builder: (_, __) => Stack(
                  alignment: Alignment.center,
                  children: List.generate(
                    5,
                    (i) => _buildRing(i, isListening),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _toggleListen,
                child: const EvaOrb(size: 150, animate: true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _WaveformDots(isListening: isListening),
        const SizedBox(height: 24),
        _buildGreeting(userName, isAr),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: suggestions.map(_buildSuggestionChip).toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildRing(int i, bool isListening) {
    final double size = 160.0 + i * 42.0;
    double scale, opacity;
    if (isListening) {
      final phase = (_ringCtrl.value + i * 0.1125) % 1.0;
      final eased = Curves.easeOut.transform(phase);
      scale = 0.5 + eased * 0.6;
      opacity = 0.7 * (1.0 - eased);
    } else {
      scale = 1.0;
      final shimmer = sin(_ringCtrl.value * 2 * pi) * 0.028 * (1.0 - i / 5.0);
      opacity = (0.20 - i * 0.032 + shimmer).clamp(0.0, 1.0);
    }
    return Transform.scale(
      scale: scale,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.accent.withOpacity(opacity),
            width: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(String userName, bool isAr) {
    final displayName =
        userName.isEmpty ? (isAr ? 'أنت' : 'you') : userName;
    if (isAr) {
      return Text(
        'كيف يمكنني مساعدتك، $displayName؟',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w300,
          color: Colors.white,
        ),
      );
    }
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w300,
          color: Colors.white,
        ),
        children: [
          const TextSpan(text: 'How can I help, '),
          TextSpan(
            text: displayName,
            style: const TextStyle(color: AppColors.accent),
          ),
          const TextSpan(text: '?'),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label) {
    return GestureDetector(
      onTap: () => _processCommand(label),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withOpacity(0.06),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Text(
          label,
          style:
              TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.72)),
        ),
      ),
    );
  }

  // ─── Conversation view ───────────────────────────────────────
  Widget _buildConversation(AppLocalizations l10n) {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      itemCount: _messages.length,
      itemBuilder: (_, i) => _BubbleTile(
        msg: _messages[i],
        isLatest: i == _messages.length - 1,
        l10n: l10n,
      ),
    );
  }

  // ─── Bottom controls ─────────────────────────────────────────
  Widget _buildBottomControls(bool isListening) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 12, 32, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _CircleIconButton(
            size: 46,
            onTap: () {},
            child: const Icon(
              Icons.graphic_eq_rounded,
              size: 20,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 24),
          GestureDetector(
            onTap: _toggleListen,
            child: AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) => Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF7CC9FF), Color(0xFF2F86D9)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(
                        isListening
                            ? 0.40 + _pulseCtrl.value * 0.20
                            : 0.32,
                      ),
                      blurRadius: isListening ? 44 : 26,
                      spreadRadius: isListening ? 3 : 0,
                    ),
                  ],
                ),
                child: Icon(
                  isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          _CircleIconButton(
            size: 46,
            onTap: () {},
            child: const Icon(
              Icons.auto_awesome,
              size: 20,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Starfield background ─────────────────────────────────────────
class _StarfieldBackground extends StatelessWidget {
  const _StarfieldBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarfieldPainter(),
      size: Size.infinite,
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(42);
    final paint = Paint()..isAntiAlias = true;
    for (int i = 0; i < 58; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final opacity = 0.10 + rng.nextDouble() * 0.42;
      final radius = 0.5 + rng.nextDouble() * 0.9;
      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
    final rng2 = Random(99);
    for (int i = 0; i < 7; i++) {
      final x = rng2.nextDouble() * size.width;
      final y = rng2.nextDouble() * size.height;
      paint.color =
          Colors.white.withOpacity(0.60 + rng2.nextDouble() * 0.25);
      canvas.drawCircle(Offset(x, y), 1.2 + rng2.nextDouble() * 0.6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Waveform dots ────────────────────────────────────────────────
class _WaveformDots extends StatefulWidget {
  final bool isListening;
  const _WaveformDots({required this.isListening});

  @override
  State<_WaveformDots> createState() => _WaveformDotsState();
}

class _WaveformDotsState extends State<_WaveformDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(34, (i) {
          double height;
          double opacity;
          if (widget.isListening) {
            final phase = _ctrl.value * 2 * pi + i * 0.4;
            height = 2.0 + 8.0 * ((sin(phase) + 1) / 2);
            opacity = (i >= 5 && i <= 29) ? 0.9 : 0.35;
          } else {
            final idlePhase = _ctrl.value * 2 * pi + i * 0.6;
            height = 2.0 + 1.5 * ((sin(idlePhase) + 1) / 2);
            opacity = 0.18 + 0.08 * ((sin(i * 0.55) + 1) / 2);
          }
          return Container(
            width: 2,
            height: height.clamp(2.0, 10.0),
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1),
              color: AppColors.accent.withOpacity(opacity),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Reusable circle icon button ─────────────────────────────────
class _CircleIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  final double size;
  const _CircleIconButton({
    required this.onTap,
    required this.child,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.06),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        child: child,
      ),
    );
  }
}

// ─── Conversation bubble ──────────────────────────────────────────
class _BubbleTile extends StatelessWidget {
  final _Msg msg;
  final bool isLatest;
  final AppLocalizations l10n;
  const _BubbleTile(
      {required this.msg, required this.isLatest, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final isEva = msg.speaker == 'eva';
    final label = isEva ? l10n.voiceEvaLabel : l10n.voiceYouLabel;
    final labelColor = isEva ? AppColors.accent : AppColors.textSecondary;
    final textColor = isEva ? Colors.white : AppColors.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isEva
              ? AppColors.accent.withOpacity(0.05)
              : Colors.white.withOpacity(0.04),
          border: Border.all(
            color: isEva
                ? AppColors.accent.withOpacity(0.20)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: labelColor,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              msg.text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isEva ? FontWeight.w600 : FontWeight.normal,
                color: textColor,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
