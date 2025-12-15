# OmniCore MENA - Flutter App Architecture

## Executive Summary

OmniCore MENA's Flutter application is a cross-platform mobile app (iOS, Android) with offline-first architecture, designed specifically for Iraqi businesses. The app features Arabic-first UI, multi-tenant organization support, role-based access control, and seamless synchronization with the backend.

**Key Architecture Decisions:**
- **State Management**: Riverpod for reactive, type-safe state management
- **Navigation**: GoRouter for declarative routing with deep linking
- **Local Database**: SQLite with Drift for offline-first operation
- **HTTP Client**: Dio with interceptors for auth, retry, and caching
- **UI Framework**: Custom design system with Arabic RTL support
- **Architecture Pattern**: Clean Architecture with Repository Pattern
- **Dependency Injection**: Riverpod providers with code generation
- **Code Generation**: Freezed for models, Riverpod annotations, JSON annotation

---

## 1. Architecture Overview

### Layered Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Widgets    │  │   Screens    │  │   Dialogs    │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
├─────────────────────────────────────────────────────────┤
│                    State Management                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Providers  │  │  Notifiers   │  │ Controllers  │  │
│  │  (Riverpod)  │  │   (BLoC)     │  │              │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
├─────────────────────────────────────────────────────────┤
│                   Domain Layer (Use Cases)              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Use Cases  │  │   Entities   │  │  Repositories│  │
│  │              │  │   (Freezed)  │  │  (Interfaces)│  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
├─────────────────────────────────────────────────────────┤
│                    Data Layer                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │  Repositories│  │  Data Sources│  │   Models     │  │
│  │  (Impl)      │  │  - Remote    │  │ (JSON/Drift) │  │
│  └──────────────┘  │  - Local     │  └──────────────┘  │
│                    └──────────────┘                    │
├─────────────────────────────────────────────────────────┤
│                   External Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Dio HTTP   │  │  SQLite/     │  │  SharedPrefs │  │
│  │   Client     │  │  Drift DB    │  │  & Secure    │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### Directory Structure

```
flutter_app/
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_dimensions.dart
│   │   │   ├── app_fonts.dart
│   │   │   └── constants.dart
│   │   ├── error/
│   │   │   ├── exceptions.dart
│   │   │   └── failures.dart
│   │   ├── network/
│   │   │   ├── dio_client.dart
│   │   │   ├── interceptors/
│   │   │   │   ├── auth_interceptor.dart
│   │   │   │   ├── logging_interceptor.dart
│   │   │   │   └── retry_interceptor.dart
│   │   │   └── network_info.dart
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart
│   │   │   ├── date_formatter.dart
│   │   │   ├── arabic_text.dart
│   │   │   ├── validators.dart
│   │   │   └── extensions.dart
│   │   ├── themes/
│   │   │   ├── app_theme.dart
│   │   │   ├── text_theme.dart
│   │   │   └── theme_provider.dart
│   │   ├── localization/
│   │   │   ├── app_localizations.dart
│   │   │   ├── app_localizations_delegate.dart
│   │   │   └── locale_provider.dart
│   │   └── routing/
│   │       ├── app_router.dart
│   │       └── route_names.dart
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── auth_local_data_source.dart
│   │   │   │   │   └── auth_remote_data_source.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── user_model.dart
│   │   │   │   │   ├── login_request_model.dart
│   │   │   │   │   └── token_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── user.dart
│   │   │   │   │   └── auth_token.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── auth_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── login_usecase.dart
│   │   │   │       ├── logout_usecase.dart
│   │   │   │       └── refresh_token_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── providers/
│   │   │       │   ├── auth_state_provider.dart
│   │   │       │   └── user_provider.dart
│   │   │       ├── screens/
│   │   │       │   ├── login_screen.dart
│   │   │       │   └── splash_screen.dart
│   │   │       └── widgets/
│   │   │           ├── login_form.dart
│   │   │           └── auth_provider_listener.dart
│   │   ├── organization/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   ├── models/
│   │   │   │   └── repositories/
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   ├── repositories/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── providers/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   ├── customers/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── products/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── sales/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── inventory/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── reports/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── settings/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   └── sync/
│   │       ├── data/
│   │       │   ├── datasources/
│   │       │   │   ├── local_data_source.dart
│   │       │   │   └── remote_data_source.dart
│   │       │   ├── models/
│   │       │   │   ├── sync_operation_model.dart
│   │       │   │   └── conflict_model.dart
│   │       │   └── repositories/
│   │       │       └── sync_repository_impl.dart
│   │       ├── domain/
│   │       │   ├── entities/
│   │       │   │   ├── sync_operation.dart
│   │       │   │   └── sync_status.dart
│   │       │   ├── repositories/
│   │       │   │   └── sync_repository.dart
│   │       │   └── usecases/
│   │       │       ├── sync_data_usecase.dart
│   │       │       ├── resolve_conflict_usecase.dart
│   │       │       └── check_sync_status_usecase.dart
│   │       └── presentation/
│   │           ├── providers/
│   │           │   ├── sync_status_provider.dart
│   │           │   ├── pending_operations_provider.dart
│   │           │   └── conflict_provider.dart
│   │           ├── screens/
│   │           │   └── sync_status_screen.dart
│   │           └── widgets/
│   │               ├── sync_status_bar.dart
│   │               ├── pending_operations_list.dart
│   │               └── conflict_resolution_dialog.dart
│   ├── shared/
│   │   ├── widgets/
│   │   │   ├── app_scaffold.dart
│   │   │   ├── custom_app_bar.dart
│   │   │   ├── loading_overlay.dart
│   │   │   ├── empty_state_widget.dart
│   │   │   ├── error_state_widget.dart
│   │   │   └── responsive_layout.dart
│   │   ├── models/
│   │   │   ├── base_model.dart
│   │   │   └── pagination_model.dart
│   │   └── services/
│   │       ├── local_storage_service.dart
│   │       ├── secure_storage_service.dart
│   │       └── connectivity_service.dart
│   ├── main.dart
│   └── app.dart
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│       ├── NotoSansArabic-Regular.ttf
│       └── NotoSansArabic-Bold.ttf
├── pubspec.yaml
└── README.md
```

