import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/device.dart';
import '../models/command_log.dart';
import '../models/room.dart';
import '../models/scene.dart';
import '../models/schedule.dart';
import '../core/database/hive_service.dart';
import '../core/network/eva_api.dart';
import '../core/notifications/notification_service.dart';
import '../core/services/scheduler_service.dart';

const _uuid = Uuid();

// ─── Device State ────────────────────────────────────────────────
class DeviceState {
  final List<Device> devices;
  final Map<String, DeviceError> errors;
  final Set<String> loading;
  final bool autoRefresh;

  const DeviceState({
    this.devices = const [],
    this.errors = const {},
    this.loading = const {},
    this.autoRefresh = true,
  });

  DeviceState copyWith({
    List<Device>? devices,
    Map<String, DeviceError>? errors,
    Set<String>? loading,
    bool? autoRefresh,
  }) => DeviceState(
    devices: devices ?? this.devices,
    errors: errors ?? this.errors,
    loading: loading ?? this.loading,
    autoRefresh: autoRefresh ?? this.autoRefresh,
  );
}

// ─── Devices Notifier ────────────────────────────────────────────
class DevicesNotifier extends StateNotifier<DeviceState> {
  final Ref _ref;
  Timer? _refreshTimer;

  DevicesNotifier(this._ref) : super(DeviceState(devices: HiveService.getDevices())) {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (state.autoRefresh) refreshStatus();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void reloadFromHive() {
    state = state.copyWith(devices: HiveService.getDevices());
  }

  // Replace one device in the current state list by id.
  List<Device> _replace(Device updated) => [
        for (final d in state.devices) if (d.id == updated.id) updated else d,
      ];

  Future<void> addDevice(Device device) async {
    await HiveService.addDevice(device);
    state = state.copyWith(devices: [...state.devices, device]);

    // Auto-link device to matching Room by name so floor plan & room cards
    // immediately show this device without manual assignment.
    if (device.room.isNotEmpty) {
      final rooms = HiveService.getRooms();
      final match = rooms.where(
        (r) => r.name.trim().toLowerCase() == device.room.trim().toLowerCase(),
      );
      for (final room in match) {
        if (!room.deviceIds.contains(device.id)) {
          room.deviceIds.add(device.id);
          await HiveService.updateRoom(room);
        }
      }
    }
  }

  Future<void> removeDevice(String id) async {
    await HiveService.deleteDevice(id);
    final errors = Map<String, DeviceError>.from(state.errors)..remove(id);
    state = state.copyWith(
      devices: state.devices.where((d) => d.id != id).toList(),
      errors: errors,
    );
  }

  Future<void> toggleDevice(Device device) async {
    final loading = Set<String>.from(state.loading)..add(device.id);
    state = state.copyWith(loading: loading);

    final newOn = !device.isOn;
    final result = await EvaApi.setPower(device.ip, newOn, deviceKey: device.deviceKey);
    final loadingDone = Set<String>.from(state.loading)..remove(device.id);

    if (result.success) {
      final now = DateTime.now();
      final updated = device.copyWith(isOn: newOn, lastSeen: now, lastStateChange: now);
      await HiveService.updateDevice(updated);
      await HiveService.addLog(CommandLog(
        id: _uuid.v4(),
        deviceId: device.id,
        deviceName: device.name,
        action: newOn ? 'ON' : 'OFF',
      ));
      _ref.read(logsProvider.notifier).refresh();
      final errors = Map<String, DeviceError>.from(state.errors)..remove(device.id);
      state = state.copyWith(devices: _replace(updated), errors: errors, loading: loadingDone);
    } else if (result.error == DeviceError.offline ||
               result.error == DeviceError.timeout) {
      // Command may have been received but response was lost (e.g. LC-Tech serial
      // transmission briefly interrupts WiFi). Verify actual state after short delay.
      await Future.delayed(const Duration(milliseconds: 800));
      final verify = await EvaApi.getStatus(device.ip, deviceKey: device.deviceKey);
      if (verify.success) {
        final actualOn = verify.data!;
        final now = DateTime.now();
        final updated = device.copyWith(
          isOn: actualOn,
          lastSeen: now,
          lastStateChange: actualOn != device.isOn ? now : device.lastStateChange,
        );
        await HiveService.updateDevice(updated);
        if (actualOn != device.isOn) {
          await HiveService.addLog(CommandLog(
            id: _uuid.v4(),
            deviceId: device.id,
            deviceName: device.name,
            action: actualOn ? 'ON' : 'OFF',
          ));
          _ref.read(logsProvider.notifier).refresh();
        }
        final errors = Map<String, DeviceError>.from(state.errors)..remove(device.id);
        state = state.copyWith(devices: _replace(updated), errors: errors, loading: loadingDone);
      } else {
        // Genuinely unreachable
        final errors = Map<String, DeviceError>.from(state.errors)
          ..[device.id] = result.error!;
        state = state.copyWith(errors: errors, loading: loadingDone);
      }
    } else {
      final errors = Map<String, DeviceError>.from(state.errors)
        ..[device.id] = result.error!;
      state = state.copyWith(errors: errors, loading: loadingDone);
    }
  }

  /// Set a device to a specific state (on/off). Used by scheduler.
  Future<void> setDevice(Device device, bool on) async {
    if (device.isOn == on) return;
    final loading = Set<String>.from(state.loading)..add(device.id);
    state = state.copyWith(loading: loading);
    final result = await EvaApi.setPower(device.ip, on, deviceKey: device.deviceKey);
    final loadingDone = Set<String>.from(state.loading)..remove(device.id);
    if (result.success) {
      final now = DateTime.now();
      final updated = device.copyWith(isOn: on, lastSeen: now, lastStateChange: now);
      await HiveService.updateDevice(updated);
      await HiveService.addLog(CommandLog(
        id: _uuid.v4(),
        deviceId: device.id,
        deviceName: device.name,
        action: on ? 'ON' : 'OFF',
      ));
      _ref.read(logsProvider.notifier).refresh();
      final errors = Map<String, DeviceError>.from(state.errors)..remove(device.id);
      state = state.copyWith(devices: _replace(updated), errors: errors, loading: loadingDone);
    } else {
      final errors = Map<String, DeviceError>.from(state.errors)
        ..[device.id] = result.error!;
      state = state.copyWith(errors: errors, loading: loadingDone);
    }
  }

  Future<void> renameDevice(Device device, String newName) async {
    if (newName.isEmpty) return;
    final updated = device.copyWith(name: newName);
    await HiveService.updateDevice(updated);
    state = state.copyWith(devices: _replace(updated));
  }

  Future<void> updateDeviceRoom(Device device, String roomName) async {
    final updated = device.copyWith(room: roomName);
    await HiveService.updateDevice(updated);
    state = state.copyWith(devices: _replace(updated));
  }

  Future<void> turnOffDevices(List<String> deviceIds) async {
    for (final id in deviceIds) {
      final idx = state.devices.indexWhere((d) => d.id == id);
      if (idx != -1 && state.devices[idx].isOn) {
        await toggleDevice(state.devices[idx]);
      }
    }
  }

  Future<void> refreshStatus() async {
    final snapshots = List<Device>.from(state.devices);
    final replacements = <String, Device>{};

    // Group devices by IP — one getAllStates call per physical device
    final byIp = <String, List<Device>>{};
    for (final d in snapshots) {
      if (d.ip.isNotEmpty) byIp.putIfAbsent(d.ip, () => []).add(d);
    }

    for (final entry in byIp.entries) {
      final ip = entry.key;
      final devices = entry.value;
      final result = await EvaApi.getAllStates(ip);

      if (result.success) {
        final states = result.data!;
        final now = DateTime.now();
        for (final device in devices) {
          final ch = EvaApi.channelFromKey(device.deviceKey);
          final newIsOn = states[ch];
          if (newIsOn == null) continue;
          final updated = device.copyWith(
            lastSeen: now,
            isOn: newIsOn,
            lastStateChange: newIsOn != device.isOn ? now : device.lastStateChange,
          );
          await HiveService.updateDevice(updated);
          replacements[device.id] = updated;
        }
      } else {
        // Mark devices on this IP as potentially offline
        for (final device in devices) {
          final lastSeen = device.lastSeen;
          if (lastSeen != null &&
              DateTime.now().difference(lastSeen).inMinutes < 10) {
            NotificationService.instance.showDeviceOffline(device.name);
          }
        }
      }
    }

    if (replacements.isNotEmpty) {
      state = state.copyWith(
        devices: [
          for (final d in state.devices)
            if (replacements.containsKey(d.id)) replacements[d.id]! else d,
        ],
      );
    }
  }

  Future<void> toggleFavorite(String deviceId) async {
    final idx = state.devices.indexWhere((d) => d.id == deviceId);
    if (idx == -1) return;
    final device = state.devices[idx];
    final updated = device.copyWith(isFavorite: !device.isFavorite);
    await HiveService.updateDevice(updated);
    state = state.copyWith(devices: _replace(updated));
  }

  void toggleAutoRefresh(bool enabled) {
    state = state.copyWith(autoRefresh: enabled);
  }
}

final devicesProvider = StateNotifierProvider<DevicesNotifier, DeviceState>(
  (ref) => DevicesNotifier(ref),
);

// ─── Logs Notifier ───────────────────────────────────────────────
class LogsNotifier extends StateNotifier<List<CommandLog>> {
  LogsNotifier() : super(HiveService.getLogs());

