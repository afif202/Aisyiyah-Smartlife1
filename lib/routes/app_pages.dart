import 'package:aisyiyah_smartlife/donasi/bindings/DetailDonasi_binding.dart';
import 'package:aisyiyah_smartlife/donasi/bindings/Donasi_binding.dart';
import 'package:aisyiyah_smartlife/donasi/bindings/KelolaDonasi_binding.dart';
import 'package:aisyiyah_smartlife/donasi/bindings/RiwayatDonasi_binding.dart';
import 'package:aisyiyah_smartlife/donasi/views/DetailDonasi_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/Donasi_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/KelolaDonasi_view.dart';
import 'package:aisyiyah_smartlife/donasi/views/RiwayatDonasi_view.dart';
import 'package:aisyiyah_smartlife/my_quran/bindings/QuranAudioPlayer/QuranAudioDownloader_binding.dart';
import 'package:aisyiyah_smartlife/my_quran/bindings/QuranAudioPlayer/QuranAudioPlayer_binding.dart';
import 'package:aisyiyah_smartlife/my_quran/views/QuranAudioPlayer/QuranAudioDownloader_view.dart';
import 'package:aisyiyah_smartlife/my_quran/views/QuranAudioPlayer/QuranAudioList_view.dart';
import 'package:aisyiyah_smartlife/profile/bindings/DetailStats_binding.dart';
import 'package:aisyiyah_smartlife/profile/bindings/EditProfile_bindings.dart';
import 'package:aisyiyah_smartlife/profile/views/DetailStats_view.dart';
import 'package:aisyiyah_smartlife/profile/views/EditProfile_view.dart';
import 'package:aisyiyah_smartlife/umkm/bindings/KelolaUmkm_binding.dart';
import 'package:aisyiyah_smartlife/umkm/controllers/KelolaUmkm_controller.dart';
import 'package:aisyiyah_smartlife/umkm/views/KelolaUmkm_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

// Auth & Initial
import 'package:aisyiyah_smartlife/splash_screen/bindings/splashscreen_binding.dart';
import 'package:aisyiyah_smartlife/login/bindings/login_binding.dart';
import 'package:aisyiyah_smartlife/signup/bindings/signup_binding.dart';
import 'package:aisyiyah_smartlife/forgot_password/bindings/forgot_password_binding.dart';

// Home & Main Features
import 'package:aisyiyah_smartlife/home/bindings/home_binding.dart';
import 'package:aisyiyah_smartlife/jadwalKegiatan/bindings/jadwal_kegiatan_binding.dart';
import 'package:aisyiyah_smartlife/my_quran/bindings/MyQuran_binding.dart';
import 'package:aisyiyah_smartlife/umkm/bindings/umkm_binding.dart';
import 'package:aisyiyah_smartlife/profile/bindings/Profile_binding.dart';

// Details
import 'package:aisyiyah_smartlife/jadwalKegiatan/bindings/DetailKegiatan_binding.dart';
import 'package:aisyiyah_smartlife/umkm/bindings/detailUmkm_binding.dart';

// MyQuran Sub-features
import 'package:aisyiyah_smartlife/my_quran/bindings/AsmaulHusna/AsmaulHusna_binding.dart';
import 'package:aisyiyah_smartlife/my_quran/bindings/BacaQuran/Quran_binding.dart';
import 'package:aisyiyah_smartlife/my_quran/bindings/JadwalSholat/jadwal_sholat_binding.dart';
import 'package:aisyiyah_smartlife/my_quran/bindings/KalenderHijriyah/KalenderHijriyah_binding.dart';


// ===== VIEWS =====
// Auth & Initial
import 'package:aisyiyah_smartlife/splash_screen/views/splashscreen_view.dart';
import 'package:aisyiyah_smartlife/login/views/login_view.dart';
import 'package:aisyiyah_smartlife/signup/views/signup_view.dart';
import 'package:aisyiyah_smartlife/forgot_password/views/forgot_password_view.dart';
import 'package:aisyiyah_smartlife/forgot_password/views/verify_otp_view.dart';
import 'package:aisyiyah_smartlife/forgot_password/views/reset_password_view.dart';

// Home & Main Features
import 'package:aisyiyah_smartlife/home/views/home_view.dart';
import 'package:aisyiyah_smartlife/jadwalKegiatan/views/jadwal_kegiatan_view.dart';
import 'package:aisyiyah_smartlife/my_quran/views/MyQuran_view.dart';
import 'package:aisyiyah_smartlife/umkm/views/umkm_view.dart';
import 'package:aisyiyah_smartlife/profile/views/Profile_view.dart';


// Details
import 'package:aisyiyah_smartlife/jadwalKegiatan/views/DetailKegiatan_view.dart';
import 'package:aisyiyah_smartlife/umkm/views/detailUmkm_view.dart';

