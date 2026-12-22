import 'package:hive/hive.dart';

part 'device.g.dart';

@HiveType(typeId: 0)
class Device extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String ip;

  @HiveField(3)
  late String room;

  @HiveField(4)
  late String icon;

  @HiveField(5)
  late bool isOn;

  @HiveField(6)
  late DateTime addedAt;

  @HiveField(7)
  late String deviceKey;

  @HiveField(8)
  DateTime? lastSeen;

  @HiveField(9)
  DateTime? lastStateChange;

  @HiveField(10)
  late bool isFavorite;

  Device({
    required this.id,
    required this.name,
    required this.ip,
    required this.room,
    required this.deviceKey,
    this.icon = '🔌',
    this.isOn = false,
    DateTime? addedAt,
    this.lastSeen,
    this.lastStateChange,
    this.isFavorite = false,
  }) : addedAt = addedAt ?? DateTime.now();

  Device copyWith({
    String? id,
    String? name,
    String? ip,
    String? room,
    String? icon,
    bool? isOn,
    DateTime? addedAt,
    String? deviceKey,
    DateTime? lastSeen,
    DateTime? lastStateChange,
    bool? isFavorite,
  }) =>
      Device(
        id: id ?? this.id,
        name: name ?? this.name,
        ip: ip ?? this.ip,
        room: room ?? this.room,
        icon: icon ?? this.icon,
        isOn: isOn ?? this.isOn,
        addedAt: addedAt ?? this.addedAt,
        deviceKey: deviceKey ?? this.deviceKey,
        lastSeen: lastSeen ?? this.lastSeen,
        lastStateChange: lastStateChange ?? this.lastStateChange,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}
