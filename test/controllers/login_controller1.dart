
import 'package:aisyiyah_smartlife/data/services/google_auth_service.dart';
import 'package:aisyiyah_smartlife/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


// ======================================================
// 1. LOGIN AUTH REPOSITORY (ABSTRAKSI AUTENTIKASI)
// ======================================================

abstract class LoginAuthRepository {
  Future<User?> signInWithPassword(String email, String password);

  Future<Map<String, dynamic>?> getProfile(String userId);
}


// ======================================================
// 2. SUPABASE IMPLEMENTATION (PRODUCTION)
// ======================================================

class SupabaseLoginAuthRepository implements LoginAuthRepository {
  @override
  Future<User?> signInWithPassword(
      String email, String password) async {
    final response =
    await Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response.user;
  }

  @override
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final response = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    return response;
  }
}


// ======================================================
// 3. LOGIN UI HANDLER (ABSTRAKSI INTERAKSI UI)
// ======================================================

abstract class LoginUiHandler {
  void showSnackbar(
      String title, String message, Color backgroundColor);

  void navigateToHome();

  void navigateToSignup(Map<String, dynamic> arguments);
}


// ======================================================
// 4. GETX IMPLEMENTATION (PRODUCTION)
// ======================================================

class GetxLoginUiHandler implements LoginUiHandler {
  @override
  void showSnackbar(
      String title, String message, Color backgroundColor) {
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
    );
  }

  @override
  void navigateToHome() {
    Get.offAllNamed(Routes.HOME);
  }

  @override
  void navigateToSignup(Map<String, dynamic> arguments) {
    Get.toNamed(Routes.SIGNUP, arguments: arguments);
  }
}


// ======================================================
// 5. LOGIN CONTROLLER
// ======================================================

class LoginController extends GetxController {
  // Dependency Injection
  final LoginAuthRepository _authRepository;
  final LoginUiHandler _uiHandler;

  GoogleAuthService? _googleAuthService;

  LoginController({
    LoginAuthRepository? authRepository,
    LoginUiHandler? uiHandler,
    GoogleAuthService? googleAuthService,
  })  : _authRepository =
      authRepository ?? SupabaseLoginAuthRepository(),
        _uiHandler = uiHandler ?? GetxLoginUiHandler(),
        _googleAuthService = googleAuthService;

  // Lazy initialization
  GoogleAuthService get googleAuthService =>
      _googleAuthService ??= GoogleAuthService();

  SupabaseClient get supabase =>
      Supabase.instance.client;


  // ====================================================
  // 6. REACTIVE STATE
  // ====================================================

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  final failedAttempts = 0.obs;
  final lockoutUntil = Rxn<DateTime>();


  // ====================================================
  // 7. TEXT CONTROLLERS
  // ====================================================

  final emailController = TextEditingController();
  final passwordController = TextEditingController();


  // ====================================================
  // 8. EMAIL & PASSWORD LOGIN
  // ====================================================

  Future<void> handleLogin() async {
    if (isLoading.value) return;

    final email = emailController.text.trim();

    // Password tidak di-trim agar spasi tetap valid.
    final password = passwordController.text;

    // Validasi input kosong
    if (email.isEmpty || password.isEmpty) {
      _uiHandler.showSnackbar(
        'Error',
        'Email dan password harus diisi',
        Colors.red,
      );
      return;
    }

    // Validasi format email
    if (!GetUtils.isEmail(email)) {
      _uiHandler.showSnackbar(
        'Error',
        'Format email tidak valid',
        Colors.red,
      );
      return;
    }

    // ==================================================
    // 9. VALIDASI LOCKOUT
    // ==================================================

    final now = DateTime.now();
    final blockedUntil = lockoutUntil.value;

    if (blockedUntil != null) {
      if (now.isBefore(blockedUntil)) {
        final remaining = blockedUntil.difference(now);

        _uiHandler.showSnackbar(
          'Terblokir',
          'Terlalu banyak percobaan gagal. '
              'Silakan coba lagi dalam '
              '${remaining.inMinutes} menit '
              '${remaining.inSeconds % 60} detik.',
          Colors.redAccent,
        );
        return;
      }

      // Masa pemblokiran telah berakhir.
      failedAttempts.value = 0;
      lockoutUntil.value = null;
    }

    isLoading.value = true;

    try {
      // ================================================
      // 10. AUTENTIKASI SUPABASE
      // ================================================

      User? user;

      try {
        user = await _authRepository.signInWithPassword(
          email,
          password,
        );
      } on AuthException catch (e) {
        _handleFailedLogin(e.message);
        return;
      }

      if (user == null) {
        _uiHandler.showSnackbar(
          'Gagal Login',
          'User tidak ditemukan.',
          Colors.redAccent,
        );
        return;
      }

      // Login berhasil, reset percobaan gagal.
      failedAttempts.value = 0;
      lockoutUntil.value = null;


      // ================================================
      // 11. AMBIL DATA PROFILE
      // ================================================

      final profile = await _authRepository.getProfile(user.id);

      if (profile == null) {
        _uiHandler.showSnackbar(
          'Gagal Login',
          'Profil pengguna tidak ditemukan.',
          Colors.redAccent,
        );
        return;
      }


      // ================================================
      // 12. PROSES DATA PROFILE
      // ================================================

      final namaDepan =
          profile['nama_depan']?.toString() ?? '';

      final namaBelakang =
          profile['nama_belakang']?.toString() ?? '';

      final fullName =
      '$namaDepan $namaBelakang'.trim();

      final userEmail =
          profile['email']?.toString() ?? email;

      final role =
          profile['role_id']?.toString() ?? 'anggota';

      final rantingId =
          profile['ranting_id']?.toString() ?? '';

      final daerahId =
          profile['daerah_id']?.toString() ?? '';


      // ================================================
      // 13. SIMPAN STATUS LOGIN
      // ================================================

      await _saveLoginStatus(
        userEmail,
        fullName,
        role,
        rantingId,
        daerahId,
      );


      // ================================================
      // 14. NAVIGASI HOME
      // ================================================

      _uiHandler.navigateToHome();

    } catch (e) {
      _uiHandler.showSnackbar(
        'Error',
        'Terjadi kesalahan sistem.',
        Colors.redAccent,
      );
    } finally {
      isLoading.value = false;
    }
  }


