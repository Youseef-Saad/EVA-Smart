// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule.dart';

class ScheduleAdapter extends TypeAdapter<Schedule> {
  @override
  final int typeId = 4;

  @override
  Schedule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Schedule(
      id: fields[0] as String,
      name: fields[1] as String,
      icon: fields[2] as String? ?? '⏰',
      scheduleType: fields[3] as int? ?? 0,
      action: fields[4] as int? ?? 1,
      targetId: fields[5] as String?,
      targetName: fields[6] as String?,
      timeMinutes: fields[7] as int?,
      repeat: fields[8] as int? ?? 1,
      weekdays: (fields[9] as List?)?.cast<int>() ?? [],
      nextRun: fields[10] as DateTime?,
      isEnabled: fields[11] as bool? ?? true,
      createdAt: fields[12] as DateTime? ?? DateTime.now(),
      countdownMinutes: fields[13] as int?,
      sunTrigger: fields[14] as int? ?? 0,
      sunOffsetMinutes: fields[15] as int?,
      oneTimeDate: fields[16] as DateTime?,
      lastRun: fields[17] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Schedule obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.icon)
      ..writeByte(3)
      ..write(obj.scheduleType)
      ..writeByte(4)
      ..write(obj.action)
      ..writeByte(5)
      ..write(obj.targetId)
      ..writeByte(6)
      ..write(obj.targetName)
      ..writeByte(7)
      ..write(obj.timeMinutes)
      ..writeByte(8)
      ..write(obj.repeat)
      ..writeByte(9)
      ..write(obj.weekdays)
      ..writeByte(10)
      ..write(obj.nextRun)
      ..writeByte(11)
      ..write(obj.isEnabled)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.countdownMinutes)
      ..writeByte(14)
      ..write(obj.sunTrigger)
      ..writeByte(15)
      ..write(obj.sunOffsetMinutes)
      ..writeByte(16)
      ..write(obj.oneTimeDate)
      ..writeByte(17)
      ..write(obj.lastRun);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