---

## 2. State Management with Riverpod

### Provider Architecture

```dart
// lib/features/auth/presentation/providers/auth_state_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../../../core/error/failures.dart';

part 'auth_state_provider.g.dart';

// Auth State
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthInitial;
  const factory AuthState.authenticated(User user) = Authenticated;
  const factory AuthState.unauthenticated() = Unauthenticated;
  const factory AuthState.loading() = AuthLoading;
  const factory AuthState.error(String message) = AuthError;
}

// Auth Provider
@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() {
    // Check if user is already logged in on app start
    return const AuthInitial();
  }

  Future<void> login({
    required String email,
    required String password,
    String? organizationId,
  }) async {
    // Update state to loading
    state = const AuthLoading();

    try {
      final loginUseCase = ref.read(loginUsecaseProvider);
      final result = await loginUseCase(LoginParams(
        email: email,
        password: password,
        organizationId: organizationId,
      ));

      result.fold(
        (failure) => state = AuthState.error(_mapFailureToMessage(failure)),
        (user) => state = AuthState.authenticated(user),
      );
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> logout() async {
    state = const AuthLoading();

    try {
      final logoutUseCase = ref.read(logoutUsecaseProvider);
      await logoutUseCase();
      state = const AuthUnauthenticated();
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return 'Network error. Please check your connection.';
      case AuthFailure:
        return 'Invalid email or password.';
      case ServerFailure:
        return 'Server error. Please try again later.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}

// Auto-dispose provider for user data
@riverpod
User? currentUser(CurrentUserRef ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.when(
    authenticated: (user) => user,
    _ => null,
  );
}
```

### Computed Providers

```dart
// lib/features/organization/presentation/providers/organization_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/organization.dart';
import '../../domain/usecases/get_organizations_usecase.dart';
import '../../domain/usecases/switch_organization_usecase.dart';

@riverpod
class OrganizationNotifier extends _$OrganizationNotifier {
  @override
  List<Organization> build() {
    return [];
  }

  Future<void> loadOrganizations() async {
    final getOrgsUseCase = ref.read(getOrganizationsUsecaseProvider);
    final result = await getOrgsUseCase();

    result.fold(
      (failure) => throw failure,
      (organizations) => state = organizations,
    );
  }

  Future<void> switchOrganization(String organizationId) async {
    final switchUseCase = ref.read(switchOrganizationUsecaseProvider);
    final result = await switchUseCase(SwitchOrgParams(organizationId));

    result.fold(
      (failure) => throw failure,
      (organization) {
        // Update selected organization in state
        state = [...state]; // Trigger rebuild
        // Invalidate other providers that depend on organization
        ref.invalidate(currentUserProvider);
      },
    );
  }
}

// Selected organization provider
@riverpod
Organization? selectedOrganization(SelectedOrganizationRef ref) {
  final organizations = ref.watch(organizationNotifierProvider);
  final currentUser = ref.watch(currentUserProvider);

  if (organizations.isEmpty || currentUser == null) {
    return null;
  }

  // Return current user's active organization
  return organizations.firstWhere(
    (org) => org.id == currentUser.organizationId,
    orElse: () => organizations.first,
  );
}
```

### Future Providers for Data Loading

```dart
// lib/features/customers/presentation/providers/customers_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/customer.dart';
import '../../domain/usecases/get_customers_usecase.dart';
import '../../domain/usecases/create_customer_usecase.dart';
import '../../domain/usecases/update_customer_usecase.dart';
import '../../domain/usecases/delete_customer_usecase.dart';

@riverpod
class CustomersNotifier extends _$CustomersNotifier {
  final Map<String, Customer> _cache = {};

  @override
  Future<List<Customer>> build() async {
    return await _loadCustomers();
  }

  Future<List<Customer>> _loadCustomers() async {
    final getCustomersUseCase = ref.read(getCustomersUsecaseProvider);
    final result = await getCustomersUseCase();

    return result.fold(
      (failure) => throw failure,
      (customers) {
        // Update cache
        for (var customer in customers) {
          _cache[customer.id] = customer;
        }
        return customers;
      },
    );
  }

  Future<void> createCustomer(CreateCustomerParams params) async {
    // Optimistic update
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempCustomer = Customer(
      id: tempId,
      name: params.name,
      email: params.email,
      phone: params.phone,
      syncStatus: SyncStatus.pending,
    );

    state = AsyncValue.data([
      ...?state.value,
      tempCustomer,
    ]);

    try {
      final createUseCase = ref.read(createCustomerUsecaseProvider);
      final result = await createUseCase(params);

      result.fold(
        (failure) {
          // Rollback on error
          _removeCustomer(tempId);
          state = AsyncValue.error(failure, StackTrace.current);
        },
        (customer) {
          // Replace temp with real customer
          _removeCustomer(tempId);
          _cache[customer.id] = customer;
          state = AsyncValue.data([
            ...?state.value?.where((c) => c.id != tempId),
            customer,
          ]);
        },
      );
    } catch (e) {
      _removeCustomer(tempId);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void _removeCustomer(String id) {
    final current = state.value ?? [];
    state = AsyncValue.data(
      current.where((c) => c.id != id).toList(),
    );
  }
}

// Stream provider for real-time updates
@riverpod
Stream<List<Customer>> customersStream(CustomersStreamRef ref) {
  final customersNotifier = ref.read(customersNotifierProvider.notifier);
  return customersNotifier.customersStream();
}
```

