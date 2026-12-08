import 'dart:async';

import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/profile/controllers/Profile_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockSupabaseClient mockSupabase;
  late MockGoTrueClient mockAuth;
  late MockNotificationService mockNotif;
  late MockAnalyticsService mockAnalytics;
  late FakeConnectivityService fakeConn;
  late FakeHiveBox fakeBox;
  late Profile_controller controller;

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({'isLoggedIn': true, 'email': 'a@b.com'});
    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockNotif = MockNotificationService();
    mockAnalytics = MockAnalyticsService();
    fakeConn = FakeConnectivityService(initialConnected: true);
    fakeBox = FakeHiveBox();

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockAnalytics.logLogout()).thenAnswer((_) async {});
    when(() => mockNotif.unsubscribeFromAllTopics()).thenAnswer((_) async {});

    Get.put<ConnectivityService>(fakeConn);
    Get.put<AnalyticsService>(mockAnalytics);

    controller = Profile_controller(
      supabaseClient: mockSupabase,
      notificationService: mockNotif,
      cacheBox: fakeBox,
    );
  });

  tearDown(() => Get.reset());

  group('08. Profile_controller.fetchLayananData() — V(G)=13', () {
    test('TC-PRF-01 [Path 1: 1→24] Offline', () async {
      fakeConn.isConnected.value = false;
      controller.userRantingId = 'R1';

      await controller.fetchLayananData();

      verifyNever(() => mockSupabase.from('layanan'));
    });

    test('TC-PRF-02 [Path 2: 1→2→4→6→8→10→11→24] Semua ID lokasi null (conditions.isEmpty)',
        () async {
      await controller.fetchLayananData();

      verifyNever(() => mockSupabase.from('layanan'));
    });

    test('TC-PRF-03 [Path 3: 1→2→3→4→6→8→10→12→23→24] Timeout/Error saat query layanan',
        () async {
      controller.userRantingId = 'R1';
      when(() => mockSupabase.from('layanan')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(error: TimeoutException('timeout')),
      );

      await controller.fetchLayananData();

      expect(fakeBox.containsKey('layanan_data'), isFalse);
    });

    test('TC-PRF-04 [Path 4: 1→2→3→4→6→8→10→12→13→22→24] Filter Ranting, hasil kosong []',
        () async {
      controller.userRantingId = 'R1';
      final qb = FakeSupabaseQueryBuilder(listResult: []);
      when(() => mockSupabase.from('layanan')).thenAnswer((_) => qb);

      await controller.fetchLayananData();

      expect(qb.recordedOrFilters.single, 'ranting_id.eq.R1');
      expect(fakeBox.containsKey('layanan_data'), isTrue);
    });

    test('TC-PRF-05 [Path 5: 1→2→4→5→6→8→10→12→13→22→24] Filter Cabang, hasil kosong []',
        () async {
      controller.userCabangId = 'C1';
      final qb = FakeSupabaseQueryBuilder(listResult: []);
      when(() => mockSupabase.from('layanan')).thenAnswer((_) => qb);

      await controller.fetchLayananData();

      expect(qb.recordedOrFilters.single, 'and(cabang_id.eq.C1,ranting_id.is.null)');
    });

    test('TC-PRF-06 [Path 6: 1→2→4→6→7→8→10→12→13→22→24] Filter Daerah, hasil kosong []',
        () async {
      controller.userDaerahId = 'D1';
      final qb = FakeSupabaseQueryBuilder(listResult: []);
      when(() => mockSupabase.from('layanan')).thenAnswer((_) => qb);

      await controller.fetchLayananData();

      expect(qb.recordedOrFilters.single, 'and(daerah_id.eq.D1,cabang_id.is.null)');
    });

    test('TC-PRF-07 [Path 7: 1→2→4→6→8→9→10→12→13→22→24] Filter Wilayah, hasil kosong []',
        () async {
      controller.userWilayahId = 'W1';
      final qb = FakeSupabaseQueryBuilder(listResult: []);
      when(() => mockSupabase.from('layanan')).thenAnswer((_) => qb);

      await controller.fetchLayananData();

      expect(qb.recordedOrFilters.single, 'and(wilayah_id.eq.W1,daerah_id.is.null)');
    });

    test('TC-PRF-08 [Path 8: 1→2→3→4→5→6→8→10→12→13→22→24] Kombinasi multi-level (Ranting + Cabang)',
        () async {
      controller.userRantingId = 'R1';
      controller.userCabangId = 'C1';
      final qb = FakeSupabaseQueryBuilder(listResult: []);
      when(() => mockSupabase.from('layanan')).thenAnswer((_) => qb);

      await controller.fetchLayananData();

      expect(
        qb.recordedOrFilters.single,
        'ranting_id.eq.R1,and(cabang_id.eq.C1,ranting_id.is.null)',
      );
    });

    test('TC-PRF-09 [Path 9: ...→13→14→15→13→22→24] Grouping item Ranting',
        () async {
      controller.userRantingId = 'R1';
      when(() => mockSupabase.from('layanan')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(listResult: [
          {'id': 1, 'nama': 'Layanan Ranting', 'ranting_id': 'R1'},
        ]),
      );

      await controller.fetchLayananData();

      expect(controller.layananRantingList.length, 1);
      expect(controller.layananCabangList, isEmpty);
    });

    test('TC-PRF-10 [Path 10: ...→13→14→16→17→13→22→24] Grouping item Cabang',
        () async {
      controller.userCabangId = 'C1';
      when(() => mockSupabase.from('layanan')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(listResult: [
          {'id': 2, 'nama': 'Layanan Cabang', 'cabang_id': 'C1'},
        ]),
      );

      await controller.fetchLayananData();

      expect(controller.layananCabangList.length, 1);
    });

    test('TC-PRF-11 [Path 11: ...→13→14→16→18→19→13→22→24] Grouping item Daerah',
        () async {
      controller.userDaerahId = 'D1';
      when(() => mockSupabase.from('layanan')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(listResult: [
          {'id': 3, 'nama': 'Layanan Daerah', 'daerah_id': 'D1'},
        ]),
      );

      await controller.fetchLayananData();

      expect(controller.layananDaerahList.length, 1);
    });

    test('TC-PRF-12 [Path 12: ...→13→14→16→18→20→21→13→22→24] Grouping item Wilayah',
        () async {
      controller.userWilayahId = 'W1';
      when(() => mockSupabase.from('layanan')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(listResult: [
          {'id': 4, 'nama': 'Layanan Wilayah', 'wilayah_id': 'W1'},
        ]),
      );

      await controller.fetchLayananData();

      expect(controller.layananWilayahList.length, 1);
    });

    test('TC-PRF-13 [Path 13: ...→13→14→16→18→20→13→22→24] Item tanpa kolom ID lokasi',
        () async {
      controller.userWilayahId = 'W1';
      when(() => mockSupabase.from('layanan')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(listResult: [
          {'id': 5, 'nama': 'Layanan Tanpa Lokasi'},
        ]),
      );

      await controller.fetchLayananData();

      expect(controller.layananRantingList, isEmpty);
      expect(controller.layananCabangList, isEmpty);
      expect(controller.layananDaerahList, isEmpty);
      expect(controller.layananWilayahList, isEmpty);
      expect(fakeBox.containsKey('layanan_data'), isTrue);
    });
  });

  group('09. Profile_controller.handleLogout() — V(G)=2', () {
    testWidgets('TC-LGO-01 [Path 1: 1→2→3→5→6] Logout sukses → LOGIN',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.PROFILE));
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await controller.handleLogout();
      await tester.pump();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isLoggedIn'), isNull);
      expect(Get.currentRoute, Routes.LOGIN);
      expect(controller.isLoading.value, isFalse);
      verify(() => mockAnalytics.logLogout()).called(1);
      verify(() => mockNotif.unsubscribeFromAllTopics()).called(1);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGO-02 [Path 2: 1→2→4→5→6] Gagal/Exception saat logout',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.PROFILE));
      when(() => mockAuth.signOut()).thenThrow(Exception('Network error'));

      await controller.handleLogout();
      await tester.pump();

      expect(find.textContaining('Gagal logout'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });
  });
}
