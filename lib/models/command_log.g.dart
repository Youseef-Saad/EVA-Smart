// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'command_log.dart';

class CommandLogAdapter extends TypeAdapter<CommandLog> {
  @override
  final int typeId = 1;

  @override
  CommandLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommandLog(
      id: fields[0] as String,
      deviceId: fields[1] as String,
      deviceName: fields[2] as String,
      action: fields[3] as String,
      voiceText: fields[4] as String?,
      timestamp: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CommandLog obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.deviceId)
      ..writeByte(2)
      ..write(obj.deviceName)
      ..writeByte(3)
      ..write(obj.action)
      ..writeByte(4)
      ..write(obj.voiceText)
      ..writeByte(5)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommandLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