---

## 3. Repository Pattern Implementation

### Repository Interface

```dart
// lib/features/customers/domain/repositories/customer_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/customer.dart';
import '../entities/customer_filter.dart';

abstract class CustomerRepository {
  Future<Either<Failure, List<Customer>>> getCustomers({
    CustomerFilter? filter,
    int page = 1,
    int limit = 20,
  });

  Future<Either<Failure, Customer>> getCustomer(String id);

  Future<Either<Failure, Customer>> createCustomer(CreateCustomerParams params);

  Future<Either<Failure, Customer>> updateCustomer(
    String id,
    UpdateCustomerParams params,
  );

  Future<Either<Failure, void>> deleteCustomer(String id);

  Future<Either<Failure, List<Customer>>> searchCustomers(String query);

  // Offline support
  Future<List<Customer>> getLocalCustomers();
  Future<void> saveCustomerLocally(Customer customer);
  Future<void> deleteLocalCustomer(String id);
}
```

### Repository Implementation

```dart
// lib/features/customers/data/repositories/customer_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_filter.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_local_data_source.dart';
import '../datasources/customer_remote_data_source.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource remoteDataSource;
  final CustomerLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  CustomerRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Customer>>> getCustomers({
    CustomerFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCustomers = await remoteDataSource.getCustomers(
          filter: filter,
          page: page,
          limit: limit,
        );

        // Cache the data locally
        for (var customer in remoteCustomers) {
          await localDataSource.cacheCustomer(customer);
        }

        return Right(remoteCustomers);
      } on ServerException {
        // Fall back to local data
        return await _getLocalCustomers();
      } on CacheException {
        return await _getLocalCustomers();
      }
    } else {
      return await _getLocalCustomers();
    }
  }

  Future<Either<Failure, List<Customer>>> _getLocalCustomers() async {
    try {
      final localCustomers = await localDataSource.getCustomers();
      return Right(localCustomers);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Customer>> createCustomer(
    CreateCustomerParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final customer = await remoteDataSource.createCustomer(params);

        // Cache locally
        await localDataSource.cacheCustomer(customer);

        return Right(customer);
      } on ServerException {
        // Create locally and queue for sync
        final customer = Customer(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          name: params.name,
          email: params.email,
          phone: params.phone,
          syncStatus: SyncStatus.pending,
        );

        await localDataSource.cacheCustomer(customer);
        return Right(customer);
      }
    } else {
      // Create locally with pending status
      final customer = Customer(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        name: params.name,
        email: params.email,
        phone: params.phone,
        syncStatus: SyncStatus.pending,
      );

      await localDataSource.cacheCustomer(customer);
      return Right(customer);
    }
  }

  @override
  Future<Either<Failure, Customer>> getCustomer(String id) async {
    try {
      // Try local first
      final localCustomer = await localDataSource.getCustomer(id);
      return Right(localCustomer);
    } on CacheException {
      // Fall back to remote
      if (await networkInfo.isConnected) {
        try {
          final customer = await remoteDataSource.getCustomer(id);
          await localDataSource.cacheCustomer(customer);
          return Right(customer);
        } on ServerException {
          return Left(ServerFailure());
        }
      } else {
        return Left(NetworkFailure());
      }
    }
  }

  @override
  Future<Either<Failure, List<Customer>>> searchCustomers(String query) async {
    // Search local cache first
    try {
      final localResults = await localDataSource.searchCustomers(query);
      return Right(localResults);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Customer>>> getLocalCustomers() async {
    try {
      final customers = await localDataSource.getCustomers();
      return Right(customers);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteCustomer(String id) async {
    try {
      await localDataSource.deleteCustomer(id);

      // If online, delete from server too
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.deleteCustomer(id);
        } on ServerException {
          // Will be synced later
        }
      }

      return const Right(null);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Customer>> updateCustomer(
    String id,
    UpdateCustomerParams params,
  ) async {
    // Optimistic update locally
    try {
      final updatedCustomer = await localDataSource.updateCustomer(id, params);

      // If online, sync to server
      if (await networkInfo.isConnected) {
        try {
          final serverCustomer = await remoteDataSource.updateCustomer(
            id,
            params,
          );
          return Right(serverCustomer);
        } on ServerException {
          // Keep local changes, mark as pending sync
          return Right(updatedCustomer);
        }
      }

      return Right(updatedCustomer);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<void> saveCustomerLocally(Customer customer) async {
    await localDataSource.cacheCustomer(customer);
  }

  @override
  Future<void> deleteLocalCustomer(String id) async {
    await localDataSource.deleteCustomer(id);
  }
}
```

---

## 4. Local Database with Drift

### Database Schema