  // ====================================================
  // 15. HANDLE FAILED LOGIN
  // ====================================================

  void _handleFailedLogin(String message) {
    failedAttempts.value++;

    if (failedAttempts.value >= 3) {
      lockoutUntil.value =
          DateTime.now().add(const Duration(minutes: 2));

      _uiHandler.showSnackbar(
        'Terblokir',
        '3x gagal login. Percobaan login '
            'ditangguhkan selama 2 menit.',
        Colors.redAccent,
      );
    } else {
      _uiHandler.showSnackbar(
        'Gagal Login',
        '$message '
            '(Percobaan: ${failedAttempts.value}/3)',
        Colors.redAccent,
      );
    }
  }


  // ====================================================
  // 16. GOOGLE SIGN IN
  // ====================================================

  Future<void> signInWithGoogle() async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      // Autentikasi Google
      final googleUser =
      await googleAuthService.signInWithGoogle();

      if (googleUser == null) return;


      // Autentikasi Google ke Supabase
      final response =
      await googleAuthService.loginToSupabase(googleUser);

      final user = response.user;

      if (user == null) {
        throw Exception('Gagal autentikasi Supabase');
      }


      // Ambil profile pengguna
      final profile =
      await _authRepository.getProfile(user.id);


      // Periksa apakah pengguna baru
      final namaDepan =
          profile?['nama_depan']?.toString() ?? '';

      final isNewUser = profile == null ||
          namaDepan.toLowerCase() == 'user' ||
          namaDepan.isEmpty;


      // Pengguna baru diarahkan ke halaman signup
      if (isNewUser) {
        _uiHandler.navigateToSignup({
          'email': googleUser.email,
          'photoUrl': googleUser.photoUrl,
          'isGoogleAuth': true,
        });

        return;
      }


      // Pengguna lama
      final namaBelakang =
          profile['nama_belakang']?.toString() ?? '';

      final fullName =
      '$namaDepan $namaBelakang'.trim();

      await _saveLoginStatus(
        profile['email']?.toString() ?? googleUser.email,
        fullName,
        profile['role_id']?.toString() ?? 'anggota',
        profile['ranting_id']?.toString() ?? '',
        profile['daerah_id']?.toString() ?? '',
      );


      // Navigasi home
      _uiHandler.navigateToHome();

    } catch (e) {
      _uiHandler.showSnackbar(
        'Gagal Login',
        'Terjadi kesalahan saat login dengan Google.',
        Colors.redAccent,
      );
    } finally {
      isLoading.value = false;
    }
  }


  // ====================================================
  // 17. SAVE LOGIN STATUS
  // ====================================================

  Future<void> _saveLoginStatus(
      String email,
      String fullName,
      String role,
      String rantingId,
      String daerahId,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('email', email);
    await prefs.setString('nama_pengguna', fullName);
    await prefs.setString('role', role);
    await prefs.setString('ranting_id', rantingId);
    await prefs.setString('daerah_id', daerahId);
  }


  // ====================================================
  // 18. UI ACTIONS
  // ====================================================

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void navigateToSignUp() {
    _uiHandler.navigateToSignup({});
  }

  void navigateToForgotPassword() {
    Get.toNamed(Routes.FORGOT_PASSWORD);
  }


  // ====================================================
  // 19. DISPOSE CONTROLLERS
  // ====================================================

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    super.onClose();
  }
}