  Future<void> addLog(CommandLog log) async {
    await HiveService.addLog(log);
    state = HiveService.getLogs();
  }

  void refresh() => state = HiveService.getLogs();
}

final logsProvider = StateNotifierProvider<LogsNotifier, List<CommandLog>>(
  (ref) => LogsNotifier(),
);

// ─── Rooms Notifier ──────────────────────────────────────────────
class RoomsNotifier extends StateNotifier<List<Room>> {
  RoomsNotifier() : super(HiveService.getRooms());

  Future<void> addRoom(Room room) async {
    await HiveService.addRoom(room);
    state = HiveService.getRooms();
  }

  Future<void> updateRoom(Room room) async {
    await HiveService.updateRoom(room);
    state = HiveService.getRooms();
  }

  Future<void> deleteRoom(String id) async {
    await HiveService.deleteRoom(id);
    state = HiveService.getRooms();
  }

  Future<void> addDeviceToRoom(String deviceId, String roomId) async {
    for (final room in state) {
      if (room.id != roomId && room.deviceIds.contains(deviceId)) {
        room.deviceIds.remove(deviceId);
        await HiveService.updateRoom(room);
      }
    }
    final target = state.firstWhere((r) => r.id == roomId);
    if (!target.deviceIds.contains(deviceId)) {
      target.deviceIds.add(deviceId);
      await HiveService.updateRoom(target);
    }
    state = HiveService.getRooms();
  }