```dart
// lib/features/customers/data/datasources/local/database.dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

part 'database.g.dart';

@DataClassName('CustomerTable')
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get branchId => text>().nullable()();
  TextColumn get serverId => text>().nullable()();
  TextColumn get name => text()();
  TextColumn get email => text>().nullable()();
  TextColumn get phone => text>().nullable()();
  TextColumn get address => text>().nullable()();
  TextColumn get notes => text>().nullable()();
  TextColumn get customerType => text>()();
  BoolColumn get deleted => boolean().withDefault(Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get lastSyncedAt => dateTime>().nullable()();
  TextColumn get syncStatus => text>().withDefault(Constant('pending'))();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SyncOperationTable')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get data => text()();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text>().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
}

@DriftDatabase(tables: [Customers, SyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => migrationStrategy;

  static Future<AppDatabase> create() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(path.join(dbFolder.path, 'omnicore.db'));
    return AppDatabase(NativeDatabase(file));
  }

  static MigrationStrategy get migrationStrategy => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Migration logic
          }
        },
        beforeOpen: (details) async {
          // Custom initialization
        },
      );

  // Customer queries
  Future<List<CustomerTable>> getAllCustomers() async {
    return (select(customers)
          ..where((c) => c.deleted.equals(false))
          ..orderBy([(c) => OrderingTerm(expression: c.name)]))
        .get();
  }

  Future<CustomerTable?> getCustomerById(String id) async {
    return (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  Future<List<CustomerTable>> searchCustomers(String query) async {
    return (select(customers)
          ..where((c) =>
              c.name.like('%${query}%') |
              c.email.like('%${query}%') |
              c.phone.like('%${query}%'))
          ..where((c) => c.deleted.equals(false)))
        .get();
  }

  Future<void> insertCustomer(CustomerTable customer) async {
    await into(customers).insert(customer);
  }

  Future<void> updateCustomer(CustomerTable customer) async {
    await update(customers).replace(customer);
  }

  Future<void> deleteCustomer(String id) async {
    await (delete(customers)..where((c) => c.id.equals(id))).go();
  }

  // Sync queue queries
  Future<List<SyncOperationTable>> getPendingOperations({int limit = 50}) async {
    return (select(syncQueue)
          ..where((s) => s.retryCount.isSmallerThan(10))
          ..orderBy([
            (s) => OrderingTerm(expression: s.priority, true),
            (s) => OrderingTerm(expression: s.timestamp),
          ])
          ..limit(limit))
        .get();
  }

  Future<void> addSyncOperation(SyncOperationTable operation) async {
    await into(syncQueue).insert(operation);
  }

  Future<void> updateSyncOperation(SyncOperationTable operation) async {
    await update(syncQueue).replace(operation);
  }

  Future<void> deleteSyncOperation(int id) async {
    await (delete(syncQueue)..where((s) => s.id.equals(id))).go();
  }
}
```

### Data Source Implementation

```dart
// lib/features/customers/data/datasources/customer_local_data_source.dart
import 'package:drift/drift.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_filter.dart';
import '../../../../core/error/exceptions.dart';
import 'database.dart';

class CustomerLocalDataSource {
  final AppDatabase _database;

  CustomerLocalDataSource(this._database);

  Future<List<Customer>> getCustomers() async {
    try {
      final tables = await _database.getAllCustomers();
      return tables.map((table) => _toCustomer(table)).toList();
    } catch (e) {
      throw CacheException();
    }
  }

  Future<Customer> getCustomer(String id) async {
    try {
      final table = await _database.getCustomerById(id);
      if (table == null) {
        throw CacheException();
      }
      return _toCustomer(table);
    } catch (e) {
      throw CacheException();
    }
  }

  Future<List<Customer>> searchCustomers(String query) async {
    try {
      final tables = await _database.searchCustomers(query);
      return tables.map((table) => _toCustomer(table)).toList();
    } catch (e) {
      throw CacheException();
    }
  }

  Future<void> cacheCustomer(Customer customer) async {
    try {
      final table = _toTable(customer);
      await _database.insertCustomer(table);
    } catch (e) {
      // Update if exists
      final existing = await _database.getCustomerById(customer.id);
      if (existing != null) {
        await _database.updateCustomer(_toTable(customer));
      } else {
        throw CacheException();
      }
    }
  }

  Future<void> updateCustomer(String id, Map<String, dynamic> data) async {
    try {
      final existing = await _database.getCustomerById(id);
      if (existing == null) {
        throw CacheException();
      }

      final updated = existing.copyWith(
        name: data['name'] ?? existing.name,
        email: data['email'] ?? existing.email,
        phone: data['phone'] ?? existing.phone,
        address: data['address'] ?? existing.address,
        notes: data['notes'] ?? existing.notes,
        updatedAt: DateTime.now(),
        syncStatus: 'pending',
        version: existing.version + 1,
      );

      await _database.updateCustomer(updated);
    } catch (e) {
      throw CacheException();
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      await _database.deleteCustomer(id);
    } catch (e) {
      throw CacheException();
    }
  }

  Customer _toCustomer(CustomerTable table) {
    return Customer(
      id: table.id,
      organizationId: table.organizationId,
      branchId: table.branchId,
      serverId: table.serverId,
      name: table.name,
      email: table.email,
      phone: table.phone,
      address: table.address,
      notes: table.notes,
      customerType: table.customerType,
      deleted: table.deleted,
      createdAt: table.createdAt,
      updatedAt: table.updatedAt,
      lastSyncedAt: table.lastSyncedAt,
      syncStatus: SyncStatus.values.firstWhere(
        (s) => s.toString().split('.').last == table.syncStatus,
        orElse: () => SyncStatus.pending,
      ),
      version: table.version,
    );
  }

  CustomerTable _toTable(Customer customer) {
    return CustomerTable(
      id: customer.id,
      organizationId: customer.organizationId,
      branchId: customer.branchId,
      serverId: customer.serverId,
      name: customer.name,
      email: customer.email,
      phone: customer.phone,
      address: customer.address,
      notes: customer.notes,
      customerType: customer.customerType,
      deleted: customer.deleted,
      createdAt: customer.createdAt,
      updatedAt: customer.updatedAt,
      lastSyncedAt: customer.lastSyncedAt,
      syncStatus: customer.syncStatus.toString().split('.').last,
      version: customer.version,
    );
  }
}
```

