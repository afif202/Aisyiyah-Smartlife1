import 'dart:async';

import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/donasi/controllers/Donasi_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockSupabaseClient mockSupabase;
  late MockGoTrueClient mockAuth;
  late MockFunctionsClient mockFunctions;
  late MockAnalyticsService mockAnalytics;
  late FakeHiveBox fakeBox;
  String? openedUrl;
  String? openedName;
  double? openedAmount;
  bool dialogOpened = false;

  Donasi_controller buildController({double dialogSubmitAmount = 25000}) {
    return Donasi_controller(
      supabaseClient: mockSupabase,
      cacheBox: fakeBox,
      openWebView: (url, name, amount) {
        openedUrl = url;
        openedName = name;
        openedAmount = amount;
      },
      showNominalDialog: (namaDonasi, onSubmitted) {
        dialogOpened = true;
        onSubmitted(dialogSubmitAmount);
      },
    );
  }

  setUp(() {
    Get.reset();
    openedUrl = null;
    openedName = null;
    openedAmount = null;
    dialogOpened = false;

    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockFunctions = MockFunctionsClient();
    mockAnalytics = MockAnalyticsService();
    fakeBox = FakeHiveBox();

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockSupabase.functions).thenReturn(mockFunctions);
    when(() => mockAnalytics.logClickDonation(any(), any())).thenAnswer((_) async {});
    Get.put<AnalyticsService>(mockAnalytics);
  });

  tearDown(() => Get.reset());

  group('10. Donasi_controller.checkPimpinanStatus() — V(G)=5', () {
    test('TC-DRL-01 [Path 1: 1→7] currentUser == null (Tamu)', () async {
      final controller = buildController();
      when(() => mockAuth.currentUser).thenReturn(null);

      await controller.checkPimpinanStatus();

      expect(controller.isPimpinan.value, isFalse);
      verifyNever(() => mockSupabase.from('profiles'));
    });

    test('TC-DRL-02 [Path 2: 1→2→6→7] Error query profiles', () async {
      final controller = buildController();
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(error: Exception('DB down')),
      );

      await controller.checkPimpinanStatus();

      expect(controller.isPimpinan.value, isFalse);
    });

    test('TC-DRL-03 [Path 3: 1→2→3→7] response == null / role == null',
        () async {
      final controller = buildController();
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: {'role': null}),
      );

      await controller.checkPimpinanStatus();

      expect(controller.isPimpinan.value, isFalse);
    });

    test('TC-DRL-04 [Path 4: 1→2→3→4→7] Role Anggota (bukan pimpinan)',
        () async {
      final controller = buildController();
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: {
          'role': {'tipe': 'Anggota'},
        }),
      );

      await controller.checkPimpinanStatus();

      expect(controller.isPimpinan.value, isFalse);
    });

    test('TC-DRL-05 [Path 5: 1→2→3→4→5→7] Role Pimpinan Daerah → isPimpinan=true',
        () async {
      final controller = buildController();
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: {
          'role': {'tipe': 'Pimpinan Daerah'},
        }),
      );

      await controller.checkPimpinanStatus();

      expect(controller.isPimpinan.value, isTrue);
    });
  });

  group('11. Donasi_controller.processPayment() & _executePaymentToApi() — V(G)=7',
      () {
    testWidgets('TC-DPY-01 [Path 1: 1→2→13] Belum login → Akses Ditolak',
        (tester) async {
      final controller = buildController();
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(null);

      controller.processPayment({'id': 'D1', 'nama': 'Infaq', 'fix_amount': true});
      await tester.pump();

      expect(find.text('Akses Ditolak'), findsOneWidget);
      verifyNever(() => mockFunctions.invoke(any(), body: any(named: 'body')));
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DPY-02 [Path 2: 1→3→4→6→7→8→9→13] Fix amount sukses → buka WebView',
        (tester) async {
      final controller = buildController();
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                status: 200,
                data: {'invoice_url': 'https://checkout.xendit.co/inv-fix'},
              ));

      controller.processPayment({
        'id': 'D1',
        'nama': 'Infaq Masjid',
        'fix_amount': true,
        'nominal': 50000,
      });
      await tester.pumpAndSettle();

      expect(openedUrl, 'https://checkout.xendit.co/inv-fix');
      expect(openedName, 'Infaq Masjid');
      expect(openedAmount, 50000);
      verify(() => mockAnalytics.logClickDonation('D1', 'Infaq Masjid')).called(1);
    });

    testWidgets('TC-DPY-03 [Path 3: 1→3→5→6→7→8→9→13] Nominal bebas via dialog sukses → buka WebView',
        (tester) async {
      final controller = buildController(dialogSubmitAmount: 25000);
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                status: 200,
                data: {'invoice_url': 'https://checkout.xendit.co/inv-free'},
              ));

      controller.processPayment({
        'id': 'D2',
        'nama': 'Sedekah Subuh',
        'fix_amount': false,
      });
      await tester.pumpAndSettle();

      expect(dialogOpened, isTrue);
      expect(openedUrl, 'https://checkout.xendit.co/inv-free');
      expect(openedAmount, 25000);
    });

    testWidgets('TC-DPY-04 [Path 4: 1→3→4→6→7→8→13] Respons sukses tapi invoice_url == null',
        (tester) async {
      final controller = buildController();
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(status: 200, data: {}));

      controller.processPayment({
        'id': 'D1',
        'nama': 'Infaq Masjid',
        'fix_amount': true,
        'nominal': 50000,
      });
      await tester.pumpAndSettle();

      expect(openedUrl, isNull);
      expect(Get.isDialogOpen, isFalse);
    });

    testWidgets('TC-DPY-05 [Path 5: 1→3→4→6→7→10→12→13] resData[error] != null (dialog sudah tertutup)',
        (tester) async {
      final controller = buildController();
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                status: 200,
                data: {'error': 'Xendit API 500'},
              ));

      controller.processPayment({
        'id': 'D1',
        'nama': 'Infaq Masjid',
        'fix_amount': true,
        'nominal': 50000,
      });
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('Xendit API 500'), findsOneWidget);
      expect(openedUrl, isNull);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DPY-06 [Path 6: 1→3→4→6→10→11→12→13] TimeoutException saat dialog loading terbuka',
        (tester) async {
      final controller = buildController();
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      final completer = Completer<FunctionResponse>();
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) => completer.future);

      controller.processPayment({
        'id': 'D1',
        'nama': 'Infaq Masjid',
        'fix_amount': true,
        'nominal': 50000,
      });
      await tester.pump(); // dialog terbuka
      expect(Get.isDialogOpen, isTrue);

      completer.completeError(TimeoutException('Network timeout'));
      await tester.pump();
      await tester.pump();

      expect(Get.isDialogOpen, isFalse);
      expect(find.text('Gagal'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DPY-07 [Path 7: 1→3→4→6→10→12→13] FunctionException 500 tanpa dialog terbuka',
        (tester) async {
      final controller = buildController();
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      final completer = Completer<FunctionResponse>();
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) => completer.future);

      controller.processPayment({
        'id': 'D1',
        'nama': 'Infaq Masjid',
        'fix_amount': true,
        'nominal': 50000,
      });
      await tester.pump();
      // Simulasi dialog tertutup lebih dulu sebelum error diterima
      if (Get.isDialogOpen ?? false) Get.back();
      await tester.pump();
      expect(Get.isDialogOpen, isFalse);

      completer.completeError(FunctionException(status: 500, details: 'Server Error'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Gagal'), findsOneWidget);
      await flushGetXTimers(tester);
    });
  });
}
