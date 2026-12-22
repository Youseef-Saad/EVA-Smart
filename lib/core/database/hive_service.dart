import 'package:hive_flutter/hive_flutter.dart';
import '../../models/device.dart';
import '../../models/command_log.dart';
import '../../models/room.dart';
import '../../models/scene.dart';
import '../../models/schedule.dart';

class HiveService {
  static const _devicesBox = 'devices';
  static const _logsBox = 'command_logs';
  static const _roomsBox = 'rooms';
  static const _scenesBox = 'scenes';
  static const _schedulesBox = 'schedules';
  static const _prefsBox = 'preferences';

  static Future<void> openBoxes() async {
    Hive.registerAdapter(DeviceAdapter());
    Hive.registerAdapter(CommandLogAdapter());
    Hive.registerAdapter(RoomAdapter());
    Hive.registerAdapter(SceneAdapter());
    Hive.registerAdapter(ScheduleAdapter());
    await Hive.openBox<Device>(_devicesBox);
    await Hive.openBox<CommandLog>(_logsBox);
    await Hive.openBox<Room>(_roomsBox);
    await Hive.openBox<Scene>(_scenesBox);
    await Hive.openBox<Schedule>(_schedulesBox);
    await Hive.openBox(_prefsBox);
  }

  static Box<Device> get devicesBox => Hive.box<Device>(_devicesBox);
  static Box<CommandLog> get logsBox => Hive.box<CommandLog>(_logsBox);
  static Box<Room> get roomsBox => Hive.box<Room>(_roomsBox);
  static Box<Scene> get scenesBox => Hive.box<Scene>(_scenesBox);
  static Box<Schedule> get schedulesBox => Hive.box<Schedule>(_schedulesBox);
  static Box get prefsBox => Hive.box(_prefsBox);

  // ─── Devices ─────────────────────────────────────────────────────
  static Future<void> addDevice(Device device) async {
    await devicesBox.put(device.id, device);
  }

  static Future<void> deleteDevice(String id) async {
    await devicesBox.delete(id);
  }

  static Future<void> updateDevice(Device device) async {
    await devicesBox.put(device.id, device);
  }

  static List<Device> getDevices() => devicesBox.values.toList();

  // ─── Logs ────────────────────────────────────────────────────────
  static Future<void> addLog(CommandLog log) async {
    await logsBox.put(log.id, log);
  }

  static List<CommandLog> getLogs() {
    final logs = logsBox.values.toList();
    logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return logs;
  }

  // ─── Rooms ───────────────────────────────────────────────────────
  static Future<void> addRoom(Room room) async {
    await roomsBox.put(room.id, room);
  }

  static Future<void> updateRoom(Room room) async {
    await roomsBox.put(room.id, room);
  }

  static Future<void> deleteRoom(String id) async {
    await roomsBox.delete(id);
  }

  static List<Room> getRooms() => roomsBox.values.toList();

  // ─── Scenes ──────────────────────────────────────────────────────
  static Future<void> addScene(Scene scene) async {
    await scenesBox.put(scene.id, scene);
  }

  static Future<void> updateScene(Scene scene) async {
    await scenesBox.put(scene.id, scene);
  }

  static Future<void> deleteScene(String id) async {
    await scenesBox.delete(id);
  }

  static List<Scene> getScenes() => scenesBox.values.toList();

  // ─── Schedules ───────────────────────────────────────────────────
  static Future<void> addSchedule(Schedule schedule) async {
    await schedulesBox.put(schedule.id, schedule);
  }

  static Future<void> updateSchedule(Schedule schedule) async {
    await schedulesBox.put(schedule.id, schedule);
  }

  static Future<void> deleteSchedule(String id) async {
    await schedulesBox.delete(id);
  }

  static List<Schedule> getSchedules() => schedulesBox.values.toList();
}