---

## 5. HTTP Client with Dio

### Dio Client Configuration

```dart
// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio();

    _configureBaseOptions();
    _addInterceptors();
  }

  void _configureBaseOptions() {
    _dio.options = BaseOptions(
      baseUrl: const String.fromEnvironment('API_BASE_URL'),
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Client-Version': '1.0.0',
      },
      responseType: ResponseType.json,
      followRedirects: false,
      validateStatus: (status) {
        return status! < 500; // Only throw on 5xx errors
      },
    );
  }

  void _addInterceptors() {
    // Logging interceptor
    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ),
    );

    // Authentication interceptor
    _dio.interceptors.add(AuthInterceptor());

    // Retry interceptor for network errors
    _dio.interceptors.add(RetryInterceptor(
      dio: _dio,
      logPrint: print,
      retries: 3,
      retryDelays: const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 3),
      ],
    ));
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  AppException _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('Connection timeout');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Unknown error';
        return ServerException(statusCode, message);

      case DioExceptionType.cancel:
        return AppException('Request was cancelled');

      case DioExceptionType.connectionError:
        return NetworkException('No internet connection');

      default:
        return AppException('Unknown error occurred');
    }
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void setOrganizationId(String organizationId) {
    _dio.options.headers['X-Organization-ID'] = organizationId;
  }

  void setBranchId(String branchId) {
    _dio.options.headers['X-Branch-ID'] = branchId;
  }
}
```

### Authentication Interceptor

```dart
// lib/core/network/interceptors/auth_interceptor.dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';

class AuthInterceptor extends Interceptor {
  late final SharedPreferences _prefs;

  AuthInterceptor() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add auth token if available
    final token = _prefs.getString(AppConstants.accessToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Add organization context
    final organizationId = _prefs.getString(AppConstants.currentOrganizationId);
    if (organizationId != null) {
      options.headers['X-Organization-ID'] = organizationId;
    }

    // Add branch context if available
    final branchId = _prefs.getString(AppConstants.currentBranchId);
    if (branchId != null) {
      options.headers['X-Branch-ID'] = branchId;
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized - attempt token refresh
    if (err.response?.statusCode == 401) {
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry the request with new token
        final token = _prefs.getString(AppConstants.accessToken);
        final opts = err.requestOptions;
        opts.headers['Authorization'] = 'Bearer $token';

        try {
          final response = await Dio().fetch(opts);
          handler.resolve(response);
          return;
        } catch (e) {
          // Refresh failed, proceed with error
        }
      } else {
        // Refresh failed, clear tokens and redirect to login
        await _clearAuthData();
      }
    }

    handler.next(err);
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = _prefs.getString(AppConstants.refreshToken);
      if (refreshToken == null) return false;

      final response = await Dio().post(
        '${AppConstants.apiBaseUrl}/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['access_token'];
        await _prefs.setString(AppConstants.accessToken, newToken);
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> _clearAuthData() async {
    await _prefs.remove(AppConstants.accessToken);
    await _prefs.remove(AppConstants.refreshToken);
    await _prefs.remove(AppConstants.currentOrganizationId);
    await _prefs.remove(AppConstants.currentBranchId);
  }
}
```

---

## 6. Navigation with GoRouter

### Route Configuration

```dart
// lib/core/routing/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/customers/presentation/screens/customers_screen.dart';
import '../../features/products/presentation/screens/products_screen.dart';
import '../../features/sales/presentation/screens/sales_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../providers/auth_provider.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.maybeWhen(
        authenticated: (_) => true,
        orElse: () => false,
      );

      final isAuthRoute = state.matchedLocation.startsWith('/login');

      // Redirect logic
      if (!isLoggedIn && !isAuthRoute && state.matchedLocation != '/splash') {
        return '/login';
      }

      if (isLoggedIn && isAuthRoute) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
        routes: [
          GoRoute(
            path: 'customers',
            name: 'customers',
            builder: (context, state) => const CustomersScreen(),
          ),
          GoRoute(
            path: 'products',
            name: 'products',
            builder: (context, state) => const ProductsScreen(),
          ),
          GoRoute(
            path: 'sales',
            name: 'sales',
            builder: (context, state) => const SalesScreen(),
          ),
          GoRoute(
            path: 'inventory',
            name: 'inventory',
            builder: (context, state) => const InventoryScreen(),
          ),
          GoRoute(
            path: 'reports',
            name: 'reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(
        child: Text('Page not found'),
      ),
    ),
  );
}
```

### Deep Linking Support

```dart
// lib/core/routing/deep_link_handler.dart
import 'package:go_router/go_router.dart';
import 'package:uni_links/uni_links.dart';
import 'dart:async';

class DeepLinkHandler {
  StreamSubscription? _sub;

  void initialize() {
    _handleIncomingLinks();
  }

  void _handleIncomingLinks() {
    _sub = linkStream.listen((String? link) {
      if (link != null) {
        _handleLink(link);
      }
    }, onError: (err) {
      print('Deep link error: $err');
    });
  }

  void _handleLink(String link) {
    final uri = Uri.parse(link);

    // Handle organization deep links
    if (uri.pathSegments.first == 'org') {
      final orgId = uri.pathSegments[1];
      // Switch organization and navigate
    }

    // Handle customer deep links
    if (uri.pathSegments.first == 'customer') {
      final customerId = uri.pathSegments[1];
      // Navigate to customer details
    }

    // Handle invoice deep links
    if (uri.pathSegments.first == 'invoice') {
      final invoiceId = uri.pathSegments[1];
      // Navigate to invoice details
    }
  }

  void dispose() {
    _sub?.cancel();
  }
}
```

