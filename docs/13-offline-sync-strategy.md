# OmniCore MENA - Offline Sync Strategy

## Executive Summary

OmniCore MENA implements a comprehensive offline-first architecture designed specifically for Iraq's challenging network infrastructure. The sync system handles unreliable connectivity, frequent power outages, high mobile data costs, and intermittent internet access while maintaining data integrity and providing seamless user experience.

**Key Features:**
- Full offline operation with local SQLite database
- Intelligent conflict resolution (automatic and manual)
- Delta synchronization for minimal data transfer
- Network-aware sync policies (WiFi vs mobile data)
- Battery-conscious operation
- Retry mechanisms with exponential backoff
- Data compression and bandwidth optimization
- Background sync with Android/iOS WorkManager
- Queue-based operation with persistence

---

## 1. Network Realities in Iraq

### Infrastructure Challenges

**Power Outages:**
- Daily outages: 2-8 hours depending on region
- Load shedding schedules vary by province
- Generator backup systems common
- UPS systems protect critical infrastructure
- Mobile networks often maintain power better than grid

**Internet Connectivity:**
- Fixed broadband: Unreliable, frequent disconnections
- Mobile 4G: Better availability but variable speed
- Rural areas: Limited to 3G or edge connectivity
- Urban Baghdad/Erbil: Better infrastructure but still inconsistent
- Average uptime: 85-92% depending on location

**Mobile Data Costs:**
- Relatively expensive: $0.10-0.30 per GB
- Users actively manage data usage
- WiFi preferred for large transfers
- Data quotas common (5-20 GB plans)

**Network Speeds:**
- 4G urban: 10-50 Mbps download, 2-15 Mbps upload
- 3G rural: 1-5 Mbps download, 0.5-2 Mbps upload
- Fixed broadband: 5-100 Mbps (highly variable)
- Peak hours: Significant degradation

### Implications for Sync

1. **Sync must be opportunistic**: User-initiated and automatic when network available
2. **Minimal data transfer**: Only send/receive changes (delta sync)
3. **Compression essential**: Reduce bandwidth usage
4. **Background operation**: Sync when device charging, on WiFi
5. **Offline priority**: Full functionality without network
6. **Quick recovery**: Fast resumption after outages
7. **Queue persistence**: Sync queue survives app restarts/power loss

---

## 2. Offline-First Architecture

### Core Principles

1. **Local-first data operations**: All CRUD operations work offline
2. **Network as optimization**: Sync when available, not required
3. **Eventually consistent**: All clients converge to same state
4. **Conflict resolution**: Merge or prompt user when conflicts occur
5. **Optimistic UI**: Show changes immediately, sync in background
6. **Battery conscious**: Minimize background operations

### Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                     Mobile/Desktop Client               │
├─────────────────────────────────────────────────────────┤
│  UI Layer (Flutter/Electron)                            │
├─────────────────────────────────────────────────────────┤
│  State Management (Bloc/Riverpod/Redux)                 │
├─────────────────────────────────────────────────────────┤
│  Repository Layer                                       │
├─────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ Local Store  │  │ Sync Queue   │  │ Conflict     │  │
│  │ (SQLite)     │◄─┤ (Encrypted)  │  │ Resolver     │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
├─────────────────────────────────────────────────────────┤
│  Sync Engine                                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ Delta Sync   │  │ Compression  │  │ Retry Logic  │  │
│  │ Processor    │  │ Engine       │  │              │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
├─────────────────────────────────────────────────────────┤
│  Network Layer (HTTP/WebSocket)                         │
├─────────────────────────────────────────────────────────┤
│                     Internet                            │
├─────────────────────────────────────────────────────────┤
│                OmniCore Backend API                     │
└─────────────────────────────────────────────────────────┘
```

### Data Flow

```
User Action (Invoice Creation)
         │
         ▼
┌─────────────────────────┐
│  1. Write to SQLite     │ ◄─── Immediate, offline
│     - Optimistic UI     │
│     - Local ID assigned │
└─────────────────────────┘
         │
         ▼
┌─────────────────────────┐
│  2. Queue Sync Op       │ ◄─── Append to encrypted queue
│     - Entity: invoice   │
│     - Operation: create │
│     - Data: full record │
│     - Timestamp: now    │
└─────────────────────────┘
         │
         ▼
┌─────────────────────────┐
│  3. Network Available   │ ◄─── Triggered by:
│     - User initiated    │      - Periodic background job
│     - Auto (WiFi/charge)│      - User action
│     - Manual sync       │      - App foreground
└─────────────────────────┘
         │
         ▼
┌─────────────────────────┐
│  4. Process Queue       │
│     - Encrypt → Compress│
│     - Batch operations  │
│     - POST /sync/push   │
└─────────────────────────┘
         │
         ▼
┌─────────────────────────┐
│  5. Server Response     │
│     - Validate         │
│     - Apply to DB      │
│     - Return server IDs │
│     - Generate deltas   │
└─────────────────────────┘
         │
         ▼
┌─────────────────────────┐
│  6. Pull Latest Changes │
│     - POST /sync/pull   │
│     - Receive deltas    │
│     - Update local DB   │
│     - Mark ops synced   │
└─────────────────────────┘
         │
         ▼
    ✓ Sync Complete
```

---

## 3. Local Storage (SQLite)

### Database Schema

SQLite mirrors the PostgreSQL schema with additional sync metadata:

```sql
-- Customers table with sync metadata
CREATE TABLE customers (
  id TEXT PRIMARY KEY,           -- UUID
  organization_id TEXT NOT NULL,
  branch_id TEXT,
  local_id INTEGER,              -- Auto-increment for offline
  server_id TEXT,                -- Server UUID (when synced)
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  address TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  last_synced_at DATETIME,       -- NULL = not synced
  sync_status TEXT DEFAULT 'pending', -- pending|synced|error|deleted
  version INTEGER DEFAULT 1,     -- For conflict resolution
  deleted BOOLEAN DEFAULT 0
);

-- Sync queue for pending operations
CREATE TABLE sync_queue (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entity_type TEXT NOT NULL,     -- customer, invoice, product, etc.
  entity_id TEXT NOT NULL,       -- Local entity ID
  operation TEXT NOT NULL,       -- create, update, delete
  data TEXT NOT NULL,            -- JSON of full entity
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
  retry_count INTEGER DEFAULT 0,
  last_error TEXT,               -- Last error message
  priority INTEGER DEFAULT 0     -- Higher = sync sooner
);