  Future<void> removeDeviceFromRoom(String deviceId, String roomId) async {
    final room = state.firstWhere((r) => r.id == roomId);
    room.deviceIds.remove(deviceId);
    await HiveService.updateRoom(room);
    state = HiveService.getRooms();
  }

  Future<void> moveDevice(String deviceId, String toRoomId) async {
    for (final room in state) {
      if (room.deviceIds.contains(deviceId)) {
        room.deviceIds.remove(deviceId);
        await HiveService.updateRoom(room);
      }
    }
    final target = state.firstWhere((r) => r.id == toRoomId);
    target.deviceIds.add(deviceId);
    await HiveService.updateRoom(target);
    state = HiveService.getRooms();
  }

  void reload() => state = HiveService.getRooms();

  String? roomNameForDevice(String deviceId) {
    for (final room in state) {
      if (room.deviceIds.contains(deviceId)) return room.name;
    }
    return null;
  }

  Room? roomForDevice(String deviceId) {
    for (final room in state) {
      if (room.deviceIds.contains(deviceId)) return room;
    }
    return null;
  }
}

final roomsProvider = StateNotifierProvider<RoomsNotifier, List<Room>>(
  (ref) => RoomsNotifier(),
);

// ─── Scene Result ────────────────────────────────────────────────
class SceneResult {
  final int success;
  final int failed;
  final String sceneName;

  const SceneResult({
    required this.success,
    required this.failed,
    required this.sceneName,
  });

  bool get hasErrors => failed > 0;
  bool get anySuccess => success > 0;
  bool get nothingToDo => success == 0 && failed == 0;
}

// ─── Scenes State ────────────────────────────────────────────────
class ScenesState {
  final List<Scene> scenes;
  final String? executingSceneId;

