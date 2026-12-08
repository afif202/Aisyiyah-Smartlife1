import 'package:aisyiyah_smartlife/core/services/ConnectivityService.dart';
import 'package:aisyiyah_smartlife/data/services/google_auth_service.dart';
import 'package:aisyiyah_smartlife/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUp_controller extends GetxController {
  final SupabaseClient supabase;
  final GoogleAuthService _googleAuthService;

  SignUp_controller({
    SupabaseClient? supabaseClient,
    GoogleAuthService? googleAuthService,
  })  : supabase = supabaseClient ?? Supabase.instance.client,
        _googleAuthService = googleAuthService ?? GoogleAuthService();

  // --- STEPPER ---
  final currentStep = 1.obs;
  final isGoogleAuth = false.obs;
  final isMember = RxnBool(); // null = belum pilih, true = member, false = bukan member
  final googlePhotoUrl = RxnString();

  int get totalSteps {
    if (isMember.value == null) return 1;

    int steps = 4; // 1: Keanggotaan, 2: Email, 3: Nama, 4: Telepon
    if (isMember.value == true) steps += 1; // 5: Lokasi
    if (!isGoogleAuth.value) steps += 1;    // 6: Password (jika bukan Google)
    steps += 1; // 7: Halaman Sukses
    return steps;
  }

  // Mendapatkan jenis konten berdasarkan langkah saat ini
  String getStepType(int step) {
    if (step == 1) return 'membership';
    if (step == 2) return 'email';
    if (step == 3) return 'name';
    if (step == 4) return 'phone';
    
    int currentIdx = 5;
    if (isMember.value == true) {
      if (step == currentIdx) return 'location';
      currentIdx++;
    }
    
    if (!isGoogleAuth.value) {
      if (step == currentIdx) return 'password';
      currentIdx++;
    }
    
    if (step == currentIdx) return 'success';
    return 'unknown';
  }

  // --- CONTROLLERS ---
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // --- VARIABLES ---
  final selectedWilayahId = RxnString();
  final selectedDaerahId = RxnString();
  final selectedCabangId = RxnString();
  final selectedRantingId = RxnString();

  // --- LIST DATA ---
  final wilayahList = <Map<String, dynamic>>[].obs;
  final daerahList = <Map<String, dynamic>>[].obs;
  final cabangList = <Map<String, dynamic>>[].obs;
  final rantingList = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
  final isRegionLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
    _checkGoogleAuth();
    _loadDraftData();
  }

  Future<void> _loadDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!isGoogleAuth.value) {
      emailController.text = prefs.getString('draft_email') ?? '';
      firstNameController.text = prefs.getString('draft_firstName') ?? '';
      lastNameController.text = prefs.getString('draft_lastName') ?? '';
      phoneController.text = prefs.getString('draft_phone') ?? '';
    }
  }

  Future<void> _saveDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_email', emailController.text.trim());
    await prefs.setString('draft_firstName', firstNameController.text.trim());
    await prefs.setString('draft_lastName', lastNameController.text.trim());
    await prefs.setString('draft_phone', phoneController.text.trim());
  }

  Future<void> _clearDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_email');
    await prefs.remove('draft_firstName');
    await prefs.remove('draft_lastName');
    await prefs.remove('draft_phone');
  }

  void _checkGoogleAuth() {
    if (Get.arguments != null && Get.arguments is Map) {
      final args = Get.arguments as Map;
      if (args['isGoogleAuth'] == true) {
        isGoogleAuth.value = true;
        emailController.text = args['email'] ?? '';
        
        // Simpan foto profil dari Google
        if (args['photoUrl'] != null) {
          googlePhotoUrl.value = args['photoUrl'];
        }

        print("Google Auth Data Loaded: ${emailController.text}");
      }
    }
  }

  void fetchInitialData() {
    fetchWilayah();
  }

  // --- STEP NAVIGATION ---

  void setMemberStatus(bool status) {
    isMember.value = status;
    currentStep.value++;
  }

  Future<bool> checkEmailExists(String email) async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return false;

      final response = await supabase
          .from('profiles')
          .select('email, nama_depan')
          .eq('email', email)
          .maybeSingle()
          .timeout(const Duration(seconds: 2));
      
      if (response == null) return false;

      // Jika nama_depan masih "user" atau kosong, kita anggap email ini 
      // masih dalam proses pendaftaran/placeholder, jadi "bolehkan" (return false).
      final namaDepan = response['nama_depan']?.toString() ?? '';
      if (namaDepan == 'user' || namaDepan.isEmpty) {
        return false;
      }

      return true; // Email benar-benar sudah terdaftar dengan profil lengkap
    } catch (e) {
      return false;
    }
  }

  Future<void> nextStep() async {
    String type = getStepType(currentStep.value);

    if (type == 'email') {
      String email = emailController.text.trim();
      if (email.isEmpty || !GetUtils.isEmail(email)) {
        Get.snackbar('Peringatan', 'Masukkan email yang valid', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      
      isLoading.value = true;
      bool exists = await checkEmailExists(email);
      isLoading.value = false;
      
      if (exists) {
        Get.snackbar('Peringatan', 'Email sudah terdaftar', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      _saveDraftData();
    } else if (type == 'name') {
      if (firstNameController.text.trim().length < 3) {
        Get.snackbar('Peringatan', 'Nama depan minimal 3 karakter', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      if (firstNameController.text.trim().length > 50) {
        Get.snackbar('Peringatan', 'Nama depan maksimal 50 karakter', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      _saveDraftData();
    } else if (type == 'phone') {
      String phone = phoneController.text.trim();
      if (phone.length < 8 || phone.length > 15 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
        Get.snackbar('Peringatan', 'Nomor telepon harus 8-15 digit angka', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      _saveDraftData();
    } else if (type == 'location') {
      if (selectedWilayahId.value == null || selectedDaerahId.value == null || selectedCabangId.value == null) {
        Get.snackbar('Peringatan', 'Mohon lengkapi lokasi keanggotaan', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
    } else if (type == 'password') {
      String password = passwordController.text;
      if (password.length < 8 || !RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)) {
        Get.snackbar('Peringatan', 'Password minimal 8 karakter, mengandung huruf besar dan angka', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      if (password != confirmPasswordController.text) {
        Get.snackbar('Peringatan', 'Konfirmasi password tidak cocok', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
    }

    if (currentStep.value < totalSteps) {
      currentStep.value++;
    }
  }

  void prevStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  void BackToLogin() async {
    if (isGoogleAuth.value && currentStep.value < totalSteps) {
      await _googleAuthService.signOut();
    }
    Get.offAllNamed(Routes.LOGIN);
  }

  // --- FETCH FUNCTIONS ---

  Future<void> fetchWilayah() async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      final response = await supabase.from('wilayah').select('id, provinsi').order('provinsi').timeout(const Duration(seconds: 2));
      wilayahList.value = List<Map<String, dynamic>>.from(response);
    } catch (e) { print("Error wilayah: $e"); }
  }

  Future<void> fetchDaerah(String wilayahId) async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      isRegionLoading.value = true;
      selectedDaerahId.value = null; selectedCabangId.value = null; selectedRantingId.value = null;
      cabangList.clear(); rantingList.clear();
      final response = await supabase.from('daerah').select('id, daerah').eq('wilayah_id', wilayahId).order('daerah').timeout(const Duration(seconds: 2));
      daerahList.value = List<Map<String, dynamic>>.from(response);
    } catch (e) { print("Error daerah: $e"); } finally { isRegionLoading.value = false; }
  }

  Future<void> fetchCabang(String daerahId) async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      isRegionLoading.value = true;
      selectedCabangId.value = null; selectedRantingId.value = null;
      rantingList.clear();
      final response = await supabase.from('cabang').select('id, cabang').eq('daerah_id', daerahId).order('cabang').timeout(const Duration(seconds: 2));
      cabangList.value = List<Map<String, dynamic>>.from(response);
    } catch (e) { print("Error cabang: $e"); } finally { isRegionLoading.value = false; }
  }

  Future<void> fetchRanting(String cabangId) async {
    try {
      if (!Get.find<ConnectivityService>().isConnected.value) return;

      isRegionLoading.value = true;
      selectedRantingId.value = null;
      final response = await supabase.from('ranting').select('id, ranting').eq('cabang_id', cabangId).order('ranting').timeout(const Duration(seconds: 2));
      rantingList.value = List<Map<String, dynamic>>.from(response);
    } catch (e) { print("Error ranting: $e"); } finally { isRegionLoading.value = false; }
  }

  // --- LOGIC PENDAFTARAN ---

  Future<void> handleSignUp() async {
    if (!Get.find<ConnectivityService>().isConnected.value) {
      Get.snackbar("Offline", "Pendaftaran memerlukan koneksi internet", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final email = emailController.text.trim();

      if (isGoogleAuth.value) {
        final user = supabase.auth.currentUser;
        if (user == null) throw 'Gagal autentikasi ke Supabase.';

        await supabase.auth.updateUser(
          UserAttributes(data: {
            'nama_depan': firstNameController.text.trim(),
            'nama_belakang': lastNameController.text.trim(),
            'no_telepon': phoneController.text.trim(),
            'wilayah_id': selectedWilayahId.value,
            'daerah_id': selectedDaerahId.value,
            'cabang_id': selectedCabangId.value,
            'ranting_id': selectedRantingId.value,
          }),
        ).timeout(const Duration(seconds: 2));

        await supabase.from('profiles').update({
          'nama_depan': firstNameController.text.trim(),
          'nama_belakang': lastNameController.text.trim(),
          'no_telepon': phoneController.text.trim(),
          'wilayah_id': selectedWilayahId.value,
          'daerah_id': selectedDaerahId.value,
          'cabang_id': selectedCabangId.value,
          'ranting_id': selectedRantingId.value,
          'foto_profile': googlePhotoUrl.value,
        }).eq('id', user.id).timeout(const Duration(seconds: 2));
      } else {
        await supabase.auth.signUp(
          email: email,
          password: passwordController.text.trim(),
          data: {
            'nama_depan': firstNameController.text.trim(),
            'nama_belakang': lastNameController.text.trim(),
            'no_telepon': phoneController.text.trim(),
            'wilayah_id': selectedWilayahId.value,
            'daerah_id': selectedDaerahId.value,
            'cabang_id': selectedCabangId.value,
            'ranting_id': selectedRantingId.value,
          }
        ).timeout(const Duration(seconds: 2));
      }

      await _clearDraftData();
      final fullName = "${firstNameController.text.trim()} ${lastNameController.text.trim()}".trim();
      await _saveLoginStatus(email, fullName);
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      Get.snackbar('Gagal', e.toString().replaceAll("Exception:", "").trim(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _saveLoginStatus(String email, String fullName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('email', email);
    await prefs.setString('nama_pengguna', fullName);
    await prefs.setString('role', 'anggota');
    await prefs.setString('wilayah_id', selectedWilayahId.value ?? '-');
    await prefs.setString('daerah_id', selectedDaerahId.value ?? '-');
    await prefs.setString('cabang_id', selectedCabangId.value ?? '-');
    await prefs.setString('ranting_id', selectedRantingId.value ?? '-');
  }

  @override
  void onClose() {
    if (isGoogleAuth.value && currentStep.value < totalSteps) {
      _googleAuthService.signOut();
    }
    super.onClose();
  }
}
