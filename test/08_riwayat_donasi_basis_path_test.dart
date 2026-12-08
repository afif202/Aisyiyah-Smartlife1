import 'package:aisyiyah_smartlife/donasi/controllers/RiwayatDonasi_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockSupabaseClient mockSupabase;
  late RiwayatDonasi_controller controller;
  String? openedUrl;

  setUp(() {
    Get.reset();
    openedUrl = null;
    mockSupabase = MockSupabaseClient();
    controller = RiwayatDonasi_controller(
      supabaseClient: mockSupabase,
      openWebView: (url) => openedUrl = url,
    );
  });

  tearDown(() => Get.reset());

  group('13. RiwayatDonasi_controller.continuePayment() — V(G)=2', () {
    testWidgets('TC-DRW-01 [Path 1: 1→2→4] Link pembayaran valid → buka WebView',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));

      controller.continuePayment('https://checkout.xendit.co/v2/pending-123');
      await tester.pump();

      expect(openedUrl, 'https://checkout.xendit.co/v2/pending-123');
    });

    testWidgets('TC-DRW-02 [Path 2: 1→3→4] Link pembayaran null/kosong → snackbar gagal',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));

      controller.continuePayment('');
      await tester.pump();

      expect(openedUrl, isNull);
      expect(find.text('Link pembayaran tidak valid atau kadaluarsa'), findsOneWidget);
      await flushGetXTimers(tester);
    });
  });
}
