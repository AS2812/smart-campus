import 'package:hive/hive.dart';

const classDays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class CampusClass {
  const CampusClass({
    required this.ownerUid,
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });

  final String ownerUid;
  final String courseName;
  final int day;
  final int time;
  final String room;
}

class CampusClassAdapter extends TypeAdapter<CampusClass> {
  @override
  final int typeId = 0;

  @override
  CampusClass read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < count; i++) {
      final fieldId = reader.readByte();
      fields[fieldId] = reader.read();
    }

    return CampusClass(
      ownerUid: fields[0] as String,
      courseName: fields[1] as String,
      day: fields[2] as int,
      time: fields[3] as int,
      room: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CampusClass value) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(value.ownerUid)
      ..writeByte(1)
      ..write(value.courseName)
      ..writeByte(2)
      ..write(value.day)
      ..writeByte(3)
      ..write(value.time)
      ..writeByte(4)
      ..write(value.room);
  }
}
