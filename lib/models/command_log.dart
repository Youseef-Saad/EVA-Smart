import 'package:hive/hive.dart';

part 'command_log.g.dart';

@HiveType(typeId: 1)
class CommandLog extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String deviceId;

  @HiveField(2)
  late String deviceName;

  @HiveField(3)
  late String action; // 'ON', 'OFF', 'VOICE'

  @HiveField(4)
  late String? voiceText;

  @HiveField(5)
  late DateTime timestamp;

  CommandLog({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.action,
    this.voiceText,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