  const ScenesState({
    this.scenes = const [],
    this.executingSceneId,
  });

  ScenesState copyWith({
    List<Scene>? scenes,
    String? executingSceneId,
    bool clearExecuting = false,
  }) => ScenesState(
    scenes: scenes ?? this.scenes,
    executingSceneId: clearExecuting ? null : (executingSceneId ?? this.executingSceneId),
  );
}

// ─── Scenes Notifier ─────────────────────────────────────────────
class ScenesNotifier extends StateNotifier<ScenesState> {
  final Ref _ref;
  ScenesNotifier(this._ref) : super(ScenesState(scenes: HiveService.getScenes())) {
    if (state.scenes.isEmpty) _seedBuiltIns();
  }

  Future<void> _seedBuiltIns() async {
    for (final scene in Scene.builtIns()) {
      await HiveService.addScene(scene);
    }
    state = state.copyWith(scenes: HiveService.getScenes());
  }

  void reload() => state = state.copyWith(scenes: HiveService.getScenes());

  Future<void> addScene(Scene scene) async {
    await HiveService.addScene(scene);
    state = state.copyWith(scenes: HiveService.getScenes());
  }

  Future<void> updateScene(Scene scene) async {
    await HiveService.updateScene(scene);
    state = state.copyWith(scenes: HiveService.getScenes());
  }

  Future<void> deleteScene(String id) async {
    await HiveService.deleteScene(id);
    state = state.copyWith(scenes: HiveService.getScenes());
  }

  Future<SceneResult> executeScene(
    Scene scene,
    List<Device> allDevices,
    List<Room> rooms,
  ) async {
    state = state.copyWith(executingSceneId: scene.id);
    try {
      final mode = scene.deviceActions['__mode__'];
      final actions = mode != null
          ? _builtInActions(mode, allDevices, rooms)
          : _customActions(scene, allDevices);

      int success = 0, failed = 0;
      for (final entry in actions) {
        final idx = allDevices.indexWhere((d) => d.id == entry.key);
        if (idx == -1) continue;
        final device = allDevices[idx];
        if (device.isOn == entry.value) {
          // Already in desired state — count as success, skip API call
          success++;
          continue;
        }
        final result = await EvaApi.setPower(device.ip, entry.value, deviceKey: device.deviceKey);
        if (result.success) {
          device.isOn = entry.value;
          await HiveService.updateDevice(device);
          await HiveService.addLog(CommandLog(
            id: _uuid.v4(),
            deviceId: device.id,
            deviceName: device.name,
            action: entry.value ? 'ON' : 'OFF',
            voiceText: 'SCENE:${scene.name}',
          ));
          _ref.read(logsProvider.notifier).refresh();
          success++;
        } else {
          failed++;
        }
      }
      return SceneResult(success: success, failed: failed, sceneName: scene.name);
    } finally {
      state = state.copyWith(clearExecuting: true);
    }
  }

  // ─── Built-in scene action resolvers ─────────────────────────
  List<MapEntry<String, bool>> _builtInActions(
    String mode,
    List<Device> devices,
    List<Room> rooms,
  ) {
    switch (mode) {
      case 'sleep':
      case 'leaving':
        return devices
            .where((d) => d.isOn)
            .map((d) => MapEntry(d.id, false))
            .toList();

      case 'morning':
        final morningRooms = rooms.where((r) {
          final n = r.name.toLowerCase();
          return n.contains('نوم') ||
              n.contains('مطبخ') ||
              n.contains('bedroom') ||
              n.contains('kitchen');
        });
        final targetIds = morningRooms.expand((r) => r.deviceIds).toSet();
        if (targetIds.isEmpty) {
          // No tagged rooms — turn on all OFF devices
          return devices
              .where((d) => !d.isOn)
              .map((d) => MapEntry(d.id, true))
              .toList();
        }
        return devices
            .where((d) => targetIds.contains(d.id) && !d.isOn)
            .map((d) => MapEntry(d.id, true))
            .toList();

      case 'cinema':
        final lightIds = devices
            .where((d) => d.icon == '💡' || d.icon.contains('💡'))
            .map((d) => d.id)
            .toSet();
        final livingRooms = rooms.where((r) {
          final n = r.name.toLowerCase();
          return n.contains('صالة') ||
              n.contains('جلوس') ||
              n.contains('living') ||
              n.contains('lounge');
        });
        final livingIds = livingRooms.expand((r) => r.deviceIds).toSet();
        final turnOffIds = {...lightIds, ...livingIds};
        return devices
            .where((d) => turnOffIds.contains(d.id) && d.isOn)
            .map((d) => MapEntry(d.id, false))
            .toList();

      default:
        return [];
    }
  }

