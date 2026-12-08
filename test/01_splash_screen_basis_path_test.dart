import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:aisyiyah_smartlife/splash_screen/controllers/splashscreen_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockNotificationService mockNotif;
  late Splashscreen_controller controller;

  setUp(() {
    Get.reset();
    mockNotif = MockNotificationService();
    when(() => mockNotif.checkTerminatedNotification()).thenAnswer((_) async {});
    controller = Splashscreen_controller(notificationService: mockNotif);
  });

  tearDown(() => Get.reset());

  group('01. Splashscreen_controller._checkLoginStatus() — V(G)=3', () {
    testWidgets('TC-SPL-01 [Path 1: 1→2→3→4→7] isLoggedIn=true & email!=null → HOME',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'isLoggedIn': true,
        'email': 'kader@aisyiyah.org',
      });
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SPLASHSCREEN));

      await controller.checkLoginStatusForTest();
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.HOME);
      verify(() => mockNotif.checkTerminatedNotification()).called(1);
    });

    testWidgets('TC-SPL-02 [Path 2: 1→2→3→5→7] isLoggedIn=true & email==null (Tamu) → MY_QURAN',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'isLoggedIn': true,
      });
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SPLASHSCREEN));

      await controller.checkLoginStatusForTest();
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.MY_QURAN);
      verifyNever(() => mockNotif.checkTerminatedNotification());
    });

    testWidgets('TC-SPL-03 [Path 3: 1→2→6→7] isLoggedIn=false → LOGIN',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'isLoggedIn': false,
      });
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SPLASHSCREEN));

      await controller.checkLoginStatusForTest();
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.LOGIN);
      verifyNever(() => mockNotif.checkTerminatedNotification());
    });
  });
}
