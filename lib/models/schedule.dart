import 'package:hive/hive.dart';

part 'schedule.g.dart';

const kScheduleIcons = [
  '⏰', '⏱️', '🌅', '🌇', '💡', '🔌', '🏠', '🌙',
  '☀️', '⚡', '❄️', '🔒', '🔓', '📅', '🎯', '🔔',
];

// scheduleType: 0=device, 1=scene, 2=room
// action:       0=turnOn, 1=turnOff
// repeat:       0=once, 1=daily, 2=weekly, 3=countdown
// sunTrigger:   0=none, 1=sunrise, 2=sunset

@HiveType(typeId: 4)
class Schedule extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String icon;

  @HiveField(3)
  late int scheduleType;

  @HiveField(4)
  late int action;

  @HiveField(5)
  String? targetId;

  @HiveField(6)
  String? targetName;

  /// Minutes from midnight (e.g. 23*60+30 = 11:30 PM). Null when sun trigger.
  @HiveField(7)
  int? timeMinutes;

  @HiveField(8)
  late int repeat;

  /// ISO weekdays 1=Mon … 7=Sun
  @HiveField(9)
  late List<int> weekdays;

  @HiveField(10)
  DateTime? nextRun;

  @HiveField(11)
  late bool isEnabled;

  @HiveField(12)
  late DateTime createdAt;

  @HiveField(13)
  int? countdownMinutes;

  @HiveField(14)
  late int sunTrigger;

  @HiveField(15)
  int? sunOffsetMinutes;

  @HiveField(16)
  DateTime? oneTimeDate;

  @HiveField(17)
  DateTime? lastRun;

  Schedule({
    required this.id,
    required this.name,
    this.icon = '⏰',
    this.scheduleType = 0,
    this.action = 1,
    this.targetId,
    this.targetName,
    this.timeMinutes,
    this.repeat = 1,
    List<int>? weekdays,
    this.nextRun,
    this.isEnabled = true,
    DateTime? createdAt,
    this.countdownMinutes,
    this.sunTrigger = 0,
    this.sunOffsetMinutes,
    this.oneTimeDate,
    this.lastRun,
  })  : weekdays = weekdays ?? [],
        createdAt = createdAt ?? DateTime.now();
}