---

## 7. Arabic-First UI Design

### RTL Configuration

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/localization/app_localizations_delegate.dart';
import 'core/routing/app_router.dart';
import 'core/themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'OmniCore MENA',
      debugShowCheckedModeBanner: false,

      // Localization
      locale: const Locale('ar', 'IQ'), // Arabic (Iraq)
      supportedLocales: const [
        Locale('ar', 'IQ'), // Arabic (Iraq)
        Locale('en', 'US'), // English (US)
      ],
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Routing
      routerConfig: router,

      // RTL support
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
    );
  }
}
```

### Arabic Text Widget

```dart
// lib/core/utils/arabic_text.dart
import 'package:flutter/material.dart';

class ArabicText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  const ArabicText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign ?? TextAlign.right,
      textDirection: TextDirection.rtl,
    );
  }
}
```

### Currency Formatter for IQD

```dart
// lib/core/utils/currency_formatter.dart
import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _numberFormat = NumberFormat('#,##0.##', 'ar_IQ');
  static final NumberFormat _englishFormat = NumberFormat('#,##0.##', 'en_US');

  static String formatIQD(
    double amount, {
    bool useArabic = true,
    bool showSymbol = true,
  }) {
    final formatter = useArabic ? _numberFormat : _englishFormat;
    final formatted = formatter.format(amount);

    if (showSymbol) {
      return useArabic ? '$formatted د.ع' : 'IQD $formatted';
    }

    return formatted;
  }

  static String formatWithSeparator(
    double amount,
    String separator,
  ) {
    final parts = amount.toString().split('.');
    final whole = parts[0];
    final decimal = parts.length > 1 ? parts[1] : '';

    final wholeWithSeparator = whole.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}$separator',
    );

    return decimal.isNotEmpty ? '$wholeWithSeparator.$decimal' : wholeWithSeparator;
  }
}
```

---

## 8. Multi-Tenant Organization Support

### Organization Context Provider

```dart
// lib/features/organization/presentation/providers/organization_context_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/organization.dart';
import '../../domain/entities/branch.dart';
import '../../domain/usecases/get_organizations_usecase.dart';
import '../../domain/usecases/get_branches_usecase.dart';

@riverpod
class OrganizationContextNotifier extends _$OrganizationContextNotifier {
  @override
  OrganizationContext build() {
    return const OrganizationContext(
      organization: null,
      branch: null,
    );
  }

  Future<void> selectOrganization(String organizationId) async {
    // Load organization details
    final getOrgUseCase = ref.read(getOrganizationUsecaseProvider);
    final orgResult = await getOrgUseCase(GetOrgParams(organizationId));

    orgResult.fold(
      (failure) => throw failure,
      (organization) {
        state = state.copyWith(organization: organization);

        // Load branches for this organization
        _loadBranches(organizationId);
      },
    );
  }

  Future<void> selectBranch(String branchId) async {
    if (state.organization == null) return;

    final getBranchUseCase = ref.read(getBranchUsecaseProvider);
    final branchResult = await getBranchUseCase(GetBranchParams(branchId));

    branchResult.fold(
      (failure) => throw failure,
      (branch) => state = state.copyWith(branch: branch),
    );
  }

  Future<void> _loadBranches(String organizationId) async {
    final getBranchesUseCase = ref.read(getBranchesUsecaseProvider);
    final branchesResult = await getBranchesUseCase(
      GetBranchesParams(organizationId),
    );

    branchesResult.fold(
      (failure) => throw failure,
      (branches) {
        // Auto-select first branch if none selected
        if (state.branch == null && branches.isNotEmpty) {
          state = state.copyWith(branch: branches.first);
        }
      },
    );
  }
}

@freezed
class OrganizationContext with _$OrganizationContext {
  const factory OrganizationContext({
    Organization? organization,
    Branch? branch,
  }) = _OrganizationContext;

  const OrganizationContext._();

  String get organizationId => organization?.id ?? '';
  String get branchId => branch?.id ?? '';
  bool get hasMultipleBranches => organization?.branches.length ?? 0 > 1;
}
```

### Organization Switcher Widget

```dart
// lib/features/organization/presentation/widgets/organization_switcher.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/organization_context_provider.dart';
import '../providers/organization_list_provider.dart';
import '../../../../core/widgets/arabic_text.dart';