  List<MapEntry<String, bool>> _customActions(
    Scene scene,
    List<Device> devices,
  ) {
    return scene.deviceActions.entries
        .where((e) => e.key != '__mode__' && e.value != 'ignore')
        .map((e) => MapEntry(e.key, e.value == 'on'))
        .toList();
  }
}

final scenesProvider = StateNotifierProvider<ScenesNotifier, ScenesState>(
  (ref) => ScenesNotifier(ref),
);

// ─── Schedules Notifier ──────────────────────────────────────────
class SchedulesNotifier extends StateNotifier<List<Schedule>> {
  final Ref _ref;
  Timer? _timer;

  SchedulesNotifier(this._ref) : super(HiveService.getSchedules()) {
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ─── CRUD ────────────────────────────────────────────────────

  void reload() => state = HiveService.getSchedules();

  Future<void> addSchedule(Schedule schedule) async {
    await HiveService.addSchedule(schedule);
    state = HiveService.getSchedules();
  }

  Future<void> updateSchedule(Schedule schedule) async {
    await HiveService.updateSchedule(schedule);
    state = HiveService.getSchedules();
  }

  Future<void> deleteSchedule(String id) async {
    await HiveService.deleteSchedule(id);
    state = HiveService.getSchedules();
  }

  Future<void> toggleEnabled(Schedule schedule) async {
    schedule.isEnabled = !schedule.isEnabled;
    if (schedule.isEnabled) {
      schedule.nextRun = SchedulerService.computeNextRun(schedule);
    }
    await HiveService.updateSchedule(schedule);
    state = HiveService.getSchedules();
  }

  // ─── Scheduler ───────────────────────────────────────────────

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _checkDue());
  }

  void checkNow() => _checkDue();

  void _checkDue() async {
    final now = DateTime.now();
    final schedules = HiveService.getSchedules();
    bool changed = false;

    for (final schedule in schedules) {
      if (!schedule.isEnabled) continue;
      final next = schedule.nextRun;
      if (next == null) continue;
      // Trigger if nextRun is at-or-before now (±30s tolerance)
      if (!next.isAfter(now.add(const Duration(seconds: 30)))) {
        await _execute(schedule);
        await _advance(schedule, now);
        changed = true;
      }
    }

    if (changed) state = HiveService.getSchedules();
  }

  Future<void> _execute(Schedule schedule) async {
    try {
      switch (schedule.scheduleType) {
        case 0: // device
          final devices = _ref.read(devicesProvider).devices;
          final idx = devices.indexWhere((d) => d.id == schedule.targetId);
          if (idx == -1) return;
          await _ref.read(devicesProvider.notifier).setDevice(devices[idx], schedule.action == 0);
        case 1: // scene
          final scenes = _ref.read(scenesProvider).scenes;
          final sIdx = scenes.indexWhere((s) => s.id == schedule.targetId);
          if (sIdx == -1) return;
          final allDevices = _ref.read(devicesProvider).devices;
          final rooms = _ref.read(roomsProvider);
          await _ref.read(scenesProvider.notifier).executeScene(scenes[sIdx], allDevices, rooms);
        case 2: // room
          final rooms = _ref.read(roomsProvider);
          final rIdx = rooms.indexWhere((r) => r.id == schedule.targetId);
          if (rIdx == -1) return;
          final on = schedule.action == 0;
          final devices = _ref.read(devicesProvider).devices;
          for (final deviceId in rooms[rIdx].deviceIds) {
            final dIdx = devices.indexWhere((d) => d.id == deviceId);
            if (dIdx == -1) continue;
            if (devices[dIdx].isOn != on) {
              await _ref.read(devicesProvider.notifier).setDevice(devices[dIdx], on);
            }
          }
      }
      schedule.lastRun = DateTime.now();
      await HiveService.updateSchedule(schedule);
      await NotificationService.instance.showScheduleTriggered(
        schedule.name,
        schedule.targetName,
        schedule.action == 0,
      );
    } catch (_) {
      // Silent — one failed schedule does not block others
    }
  }

