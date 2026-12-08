import 'dart:io';

import 'package:aisyiyah_smartlife/donasi/controllers/FormDonasi_controller.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/test_doubles.dart';

void main() {
  late MockSupabaseClient mockSupabase;
  late MockGoTrueClient mockAuth;
  late MockSupabaseStorageClient mockStorage;
  late MockStorageFileApi mockStorageFileApi;
  late FormDonasi_controller controller;

  setUpAll(() {
    registerFallbackValue(File('dummy.jpg'));
  });

  setUp(() {
    Get.reset();
    mockSupabase = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockStorage = MockSupabaseStorageClient();
    mockStorageFileApi = MockStorageFileApi();

    when(() => mockSupabase.auth).thenReturn(mockAuth);
    when(() => mockSupabase.storage).thenReturn(mockStorage);
    when(() => mockStorage.from('donasi-gambar')).thenReturn(mockStorageFileApi);

    controller = FormDonasi_controller(supabaseClient: mockSupabase);
  });

  tearDown(() => Get.reset());

  Widget createFormHostApp() {
    return GetMaterialApp(
      home: const Scaffold(body: Text('Kelola Page')),
      getPages: [
        GetPage(
          name: '/form-donasi',
          page: () => const Scaffold(body: Text('Form Donasi')),
        ),
      ],
    );
  }

  group('14. FormDonasi_controller.saveDonasi() — V(G)=15', () {
    testWidgets('TC-DFM-01 [Path 1: 1→25] Guard isLoading == true',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.isLoading.value = true;

      await controller.saveDonasi();

      verifyNever(() => mockAuth.currentUser);
    });

    testWidgets('TC-DFM-02 [Path 2: 1→2→3→25] Foto dan URL kosong',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Foto program donasi wajib diunggah'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-03 [Path 3: 1→2→4→5→25] Nama kosong', (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = '';

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Nama donasi wajib diisi'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-04 [Path 4: 1→2→4→6→7→25] Nama di luar 3–50 karakter',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = 'AB';

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Nama program harus antara 3 sampai 50 karakter'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-05 [Path 5: 1→2→4→6→8→9→25] Deskripsi diisi < 10 karakter',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = 'Infaq Masjid';
      controller.deskripsiController.text = 'Pendek';

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Jika diisi, deskripsi program minimal 10 karakter'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-06 [Path 6: 1→2→4→6→8→10→11→12→25] fixAmount=true, nominal kosong',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = 'Infaq Masjid';
      controller.fixAmount.value = true;
      controller.nominalController.text = '';

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Nominal wajib diisi jika nominal tetap aktif'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-07 [Path 7: 1→2→4→6→8→10→11→13→14→25] fixAmount=true, nominal bukan angka',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = 'Infaq Masjid';
      controller.fixAmount.value = true;
      controller.nominalController.text = 'abc';

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Nominal harus berupa angka'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-08 [Path 8: 1→2→4→6→8→10→15→16→24→25] fixAmount=false, currentUser == null',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = 'Infaq Masjid';
      controller.fixAmount.value = false;
      when(() => mockAuth.currentUser).thenReturn(null);

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Sesi berakhir, silakan login kembali'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-09 [Path 9: 1→2→4→6→8→10→11→13→15→16→24→25] fixAmount=true nominal valid, currentUser == null',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.currentImageUrl.value = 'https://img.example/a.jpg';
      controller.namaController.text = 'Infaq Masjid';
      controller.fixAmount.value = true;
      controller.nominalController.text = '50000';
      when(() => mockAuth.currentUser).thenReturn(null);

      await controller.saveDonasi();
      await tester.pump();

      expect(find.text('Sesi berakhir, silakan login kembali'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-10 [Path 10: 1→2→4→6→8→10→15→17→18→23→24→25] Upload gambar storage gagal',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.selectedImage.value = File('foto_donasi.jpg');
      controller.namaController.text = 'Infaq Masjid';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockStorageFileApi.upload(any(), any()))
          .thenThrow(Exception('Storage 403'));

      await controller.saveDonasi();
      await tester.pump();

      expect(find.textContaining('Gagal menyimpan data'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-11 [Path 11: ...→17→18→19→20→22→24→25] Edit donasi + upload gambar baru sukses',
        (tester) async {
      await tester.pumpWidget(createFormHostApp());
      Get.toNamed('/form-donasi');
      await tester.pumpAndSettle();

      controller.editId = 'D-100';
      controller.selectedImage.value = File('baru.jpg');
      controller.namaController.text = 'Infaq Masjid Baru';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockStorageFileApi.upload(any(), any()))
          .thenAnswer((_) async => 'donasi/baru.jpg');
      when(() => mockStorageFileApi.getPublicUrl(any()))
          .thenReturn('https://storage.supabase.co/donasi/baru.jpg');
      final qb = FakeSupabaseQueryBuilder();
      when(() => mockSupabase.from('donasi_rk')).thenAnswer((_) => qb);

      await controller.saveDonasi();
      await tester.pump();

      expect(qb.updateCalls, 1);
      expect(qb.insertCalls, 0);
      expect(find.text('Program berhasil diperbarui'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-12 [Path 12: ...→17→19→20→22→24→25] Edit donasi tanpa ganti gambar sukses',
        (tester) async {
      await tester.pumpWidget(createFormHostApp());
      Get.toNamed('/form-donasi');
      await tester.pumpAndSettle();

      controller.editId = 'D-100';
      controller.currentImageUrl.value = 'https://img.example/lama.jpg';
      controller.namaController.text = 'Infaq Masjid Edit';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      final qb = FakeSupabaseQueryBuilder();
      when(() => mockSupabase.from('donasi_rk')).thenAnswer((_) => qb);

      await controller.saveDonasi();
      await tester.pump();

      expect(qb.updateCalls, 1);
      verifyNever(() => mockStorageFileApi.upload(any(), any()));
      expect(find.text('Program berhasil diperbarui'), findsOneWidget);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-13 [Path 13: ...→17→19→20→23→24→25] Edit donasi gagal update DB',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.editId = 'D-100';
      controller.currentImageUrl.value = 'https://img.example/lama.jpg';
      controller.namaController.text = 'Infaq Masjid Edit';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockSupabase.from('donasi_rk')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(error: Exception('DB update failed')),
      );

      await controller.saveDonasi();
      await tester.pump();

      expect(find.textContaining('Gagal menyimpan data'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-14 [Path 14: ...→17→19→21→22→24→25] Tambah donasi baru (insert) sukses',
        (tester) async {
      await tester.pumpWidget(createFormHostApp());
      Get.toNamed('/form-donasi');
      await tester.pumpAndSettle();

      controller.editId = null;
      controller.currentImageUrl.value = 'https://img.example/baru.jpg';
      controller.namaController.text = 'Program Donasi Baru';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      final qb = FakeSupabaseQueryBuilder();
      when(() => mockSupabase.from('donasi_rk')).thenAnswer((_) => qb);

      await controller.saveDonasi();
      await tester.pump();

      expect(qb.insertCalls, 1);
      expect(qb.updateCalls, 0);
      expect(find.text('Program berhasil ditambahkan'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });

    testWidgets('TC-DFM-15 [Path 15: ...→17→19→21→23→24→25] Tambah donasi baru gagal insert DB',
        (tester) async {
      await tester.pumpWidget(createTestApp(initialRoute: Routes.DONASI));
      controller.editId = null;
      controller.currentImageUrl.value = 'https://img.example/baru.jpg';
      controller.namaController.text = 'Program Donasi Baru';
      when(() => mockAuth.currentUser).thenReturn(makeFakeUser());
      when(() => mockSupabase.from('donasi_rk')).thenAnswer(
        (_) => FakeSupabaseQueryBuilder(error: Exception('DB insert failed')),
      );

      await controller.saveDonasi();
      await tester.pump();

      expect(find.textContaining('Gagal menyimpan data'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
      await flushGetXTimers(tester);
    });
  });
}
