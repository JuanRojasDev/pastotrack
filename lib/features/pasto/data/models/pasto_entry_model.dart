import 'dart:convert';
import 'dart:typed_data';

import 'package:hive/hive.dart';

import '../../domain/entities/pasto_entry.dart';

@HiveType(typeId: 0)
class PastoEntryModel extends HiveObject {
  PastoEntryModel({
    required this.id,
    required this.lotNumber,
    required this.entryTime,
    required this.exitTime,
    required this.createdAt,
    this.photoBytes,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String lotNumber;

  @HiveField(2)
  final DateTime entryTime;

  @HiveField(3)
  final DateTime exitTime;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final Uint8List? photoBytes;

  factory PastoEntryModel.fromEntity(PastoEntry entry) => PastoEntryModel(
    id: entry.id,
    lotNumber: entry.lotNumber,
    entryTime: entry.entryTime,
    exitTime: entry.exitTime,
    createdAt: entry.createdAt,
    photoBytes: entry.photoBytes,
  );

  PastoEntry toEntity() => PastoEntry(
    id: id,
    lotNumber: lotNumber,
    entryTime: entryTime,
    exitTime: exitTime,
    createdAt: createdAt,
    photoBytes: photoBytes,
  );

  factory PastoEntryModel.fromJson(Map<String, dynamic> json) {
    final photoBase64 =
        (json['photoBase64'] ?? json['photo_base64']) as String?;
    final idValue = json['id'] ?? json['uuid'];
    return PastoEntryModel(
      id: idValue.toString(),
      lotNumber: json['lotNumber'].toString(),
      entryTime: _parseDate(json['entryTime']),
      exitTime: _parseDate(json['exitTime']),
      createdAt: _parseDate(json['createdAt']),
      photoBytes: photoBase64 == null ? null : base64Decode(photoBase64),
    );
  }

  Map<String, dynamic> toJson({bool includePhoto = true}) {
    final payload = <String, dynamic>{
      'id': id,
      'lotNumber': lotNumber,
      'entryTime': entryTime.toIso8601String(),
      'exitTime': exitTime.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
    if (includePhoto && photoBytes != null) {
      final base64 = base64Encode(photoBytes!);
      payload['photoBase64'] = base64;
    }
    return payload;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) {
      return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    }
    if (value is DateTime) return value;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    if (value is double) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return DateTime.parse(value as String);
  }
}

class PastoEntryModelAdapter extends TypeAdapter<PastoEntryModel> {
  @override
  final int typeId = 0;

  @override
  PastoEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PastoEntryModel(
      id: fields[0] as String,
      lotNumber: fields[1] as String,
      entryTime: fields[2] as DateTime,
      exitTime: fields[3] as DateTime,
      createdAt: fields[4] as DateTime,
      photoBytes: fields[5] as Uint8List?,
    );
  }

  @override
  void write(BinaryWriter writer, PastoEntryModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.lotNumber)
      ..writeByte(2)
      ..write(obj.entryTime)
      ..writeByte(3)
      ..write(obj.exitTime)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.photoBytes);
  }
}