  Future<void> _advance(Schedule schedule, DateTime now) async {
    final after = now.add(const Duration(minutes: 1));
    switch (schedule.repeat) {
      case 0: // once — disable after running
        schedule.isEnabled = false;
        schedule.nextRun = null;
      case 1: // daily
        schedule.nextRun = SchedulerService.nextDailyRun(schedule, after: after);
      case 2: // weekly
        schedule.nextRun = SchedulerService.nextWeeklyRun(schedule, after: after);
      case 3: // countdown — disable after running
        schedule.isEnabled = false;
        schedule.nextRun = null;
    }
    await HiveService.updateSchedule(schedule);
  }
}

final schedulesProvider = StateNotifierProvider<SchedulesNotifier, List<Schedule>>(
  (ref) => SchedulesNotifier(ref),
);

// ─── Locale ──────────────────────────────────────────────────────
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(_loadLocale());

  static Locale _loadLocale() {
    final code = HiveService.prefsBox.get('locale', defaultValue: 'ar') as String;
    return Locale(code);
  }

  Future<void> setLocale(String languageCode) async {
    await HiveService.prefsBox.put('locale', languageCode);
    state = Locale(languageCode);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(),
);

// kept for backward compat — screens that still reference it read the code
final languageProvider = StateProvider<String>((ref) => 'ar');

// ─── View Mode (Grid / List) ─────────────────────────────────────
class ViewModeNotifier extends StateNotifier<bool> {
  ViewModeNotifier() : super(_loadIsGrid());

  static bool _loadIsGrid() {
    return HiveService.prefsBox.get('view_mode', defaultValue: 'grid') as String == 'grid';
  }

  void toggle() {
    final newVal = !state;
    HiveService.prefsBox.put('view_mode', newVal ? 'grid' : 'list');
    state = newVal;
  }
}

final isGridViewProvider = StateNotifierProvider<ViewModeNotifier, bool>(
  (ref) => ViewModeNotifier(),
);

// ─── Theme Mode ──────────────────────────────────────────────────
class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(_load());

  static ThemeMode _load() {
    final val = HiveService.prefsBox.get('theme_mode', defaultValue: 'dark') as String;
    return val == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  void toggle() {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    HiveService.prefsBox.put('theme_mode', next == ThemeMode.dark ? 'dark' : 'light');
    state = next;
  }
}

final themeModeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>(
  (ref) => ThemeNotifier(),
);

// ─── User Name ───────────────────────────────────────────────────
class UserNameNotifier extends StateNotifier<String> {
  UserNameNotifier()
      : super(HiveService.prefsBox.get('user_name', defaultValue: '') as String);

  Future<void> setName(String name) async {
    await HiveService.prefsBox.put('user_name', name);
    state = name;
  }
}

final userNameProvider = StateNotifierProvider<UserNameNotifier, String>(
  (ref) => UserNameNotifier(),
);

// ─── Avatar Color Index ──────────────────────────────────────────
class AvatarColorNotifier extends StateNotifier<int> {
  AvatarColorNotifier()
      : super(HiveService.prefsBox.get('avatar_color_idx', defaultValue: 0) as int);

  Future<void> setIndex(int idx) async {
    await HiveService.prefsBox.put('avatar_color_idx', idx);
    state = idx;
  }
}

final avatarColorProvider = StateNotifierProvider<AvatarColorNotifier, int>(
  (ref) => AvatarColorNotifier(),
);

// ─── Notifications Enabled ───────────────────────────────────────
class NotificationsEnabledNotifier extends StateNotifier<bool> {
  NotificationsEnabledNotifier()
      : super(
            HiveService.prefsBox.get('notifications_enabled', defaultValue: true) as bool);

  Future<void> toggle() async {
    final next = !state;
    await HiveService.prefsBox.put('notifications_enabled', next);
    state = next;
  }
}

final notificationsEnabledProvider =
    StateNotifierProvider<NotificationsEnabledNotifier, bool>(
  (ref) => NotificationsEnabledNotifier(),
);
