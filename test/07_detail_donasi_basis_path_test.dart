import 'dart:async';

import 'package:aisyiyah_smartlife/donasi/controllers/DetailDonasi_controller.dart';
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
  late DetailDonasi_controller controller;
  String? openedUrl;
  String? openedName;
  double? openedAmount;

  setUp(() {
    Get.reset();
    openedUrl = null;
    openedName = null;
    openedAmount = null;

    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockFunctions = MockFunctionsClient();

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockSupabase.functions).thenReturn(mockFunctions);

    controller = DetailDonasi_controller(
      supabaseClient: mockSupabase,
      donasiId: 'D-001',
      openWebView: (url, name, amount) {
        openedUrl = url;
        openedName = name;
        openedAmount = amount;
      },
    );
  });

  tearDown(() => Get.reset());

  group('12. DetailDonasi_controller.bayarDonasi() — V(G)=7', () {
    testWidgets('TC-DBD-01 [Path 1: 1→2→13] Belum login', (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(null);

      await controller.bayarDonasi();
      await tester.pump();

      expect(find.text('Login Diperlukan'), findsOneWidget);
      verifyNever(() => mockFunctions.invoke(any(), body: any(named: 'body')));
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DBD-02 [Path 2: 1→3→13] data.value == null',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      controller.data.value = null;

      await controller.bayarDonasi();
      await tester.pump();

      expect(controller.isPaying.value, isFalse);
      verifyNever(() => mockFunctions.invoke(any(), body: any(named: 'body')));
    });

    testWidgets('TC-DBD-03 [Path 3: 1→3→4→5→6→13] Nominal bebas < Rp10.000',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      controller.data.value = {
        'id': 'D-001',
        'nama': 'Infaq Bencana',
        'fix_amount': false,
      };
      controller.nominalController.text = '5000';

      await controller.bayarDonasi();
      await tester.pump();

      expect(find.text('Nominal Kurang'), findsOneWidget);
      expect(find.text('Minimal donasi adalah Rp 10.000'), findsOneWidget);
      verifyNever(() => mockFunctions.invoke(any(), body: any(named: 'body')));
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DBD-04 [Path 4: 1→3→4→5→8→9→10→12→13] Nominal bebas >= Rp10.000 sukses → WebView',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      controller.data.value = {
        'id': 'D-001',
        'nama': 'Infaq Bencana',
        'fix_amount': false,
      };
      controller.nominalController.text = 'Rp 20.000';
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                status: 200,
                data: {'invoice_url': 'https://checkout.xendit.co/inv-20k'},
              ));

      await controller.bayarDonasi();
      await tester.pump();

      expect(openedUrl, 'https://checkout.xendit.co/inv-20k');
      expect(openedName, 'Infaq Bencana');
      expect(openedAmount, 20000);
      expect(controller.isPaying.value, isFalse);
    });

    testWidgets('TC-DBD-05 [Path 5: 1→3→4→7→8→9→10→12→13] Nominal tetap (fix_amount=true) sukses → WebView',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      controller.data.value = {
        'id': 'D-001',
        'nama': 'Paket Sembako',
        'fix_amount': true,
        'nominal': 50000,
      };
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                status: 200,
                data: {'invoice_url': 'https://checkout.xendit.co/inv-50k'},
              ));

      await controller.bayarDonasi();
      await tester.pump();

      expect(openedUrl, 'https://checkout.xendit.co/inv-50k');
      expect(openedAmount, 50000);
      expect(controller.isPaying.value, isFalse);
    });

    testWidgets('TC-DBD-06 [Path 6: 1→3→4→5→8→9→11→12→13] Server status 500 / resData[error] != null',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      controller.data.value = {
        'id': 'D-001',
        'nama': 'Infaq Bencana',
        'fix_amount': false,
      };
      controller.nominalController.text = '15000';
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenAnswer((_) async => FunctionResponse(
                status: 500,
                data: {'error': 'Internal Server Error'},
              ));

      await controller.bayarDonasi();
      await tester.pump();

      expect(find.textContaining('Internal Server Error'), findsOneWidget);
      expect(openedUrl, isNull);
      expect(controller.isPaying.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DBD-07 [Path 7: 1→3→4→5→8→11→12→13] TimeoutException / error jaringan saat invoke',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      controller.data.value = {
        'id': 'D-001',
        'nama': 'Infaq Bencana',
        'fix_amount': false,
      };
      controller.nominalController.text = '15000';
      when(() => mockFunctions.invoke('xendit-payment', body: any(named: 'body')))
          .thenThrow(TimeoutException('Connection timed out'));

      await controller.bayarDonasi();
      await tester.pump();

      expect(find.textContaining('Gagal memproses pembayaran'), findsOneWidget);
      expect(openedUrl, isNull);
      expect(controller.isPaying.value, isFalse);
      await flushGetXTimers(tester);
    });
  });
}
