import 'dart:async';

import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/core/services/notification/NotificationService.dart';
import 'package:aisyiyah_smartlife/data/services/google_auth_service.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================================
// MOCKS (mocktail)
// ============================================================================
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockFunctionsClient extends Mock implements FunctionsClient {}

class MockSupabaseStorageClient extends Mock implements SupabaseStorageClient {}

class MockStorageFileApi extends Mock implements StorageFileApi {}

class MockGoogleAuthService extends Mock implements GoogleAuthService {}

class MockNotificationService extends Mock implements NotificationService {}

class MockAnalyticsService extends GetxService
    with Mock
    implements AnalyticsService {}

// ============================================================================
// FAKE CONNECTIVITY SERVICE
// ============================================================================
class FakeConnectivityService extends GetxService implements ConnectivityService {
  @override
  final RxBool isConnected;

  FakeConnectivityService({bool initialConnected = true})
      : isConnected = initialConnected.obs;

  @override
  Future<bool> waitConnected({int timeoutSeconds = 2}) async => isConnected.value;
}

// ============================================================================
// FAKE IN-MEMORY HIVE BOX
// ============================================================================
class FakeHiveBox extends Fake implements Box {
  final Map<dynamic, dynamic> store = {};

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) {
    return store.containsKey(key) ? store[key] : defaultValue;
  }

  @override
  Future<void> put(dynamic key, dynamic value) async {
    store[key] = value;
  }

  @override
  bool containsKey(dynamic key) => store.containsKey(key);
}

// ============================================================================
// FAKE POSTGREST / SUPABASE QUERY BUILDERS
// ============================================================================
class FakePostgrestTransformBuilder<T> extends Fake
    implements PostgrestTransformBuilder<T> {
  final T? _result;
  final Object? _error;

  FakePostgrestTransformBuilder({T? result, Object? error})
      : _result = result,
        _error = error;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    if (_error != null) {
      return Future<T>.error(_error).then(onValue, onError: onError);
    }
    return Future<T>.value(_result as T).then(onValue, onError: onError);
  }

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) {
    if (_error != null) return Future<T>.error(_error);
    return Future<T>.value(_result as T).timeout(timeLimit, onTimeout: onTimeout);
  }
}

class FakePostgrestFilterBuilder<T> extends Fake
    implements PostgrestFilterBuilder<T> {
  final dynamic _listResult;
  final Map<String, dynamic>? _singleResult;
  final Object? _error;
  final List<String> recordedOrFilters = [];

  FakePostgrestFilterBuilder({
    dynamic listResult,
    Map<String, dynamic>? singleResult,
    Object? error,
  })  : _listResult = listResult,
        _singleResult = singleResult,
        _error = error;

  @override
  PostgrestFilterBuilder<T> eq(String column, Object value) => this;

  @override
  PostgrestFilterBuilder<T> or(String filters, {String? referencedTable}) {
    recordedOrFilters.add(filters);
    return this;
  }

  @override
  PostgrestTransformBuilder<T> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    return FakePostgrestTransformBuilder<T>(
      result: _listResult as T?,
      error: _error,
    );
  }

  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() {
    return FakePostgrestTransformBuilder<PostgrestMap?>(
      result: _singleResult,
      error: _error,
    );
  }

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    if (_error != null) {
      return FakePostgrestTransformBuilder<PostgrestMap>(error: _error);
    }
    return FakePostgrestTransformBuilder<PostgrestMap>(
      result: _singleResult ?? <String, dynamic>{},
    );
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    if (_error != null) {
      return Future<T>.error(_error).then(onValue, onError: onError);
    }
    return Future<T>.value(_listResult as T).then(onValue, onError: onError);
  }

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) {
    if (_error != null) return Future<T>.error(_error);
    return Future<T>.value(_listResult as T)
        .timeout(timeLimit, onTimeout: onTimeout);
  }
}

class FakeSupabaseQueryBuilder extends Fake implements SupabaseQueryBuilder {
  final List<Map<String, dynamic>> listResult;
  final Map<String, dynamic>? singleResult;
  final Object? error;
  final List<String> recordedOrFilters = [];
  int insertCalls = 0;
  int updateCalls = 0;
  Map<dynamic, dynamic>? lastPayload;

