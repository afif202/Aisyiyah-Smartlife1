import 'dart:async';

import 'package:aisyiyah_smartlife/core/services/analytics/AnalyticsService.dart';
import 'package:aisyiyah_smartlife/login/controllers/login_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockSupabaseClient mockSupabase;
  late MockGoTrueClient mockAuth;
  late MockGoogleAuthService mockGoogleAuth;
  late MockAnalyticsService mockAnalytics;
  late LoginController controller;

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockGoogleAuth = MockGoogleAuthService();
    mockAnalytics = MockAnalyticsService();

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockAnalytics.logLogin(any())).thenAnswer((_) async {});
    Get.put<AnalyticsService>(mockAnalytics);

    controller = LoginController(
      supabaseClient: mockSupabase,
      googleAuthService: mockGoogleAuth,
    );
  });

  tearDown(() => Get.reset());

  group('02. LoginController.handleLogin() — V(G)=10', () {
    testWidgets('TC-LGN-01 [Path 1: 1→2→3→18] Email/password kosong',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = '';
      controller.passwordController.text = '';

      await controller.handleLogin();
      await tester.pump();

      expect(find.text('Email dan password harus diisi'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-02 [Path 2: 1→2→4→5→18] Format email tidak valid',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'user.invalid';
      controller.passwordController.text = 'Pass1234';

      await controller.handleLogin();
      await tester.pump();

      expect(find.textContaining('Format email tidak valid'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-03 [Path 3: 1→2→4→6→7→18] Akun sedang dalam masa lockout',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Pass1234';
      controller.lockoutUntil.value =
          DateTime.now().add(const Duration(seconds: 90));

      await controller.handleLogin();
      await tester.pump();

      expect(find.text('Terblokir'), findsOneWidget);
      verifyNever(() => mockAuth.signInWithPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ));
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-04 [Path 4: 1→2→4→6→8→13→15→17→18] AuthException percobaan < 3',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Salah123';
      controller.failedAttempts.value = 0;

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Salah123',
          )).thenThrow(const AuthException('Invalid login credentials'));

      await controller.handleLogin();
      await tester.pump();

      expect(controller.failedAttempts.value, 1);
      expect(controller.lockoutUntil.value, isNull);
      expect(find.textContaining('Percobaan: 1/3'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-05 [Path 5: 1→2→4→6→8→13→14→17→18] AuthException ke-3 memicu lockout 2 menit',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Salah123';
      controller.failedAttempts.value = 2;

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Salah123',
          )).thenThrow(const AuthException('Invalid login credentials'));

      await controller.handleLogin();
      await tester.pump();

      expect(controller.failedAttempts.value, 3);
      expect(controller.lockoutUntil.value, isNotNull);
      expect(find.textContaining('3x Gagal login'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-06 [Path 6: 1→2→4→6→8→16→17→18] TimeoutException saat signInWithPassword',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Pass1234';

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Pass1234',
          )).thenThrow(TimeoutException('Timeout'));

      await controller.handleLogin();
      await tester.pump();

      expect(find.text('Terjadi kesalahan sistem.'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-07 [Path 7: 1→2→4→6→8→9→13→15→17→18] response.user == null → AuthException',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Pass1234';

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Pass1234',
          )).thenAnswer((_) async => AuthResponse(user: null));

      await controller.handleLogin();
      await tester.pump();

      expect(controller.failedAttempts.value, 1);
      expect(find.textContaining('User tidak ditemukan.'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-08 [Path 8: 1→2→4→6→8→9→10→16→17→18] Timeout/Error saat query profiles',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Pass1234';

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Pass1234',
          )).thenAnswer((_) async => AuthResponse(user: makeFakeUser()));
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(error: TimeoutException('DB timeout')),
      );

      await controller.handleLogin();
      await tester.pump();

      expect(controller.failedAttempts.value, 0);
      expect(find.text('Terjadi kesalahan sistem.'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-09 [Path 9: 1→2→4→6→8→9→10→11→13→15→17→18] profile == null → AuthException',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Pass1234';

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Pass1234',
          )).thenAnswer((_) async => AuthResponse(user: makeFakeUser()));
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: null),
      );

      await controller.handleLogin();
      await tester.pump();

      expect(controller.failedAttempts.value, 1);
      expect(find.textContaining('Profil tidak ditemukan.'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-LGN-10 [Path 10: 1→2→4→6→8→9→10→11→12→17→18] Login valid sukses → HOME',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.LOGIN));
      controller.emailController.text = 'a@b.com';
      controller.passwordController.text = 'Pass1234';

      when(() => mockAuth.signInWithPassword(
            email: 'a@b.com',
            password: 'Pass1234',
          )).thenAnswer((_) async => AuthResponse(user: makeFakeUser()));
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: {
          'email': 'a@b.com',
          'nama_depan': 'Siti',
          'nama_belakang': 'Walidah',
          'role_id': 'daerah',
          'ranting_id': 'R1',
          'daerah_id': 'D1',
        }),
      );

      await controller.handleLogin();
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isLoggedIn'), isTrue);
      expect(prefs.getString('nama_pengguna'), 'Siti Walidah');
      expect(Get.currentRoute, Routes.HOME);
      expect(controller.isLoading.value, isFalse);
      verify(() => mockAnalytics.logLogin('email_password')).called(1);
    });
  });
}