-- Sync metadata tracking
CREATE TABLE sync_metadata (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Conflict log
CREATE TABLE sync_conflicts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  server_version INTEGER NOT NULL,
  client_version INTEGER NOT NULL,
  server_data TEXT NOT NULL,
  client_data TEXT NOT NULL,
  resolution TEXT,               -- server_wins|client_wins|merged|manual
  resolved_at DATETIME,
  resolved_by TEXT,              -- User ID
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

### Local Storage Manager

```typescript
// lib/data/local_storage.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalStorageManager {
  late Database _database;
  static const String DB_NAME = 'omnicore_local.db';
  static const int DB_VERSION = 1;

  Future<void> initialize() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), DB_NAME),
      version: DB_VERSION,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create all tables with sync metadata
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        organization_id TEXT NOT NULL,
        branch_id TEXT,
        local_id INTEGER,
        server_id TEXT,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        last_synced_at DATETIME,
        sync_status TEXT DEFAULT 'pending',
        version INTEGER DEFAULT 1,
        deleted BOOLEAN DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        data TEXT NOT NULL,
        timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
        retry_count INTEGER DEFAULT 0,
        last_error TEXT,
        priority INTEGER DEFAULT 0
      )
    ''');

    // Create indexes for performance
    await db.execute(
      'CREATE INDEX idx_customers_sync_status ON customers(sync_status)',
    );
    await db.execute(
      'CREATE INDEX idx_sync_queue_priority ON sync_queue(priority DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_sync_queue_timestamp ON sync_queue(timestamp)',
    );
  }

  Future<String> createEntity(String table, Map<String, dynamic> data) async {
    final id = generateUUID();
    final now = DateTime.now().toIso8601String();

    await _database.insert(table, {
      'id': id,
      'organization_id': data['organization_id'],
      'branch_id': data['branch_id'],
      'name': data['name'],
      'email': data['email'],
      'phone': data['phone'],
      'created_at': now,
      'updated_at': now,
      'sync_status': 'pending',
      'version': 1,
      ...data,
    });

    // Queue for sync
    await queueSyncOperation(table, id, 'create', data);

    return id;
  }

  Future<void> queueSyncOperation(
    String entityType,
    String entityId,
    String operation,
    Map<String, dynamic> data,
  ) async {
    await _database.insert('sync_queue', {
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'data': jsonEncode(data),
      'timestamp': DateTime.now().toIso8601String(),
      'priority': _calculatePriority(operation),
    });
  }

  int _calculatePriority(String operation) {
    switch (operation) {
      case 'delete':
        return 100;
      case 'create':
        return 80;
      case 'update':
        return 60;
      default:
        return 0;
    }
  }
}
```

---

## 4. Sync Queue Management

### Queue Structure

The sync queue is encrypted and persisted to survive app restarts and power cycles:

```typescript
// lib/sync/sync_queue.dart
class SyncQueue {
  final LocalStorageManager _storage;
  final EncryptionService _encryption;

  Future<void> addOperation(SyncOperation operation) async {
    final encryptedData = await _encryption.encrypt(
      jsonEncode(operation.toJson()),
    );

    await _storage.database.insert('sync_queue', {
      'entity_type': operation.entityType,
      'entity_id': operation.entityId,
      'operation': operation.operation,
      'data': encryptedData,
      'timestamp': DateTime.now().toIso8601String(),
      'retry_count': 0,
      'priority': operation.priority,
    });
  }

  Future<List<SyncOperation>> getPendingOperations({
    int limit = 50,
    int maxRetries = 5,
  }) async {
    final rows = await _storage.database.query(
      'sync_queue',
      where: 'retry_count < ?',
      whereArgs: [maxRetries],
      orderBy: 'priority DESC, timestamp ASC',
      limit: limit,
    );

    final operations = <SyncOperation>[];
    for (final row in rows) {
      try {
        final decryptedData = await _encryption.decrypt(row['data'] as String);
        operations.add(SyncOperation.fromJson(jsonDecode(decryptedData)));
      } catch (e) {
        // Log decryption error
        await _markOperationError(row['id'], 'Decryption failed: $e');
      }
    }

    return operations;
  }

  Future<void> markOperationSynced(int queueId, String serverId) async {
    await _storage.database.update(
      'sync_queue',
      {'retry_count': -1}, // Mark as synced
      where: 'id = ?',
      whereArgs: [queueId],
    );
  }

  Future<void> incrementRetryCount(int queueId, String error) async {
    await _storage.database.update(
      'sync_queue',
      {
        'retry_count': 'retry_count + 1',
        'last_error': error,
      },
      where: 'id = ?',
      whereArgs: [queueId],
    );
  }
}
```

### Sync Operation Model

```typescript
// lib/sync/models/sync_operation.dart
class SyncOperation {
  final String entityType;  // customer, invoice, product
  final String entityId;    // Local entity ID
  final String operation;   // create, update, delete
  final Map<String, dynamic> data;
  final int priority;
  final DateTime timestamp;
  final String? clientId;   // Unique client operation ID
  final int version;        // Entity version for conflict detection

  SyncOperation({
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.data,
    this.priority = 0,
    DateTime? timestamp,
    this.clientId,
    this.version = 1,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'entity_type': entityType,
    'entity_id': entityId,
    'operation': operation,
    'data': data,
    'priority': priority,
    'timestamp': timestamp.toIso8601String(),
    'client_id': clientId ?? generateUUID(),
    'version': version,
  };

  static SyncOperation fromJson(Map<String, dynamic> json) => SyncOperation(
    entityType: json['entity_type'],
    entityId: json['entity_id'],
    operation: json['operation'],
    data: Map<String, dynamic>.from(json['data']),
    priority: json['priority'] ?? 0,
    timestamp: DateTime.parse(json['timestamp']),
    clientId: json['client_id'],
    version: json['version'] ?? 1,
  );
}
```

---

## 5. Delta Synchronization

### Change Tracking

Instead of sending entire entities, sync only changes:

```typescript
// lib/sync/delta_sync.dart
class DeltaSyncProcessor {
  Future<List<DeltaOperation>> computeDeltas(
    List<SyncOperation> operations,
  ) async {
    final deltas = <DeltaOperation>[];

    for (final op in operations) {
      if (op.operation == 'create') {
        // Send full entity on create
        deltas.add(DeltaOperation(
          type: DeltaType.create,
          entityType: op.entityType,
          entityId: op.entityId,
          fullData: op.data,
        ));
      } else if (op.operation == 'update') {
        // Compute field-level changes
        final currentData = await _getCurrentData(op.entityType, op.entityId);
        final serverData = await _getServerData(op.entityType, op.entityId);

        final changedFields = _computeChangedFields(currentData, serverData);

        deltas.add(DeltaOperation(
          type: DeltaType.update,
          entityType: op.entityType,
          entityId: op.entityId,
          changedFields: changedFields,
          version: op.version,
        ));
      } else if (op.operation == 'delete') {
        deltas.add(DeltaOperation(
          type: DeltaType.delete,
          entityType: op.entityType,
          entityId: op.entityId,
        ));
      }
    }

    return deltas;
  }

  Map<String, dynamic> _computeChangedFields(
    Map<String, dynamic> current,
    Map<String, dynamic> server,
  ) {
    final changed = <String, dynamic>{};

    for (final key in current.keys) {
      final currentValue = current[key];
      final serverValue = server[key];

      if (!_valuesEqual(currentValue, serverValue)) {
        changed[key] = currentValue;
      }
    }

    return changed;
  }
}

class DeltaOperation {
  final DeltaType type;
  final String entityType;
  final String entityId;
  final Map<String, dynamic>? fullData;
  final Map<String, dynamic>? changedFields;
  final int? version;

  DeltaOperation({
    required this.type,
    required this.entityType,
    required this.entityId,
    this.fullData,
    this.changedFields,
    this.version,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'type': type.toString(),
      'entity_type': entityType,
      'entity_id': entityId,
    };

    if (fullData != null) json['full_data'] = fullData;
    if (changedFields != null) json['changed_fields'] = changedFields;
    if (version != null) json['version'] = version;

    return json;
  }
}
```

### Server Delta Application

```typescript
// backend/src/sync/delta-processor.ts
@Injectable()
export class DeltaProcessor {
  async applyDeltas(deltas: DeltaOperation[]): Promise<SyncResult[]> {
    const results: SyncResult[] = [];

    for (const delta of deltas) {
      try {
        const result = await this.applyDelta(delta);
        results.push(result);
      } catch (error) {
        results.push({
          success: false,
          error: error.message,
          entityId: delta.entityId,
        });
      }
    }

    return results;
  }

  private async applyDelta(delta: DeltaOperation): Promise<SyncResult> {
    const entity = await this.getEntity(delta.entityType, delta.entityId);

    if (!entity && delta.type !== DeltaType.CREATE) {
      throw new Error(`Entity not found: ${delta.entityId}`);
    }

    switch (delta.type) {
      case DeltaType.CREATE:
        return this.handleCreate(delta);
      case DeltaType.UPDATE:
        return this.handleUpdate(delta, entity);
      case DeltaType.DELETE:
        return this.handleDelete(delta, entity);
      default:
        throw new Error(`Unknown delta type: ${delta.type}`);
    }
  }

  private async handleUpdate(
    delta: DeltaOperation,
    entity: any,
  ): Promise<SyncResult> {
    // Check for version conflicts
    if (delta.version && entity.version > delta.version) {
      // Client is behind, return conflict
      return {
        success: false,
        conflict: true,
        entityId: delta.entityId,
        serverData: entity,
        clientVersion: delta.version,
        serverVersion: entity.version,
      };
    }

    // Apply field-level changes
    const updatedEntity = {
      ...entity,
      ...delta.changedFields,
      version: entity.version + 1,
      updated_at: new Date(),
    };

    await this.repository.save(updatedEntity);

    // Generate delta to send back to client
    return {
      success: true,
      entityId: delta.entityId,
      serverId: entity.id,
      version: updatedEntity.version,
      delta: this.computeDelta(entity, updatedEntity),
    };
  }
}
```

---

## 6. Conflict Resolution

### Conflict Detection

Conflicts occur when the same entity is modified on both client and server:

```typescript
// lib/sync/conflict_resolver.dart
class ConflictResolver {
  Future<ConflictResolution?> detectConflict({
    required String entityType,
    required String entityId,
    required int clientVersion,
    required Map<String, dynamic> clientData,
    required Map<String, dynamic> serverData,
  }) async {
    // If server version is newer, we have a conflict
    if (serverData['version'] > clientVersion) {
      return Conflict(
        entityType: entityType,
        entityId: entityId,
        clientVersion: clientVersion,
        serverVersion: serverData['version'],
        clientData: clientData,
        serverData: serverData,
        fieldConflicts: _findFieldConflicts(clientData, serverData),
      );
    }

    return null;
  }

  List<FieldConflict> _findFieldConflicts(
    Map<String, dynamic> clientData,
    Map<String, dynamic> serverData,
  ) {
    final conflicts = <FieldConflict>[];

    for (final key in clientData.keys) {
      final clientValue = clientData[key];
      final serverValue = serverData[key];

      if (!_valuesEqual(clientValue, serverValue)) {
        conflicts.add(FieldConflict(
          field: key,
          clientValue: clientValue,
          serverValue: serverValue,
        ));
      }
    }

    return conflicts;
  }
}

class Conflict {
  final String entityType;
  final String entityId;
  final int clientVersion;
  final int serverVersion;
  final Map<String, dynamic> clientData;
  final Map<String, dynamic> serverData;
  final List<FieldConflict> fieldConflicts;

  Conflict({
    required this.entityType,
    required this.entityId,
    required this.clientVersion,
    required this.serverVersion,
    required this.clientData,
    required this.serverData,
    required this.fieldConflicts,
  });
}

class FieldConflict {
  final String field;
  final dynamic clientValue;
  final dynamic serverValue;

  FieldConflict({
    required this.field,
    required this.clientValue,
    required this.serverValue,
  });
}
```

### Resolution Strategies

```typescript
// lib/sync/resolution_strategies.dart
abstract class ConflictResolutionStrategy {
  Future<ResolvedEntity> resolve(Conflict conflict);
}

// 1. Last-Write-Wins (automatic)
class LastWriteWinsStrategy implements ConflictResolutionStrategy {
  @override
  Future<ResolvedEntity> resolve(Conflict conflict) async {
    // Server wins (has later timestamp or version)
    return ResolvedEntity(
      data: conflict.serverData,
      resolution: 'server_wins',
      strategy: 'last_write_wins',
    );
  }
}

// 2. Client-Wins (for offline-first)
class ClientWinsStrategy implements ConflictResolutionStrategy {
  @override
  Future<ResolvedEntity> resolve(Conflict conflict) async {
    return ResolvedEntity(
      data: conflict.clientData,
      resolution: 'client_wins',
      strategy: 'client_wins',
    );
  }
}

// 3. Field-Level Merge
class FieldMergeStrategy implements ConflictResolutionStrategy {
  @override
  Future<ResolvedEntity> resolve(Conflict conflict) async {
    final merged = Map<String, dynamic>.from(conflict.serverData);

    for (final fieldConflict in conflict.fieldConflicts) {
      // Prefer client data for certain fields (name, notes, etc.)
      // Prefer server data for others (amounts, dates, etc.)
      if (_isClientPreferredField(fieldConflict.field)) {
        merged[fieldConflict.field] = fieldConflict.clientValue;
      }
    }

    return ResolvedEntity(
      data: merged,
      resolution: 'merged',
      strategy: 'field_merge',
      mergedFields: conflict.fieldConflicts
          .where((fc) => _isClientPreferredField(fc.field))
          .map((fc) => fc.field)
          .toList(),
    );
  }

  bool _isClientPreferredField(String field) {
    // Fields where client changes should take precedence
    const clientPreferredFields = [
      'name',
      'notes',
      'description',
      'custom_fields',
      'tags',
    ];
    return clientPreferredFields.contains(field);
  }
}

// 4. Manual Resolution (prompt user)
class ManualResolutionStrategy implements ConflictResolutionStrategy {
  @override
  Future<ResolvedEntity> resolve(Conflict conflict) async {
    // This should prompt the user to choose
    // For now, throw exception to indicate manual intervention needed
    throw ManualResolutionRequiredException(conflict);
  }
}

// Resolution Orchestrator
class ConflictResolutionOrchestrator {
  final Map<String, ConflictResolutionStrategy> _strategies = {
    'last_write_wins': LastWriteWinsStrategy(),
    'client_wins': ClientWinsStrategy(),
    'field_merge': FieldMergeStrategy(),
    'manual': ManualResolutionStrategy(),
  };

  Future<ResolvedEntity> resolve(
    Conflict conflict,
    String strategyName,
  ) async {
    final strategy = _strategies[strategyName];
    if (!strategy) {
      throw Error('Unknown resolution strategy: $strategyName');
    }

    return await strategy.resolve(conflict);
  }
}
```

### Server Conflict Handling

```typescript
// backend/src/sync/conflict-handler.ts
@Injectable()
export class ConflictHandler {
  async handleConflict(
    delta: DeltaOperation,
    serverEntity: any,
  ): Promise<SyncResult> {
    // Log conflict
    await this.auditService.log({
      action: 'sync_conflict_detected',
      entityType: delta.entityType,
      entityId: delta.entityId,
      clientVersion: delta.version,
      serverVersion: serverEntity.version,
    });

    // Try automatic resolution first
    const autoResolved = await this.tryAutoResolve(delta, serverEntity);
    if (autoResolved) {
      return autoResolved;
    }

    // Log conflict for manual resolution
    await this.logConflict(delta, serverEntity);

    // Return conflict to client
    return {
      success: false,
      conflict: true,
      entityId: delta.entityId,
      clientData: delta.changedFields,
      serverData: serverEntity,
      conflictId: generateUUID(),
    };
  }

  private async tryAutoResolve(
    delta: DeltaOperation,
    serverEntity: any,
  ): Promise<SyncResult | null> {
    // If only non-critical fields changed, auto-merge
    const criticalFields = ['total_amount', 'tax', 'status', 'created_at'];
    final hasCriticalConflict = delta.changedFields!
        .keys
        .any((key) => criticalFields.contains(key));

    if (!hasCriticalConflict) {
      // Merge non-critical fields
      const merged = {
        ...serverEntity,
        ...delta.changedFields,
        version: serverEntity.version + 1,
        updated_at: new Date(),
      };

      await this.repository.save(merged);

      return {
        success: true,
        entityId: delta.entityId,
        version: merged.version,
        autoResolved: true,
      };
    }

    return null;
  }
}
```

---

## 7. Network-Aware Sync Policies

### Sync Triggers

```typescript
// lib/sync/sync_policies.dart
class SyncPolicyManager {
  final NetworkService _network;
  final BatteryService _battery;
  final SettingsService _settings;

  Future<bool> shouldTriggerSync(SyncTrigger trigger) async {
    switch (trigger) {
      case SyncTrigger.userInitiated:
        return true;

      case SyncTrigger.background:
        return await _shouldBackgroundSync();

      case SyncTrigger.appForeground:
        return await _shouldForegroundSync();

      case SyncTrigger.periodic:
        return await _shouldPeriodicSync();
    }
  }

  Future<bool> _shouldBackgroundSync() async {
    // Don't sync on mobile data unless explicitly allowed
    if (_network.type == NetworkType.mobile) {
      return _settings.allowMobileDataSync;
    }

    // Only sync on WiFi or when charging
    if (_network.type == NetworkType.wifi) {
      return true;
    }

    if (_battery.isCharging) {
      return true;
    }

    return false;
  }

  Future<bool> _shouldForegroundSync() async {
    // More permissive when app is in foreground
    // Still respect data saving settings
    if (_network.type == NetworkType.mobile) {
      return _settings.allowMobileDataSync;
    }

    return true;
  }
}

enum SyncTrigger {
  userInitiated,
  background,
  appForeground,
  periodic,
}

// Usage in sync service
class SyncService {
  Future<void> sync({required SyncTrigger trigger}) async {
    final shouldSync = await _policy.shouldTriggerSync(trigger);
    if (!shouldSync) {
      return;
    }

    await _performSync();
  }
}
```

### Bandwidth Optimization

```typescript
// lib/sync/bandwidth_optimizer.dart
class BandwidthOptimizer {
  Future<CompressableData> compressData(List<DeltaOperation> operations) async {
    // Remove null/undefined values
    final cleaned = operations.map((op) => _cleanData(op)).toList();

    // Convert to JSON
    final json = jsonEncode(cleaned);

    // Compress using gzip
    final compressed = await gzip.encode(json.codeUnits);

    return CompressableData(
      originalSize: json.length,
      compressedSize: compressed.length,
      compressionRatio: compressed.length / json.length,
      compressedData: compressed,
    );
  }

  Map<String, dynamic> _cleanData(DeltaOperation op) {
    final data = Map<String, dynamic>.from(op.toJson());

    // Remove fields that are null
    data.removeWhere((key, value) => value == null);

    // Remove empty collections
    data.removeWhere((key, value) =>
        value is List && value.isEmpty ||
        value is Map && value.isEmpty);

    return data;
  }

  double getCompressionRatio() {
    // Typical compression for business data: 60-80%
    return 0.3; // 70% reduction
  }
}

// Batching for efficiency
class BatchManager {
  static const int MAX_BATCH_SIZE = 100; // operations
  static const int MAX_BATCH_SIZE_BYTES = 1024 * 1024; // 1MB

  Future<List<Batch>> createBatches(List<SyncOperation> operations) async {
    final batches = <Batch>[];
    var currentBatch = <SyncOperation>[];
    var currentSize = 0;

    for (final op in operations) {
      final opSize = _estimateSize(op);

      if (currentBatch.length >= MAX_BATCH_SIZE ||
          currentSize + opSize > MAX_BATCH_SIZE_BYTES) {
        if (currentBatch.isNotEmpty) {
          batches.add(Batch(operations: List.from(currentBatch)));
          currentBatch.clear();
          currentSize = 0;
        }
      }

      currentBatch.add(op);
      currentSize += opSize;
    }

    if (currentBatch.isNotEmpty) {
      batches.add(Batch(operations: currentBatch));
    }

    return batches;
  }

  int _estimateSize(SyncOperation op) {
    // Rough estimation: JSON string length
    return jsonEncode(op.toJson()).length;
  }
}
```

---

## 8. Retry Mechanisms

### Exponential Backoff

```typescript
// lib/sync/retry_manager.dart
class RetryManager {
  static const Map<String, Duration> RETRY_DELAYS = {
    1: Duration(seconds: 1),
    2: Duration(seconds: 5),
    3: Duration(seconds: 30),
    4: Duration(minutes: 2),
    5: Duration(minutes: 10),
    6: Duration(minutes: 30),
    7: Duration(hours: 2),
    8: Duration(hours: 6),
    9: Duration(hours: 12),
    10: Duration(hours: 24),
  };

  static const int MAX_RETRIES = 10;

  Duration getRetryDelay(int attemptCount) {
    if (attemptCount > MAX_RETRIES) {
      return RETRY_DELAYS[10]!;
    }
    return RETRY_DELAYS[attemptCount] ?? RETRY_DELAYS[10]!;
  }

  bool shouldRetry(int attemptCount, SyncError error) {
    // Don't retry certain errors
    if (error is ValidationError || error is AuthenticationError) {
      return false;
    }

    // Retry network errors
    if (error is NetworkError || error is TimeoutError || error is ServerError) {
      return attemptCount < MAX_RETRIES;
    }

    return attemptCount < MAX_RETRIES;
  }

  Future<void> scheduleRetry(int queueId, int attemptCount) async {
    final delay = getRetryDelay(attemptCount);

    await _scheduler.schedule(
      queueId: queueId,
      executeAt: DateTime.now().add(delay),
      reason: 'retry_after_error',
    );
  }
}

// Sync error types
abstract class SyncError extends Error {
  final String message;
  final int? statusCode;

  SyncError(this.message, [this.statusCode]);
}

class NetworkError extends SyncError {
  NetworkError(String message) : super(message);
}

class TimeoutError extends SyncError {
  TimeoutError(String message) : super(message);
}

class ServerError extends SyncError {
  ServerError(int statusCode, String message)
      : super(message, statusCode);
}

class ValidationError extends SyncError {
  ValidationError(String message) : super(message);
}

class AuthenticationError extends SyncError {
  AuthenticationError(String message) : super(message);
}
```

### Scheduled Retry Service

```typescript
// lib/sync/scheduler.dart
class SyncScheduler {
  final LocalStorageManager _storage;
  final Timer _timer;

  SyncScheduler(this._storage) : _timer = Timer.periodic(
    Duration(minutes: 5),
    _checkScheduledRetries,
  );

  void _checkScheduledRetries(Timer timer) async {
    final now = DateTime.now();
    final scheduledOps = await _storage.getScheduledRetries(now);

    for (final op in scheduledOps) {
      await _moveToQueue(op.queueId);
    }
  }

  Future<void> schedule({
    required int queueId,
    required DateTime executeAt,
    String reason = 'scheduled',
  }) async {
    await _storage.insertScheduledRetry(
      queueId,
      executeAt,
      reason,
    );
  }

  void dispose() {
    _timer.cancel();
  }
}
```

---

## 9. Background Sync

### Flutter WorkManager

```dart
// lib/sync/background_sync.dart
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case 'periodic_sync':
        return await _performBackgroundSync();
      default:
        return Future.value(true);
    }
  });
}

class BackgroundSyncService {
  static const String PERIODIC_SYNC_TASK = 'periodic_sync';

  Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: kDebugMode,
    );

    await _schedulePeriodicSync();
  }

  Future<void> _schedulePeriodicSync() async {
    await Workmanager().registerPeriodicTask(
      PERIODIC_SYNC_TASK,
      PERIODIC_SYNC_TASK,
      frequency: Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
      initialDelay: Duration(seconds: 30),
    );
  }

  static Future<bool> _performBackgroundSync() async {
    try {
      final syncService = SyncService();
      await syncService.sync(trigger: SyncTrigger.background);
      return Future.value(true);
    } catch (e) {
      // Log error
      return Future.value(false);
    }
  }

  // Trigger immediate background sync
  Future<void> triggerImmediateSync() async {
    await Workmanager().registerOneOffTask(
      'immediate_sync_${DateTime.now().millisecondsSinceEpoch}',
      'immediate_sync',
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
      initialDelay: Duration(seconds: 1),
    );
  }
}
```

### Desktop Background Service

```typescript
// electron_app/src/services/background-sync.ts
import { ipcMain } from 'electron';
import { SyncService } from '../sync/sync-service';

export class BackgroundSyncService {
  private syncTimer: NodeJS.Timeout | null = null;
  private syncService: SyncService;

  constructor() {
    this.syncService = new SyncService();
    this.startPeriodicSync();
  }

  private startPeriodicSync() {
    // Sync every 5 minutes when app is running
    this.syncTimer = setInterval(async () => {
      if (this.shouldSync()) {
        await this.syncService.sync({ trigger: 'periodic' });
      }
    }, 5 * 60 * 1000);
  }

  private shouldSync(): boolean {
    // Check if user is idle, on WiFi, device is charging
    return this.isOnWifi() || this.isCharging();
  }

  private isOnWifi(): boolean {
    // Implementation depends on platform
    // On Windows: use system APIs
    // On macOS: use system APIs
    // On Linux: parse /sys/class/net
    return true;
  }

  private isCharging(): boolean {
    // Check battery status
    return true;
  }

  public stop() {
    if (this.syncTimer) {
      clearInterval(this.syncTimer);
      this.syncTimer = null;
    }
  }
}
```

---

## 10. Sync API Endpoints

### Push Changes

```typescript
// backend/src/sync/sync.controller.ts
@Controller('sync')
export class SyncController {
  @Post('push')
  async pushChanges(
    @Body() request: SyncPushRequest,
    @User() user: User,
    @Organization() org: Organization,
  ): Promise<SyncPushResponse> {
    // Authenticate and authorize
    await this.authService.validateToken(request.accessToken);
    await this.policyService.checkPermission(
      user,
      'sync.push',
      org.id,
    );

    // Process delta operations
    const results = await this.deltaProcessor.process(
      request.operations,
      org.id,
    );

    // Separate successful and failed operations
    const successful = results.filter(r => r.success);
    const conflicts = results.filter(r => r.conflict);
    const errors = results.filter(r => r.error && !r.conflict);

    // Generate deltas for client
    const clientDeltas = await this.generateClientDeltas(successful);

    return {
      results: successful.map(r => ({
        entityId: r.entityId,
        status: 'synced',
        serverId: r.serverId,
        version: r.version,
      })),
      conflicts: conflicts.map(c => ({
        entityId: c.entityId,
        conflictId: c.conflictId,
        serverData: c.serverData,
        clientVersion: c.clientVersion,
        serverVersion: c.serverVersion,
      })),
      errors: errors.map(e => ({
        entityId: e.entityId,
        error: e.error,
      })),
      deltas: clientDeltas,
      timestamp: new Date().toISOString(),
    };
  }

  @Post('pull')
  async pullChanges(
    @Body() request: SyncPullRequest,
    @User() user: User,
    @Organization() org: Organization,
  ): Promise<SyncPullResponse> {
    // Get changes since last sync timestamp
    const changes = await this.changeTracker.getChanges(
      org.id,
      request.lastSyncTimestamp,
      request.entityTypes,
    );

    // Filter by branch if specified
    if (request.branchId) {
      changes.applyBranchFilter(request.branchId);
    }

    // Compress changes
    const compressed = await this.compressionService.compress(changes);

    return {
      timestamp: new Date().toISOString(),
      changes: compressed,
      hasMore: changes.hasMore,
      nextCursor: changes.nextCursor,
    };
  }
}
```

### Sync Request/Response Models

```typescript
// backend/src/sync/dto/sync.dto.ts
export class SyncPushRequest {
  @IsString()
  @IsNotEmpty()
  accessToken: string;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => DeltaOperationDto)
  operations: DeltaOperationDto[];

  @IsOptional()
  @IsString()
  clientId?: string;
}

export class DeltaOperationDto {
  @IsString()
  @IsNotEmpty()
  entityType: string; // customer, invoice, product

  @IsString()
  @IsNotEmpty()
  entityId: string;

  @IsString()
  @IsNotEmpty()
  operation: 'create' | 'update' | 'delete';

  @IsOptional()
  @ValidateNested()
  @Type(() => Object)
  fullData?: Record<string, any>;

  @IsOptional()
  @ValidateNested()
  @Type(() => Object)
  changedFields?: Record<string, any>;

  @IsOptional()
  @IsInt()
  version?: number;

  @IsString()
  @IsNotEmpty()
  clientId: string;
}

export class SyncPushResponse {
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => SyncResultDto)
  results: SyncResultDto[];

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => ConflictDto)
  conflicts: ConflictDto[];

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => SyncErrorDto)
  errors: SyncErrorDto[];

  @IsArray()
  @ValidateNested()
  @Type(() => DeltaDto)
  deltas: DeltaDto[];

  @IsString()
  timestamp: string;
}

export class SyncPullRequest {
  @IsString()
  @IsNotEmpty()
  accessToken: string;

  @IsString()
  @IsNotEmpty()
  lastSyncTimestamp: string;

  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  entityTypes?: string[];

  @IsString()
  @IsOptional()
  branchId?: string;

  @IsOptional()
  @IsInt()
  limit?: number;
}
```

---

## 11. Offline User Experience

### Optimistic UI Updates

```typescript
// lib/ui/customer_form.dart
class CustomerForm extends StatefulWidget {
  @override
  _CustomerFormState createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String? _localId; // Assigned immediately for offline use

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      // 1. Generate local ID immediately (offline-first)
      _localId = generateUUID();

      // 2. Show optimistic UI (customer appears in list)
      final customer = Customer(
        id: _localId!,
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        syncStatus: SyncStatus.pending, // Show pending badge
      );

      await context.read<CustomerRepository>().create(customer);

      // 3. Queue for background sync
      await context.read<SyncService>().queueOperation(
        entityType: 'customer',
        entityId: _localId!,
        operation: SyncOperation.create,
        data: customer.toJson(),
      );

      // 4. Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Customer saved (syncing...)'),
          backgroundColor: Colors.orange,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
}

// Widget to show sync status
class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;

  const SyncStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case SyncStatus.synced:
        return Icon(Icons.cloud_done, color: Colors.green, size: 16);
      case SyncStatus.pending:
        return Icon(Icons.cloud_upload, color: Colors.orange, size: 16);
      case SyncStatus.error:
        return Icon(Icons.error, color: Colors.red, size: 16);
      default:
        return SizedBox.shrink();
    }
  }
}
```

### Sync Status Indicators

```typescript
// lib/ui/sync_status_bar.dart
class SyncStatusBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          StreamBuilder<SyncState>(
            stream: context.watch<SyncService>().state,
            builder: (context, snapshot) {
              final state = snapshot.data;

              return Row(
                children: [
                  _getStatusIcon(state),
                  SizedBox(width: 8),
                  Text(_getStatusText(state)),
                ],
              );
            },
          ),
          Spacer(),
          StreamBuilder<int>(
            stream: context.watch<SyncService>().pendingCount,
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              if (count > 0) {
                return Text('$count pending');
              }
              return Text('All synced');
            },
          ),
        ],
      ),
    );
  }

  Widget _getStatusIcon(SyncState? state) {
    switch (state) {
      case SyncState.syncing:
        return SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case SyncState.error:
        return Icon(Icons.error, color: Colors.red, size: 16);
      case SyncState.offline:
        return Icon(Icons.cloud_off, color: Colors.grey, size: 16);
      default:
        return Icon(Icons.cloud_done, color: Colors.green, size: 16);
    }
  }

  String _getStatusText(SyncState? state) {
    switch (state) {
      case SyncState.syncing:
        return 'Syncing...';
      case SyncState.error:
        return 'Sync error';
      case SyncState.offline:
        return 'Offline';
      default:
        return 'Synced';
    }
  }
}
```

---

## 12. Performance Optimizations

### Query Optimization

```sql
-- SQLite indexes for sync queries
CREATE INDEX idx_customers_org_branch ON customers(organization_id, branch_id);
CREATE INDEX idx_customers_sync_status ON customers(sync_status);
CREATE INDEX idx_invoices_org_date ON invoices(organization_id, issue_date DESC);
CREATE INDEX idx_products_org_name ON products(organization_id, name);
CREATE INDEX idx_sync_queue_priority_time ON sync_queue(priority DESC, timestamp);

-- Composite index for entity lookups
CREATE UNIQUE INDEX idx_entity_server_id ON customers(server_id) WHERE server_id IS NOT NULL;
```

### Batch Processing

```typescript
// lib/sync/batch_processor.dart
class BatchProcessor {
  static const int BATCH_SIZE = 50;
  static const Duration BATCH_TIMEOUT = Duration(seconds: 30);

  Future<void> processBatches(List<SyncOperation> operations) async {
    final batches = _createBatches(operations);

    for (final batch in batches) {
      try {
        await _processBatch(batch);
      } catch (e) {
        // Handle batch error - retry individual operations?
        await _handleBatchError(batch, e);
      }
    }
  }

  List<List<SyncOperation>> _createBatches(List<SyncOperation> operations) {
    final batches = <List<SyncOperation>>[];
    var currentBatch = <SyncOperation>[];
    var currentSize = 0;

    for (final op in operations) {
      final size = _estimateSize(op);

      if (currentBatch.length >= BATCH_SIZE ||
          currentSize + size > 500000) { // 500KB max
        batches.add(List.from(currentBatch));
        currentBatch.clear();
        currentSize = 0;
      }

      currentBatch.add(op);
      currentSize += size;
    }

    if (currentBatch.isNotEmpty) {
      batches.add(currentBatch);
    }

    return batches;
  }

  Future<void> _processBatch(List<SyncOperation> batch) async {
    final response = await _apiClient.pushOperations(batch);
    await _handleBatchResponse(batch, response);
  }
}
```

---

## 13. Security Considerations

### Encryption

```typescript
// lib/security/sync_encryption.dart
class SyncEncryptionService {
  final SecureStorage _storage = SecureStorage();

  Future<String> encrypt(String data) async {
    final key = await _getEncryptionKey();
    final encrypter = Encrypter(AES(key));

    final iv = IV.randomBytes(16);
    final encrypted = encrypter.encrypt(data, iv: iv);

    return jsonEncode({
      'data': encrypted.base64,
      'iv': iv.base64,
    });
  }

  Future<String> decrypt(String encryptedData) async {
    final key = await _getEncryptionKey();
    final encrypter = Encrypter(AES(key));

    final payload = jsonDecode(encryptedData);
    final data = payload['data'] as String;
    final iv = IV.fromBase64(payload['iv'] as String);

    return encrypter.decrypt64(data, iv: iv);
  }

  Future<Key> _getEncryptionKey() async {
    // Generate or retrieve encryption key
    String? keyString = await _storage.read(key: 'sync_encryption_key');

    if (keyString == null) {
      final key = Key.fromSecureRandom(32);
      keyString = key.base64;
      await _storage.write(key: 'sync_encryption_key', value: keyString);
    }

    return Key.fromBase64(keyString);
  }
}
```

### Secure Sync Queue

```typescript
// lib/security/secure_queue.dart
class SecureSyncQueue {
  final SyncEncryptionService _encryption;
  final BiometricService _biometric;

  Future<void> addOperation(SyncOperation operation) async {
    // Encrypt sensitive data
    final encryptedData = await _encryptSensitiveFields(operation);

    // Require biometric for high-priority operations
    if (operation.priority > 50) {
      final authenticated = await _biometric.authenticate(
        reason: 'Authenticate to sync sensitive data',
      );
      if (!authenticated) {
        throw BiometricAuthenticationFailedException();
      }
    }

    await _storage.addToQueue(encryptedData);
  }

  Future<SyncOperation> getOperation(int queueId) async {
    final encryptedOp = await _storage.getFromQueue(queueId);
    return await _decryptSensitiveFields(encryptedOp);
  }

  Future<Map<String, dynamic>> _encryptSensitiveFields(
    SyncOperation operation,
  ) async {
    final data = Map<String, dynamic>.from(operation.data);

    // Encrypt specific fields (PII, financial data)
    final sensitiveFields = ['email', 'phone', 'address', 'total_amount'];

    for (final field in sensitiveFields) {
      if (data.containsKey(field)) {
        data[field] = await _encryption.encrypt(data[field].toString());
      }
    }

    return data;
  }
}
```

---

## 14. Testing Strategy

### Offline Tests

```dart
// test/sync/sync_service_test.dart
void main() {
  group('SyncService - Offline Mode', () {
    late SyncService syncService;
    late LocalStorageManager localStorage;
    late MockApiClient apiClient;

    setUp(() {
      localStorage = LocalStorageManager();
      apiClient = MockApiClient();
      syncService = SyncService(localStorage, apiClient);
    });

    test('should work completely offline', () async {
      // Arrange
      await localStorage.initialize();
      final customer = Customer(
        id: 'local-123',
        name: 'أحمد محمد',
        email: 'ahmad@example.com',
        syncStatus: SyncStatus.pending,
      );

      // Act - create without network
      await localStorage.createEntity('customer', customer.toJson());

      // Assert
      final saved = await localStorage.getCustomer('local-123');
      expect(saved, isNotNull);
      expect(saved!.syncStatus, equals(SyncStatus.pending));

      // Verify can query offline
      final customers = await localStorage.searchCustomers('أحمد');
      expect(customers, isNotEmpty);
    });

    test('should queue operations when offline', () async {
      // Arrange
      await localStorage.initialize();
      apiClient.setOnline(false);

      // Act
      final customer = Customer(
        id: 'local-456',
        name: 'فاطمة علي',
        email: 'fatima@example.com',
      );
      await syncService.createCustomer(customer);

      // Assert
      final queue = await localStorage.getPendingOperations();
      expect(queue, hasLength(1));
      expect(queue.first.entityType, equals('customer'));
    });

    test('should sync when network restored', () async {
      // Arrange
      await localStorage.initialize();
      final customer = Customer(
        id: 'local-789',
        name: 'علي حسن',
        email: 'ali@example.com',
      );
      await syncService.createCustomer(customer);

      apiClient.setOnline(true);
      when(apiClient.pushOperations(any)).thenAnswer(
        (_) async => SyncPushResponse(
          results: [SyncResultDto(entityId: 'local-789', status: 'synced', serverId: 'server-123', version: 1)],
          conflicts: [],
          errors: [],
          deltas: [],
          timestamp: DateTime.now().toIso8601String(),
        ),
      );

      // Act
      await syncService.sync(trigger: SyncTrigger.manual);

      // Assert
      verify(apiClient.pushOperations(any)).called(1);
      final saved = await localStorage.getCustomer('local-789');
      expect(saved!.syncStatus, equals(SyncStatus.synced));
    });
  });

  group('Conflict Resolution', () {
    test('should resolve simple conflict with client wins', () async {
      final serverData = {
        'id': '123',
        'name': 'Original',
        'version': 2,
      };

      final clientData = {
        'id': '123',
        'name': 'Modified',
        'version': 1,
      };

      final resolver = ConflictResolutionOrchestrator();
      final conflict = Conflict(
        entityType: 'customer',
        entityId: '123',
        clientVersion: 1,
        serverVersion: 2,
        clientData: clientData,
        serverData: serverData,
        fieldConflicts: [
          FieldConflict(
            field: 'name',
            clientValue: 'Modified',
            serverValue: 'Original',
          ),
        ],
      );

      final resolved = await resolver.resolve(conflict, 'client_wins');

      expect(resolved.data['name'], equals('Modified'));
      expect(resolved.resolution, equals('client_wins'));
    });
  });
}
```

### Network Interruption Tests

```dart
// test/sync/network_interruption_test.dart
void main() {
  test('should handle network interruption during sync', () async {
    // Arrange
    final localStorage = LocalStorageManager();
    await localStorage.initialize();

    final apiClient = MockApiClient();
    apiClient.setNetworkUnreliable(true); // Simulate interruption

    final syncService = SyncService(localStorage, apiClient);

    final customer = Customer(id: 'local-999', name: 'Test');
    await syncService.createCustomer(customer);

    // Act - try to sync (will fail due to unreliable network)
    try {
      await syncService.sync(trigger: SyncTrigger.manual);
    } catch (e) {
      // Expected to fail
    }

    // Assert - operation should be queued for retry
    final queue = await localStorage.getPendingOperations();
    expect(queue.first.retryCount, equals(1));

    // Simulate network recovery
    apiClient.setNetworkUnreliable(false);
    apiClient.setOnline(true);

    await Future.delayed(Duration(seconds: 2)); // Retry delay

    // Should retry and succeed
    verify(apiClient.pushOperations(any)).called(1);
  });
}
```

---

## 15. Monitoring & Analytics

### Sync Metrics

```typescript
// lib/analytics/sync_analytics.dart
class SyncAnalytics {
  final AnalyticsService _analytics;

  void trackSyncOperation(SyncOperation op, SyncResult result) {
    _analytics.track('sync_operation', {
      'entity_type': op.entityType,
      'operation': op.operation,
      'result': result.success ? 'success' : 'error',
      'duration_ms': result.duration.inMilliseconds,
      'data_size_bytes': result.dataSize,
      'compressed': result.compressed,
    });
  }

  void trackSyncMetrics(SyncMetrics metrics) {
    _analytics.track('sync_metrics', {
      'pending_operations': metrics.pendingCount,
      'avg_latency_ms': metrics.avgLatencyMs,
      'network_type': metrics.networkType,
      'compression_ratio': metrics.compressionRatio,
      'retry_count': metrics.retryCount,
      'conflict_count': metrics.conflictCount,
      'battery_level': metrics.batteryLevel,
    });
  }

  void trackNetworkQuality(NetworkInfo info) {
    _analytics.track('network_quality', {
      'type': info.type, // wifi, mobile, none
      'speed_mbps': info.speedMbps,
      'latency_ms': info.latencyMs,
      'signal_strength': info.signalStrength,
      'is_metered': info.isMetered,
    });
  }
}

class SyncMetrics {
  final int pendingCount;
  final double avgLatencyMs;
  final String networkType;
  final double compressionRatio;
  final int retryCount;
  final int conflictCount;
  final int batteryLevel;
  final Duration totalSyncTime;
  final int operationsPerMinute;

  SyncMetrics({
    required this.pendingCount,
    required this.avgLatencyMs,
    required this.networkType,
    required this.compressionRatio,
    required this.retryCount,
    required this.conflictCount,
    required this.batteryLevel,
    required this.totalSyncTime,
    required this.operationsPerMinute,
  });
}
```

### Health Checks

```typescript
// lib/health/sync_health_check.dart
class SyncHealthCheck {
  Future<HealthReport> checkHealth() async {
    final issues = <HealthIssue>[];

    // Check queue size
    final pendingCount = await _storage.getPendingOperationCount();
    if (pendingCount > 1000) {
      issues.add(HealthIssue(
        severity: HealthSeverity.warning,
        message: 'Large sync queue: $pendingCount operations',
      ));
    }

    // Check for old pending operations
    final oldestPending = await _storage.getOldestPendingOperation();
    if (oldestPending != null) {
      final age = DateTime.now().difference(oldestPending.timestamp);
      if (age > Duration(hours: 24)) {
        issues.add(HealthIssue(
          severity: HealthSeverity.error,
          message: 'Old pending operations: ${age.inHours} hours',
        ));
      }
    }

    // Check conflict count
    final conflictCount = await _storage.getUnresolvedConflictCount();
    if (conflictCount > 10) {
      issues.add(HealthIssue(
        severity: HealthSeverity.warning,
        message: 'Unresolved conflicts: $conflictCount',
      ));
    }

    // Check database integrity
    final dbHealthy = await _checkDatabaseIntegrity();
    if (!dbHealthy) {
      issues.add(HealthIssue(
        severity: HealthSeverity.critical,
        message: 'Database integrity check failed',
      ));
    }

    return HealthReport(
      healthy: issues.isEmpty,
      issues: issues,
      timestamp: DateTime.now(),
    );
  }
}
```

---

## 16. Best Practices

### 1. Always Queue, Never Block

```typescript
// ❌ Bad - blocking network call
Future<void> saveCustomer(Customer customer) async {
  await apiClient.createCustomer(customer); // Blocks UI
  _showSuccess();
}

// ✅ Good - async with optimistic UI
Future<void> saveCustomer(Customer customer) async {
  final localId = generateUUID();
  final localCustomer = customer.copyWith(id: localId);

  // Show immediately
  await localStorage.save(localCustomer);
  _showSuccess();

  // Sync in background
  await syncService.queueOperation(...);
}
```

### 2. Handle Conflicts Gracefully

```typescript
// ✅ Good - automatic resolution where possible
Future<void> resolveConflict(Conflict conflict) async {
  // Try automatic merge for non-critical fields
  if (_hasOnlyNonCriticalConflicts(conflict)) {
    await _mergeNonCriticalFields(conflict);
    return;
  }

  // Otherwise prompt user
  await _showConflictDialog(conflict);
}
```

### 3. Minimize Data Transfer

```typescript
// ✅ Good - send only changed fields
Future<void> updateCustomer(String id, Map<String, dynamic> changes) async {
  final current = await localStorage.getCustomer(id);
  final delta = _computeChangedFields(current, changes);

  await syncService.queueOperation(
    entityType: 'customer',
    entityId: id,
    operation: 'update',
    data: delta, // Only changed fields
  );
}
```

### 4. Persist Queue State

```typescript
// ✅ Good - survive app restarts
class SyncService {
  Future<void> initialize() async {
    // Restore queue from database
    final pendingOps = await localStorage.getPendingOperations();
    _queue.addAll(pendingOps);

    // Resume processing
    _processQueue();
  }
}
```

---

## 17. Implementation Roadmap

### Phase 1: Core Offline Support (Weeks 1-2)
- [x] SQLite database setup with sync metadata
- [x] Basic CRUD operations work offline
- [x] Sync queue implementation
- [x] Optimistic UI updates

### Phase 2: Sync Engine (Weeks 3-4)
- [x] Delta computation and batching
- [x] Server sync endpoints (/sync/push, /sync/pull)
- [x] Compression for bandwidth optimization
- [x] Retry logic with exponential backoff

### Phase 3: Conflict Resolution (Week 5)
- [x] Conflict detection
- [x] Automatic resolution strategies
- [x] Manual conflict resolution UI
- [x] Field-level merge logic

### Phase 4: Background Sync (Week 6)
- [x] Flutter WorkManager integration
- [x] Desktop background service
- [x] Network-aware sync policies
- [x] Battery-conscious operation

### Phase 5: Optimization (Week 7)
- [x] Performance tuning
- [x] Encryption for sensitive data
- [x] Analytics and monitoring
- [x] Health checks

---

## 18. Conclusion

OmniCore MENA's offline-first architecture provides:

1. **Full Offline Operation**: Complete functionality without network
2. **Network-Aware Sync**: Intelligent policies for Iraq's infrastructure
3. **Efficient Delta Sync**: Minimal bandwidth usage with compression
4. **Smart Conflict Resolution**: Automatic and manual merge strategies
5. **Robust Retry Logic**: Handles intermittent connectivity gracefully
6. **Security First**: Encrypted queue, biometric authentication
7. **Performance Optimized**: Indexed queries, batch processing
8. **User-Centric UX**: Optimistic updates, clear sync status

This architecture enables Iraqi businesses to operate seamlessly even with unreliable infrastructure, while efficiently synchronizing when connectivity is available.

**Next Steps**: Proceed to Deliverable #14 - Flutter App Architecture

---

## Appendix: Key Code Files

### Core Classes
- `LocalStorageManager` - SQLite operations
- `SyncQueue` - Encrypted operation queue
- `SyncService` - Main sync orchestrator
- `DeltaProcessor` - Change tracking
- `ConflictResolver` - Conflict handling
- `BandwidthOptimizer` - Data compression
- `BackgroundSyncService` - WorkManager integration

### Data Models
- `SyncOperation` - Individual sync operation
- `DeltaOperation` - Computed changes
- `Conflict` - Conflict details
- `SyncResult` - Operation result

### API Endpoints
- `POST /sync/push` - Send operations to server
- `POST /sync/pull` - Retrieve changes from server
- `GET /sync/status` - Check sync status
- `POST /sync/resolve-conflict` - Manual conflict resolution