class OrganizationSwitcher extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizationContext = ref.watch(organizationContextNotifierProvider);
    final organizations = ref.watch(organizationListNotifierProvider);

    return PopupMenuButton<String>(
      icon: Icon(Icons.business),
      tooltip: 'Select Organization',
      itemBuilder: (context) => organizations.map((org) {
        return PopupMenuItem<String>(
          value: org.id,
          child: Row(
            children: [
              Icon(
                org.id == organizationContext.organizationId
                    ? Icons.check_circle
                    : Icons.business,
                color: org.id == organizationContext.organizationId
                    ? Theme.of(context).primaryColor
                    : null,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ArabicText(
                      org.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (org.description != null)
                      Text(
                        org.description!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onSelected: (orgId) {
        ref.read(organizationContextNotifierProvider.notifier).selectOrganization(orgId);
      },
    );
  }
}
```

---

## 9. Role-Based UI Rendering

### Permission System

```dart
// lib/features/auth/presentation/providers/permissions_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/role.dart';
import '../../domain/entities/permission.dart';

@riverpod
class PermissionsNotifier extends _$PermissionsNotifier {
  @override
  Set<Permission> build() {
    final user = ref.watch(currentUserProvider);
    return user?.permissions ?? {};
  }

  bool hasPermission(Permission permission) {
    return state.contains(permission);
  }

  bool hasAnyPermission(List<Permission> permissions) {
    return permissions.any((p) => state.contains(p));
  }

  bool hasAllPermissions(List<Permission> permissions) {
    return permissions.every((p) => state.contains(p));
  }
}

// Permission-based widget
class PermissionGate extends ConsumerWidget {
  final Permission permission;
  final Widget child;
  final Widget? fallback;

  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPermission = ref.watch(permissionsNotifierProvider).hasPermission(permission);

    if (!hasPermission && fallback != null) {
      return fallback!;
    }

    return hasPermission ? child : const SizedBox.shrink();
  }
}

// Usage example
PermissionGate(
  permission: Permission.customersCreate,
  fallback: Icon(Icons.lock, color: Colors.grey),
  child: ElevatedButton(
    onPressed: () => _createCustomer(),
    child: ArabicText('إضافة عميل'),
  ),
)
```

---

## 10. State Persistence

### SharedPreferences Integration

```dart
// lib/shared/services/local_storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Generic getters
  T? get<T>(String key) {
    switch (T) {
      case String:
        return _prefs.getString(key) as T?;
      case int:
        return _prefs.getInt(key) as T?;
      case double:
        return _prefs.getDouble(key) as T?;
      case bool:
        return _prefs.getBool(key) as T?;
      case List<String>:
        return _prefs.getStringList(key) as T?;
      default:
        return null;
    }
  }

  // Generic setters
  Future<bool> set<T>(String key, T value) {
    switch (T) {
      case String:
        return _prefs.setString(key, value as String);
      case int:
        return _prefs.setInt(key, value as int);
      case double:
        return _prefs.setDouble(key, value as double);
      case bool:
        return _prefs.setBool(key, value as bool);
      case List<String>:
        return _prefs.setStringList(key, value as List<String>);
      default:
        return Future.value(false);
    }
  }

  Future<bool> remove(String key) => _prefs.remove(key);
  Future<bool> clear() => _prefs.clear();
}
```

### Secure Storage for Sensitive Data

```dart
// lib/shared/services/secure_storage_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  Future<void> write({
    required String key,
    required String value,
  }) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  Future<Map<String, String>> readAll() async {
    return await _storage.readAll();
  }

  Future<bool> containsKey(String key) async {
    return await _storage.containsKey(key: key);
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
```

---

## 11. Error Handling

### Global Error Handler

```dart
// lib/core/error/global_error_handler.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GlobalErrorHandler {
  static void handleError(
    Object error,
    StackTrace stackTrace,
    WidgetRef ref,
  ) {
    // Log to analytics
    // Log to crash reporting service
    // Show user-friendly error message

    if (error is NetworkException) {
      _showErrorDialog(
        ref,
        'Network Error',
        'Please check your internet connection and try again.',
      );
    } else if (error is ServerException) {
      _showErrorDialog(
        ref,
        'Server Error',
        'We encountered a server error. Please try again later.',
      );
    } else {
      _showErrorDialog(
        ref,
        'Error',
        'An unexpected error occurred. Please try again.',
      );
    }
  }

  static void _showErrorDialog(
    WidgetRef ref,
    String title,
    String message,
  ) {
    // Show error dialog
  }
}
```

### Error Widget

```dart
// lib/shared/widgets/error_state_widget.dart
import 'package:flutter/material.dart';
import '../../core/utils/arabic_text.dart';

class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorStateWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: 16),
          ArabicText(
            message,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: ArabicText('إعادة المحاولة'),
            ),
          ],
        ],
      ),
    );
  }
}
```

---

## 12. Testing Strategy

### Unit Tests

```dart
// test/features/customers/domain/usecases/get_customers_usecase_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import '../../../../lib/features/customers/domain/entities/customer.dart';
import '../../../../lib/features/customers/domain/repositories/customer_repository.dart';
import '../../../../lib/features/customers/domain/usecases/get_customers_usecase.dart';
import '../../../../lib/core/error/failures.dart';

void main() {
  late GetCustomersUseCase useCase;
  late MockCustomerRepository mockRepository;

  setUp(() {
    mockRepository = MockCustomerRepository();
    useCase = GetCustomersUseCase(mockRepository);
  });

  test('should get list of customers from repository', () async {
    // Arrange
    final customers = [
      Customer(
        id: '1',
        name: 'أحمد محمد',
        email: 'ahmad@example.com',
        phone: '+9647701234567',
        organizationId: 'org-1',
      ),
      Customer(
        id: '2',
        name: 'فاطمة علي',
        email: 'fatima@example.com',
        phone: '+9647707654321',
        organizationId: 'org-1',
      ),
    ];

    when(mockRepository.getCustomers())
        .thenAnswer((_) async => Right(customers));

    // Act
    final result = await useCase();

    // Assert
    expect(result, Right(customers));
    verify(mockRepository.getCustomers());
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    when(mockRepository.getCustomers())
        .thenAnswer((_) async => Left(ServerFailure()));

    // Act
    final result = await useCase();

    // Assert
    expect(result, Left(ServerFailure()));
    verify(mockRepository.getCustomers());
  });
}
```

### Widget Tests

```dart
// test/features/customers/presentation/screens/customers_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../lib/features/customers/presentation/screens/customers_screen.dart';
import '../../../../lib/features/customers/presentation/providers/customers_provider.dart';

