import 'package:hive/hive.dart';

part 'scene.g.dart';

const kSceneIcons = [
  '🌙', '☀️', '🎬', '🏃', '🎵', '🍽️', '📚', '🌡️',
  '🔒', '💡', '🏠', '⭐', '🌿', '🎮', '☕', '🛁',
];

@HiveType(typeId: 3)
class Scene extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String icon;

  @HiveField(3)
  late int colorValue;

  /// Keys: device ID → 'on'/'off', or '__mode__' → built-in mode name.
  @HiveField(4)
  late Map<String, String> deviceActions;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  late bool isBuiltIn;

  Scene({
    required this.id,
    required this.name,
    this.icon = '⭐',
    this.colorValue = 0xFF00D4FF,
    Map<String, String>? deviceActions,
    DateTime? createdAt,
    this.isBuiltIn = false,
  })  : deviceActions = deviceActions ?? {},
        createdAt = createdAt ?? DateTime.now();

  int get customActionCount =>
      deviceActions.entries.where((e) => e.key != '__mode__').length;

  static List<Scene> builtIns() => [
        Scene(
          id: '__sleep',
          name: 'وضع النوم',
          icon: '🌙',
          colorValue: 0xFF7C3AED,
          deviceActions: {'__mode__': 'sleep'},
          isBuiltIn: true,
        ),
        Scene(
          id: '__morning',
          name: 'صباح الخير',
          icon: '☀️',
          colorValue: 0xFFF59E0B,
          deviceActions: {'__mode__': 'morning'},
          isBuiltIn: true,
        ),
        Scene(
          id: '__cinema',
          name: 'وضع السينما',
          icon: '🎬',
          colorValue: 0xFF3B82F6,
          deviceActions: {'__mode__': 'cinema'},
          isBuiltIn: true,
        ),
        Scene(
          id: '__leaving',
          name: 'مغادرة المنزل',
          icon: '🏃',
          colorValue: 0xFFEF4444,
          deviceActions: {'__mode__': 'leaving'},
          isBuiltIn: true,
        ),
      ];
}