// MyQuran Sub-features
import 'package:aisyiyah_smartlife/my_quran/views/AsmaulHusna/AsmaulHusna.dart';
import 'package:aisyiyah_smartlife/my_quran/views/BacaQuran/QuranList_view.dart';
import 'package:aisyiyah_smartlife/my_quran/views/JadwalSholat/JadwalSholat_view.dart';
import 'package:aisyiyah_smartlife/my_quran/views/KalenderHijriyah/KalenderHijriyah_view.dart';
import 'package:aisyiyah_smartlife/my_quran/views/BacaQuran/QuranDetail_view.dart';

import 'app_routes.dart';
export 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASHSCREEN;

  static final routes = [

    // ==== INITAL ROUTE =====
    GetPage(
      name: AppPaths.SPLASHSCREEN,
      page: () => const Splashscreen_view(),
      binding: Splashscreen_binding(),
    ),

    //===== AUTH =====
    GetPage(
      name: AppPaths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppPaths.SIGNUP,
      page: () => const SignUp_view(),
      binding: SignUpBinding(),
    ),
    GetPage(
      name: AppPaths.FORGOT_PASSWORD,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: AppPaths.VERIFY_OTP,
      page: () => const VerifyOtpView(),
    ),
    GetPage(
      name: AppPaths.RESET_PASSWORD,
      page: () => const ResetPasswordView(),
    ),


    //=====HomePage=====
    GetPage(
      name: AppPaths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
        transition: Transition.leftToRight,
        transitionDuration: Duration(milliseconds: 320)
    ),

    // ===== Menu Feature =====
    GetPage(
      name: AppPaths.JADWALKEGIATAN,
      page: () => const JadwalKegiatanView(),
      binding: JadwalKegiatanBinding(),
    ),
    GetPage(
      name: AppPaths.MY_QURAN,
      page: () => const MyQuranView(),
      binding: MyQuranBinding(),
    ),
    GetPage(
      name: AppPaths.UMKM,
      page: () => const UmkmView(),
      binding: UmkmBinding(),
    ),
    GetPage(
      name: AppPaths.DONASI,
      page: () => Donasi_view(),
      binding: Donasi_binding(),
    ),

    GetPage(
      name: AppPaths.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 320)
    ),

    // ===== Detail Page =====
    //khsus buat RK
    GetPage(
      name: AppPaths.DETAILDONASI,
      page: () => DetailDonasi_view(),
      binding: DetailDonasi_binding(),
    ),
    GetPage(
      name: AppPaths.RIWAYATDONASI,
      page: () => RiwayatDonasi_view(),
      binding: RiwayatDonasi_binding(),
    ),
    GetPage(
      name: AppPaths.KELOLADONASI,
      page: () => KelolaDonasi_view(),
      binding: KelolaDonasi_binding(),
    ),


    GetPage(
      name: AppPaths.DETAILKEGIATAN,
      page: () => DetailKegiatanView(),
      binding: DetailKegiatanBinding(),
    ),
    GetPage(
      name: AppPaths.DETAILUMKM,
      page: () => const DetailUmkmView(),
      binding: DetailUmkmBinding(),
    ),


    // ===== Manage Page =====
    GetPage(
      name: AppPaths.KELOLAUMKM,
      page: () => KelolaUmkm_view(),
      binding: KelolaUmkm_binding(),
    ),


    //> MyQuran
    GetPage(
      name: AppPaths.ASMAULHUSNA,
      page: () => AsmaulHusnaView(),
      binding: AsmaulHusna_binding(),
    ),
    GetPage(
      name: AppPaths.BACA_QURAN,
      page: () => QuranListView(),
      binding: QuranBinding(),
    ),
    GetPage(
      name: AppPaths.JADWALSHOLAT,
      page: () => JadwalSholat_view(),
      binding: JadwalSholat_binding(),
    ),
    GetPage(
      name: AppPaths.KALENDERHIJRIYAH,
      page: () => KalenderHijriyah_view(),
      binding: KalenderHijriyah_binding(),
    ),
    GetPage(
      name: AppPaths.QURANAUDIOPLAYER,
      page: () => const QuranAudioList_view(),
      binding: QuranAudioPlayer_binding(),
    ),

    //>>MyQuran/Baca_Quran
    GetPage(
      name: AppPaths.DETAIL_SURAH,
      page: () => QuranDetailView(surah: Get.arguments),
      binding: QuranBinding(),
    ),

  //>>MyQuran/QuranAudioPlayer
    GetPage(
        name: AppPaths.QURANAUDIODOWNLOADER,
        page: () => QuranAudioDownloader_view(),
        binding:QuranAudioDownloader_bindings(),
    ),

    //Profiles
    GetPage(
      name: AppPaths.PROFILE_DETAIL,
      page: () => const DetailStats_view(),
      binding: DetailStatsBinding(),
    ),
    GetPage(
      name: AppPaths.PROFILE_EDIT,
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
    ),
  ];
}