import 'pasto_entry_model.dart';

class PastoSyncPushRequest {
  PastoSyncPushRequest({
    required this.items,
    this.deletedIds = const [],
    this.deviceId,
    this.clientTime,
  });

  final List<PastoEntryModel> items;
  final List<String> deletedIds;
  final String? deviceId;
  final DateTime? clientTime;

  Map<String, dynamic> toJson() => {
    'device_id': deviceId,
    'client_time': clientTime?.toIso8601String(),
    'items': items.map((e) => e.toJson(includePhoto: false)).toList(),
    'deleted_ids': deletedIds,
  };
}

class PastoSyncPushResponse {
  PastoSyncPushResponse({
    required this.accepted,
    required this.rejected,
    required this.newCursor,
    required this.serverTime,
  });

  final List<String> accepted;
  final List<Map<String, dynamic>> rejected;
  final int newCursor;
  final DateTime serverTime;

  factory PastoSyncPushResponse.fromJson(Map<String, dynamic> json) {
    final cursorValue = json['new_cursor'];
    final serverTimeValue = json['server_time'];
    final acceptedRaw = (json['accepted'] ?? const []) as List<dynamic>;
    return PastoSyncPushResponse(
      accepted: acceptedRaw
          .map((item) {
            if (item is String || item is num) {
              return item.toString();
            }
            if (item is Map<String, dynamic>) {
              final value = item['uuid'] ?? item['id'];
              return value?.toString();
            }
            return null;
          })
          .whereType<String>()
          .toList(),
      rejected: List<Map<String, dynamic>>.from(json['rejected'] ?? const []),
      newCursor: cursorValue == null ? 0 : (cursorValue as num).toInt(),
      serverTime: serverTimeValue == null
          ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
          : DateTime.parse(serverTimeValue as String),
    );
  }
}

class PastoSyncPullResponse {
  PastoSyncPullResponse({
    required this.items,
    required this.deleted,
    required this.newCursor,
  });

  final List<PastoEntryModel> items;
  final List<String> deleted;
  final int newCursor;

  factory PastoSyncPullResponse.fromJson(Map<String, dynamic> json) {
    final itemsJson = List<Map<String, dynamic>>.from(
      json['items'] ?? const [],
    );
    final cursorValue = json['new_cursor'];
    return PastoSyncPullResponse(
      items: itemsJson.map(PastoEntryModel.fromJson).toList(),
      deleted: List<String>.from(json['deleted'] ?? const []),
      newCursor: cursorValue == null ? 0 : (cursorValue as num).toInt(),
    );
  }
}
