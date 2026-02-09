import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class PastoEntry extends Equatable {
  const PastoEntry({
    required this.id,
    required this.lotNumber,
    required this.entryTime,
    required this.exitTime,
    required this.createdAt,
    this.photoBytes,
  });

  final String id;
  final String lotNumber;
  final DateTime entryTime;
  final DateTime exitTime;
  final DateTime createdAt;
  final Uint8List? photoBytes;

  @override
  List<Object?> get props => [
    id,
    lotNumber,
    entryTime,
    exitTime,
    createdAt,
    photoBytes,
  ];
}