  FakeSupabaseQueryBuilder({
    this.listResult = const [],
    this.singleResult,
    this.error,
  });

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    final fb = FakePostgrestFilterBuilder<PostgrestList>(
      listResult: listResult,
      singleResult: singleResult,
      error: error,
    );
    return _OrTrackingFilterBuilder(fb, recordedOrFilters);
  }

  @override
  PostgrestFilterBuilder<dynamic> update(
    Map<dynamic, dynamic> values, {
    CountOption? count,
  }) {
    updateCalls++;
    lastPayload = values;
    return FakePostgrestFilterBuilder<dynamic>(
      listResult: <dynamic>[],
      error: error,
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> insert(
    Object values, {
    bool defaultToNull = true,
    CountOption? count,
  }) {
    insertCalls++;
    if (values is Map) lastPayload = values;
    return FakePostgrestFilterBuilder<dynamic>(
      listResult: <dynamic>[],
      error: error,
    );
  }
}

class _OrTrackingFilterBuilder extends Fake
    implements PostgrestFilterBuilder<PostgrestList> {
  final FakePostgrestFilterBuilder<PostgrestList> _inner;
  final List<String> _sink;

  _OrTrackingFilterBuilder(this._inner, this._sink);

  @override
  PostgrestFilterBuilder<PostgrestList> eq(String column, Object value) => this;

  @override
  PostgrestFilterBuilder<PostgrestList> or(
    String filters, {
    String? referencedTable,
  }) {
    _sink.add(filters);
    return _inner.or(filters, referencedTable: referencedTable);
  }

  @override
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) =>
      _inner.order(
        column,
        ascending: ascending,
        nullsFirst: nullsFirst,
        referencedTable: referencedTable,
      );

  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() => _inner.maybeSingle();

  @override
  PostgrestTransformBuilder<PostgrestMap> single() => _inner.single();

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) =>
      _inner.then(onValue, onError: onError);

  @override
  Future<PostgrestList> timeout(
    Duration timeLimit, {
    FutureOr<PostgrestList> Function()? onTimeout,
  }) =>
      _inner.timeout(timeLimit, onTimeout: onTimeout);
}

// ============================================================================
// TEST HELPERS
// ============================================================================
User makeFakeUser({
  String id = 'user-123',
  String email = 'kader@aisyiyah.org',
}) {
  return User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
    email: email,
  );
}

Widget createTestApp({String initialRoute = Routes.LOGIN}) {
  return GetMaterialApp(
    initialRoute: initialRoute,
    getPages: [
      GetPage(
        name: Routes.SPLASHSCREEN,
        page: () => const Scaffold(body: Text('Splash Page')),
      ),
      GetPage(
        name: Routes.LOGIN,
        page: () => const Scaffold(body: Text('Login Page')),
      ),
      GetPage(
        name: Routes.SIGNUP,
        page: () => const Scaffold(body: Text('SignUp Page')),
      ),
      GetPage(
        name: Routes.FORGOT_PASSWORD,
        page: () => const Scaffold(body: Text('Forgot Password Page')),
      ),
      GetPage(
        name: Routes.VERIFY_OTP,
        page: () => const Scaffold(body: Text('Verify OTP Page')),
      ),
      GetPage(
        name: Routes.RESET_PASSWORD,
        page: () => const Scaffold(body: Text('Reset Password Page')),
      ),
      GetPage(
        name: Routes.HOME,
        page: () => const Scaffold(body: Text('Home Page')),
      ),
      GetPage(
        name: Routes.MY_QURAN,
        page: () => const Scaffold(body: Text('MyQuran Page')),
      ),
      GetPage(
        name: Routes.DONASI,
        page: () => const Scaffold(body: Text('Donasi Page')),
      ),
      GetPage(
        name: Routes.PROFILE,
        page: () => const Scaffold(body: Text('Profile Page')),
      ),
    ],
  );
}

Future<void> flushGetXTimers(WidgetTester tester) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}
