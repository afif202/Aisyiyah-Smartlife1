abstract class Routes {
  Routes._();

  // ==== INITIAL ROUTE =====
  static const SPLASHSCREEN   = AppPaths.SPLASHSCREEN;

  //===== AUTH =====
  static const LOGIN           = AppPaths.LOGIN;
  static const SIGNUP          = AppPaths.SIGNUP;
  static const FORGOT_PASSWORD = AppPaths.FORGOT_PASSWORD;
  static const VERIFY_OTP      = AppPaths.VERIFY_OTP;
  static const RESET_PASSWORD  = AppPaths.RESET_PASSWORD;

  //=====HomePage=====
  static const HOME           = AppPaths.HOME;

  // ===== Menu Feature =====
  static const JADWALKEGIATAN = AppPaths.JADWALKEGIATAN;
  static const MY_QURAN       = AppPaths.MY_QURAN;
  static const UMKM           = AppPaths.UMKM;

  //detail donasi khusus matkul RK
  static const DETAILDONASI   = AppPaths.DETAILDONASI;
  static const RIWAYATDONASI  = AppPaths.RIWAYATDONASI;

  static const DONASI         = AppPaths.DONASI;

  static const PROFILE        = AppPaths.PROFILE;

  // ===== Detail Page =====
  static const DETAILKEGIATAN = AppPaths.DETAILKEGIATAN;
  static const DETAILUMKM     = AppPaths.DETAILUMKM;

  // ===== Manage Page =====
  static const KELOLAUMKM     = AppPaths.KELOLAUMKM;
  static const KELOLADONASI   = AppPaths.KELOLADONASI;

  //> MyQuran
  static const ASMAULHUSNA      = AppPaths.ASMAULHUSNA;
  static const BACA_QURAN       = AppPaths.BACA_QURAN;
  static const JADWALSHOLAT     = AppPaths.JADWALSHOLAT;
  static const KALENDERHIJRIYAH = AppPaths.KALENDERHIJRIYAH;
  static const QURANAUDIOPLAYER = AppPaths.QURANAUDIOPLAYER;

  //>>MyQuran/Baca_Quran
  static const DETAIL_SURAH     = AppPaths.DETAIL_SURAH;

  //>>MyQuran/QuranAudioPlayer
  static const QURANAUDIODOWNLOADER = AppPaths.QURANAUDIODOWNLOADER;

  //Profiles
  static const PROFILE_EDIT   = AppPaths.PROFILE_EDIT;
  static const PROFILE_DETAIL = AppPaths.PROFILE_DETAIL;
}

abstract class AppPaths {
  AppPaths._();

  // ======================= INITIAL ROUTE =================================
  static const SPLASHSCREEN       = "/splash_screen/";

  //============================ AUTH =====================================
  static const LOGIN              = "/login";
  static const SIGNUP             = "/signup";
  static const FORGOT_PASSWORD    = "/forgot-password";
  static const VERIFY_OTP         = "/verify-otp";
  static const RESET_PASSWORD     = "/reset-password";

  //=============================HomePage==================================
  static const HOME               = "/home";

  // ========================= Menu Feature ===============================
  static const JADWALKEGIATAN     = "/jadwalkegiatan";
  static const MY_QURAN           = "/my-quran";
  static const UMKM               = "/umkm";

  //khusus matkul RK saja
  static const DETAILDONASI       = "/donasi/detail/:id";
  static const RIWAYATDONASI      = "/donasi/riwayat";

  static const DONASI             = "/donasi";
  static const PROFILE            = "/profile";

  // ========================== Detail Page ===============================
  static const DETAILKEGIATAN     = "/detail-kegiatan";
  static const DETAILUMKM         = "/umkm/detail/:id";

  // ===== Manage Page =====
  static const KELOLAUMKM         = "/umkm/kelolaUmkm";
  static const KELOLADONASI       = "/donasi/kelolaDonasi";

  //> MyQuran
  static const ASMAULHUSNA        = "/asmaulhusna";
  static const BACA_QURAN         = "/baca-quran";
  static const JADWALSHOLAT       = "/jadwalsholat";
  static const KALENDERHIJRIYAH   = "/kalenderhijriyah";
  static const QURANAUDIOPLAYER   = "/quranaudioplayer";

  //>>MyQuran/Baca_Quran
  static const DETAIL_SURAH       = "/detail-surah";

  //>>MyQuran/QuranAudioPlayer
  static const QURANAUDIODOWNLOADER = "/quranaudiodownloader";

  //Profiles
  static const PROFILE_DETAIL     = '/profile/detail';
  static const PROFILE_EDIT       = '/profile/edit';
}