void main() {
  testWidgets('should display list of customers', (WidgetTester tester) async {
    // Arrange
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Act
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: CustomersScreen(),
        ),
      ),
    );

    // Wait for data to load
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
  });
}
```

### Integration Tests

```dart
// integration_test/app_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../test_driver/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    testWidgets('complete login flow', (tester) async {
      // Start app
      appMain();

      // Wait for splash screen
      await tester.pumpAndSettle(Duration(seconds: 3));

      // Enter credentials
      await tester.enterText(
        find.byKey(Key('email_field')),
        'test@example.com',
      );

      await tester.enterText(
        find.byKey(Key('password_field')),
        'password123',
      );

      // Tap login button
      await tester.tap(find.byKey(Key('login_button')));

      // Wait for navigation to dashboard
      await tester.pumpAndSettle(Duration(seconds: 5));

      // Verify dashboard is shown
      expect(find.text('Dashboard'), findsOneWidget);
    });
  });
}
```

---

## 13. Performance Optimizations

### Widget Caching

```dart
// lib/shared/widgets/cached_network_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: width != null ? (width! * 2).toInt() : null,
      memCacheHeight: height != null ? (height! * 2).toInt() : null,
      placeholder: (context, url) => placeholder ?? CircularProgressIndicator(),
      errorWidget: (context, url, error) =>
          errorWidget ?? Icon(Icons.error),
    );
  }
}
```

### List Performance

```dart
// lib/features/customers/presentation/widgets/customer_list.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/customers_provider.dart';
import '../../../../core/widgets/arabic_text.dart';

class CustomerList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersNotifierProvider);

    return customersAsync.when(
      data: (customers) {
        if (customers.isEmpty) {
          return Center(
            child: ArabicText(
              'لا يوجد عملاء',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          );
        }

        return ListView.builder(
          itemCount: customers.length,
          itemBuilder: (context, index) {
            final customer = customers[index];
            return CustomerListItem(customer: customer);
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stack) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.refresh(customersNotifierProvider),
      ),
    );
  }
}

class CustomerListItem extends StatelessWidget {
  final Customer customer;

  const CustomerListItem({required this.customer});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(customer.name.substring(0, 1)),
        ),
        title: ArabicText(customer.name),
        subtitle: ArabicText(
          customer.email ?? customer.phone ?? '',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.pushNamed(
          context,
          '/customers/${customer.id}',
        ),
      ),
    );
  }
}
```

---

## 14. Build Configuration

### pubspec.yaml

```yaml
name: omnicore_mena
description: Business Operating System for Iraqi Businesses
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: ">=3.16.0"

dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3

  # Navigation
  go_router: ^12.1.1

  # Networking
  dio: ^5.4.0
  pretty_dio_logger: ^1.3.1

  # Local Storage
  drift: ^2.14.1
  sqlite3_flutter_libs: ^0.5.16
  path_provider: ^2.1.1
  path: ^1.8.3

  # Secure Storage
  flutter_secure_storage: ^9.0.0

  # Shared Preferences
  shared_preferences: ^2.2.2

  # UI & Theming
  google_fonts: ^6.1.0
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.0

  # Localization
  intl: ^0.18.1
  flutter_localizations:
    sdk: flutter

  # Utilities
  uuid: ^4.2.1
  connectivity_plus: ^5.0.2
  equatable: ^2.0.5
  dartz: ^0.10.1
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1

  # Error Handling
  sentry_flutter: ^7.12.0

  # Background Sync
  workmanager: ^0.5.2

  # Deep Links
  uni_links: ^0.5.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

  # Code Generation
  build_runner: ^2.4.7
  riverpod_generator: ^2.3.9
  freezed: ^2.4.6
  json_serializable: ^6.7.1
  drift_dev: ^2.14.1
  go_router_builder: ^2.3.3

  # Testing
  integration_test:
    sdk: flutter
  mockito: ^5.4.3

flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/icons/
    - assets/fonts/

  fonts:
    - family: NotoSansArabic
      fonts:
        - asset: assets/fonts/NotoSansArabic-Regular.ttf
        - asset: assets/fonts/NotoSansArabic-Bold.ttf
          weight: 700
```

### App Configuration

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.omnicore.mena">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.USE_FINGERPRINT" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC" />

    <application
        android:label="OmniCore MENA"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">

            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme" />

            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>

            <!-- Deep link support -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="omnicore" />
            </intent-filter>
        </activity>

        <service
            android:name="com.dexterous.fluttergen.AssetsAudioService"
            android:enabled="true"
            android:exported="false" />
    </application>
</manifest>
```

---

## 15. Conclusion

OmniCore MENA's Flutter architecture provides:

1. **Clean Architecture**: Separated concerns with clear boundaries
2. **Riverpod State Management**: Type-safe, reactive state management
3. **Repository Pattern**: Unified data access from multiple sources
4. **Offline-First**: SQLite with Drift for local persistence
5. **Arabic-First Design**: RTL support with Arabic typography
6. **Multi-Tenant Support**: Organization and branch context
7. **Role-Based UI**: Permission-driven rendering
8. **GoRouter Navigation**: Declarative routing with deep linking
9. **Dio HTTP Client**: Robust networking with interceptors
10. **Comprehensive Testing**: Unit, widget, and integration tests

The architecture is scalable, maintainable, and optimized for Iraq's infrastructure challenges.

**Next Steps**: Proceed to Deliverable #15 - Arabic-First Design System & Tokens
