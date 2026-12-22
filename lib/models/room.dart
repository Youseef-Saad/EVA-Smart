import 'package:hive/hive.dart';

part 'room.g.dart';

const kRoomColors = [
  0xFF00D4FF, 0xFF7C3AED, 0xFF10B981, 0xFFEF4444,
  0xFFF59E0B, 0xFF3B82F6, 0xFFEC4899, 0xFF14B8A6,
  0xFFF97316, 0xFF8B5CF6,
];

const kRoomIcons = [
  '🏠', '🛋️', '🍳', '🛏️', '🚿', '🏢', '🌿', '🚗',
  '🏋️', '📚', '🎮', '🌙', '☕', '🖥️', '🎵', '🏊',
];

@HiveType(typeId: 2)
class Room extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String icon;

  @HiveField(3)
  late List<String> deviceIds;

  @HiveField(4)
  late int colorValue;

  Room({
    required this.id,
    required this.name,
    this.icon = '🏠',
    List<String>? deviceIds,
    this.colorValue = 0xFF00D4FF,
  }) : deviceIds = deviceIds ?? [];
}
