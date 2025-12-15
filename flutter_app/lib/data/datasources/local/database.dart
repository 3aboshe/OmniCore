import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

part 'database.g.dart';

// Tables
@DataClassName('User')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get email => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get accessToken => text()();
  TextColumn get refreshToken => text()();
  DateTimeColumn get lastLoginAt => dateTime().nullable()();
  BoolColumn get isLoggedIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(const Constant(DateTime.now()))();
  DateTimeColumn get updatedAt => dateTime().withDefault(const Constant(DateTime.now()))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Product')
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get sku => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get unit => text()();
  RealColumn get purchasePrice => real()();
  RealColumn get sellingPrice => real()();
  IntColumn get minStockLevel => integer().withDefault(const Constant(0))();
  BoolColumn get trackInventory => boolean().withDefault(const Constant(true))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(const Constant(DateTime.now()))();
  DateTimeColumn get updatedAt => dateTime().withDefault(const Constant(DateTime.now()))();

  @override
  Set<Column> get primaryKey => {id};

  Index('idx_products_org', ('organizationId'));
  Index('idx_products_sku', ('sku'));
}

@DataClassName('SyncOperation')
class SyncOperations extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()(); // CREATE, UPDATE, DELETE
  TextColumn get data => text()(); // JSON string
  TextColumn get status => text().withDefault(const Constant('PENDING'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get error => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(const Constant(DateTime.now()))();
  DateTimeColumn get updatedAt => dateTime().withDefault(const Constant(DateTime.now()))();

  @override
  Set<Column> get primaryKey => {id};

  Index('idx_sync_org', ('organizationId'));
  Index('idx_sync_status', ('status'));
}

@DriftDatabase(tables: [Users, Products, SyncOperations])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => migrationStrategy();

  static Future<AppDatabase> getDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'omnicore.db'));
    return AppDatabase(NativeDatabase(file));
  }

  MigrationStrategy migrationStrategy() {
    return MigrationStrategy(
      onCreate: (migrator) async {
        await migrator.createAll();
      },
      onUpgrade: (migrator, from, to) async {},
      beforeOpen: (details) async {},
    );
  }
}

// DAOs
@DriftAccessor(tables: [Users, Products, SyncOperations])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  final AppDatabase db;

  UserDao(this.db);

  Future<void> upsertUser(User user) async {
    await db.users.insertOne(user);
  }

  Stream<List<User>> watchAllUsers() {
    return db.users.select().watch();
  }

  Future<User?> getCurrentUser() async {
    final list = await db.users.select().where((u) => u.isLoggedIn).get();
    return list.isNotEmpty ? list.first : null;
  }

  Future<void> logoutAll() async {
    await db.users.update().set(db.users.isLoggedIn, false).write();
  }

  Future<void> clearAllUsers() async {
    await db.users.delete().go();
  }
}

@DriftAccessor(tables: [Products])
class ProductDao extends DatabaseAccessor<AppDatabase> with _$ProductDaoMixin {
  final AppDatabase db;

  ProductDao(this.db);

  Future<void> insertOrUpdateProduct(Product product) async {
    await db.products.insertOne(
      product,
      mode: InsertMode.insertOrReplace,
    );
  }

  Stream<List<Product>> watchProducts(String organizationId) {
    return db.products.select().where((p) => p.organizationId.equals(organizationId) & p.isActive).watch();
  }

  Future<List<Product>> getProducts(String organizationId) async {
    return db.products.select().where((p) => p.organizationId.equals(organizationId) & p.isActive).get();
  }

  Future<void> clearProducts(String organizationId) async {
    await db.products.delete().where((p) => p.organizationId.equals(organizationId)).go();
  }
}

@DriftAccessor(tables: [SyncOperations])
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  final AppDatabase db;

  SyncDao(this.db);

  Future<void> addSyncOperation(SyncOperation operation) async {
    await db.syncOperations.insertOne(operation);
  }

  Future<List<SyncOperation>> getPendingOperations(String organizationId) async {
    return db.syncOperations.select()
      .where((s) => s.organizationId.equals(organizationId) & s.status.equals('PENDING'))
      .get();
  }

  Future<void> updateOperationStatus(String id, String status, {String? error}) async {
    await db.syncOperations.update().where((s) => s.id.equals(id)).write(
      SyncOperationsCompanion(
        status: Value(status),
        lastAttemptAt: Value(DateTime.now()),
        error: Value(error),
      ),
    );
  }

  Future<void> clearSyncOperations(String organizationId) async {
    await db.syncOperations.delete().where((s) => s.organizationId.equals(organizationId)).go();
  }
}

AppDatabase? _database;
Future<AppDatabase> getDatabase() async {
  if (_database != null) return _database!;
  _database = await AppDatabase.getDatabase();
  return _database!;
}
