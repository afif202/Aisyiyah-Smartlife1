import 'dart:async';

import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/forgot_password/controllers/forgot_password_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockSupabaseClient mockSupabase;
  late MockGoTrueClient mockAuth;
  late MockAnalyticsService mockAnalytics;
  late FakeConnectivityService fakeConn;
  late ForgotPasswordController controller;

  setUpAll(() {
    registerFallbackValue(OtpType.recovery);
    registerFallbackValue(UserAttributes());
  });

  setUp(() {
    Get.reset();
    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockAnalytics = MockAnalyticsService();
    fakeConn = FakeConnectivityService(initialConnected: true);

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockAnalytics.logCustomEvent(any(), any())).thenAnswer((_) async {});
    Get.put<ConnectivityService>(fakeConn);
    Get.put<AnalyticsService>(mockAnalytics);

    controller = ForgotPasswordController(supabaseClient: mockSupabase);
  });

  tearDown(() => Get.reset());

  group('05. ForgotPasswordController.sendOtpCode() — V(G)=5', () {
    testWidgets('TC-FGP-01 [Path 1: 1→2→10] Offline', (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.FORGOT_PASSWORD));
      fakeConn.isConnected.value = false;

      await controller.sendOtpCode();
      await tester.pump();

      expect(find.text('Offline'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-FGP-02 [Path 2: 1→3→4→10] Email kosong / tidak valid',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.FORGOT_PASSWORD));
      controller.emailController.text = 'bukan-email';

      await controller.sendOtpCode();
      await tester.pump();

      expect(find.text('Masukkan email yang valid'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-FGP-03 [Path 3: 1→3→5→6→9→10] Kirim OTP sukses → VERIFY_OTP',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.FORGOT_PASSWORD));
      controller.emailController.text = 'user@aisyiyah.org';
      when(() => mockAuth.resetPasswordForEmail('user@aisyiyah.org'))
          .thenAnswer((_) async {});

      await controller.sendOtpCode();
      await tester.pump();

      expect(Get.currentRoute, Routes.VERIFY_OTP);
      expect(controller.isLoading.value, isFalse);
      verify(() => mockAnalytics.logCustomEvent('forgot_password_request', any())).called(1);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-FGP-04 [Path 4: 1→3→5→7→9→10] AuthException saat kirim OTP',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.FORGOT_PASSWORD));
      controller.emailController.text = 'user@aisyiyah.org';
      when(() => mockAuth.resetPasswordForEmail('user@aisyiyah.org'))
          .thenThrow(const AuthException('Rate limit exceeded'));

      await controller.sendOtpCode();
      await tester.pump();

      expect(find.text('Rate limit exceeded'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-FGP-05 [Path 5: 1→3→5→8→9→10] TimeoutException saat kirim OTP',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.FORGOT_PASSWORD));
      controller.emailController.text = 'user@aisyiyah.org';
      when(() => mockAuth.resetPasswordForEmail('user@aisyiyah.org'))
          .thenThrow(TimeoutException('timeout'));

      await controller.sendOtpCode();
      await tester.pump();

      expect(find.text('Terjadi kesalahan sistem'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });
  });

  group('06. ForgotPasswordController.verifyOtpCode() — V(G)=6', () {
    testWidgets('TC-OTP-01 [Path 1: 1→2→11] Offline', (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.VERIFY_OTP));
      fakeConn.isConnected.value = false;

      await controller.verifyOtpCode();
      await tester.pump();

      expect(find.text('Offline'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-OTP-02 [Path 2: 1→3→4→11] Format OTP tidak valid',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.VERIFY_OTP));
      controller.otpController.text = '12AB';

      await controller.verifyOtpCode();
      await tester.pump();

      expect(find.textContaining('Kode OTP harus berupa angka'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-OTP-03 [Path 3: 1→3→5→6→7→10→11] OTP valid (session != null) → RESET_PASSWORD',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.VERIFY_OTP));
      controller.emailController.text = 'user@aisyiyah.org';
      controller.otpController.text = '123456';
      final fakeSession = Session(
        accessToken: 'tok',
        tokenType: 'bearer',
        user: makeFakeUser(),
      );
      when(() => mockAuth.verifyOTP(
            email: 'user@aisyiyah.org',
            token: '123456',
            type: OtpType.recovery,
          )).thenAnswer((_) async => AuthResponse(session: fakeSession, user: makeFakeUser()));

      await controller.verifyOtpCode();
      await tester.pump();

      expect(Get.currentRoute, Routes.RESET_PASSWORD);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-OTP-04 [Path 4: 1→3→5→6→10→11] Respons session == null (silent fail)',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.VERIFY_OTP));
      controller.emailController.text = 'user@aisyiyah.org';
      controller.otpController.text = '123456';
      when(() => mockAuth.verifyOTP(
            email: 'user@aisyiyah.org',
            token: '123456',
            type: OtpType.recovery,
          )).thenAnswer((_) async => AuthResponse(session: null));

      await controller.verifyOtpCode();
      await tester.pump();

      expect(Get.currentRoute, Routes.VERIFY_OTP);
      expect(controller.isLoading.value, isFalse);
    });

    testWidgets('TC-OTP-05 [Path 5: 1→3→5→8→10→11] AuthException (OTP salah/expired)',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.VERIFY_OTP));
      controller.emailController.text = 'user@aisyiyah.org';
      controller.otpController.text = '999999';
      when(() => mockAuth.verifyOTP(
            email: 'user@aisyiyah.org',
            token: '999999',
            type: OtpType.recovery,
          )).thenThrow(const AuthException('Token has expired'));

      await controller.verifyOtpCode();
      await tester.pump();

      expect(find.text('OTP Salah'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-OTP-06 [Path 6: 1→3→5→9→10→11] TimeoutException saat verifikasi OTP',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.VERIFY_OTP));
      controller.emailController.text = 'user@aisyiyah.org';
      controller.otpController.text = '123456';
      when(() => mockAuth.verifyOTP(
            email: 'user@aisyiyah.org',
            token: '123456',
            type: OtpType.recovery,
          )).thenThrow(TimeoutException('timeout'));

      await controller.verifyOtpCode();
      await tester.pump();

      expect(find.text('Gagal memverifikasi OTP'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });
  });

  group('07. ForgotPasswordController.createNewPassword() — V(G)=6', () {
    testWidgets('TC-RST-01 [Path 1: 1→2→12] Offline', (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.RESET_PASSWORD));
      fakeConn.isConnected.value = false;

      await controller.createNewPassword();
      await tester.pump();

      expect(find.text('Offline'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-RST-02 [Path 2: 1→3→4→12] Password lemah', (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.RESET_PASSWORD));
      controller.passwordController.text = 'abc123';

      await controller.createNewPassword();
      await tester.pump();

      expect(find.textContaining('Password minimal 8 karakter'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-RST-03 [Path 3: 1→3→5→6→12] Konfirmasi password berbeda',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.RESET_PASSWORD));
      controller.passwordController.text = 'Baru1234';
      controller.confirmPasswordController.text = 'Beda1234';

      await controller.createNewPassword();
      await tester.pump();

      expect(find.text('Konfirmasi password tidak cocok'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-RST-04 [Path 4: 1→3→5→7→8→11→12] Update password sukses → LOGIN',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.RESET_PASSWORD));
      controller.passwordController.text = 'Baru1234';
      controller.confirmPasswordController.text = 'Baru1234';
      when(() => mockAuth.updateUser(any())).thenAnswer(
        (_) async => UserResponse.fromJson({'user': makeFakeUser().toJson()}),
      );

      await controller.createNewPassword();
      await tester.pump();

      expect(Get.currentRoute, Routes.LOGIN);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-RST-05 [Path 5: 1→3→5→7→9→11→12] AuthException saat updateUser',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.RESET_PASSWORD));
      controller.passwordController.text = 'Baru1234';
      controller.confirmPasswordController.text = 'Baru1234';
      when(() => mockAuth.updateUser(any()))
          .thenThrow(const AuthException('Same password'));

      await controller.createNewPassword();
      await tester.pump();

      expect(find.text('Same password'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-RST-06 [Path 6: 1→3→5→7→10→11→12] TimeoutException saat updateUser',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.RESET_PASSWORD));
      controller.passwordController.text = 'Baru1234';
      controller.confirmPasswordController.text = 'Baru1234';
      when(() => mockAuth.updateUser(any())).thenThrow(TimeoutException('timeout'));

      await controller.createNewPassword();
      await tester.pump();

      expect(find.text('Gagal memperbarui password'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });
  });
}
