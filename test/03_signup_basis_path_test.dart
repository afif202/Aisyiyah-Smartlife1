import 'dart:async';

import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:aisyiyah_smartlife/signup/controllers/signup_controller.dart';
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
  late FakeConnectivityService fakeConn;
  late SignUp_controller controller;

  setUpAll(() {
    registerFallbackValue(UserAttributes());
  });

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockGoogleAuth = MockGoogleAuthService();
    fakeConn = FakeConnectivityService(initialConnected: true);

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    Get.put<ConnectivityService>(fakeConn);

    controller = SignUp_controller(
      supabaseClient: mockSupabase,
      googleAuthService: mockGoogleAuth,
    );
    controller.isMember.value = true;
    controller.isGoogleAuth.value = false;
  });

  tearDown(() => Get.reset());

  group('03A. SignUp_controller.nextStep() — V(G)=15', () {
    testWidgets('TC-SGN-01 [Path 1: 1→2→3→4→28] Step email tidak valid',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 2; // email
      controller.emailController.text = 'invalid-email';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 2);
      expect(find.text('Masukkan email yang valid'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-02 [Path 2: 1→2→3→5→6→28] Step email sudah terdaftar',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 2;
      controller.emailController.text = 'ada@aisyiyah.org';
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: {
          'email': 'ada@aisyiyah.org',
          'nama_depan': 'Siti',
        }),
      );

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 2);
      expect(find.text('Email sudah terdaftar'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-03 [Path 3: 1→2→3→5→7→26→27→28] Step email valid & tersedia',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 2;
      controller.emailController.text = 'baru@aisyiyah.org';
      when(() => mockSupabase.from('profiles')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(singleResult: null),
      );

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 3);
    });

    testWidgets('TC-SGN-04 [Path 4: 1→2→8→9→10→28] Step name < 3 karakter',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 3; // name
      controller.firstNameController.text = 'Ai';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 3);
      expect(find.text('Nama depan minimal 3 karakter'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-05 [Path 5: 1→2→8→9→11→12→28] Step name > 50 karakter',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 3;
      controller.firstNameController.text = 'A' * 51;

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 3);
      expect(find.text('Nama depan maksimal 50 karakter'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-06 [Path 6: 1→2→8→9→11→13→26→27→28] Step name valid 3–50 karakter',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 3;
      controller.firstNameController.text = 'Aisyah';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 4);
    });

    testWidgets('TC-SGN-07 [Path 7: 1→2→8→14→15→16→28] Step phone bukan 8–15 digit angka',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 4; // phone
      controller.phoneController.text = '0812abc';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 4);
      expect(find.text('Nomor telepon harus 8-15 digit angka'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-08 [Path 8: 1→2→8→14→15→17→26→27→28] Step phone valid',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 4;
      controller.phoneController.text = '081234567890';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 5);
    });

    testWidgets('TC-SGN-09 [Path 9: 1→2→8→14→18→19→20→28] Step location belum lengkap',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 5; // location
      controller.selectedWilayahId.value = 'W1';
      controller.selectedDaerahId.value = 'D1';
      controller.selectedCabangId.value = null;

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 5);
      expect(find.text('Mohon lengkapi lokasi keanggotaan'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-10 [Path 10: 1→2→8→14→18→19→26→27→28] Step location lengkap',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 5;
      controller.selectedWilayahId.value = 'W1';
      controller.selectedDaerahId.value = 'D1';
      controller.selectedCabangId.value = 'C1';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 6);
    });

    testWidgets('TC-SGN-11 [Path 11: 1→2→8→14→18→21→22→23→28] Step password lemah',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 6; // password
      controller.passwordController.text = 'lemah12';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 6);
      expect(find.textContaining('Password minimal 8 karakter'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-12 [Path 12: 1→2→8→14→18→21→22→24→25→28] Step password konfirmasi beda',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 6;
      controller.passwordController.text = 'Kuat1234';
      controller.confirmPasswordController.text = 'Beda1234';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 6);
      expect(find.text('Konfirmasi password tidak cocok'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-SGN-13 [Path 13: 1→2→8→14→18→21→22→24→26→27→28] Step password valid & cocok',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 6;
      controller.passwordController.text = 'Kuat1234';
      controller.confirmPasswordController.text = 'Kuat1234';

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 7);
    });

    testWidgets('TC-SGN-14 [Path 14: 1→2→8→14→18→21→26→27→28] Step membership (< totalSteps)',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = 1; // membership

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 2);
    });

    testWidgets('TC-SGN-15 [Path 15: 1→2→8→14→18→21→26→28] Step success (== totalSteps)',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.currentStep.value = controller.totalSteps; // 7 (success)

      await controller.nextStep();
      await tester.pump();

      expect(controller.currentStep.value, 7);
    });
  });

  group('03B. SignUp_controller.handleSignUp() — V(G)=6', () {
    testWidgets('TC-REG-01 [Path 1: 1→2→11] Offline saat registrasi',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      fakeConn.isConnected.value = false;

      await controller.handleSignUp();
      await tester.pump();

      expect(find.text('Offline'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-REG-02 [Path 2: 1→3→4→5→9→10→11] Google Auth dengan currentUser == null',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.isGoogleAuth.value = true;
      when(() => mockAuth.currentUser).thenReturn(null);

      await controller.handleSignUp();
      await tester.pump();

      expect(find.textContaining('Gagal autentikasi ke Supabase.'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-REG-03 [Path 3: 1→3→4→5→6→9→10→11] Google Auth timeout/error update profil',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.isGoogleAuth.value = true;
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockAuth.updateUser(any())).thenThrow(TimeoutException('timeout'));

      await controller.handleSignUp();
      await tester.pump();

      expect(find.text('Gagal'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-REG-04 [Path 4: 1→3→4→5→6→8→10→11] Google Auth registrasi sukses → HOME',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.isGoogleAuth.value = true;
      controller.emailController.text = 'google@aisyiyah.org';
      controller.firstNameController.text = 'Aisyah';
      controller.lastNameController.text = 'Putri';
      controller.phoneController.text = '081234567890';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockAuth.updateUser(any()))
          .thenAnswer((_) async => UserResponse.fromJson({'user': makeFakeUser().toJson()}));
      final profilesBuilder = FakeSupabaseQueryBuilder();
      when(() => mockSupabase.from('profiles')).thenAnswer((_) => profilesBuilder);

      await controller.handleSignUp();
      await tester.pumpAndSettle();

      expect(profilesBuilder.updateCalls, 1);
      expect(Get.currentRoute, Routes.HOME);
      expect(controller.isLoading.value, isFalse);
    });

    testWidgets('TC-REG-05 [Path 5: 1→3→4→7→9→10→11] Email/Password signUp error/timeout',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.isGoogleAuth.value = false;
      controller.emailController.text = 'baru@aisyiyah.org';
      controller.passwordController.text = 'Kuat1234';
      when(() => mockAuth.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
            data: any(named: 'data'),
          )).thenThrow(const AuthException('User already registered'));

      await controller.handleSignUp();
      await tester.pump();

      expect(find.text('Gagal'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-REG-06 [Path 6: 1→3→4→7→8→10→11] Email/Password signUp sukses → HOME',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.SIGNUP));
      controller.isGoogleAuth.value = false;
      controller.emailController.text = 'baru@aisyiyah.org';
      controller.firstNameController.text = 'Siti';
      controller.lastNameController.text = 'Rahma';
      controller.phoneController.text = '081234567890';
      controller.passwordController.text = 'Kuat1234';
      when(() => mockAuth.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
            data: any(named: 'data'),
          )).thenAnswer((_) async => AuthResponse(user: makeFakeUser()));

      await controller.handleSignUp();
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isLoggedIn'), isTrue);
      expect(prefs.getString('role'), 'anggota');
      expect(Get.currentRoute, Routes.HOME);
      expect(controller.isLoading.value, isFalse);
    });
  });
}
