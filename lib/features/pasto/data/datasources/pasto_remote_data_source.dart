import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/pasto_entry_model.dart';
import '../models/pasto_sync_models.dart';

abstract class PastoRemoteDataSource {
  Future<void> sendEntry(PastoEntryModel entry);

  Future<PastoEntryModel> createEntry(PastoEntryModel entry);
  Future<void> uploadEntryPhoto(String entryId, Uint8List photoBytes);
  Future<PastoEntryModel> updateEntry(String id, PastoEntryModel entry);
  Future<void> deleteEntry(String id);
  Future<List<PastoEntryModel>> fetchEntries({
    DateTime? updatedSince,
    int? limit,
    int? offset,
    bool includeDeleted = false,
  });

  Future<PastoSyncPushResponse> syncPush(PastoSyncPushRequest request);
  Future<PastoSyncPullResponse> syncPull({int? cursor, int? limit});
}

class PastoRemoteDataSourceImpl implements PastoRemoteDataSource {
  PastoRemoteDataSourceImpl({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  String get _deviceId => dotenv.env['PASTO_DEVICE_ID']?.trim() ?? '';

  Options _deviceOptions() {
    if (_deviceId.isEmpty) return Options();
    return Options(headers: {'X-Device-Id': _deviceId});
  }

  @override
  Future<void> sendEntry(PastoEntryModel entry) async {
    await createEntry(entry);
  }

  @override
  Future<PastoEntryModel> createEntry(PastoEntryModel entry) async {
    try {
      final response = await _api.dio.post(
        '/api/pasto/entries',
        data: entry.toJson(includePhoto: false),
        options: _deviceOptions(),
      );
      return PastoEntryModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  @override
  Future<void> uploadEntryPhoto(String entryId, Uint8List photoBytes) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          photoBytes,
          filename: 'pasto_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      });
      await _api.dio.post(
        '/api/pasto/entries/$entryId/photos',
        data: formData,
        options: _deviceOptions(),
      );
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  @override
  Future<PastoEntryModel> updateEntry(String id, PastoEntryModel entry) async {
    try {
      final response = await _api.dio.patch(
        '/api/pasto/entries/$id',
        data: entry.toJson(),
        options: _deviceOptions(),
      );
      return PastoEntryModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  @override
  Future<void> deleteEntry(String id) async {
    try {
      await _api.dio.delete(
        '/api/pasto/entries/$id',
        options: _deviceOptions(),
      );
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  @override
  Future<List<PastoEntryModel>> fetchEntries({
    DateTime? updatedSince,
    int? limit,
    int? offset,
    bool includeDeleted = false,
  }) async {
    try {
      final response = await _api.dio.get(
        '/api/pasto/entries',
        queryParameters: {
          if (updatedSince != null)
            'updated_since': updatedSince.toIso8601String(),
          if (limit != null) 'limit': limit,
          if (offset != null) 'offset': offset,
          'include_deleted': includeDeleted,
        },
        options: _deviceOptions(),
      );

      final list = List<Map<String, dynamic>>.from(response.data as List);
      return list.map(PastoEntryModel.fromJson).toList();
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  @override
  Future<PastoSyncPushResponse> syncPush(PastoSyncPushRequest request) async {
    try {
      final response = await _api.dio.post(
        '/api/sync/pasto/push',
        data: request.toJson(),
        options: _deviceOptions(),
      );
      return PastoSyncPushResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  @override
  Future<PastoSyncPullResponse> syncPull({int? cursor, int? limit}) async {
    try {
      final response = await _api.dio.get(
        '/api/sync/pasto/pull',
        queryParameters: {
          if (cursor != null) 'cursor': cursor,
          if (limit != null) 'limit': limit,
        },
        options: _deviceOptions(),
      );
      return PastoSyncPullResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }
}
