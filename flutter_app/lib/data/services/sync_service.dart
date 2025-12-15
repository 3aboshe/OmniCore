import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/local/database.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    syncDao: SyncDao(AppDatabase.instance),
    apiService: ApiService.create(),
  );
});

enum SyncStatus { idle, syncing, success, error }

class SyncService {
  final SyncDao _syncDao;
  final ApiService _apiService;

  SyncStatus _status = SyncStatus.idle;
  SyncStatus get status => _status;

  SyncService({
    required SyncDao syncDao,
    required ApiService apiService,
  }) : _syncDao = syncDao,
       _apiService = apiService;

  Future<void> queueOperation(String organizationId, String entityType, String entityId, String operation, Map<String, dynamic> data) async {
    final syncOp = SyncOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: organizationId,
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      data: jsonEncode(data),
      status: 'PENDING',
      attempts: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _syncDao.addSyncOperation(syncOp);
  }

  Future<SyncResult> syncPendingOperations(String organizationId) async {
    if (_status == SyncStatus.syncing) {
      return SyncResult(
        success: false,
        message: 'Sync already in progress',
      );
    }

    _status = SyncStatus.syncing;

    try {
      final pendingOps = await _syncDao.getPendingOperations(organizationId);

      if (pendingOps.isEmpty) {
        _status = SyncStatus.success;
        return SyncResult(
          success: true,
          message: 'No pending operations',
          syncedCount: 0,
        );
      }

      int successCount = 0;
      int failedCount = 0;

      for (final op in pendingOps) {
        try {
          final success = await _processOperation(op);

          if (success) {
            await _syncDao.updateOperationStatus(op.id, 'COMPLETED');
            successCount++;
          } else {
            await _syncDao.updateOperationStatus(
              op.id,
              'FAILED',
              error: 'Server rejected operation',
            );
            failedCount++;
          }
        } catch (e) {
          final newAttempts = op.attempts + 1;
          final status = newAttempts >= 3 ? 'FAILED' : 'PENDING';

          await _syncDao.updateOperationStatus(
            op.id,
            status,
            error: e.toString(),
          );

          if (newAttempts < 3) {
            // Will retry later
          } else {
            failedCount++;
          }
        }
      }

      _status = SyncStatus.success;

      return SyncResult(
        success: true,
        message: 'Sync completed',
        syncedCount: successCount,
        failedCount: failedCount,
      );
    } catch (e) {
      _status = SyncStatus.error;
      return SyncResult(
        success: false,
        message: 'Sync failed: ${e.toString()}',
      );
    }
  }

  Future<bool> _processOperation(SyncOperation op) async {
    final data = jsonDecode(op.data);

    switch (op.operation) {
      case 'CREATE':
        // Map to API endpoint based on entity type
        switch (op.entityType) {
          case 'Product':
            await _apiService.createProduct(data);
            return true;
          default:
            throw Exception('Unsupported entity type: ${op.entityType}');
        }

      case 'UPDATE':
        // Implement update logic
        return true;

      case 'DELETE':
        // Implement delete logic
        return true;

      default:
        throw Exception('Unsupported operation: ${op.operation}');
    }
  }

  Future<List<SyncOperation>> getPendingOperations(String organizationId) async {
    return await _syncDao.getPendingOperations(organizationId);
  }

  Future<void> clearSyncData(String organizationId) async {
    await _syncDao.clearSyncOperations(organizationId);
  }
}

class SyncResult {
  final bool success;
  final String message;
  final int syncedCount;
  final int failedCount;

  SyncResult({
    required this.success,
    required this.message,
    this.syncedCount = 0,
    this.failedCount = 0,
  });
}
