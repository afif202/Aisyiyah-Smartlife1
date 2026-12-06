import 'package:aisyiyah_smartlife/data/services/google_auth_service.dart';
import 'package:aisyiyah_smartlife/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ISignUpRepository {
  Future<Map<String, dynamic>?> checkEmailExists(String email);
  Future<List<Map<String, dynamic>>> fetchWilayah();
  Future<List<Map<String, dynamic>>> fetchDaerah(String wilayahId);
  Future<List<Map<String, dynamic>>> fetchCabang(String daerahId);
  Future<List<Map<String, dynamic>>> fetchRanting(String cabangId);
  Future<void> signUp({required String email, required String password, required Map<String, dynamic> data});
  Future<void> updateProfile(String userId, Map<String, dynamic> data);
  Future<void> updateAuthUser(Map<String, dynamic> data);
}

abstract class ISignUpUIHandler {
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText});
  void navigateToHome();
  void navigateToLogin();
}

class SignUpRepositoryImpl implements ISignUpRepository {
  final SupabaseClient supabase;
  SignUpRepositoryImpl(this.supabase);

  @override
  Future<Map<String, dynamic>?> checkEmailExists(String email) async {
    return await supabase
        .from('profiles')
        .select('email, nama_depan')
        .eq('email', email)
        .maybeSingle();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchWilayah() async {
    final response = await supabase.from('wilayah').select('id, provinsi').order('provinsi');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDaerah(String wilayahId) async {
    final response = await supabase.from('daerah').select('id, daerah').eq('wilayah_id', wilayahId).order('daerah');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCabang(String daerahId) async {
    final response = await supabase.from('cabang').select('id, cabang').eq('daerah_id', daerahId).order('cabang');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchRanting(String cabangId) async {
    final response = await supabase.from('ranting').select('id, ranting').eq('cabang_id', cabangId).order('ranting');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<void> signUp({required String email, required String password, required Map<String, dynamic> data}) async {
    await supabase.auth.signUp(email: email, password: password, data: data);
  }

  @override
  Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    await supabase.from('profiles').update(data).eq('id', userId);
  }

  @override
  Future<void> updateAuthUser(Map<String, dynamic> data) async {
    await supabase.auth.updateUser(UserAttributes(data: data));
  }
}

class SignUpUIHandlerImpl implements ISignUpUIHandler {
  @override
  void showSnackbar(String title, String message, {Color? backgroundColor, Color? colorText}) {
    Get.snackbar(title, message, backgroundColor: backgroundColor, colorText: colorText);
  }

  @override
  void navigateToHome() {
    Get.offAllNamed(Routes.HOME);
  }

  @override
  void navigateToLogin() {
    Get.offAllNamed(Routes.LOGIN);
  }
}

class TestSignUpController extends GetxController {
  final ISignUpRepository repository;
  final ISignUpUIHandler uiHandler;
  final GoogleAuthService googleAuthService;
  final SupabaseClient supabase;

  TestSignUpController({
    required this.repository,
    required this.uiHandler,
    required this.googleAuthService,
    required this.supabase,
  });

  final currentStep = 1.obs;
  final isGoogleAuth = false.obs;
  final isMember = RxnBool();
  final googlePhotoUrl = RxnString();

  int get totalSteps {
    if (isMember.value == null) return 1;
    int steps = 4;
    if (isMember.value == true) steps += 1;
    if (!isGoogleAuth.value) steps += 1;
    steps += 1;
    return steps;
  }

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

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final selectedWilayahId = RxnString();
  final selectedDaerahId = RxnString();
  final selectedCabangId = RxnString();
  final selectedRantingId = RxnString();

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
    checkGoogleAuth();
    loadDraftData();
  }

  Future<void> loadDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!isGoogleAuth.value) {
      emailController.text = prefs.getString('draft_email') ?? '';
      firstNameController.text = prefs.getString('draft_firstName') ?? '';
      lastNameController.text = prefs.getString('draft_lastName') ?? '';
      phoneController.text = prefs.getString('draft_phone') ?? '';
    }
  }

  Future<void> saveDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_email', emailController.text.trim());
    await prefs.setString('draft_firstName', firstNameController.text.trim());
    await prefs.setString('draft_lastName', lastNameController.text.trim());
    await prefs.setString('draft_phone', phoneController.text.trim());
  }

  Future<void> clearDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_email');
    await prefs.remove('draft_firstName');
    await prefs.remove('draft_lastName');
    await prefs.remove('draft_phone');
  }

  void checkGoogleAuth() {
    if (Get.arguments != null && Get.arguments is Map) {
      final args = Get.arguments as Map;
      if (args['isGoogleAuth'] == true) {
        isGoogleAuth.value = true;
        emailController.text = args['email'] ?? '';
        if (args['photoUrl'] != null) {
          googlePhotoUrl.value = args['photoUrl'];
        }
      }
    }
  }

  void fetchInitialData() {
    fetchWilayah();
  }

  void setMemberStatus(bool status) {
    isMember.value = status;
    currentStep.value++;
  }

  Future<bool> checkEmailExists(String email) async {
    try {
      final response = await repository.checkEmailExists(email);
      if (response == null) return false;
      final namaDepan = response['nama_depan']?.toString() ?? '';
      if (namaDepan == 'user' || namaDepan.isEmpty) {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  void nextStep() async {
    String type = getStepType(currentStep.value);

    if (type == 'email') {
      String email = emailController.text.trim();
      if (email.isEmpty || !GetUtils.isEmail(email)) {
        uiHandler.showSnackbar('Peringatan', 'Masukkan email yang valid', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      isLoading.value = true;
      bool exists = await checkEmailExists(email);
      isLoading.value = false;
      if (exists) {
        uiHandler.showSnackbar('Peringatan', 'Email sudah terdaftar', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      saveDraftData();
    } else if (type == 'name') {
      if (firstNameController.text.trim().length < 3) {
        uiHandler.showSnackbar('Peringatan', 'Nama depan minimal 3 karakter', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      saveDraftData();
    } else if (type == 'phone') {
      String phone = phoneController.text.trim();
      if (phone.length < 8 || phone.length > 15 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
        uiHandler.showSnackbar('Peringatan', 'Nomor telepon harus 8-15 digit angka', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      saveDraftData();
    } else if (type == 'location') {
      if (selectedWilayahId.value == null || selectedDaerahId.value == null || selectedCabangId.value == null) {
        uiHandler.showSnackbar('Peringatan', 'Mohon lengkapi lokasi keanggotaan', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
    } else if (type == 'password') {
      String password = passwordController.text;
      if (password.length < 8 || !RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)) {
        uiHandler.showSnackbar('Peringatan', 'Password minimal 8 karakter, mengandung huruf besar dan angka', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }
      if (password != confirmPasswordController.text) {
        uiHandler.showSnackbar('Peringatan', 'Konfirmasi password tidak cocok', backgroundColor: Colors.orange, colorText: Colors.white);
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
      await googleAuthService.signOut();
    }
    uiHandler.navigateToLogin();
  }

  Future<void> fetchWilayah() async {
    try {
      wilayahList.value = await repository.fetchWilayah();
    } catch (e) { debugPrint("Error wilayah: $e"); }
  }

  Future<void> fetchDaerah(String wilayahId) async {
    try {
      isRegionLoading.value = true;
      selectedDaerahId.value = null; selectedCabangId.value = null; selectedRantingId.value = null;
      cabangList.clear(); rantingList.clear();
      daerahList.value = await repository.fetchDaerah(wilayahId);
    } catch (e) { debugPrint("Error daerah: $e"); } finally { isRegionLoading.value = false; }
  }

  Future<void> fetchCabang(String daerahId) async {
    try {
      isRegionLoading.value = true;
      selectedCabangId.value = null; selectedRantingId.value = null;
      rantingList.clear();
      cabangList.value = await repository.fetchCabang(daerahId);
    } catch (e) { debugPrint("Error cabang: $e"); } finally { isRegionLoading.value = false; }
  }

  Future<void> fetchRanting(String cabangId) async {
    try {
      isRegionLoading.value = true;
      selectedRantingId.value = null;
      rantingList.value = await repository.fetchRanting(cabangId);
    } catch (e) { debugPrint("Error ranting: $e"); } finally { isRegionLoading.value = false; }
  }

  Future<void> handleSignUp() async {
    isLoading.value = true;
    try {
      final email = emailController.text.trim();
      final profileData = {
        'nama_depan': firstNameController.text.trim(),
        'nama_belakang': lastNameController.text.trim(),
        'no_telepon': phoneController.text.trim(),
        'wilayah_id': selectedWilayahId.value,
        'daerah_id': selectedDaerahId.value,
        'cabang_id': selectedCabangId.value,
        'ranting_id': selectedRantingId.value,
      };

      if (isGoogleAuth.value) {
        final user = supabase.auth.currentUser;
        if (user == null) throw 'Gagal autentikasi ke Supabase.';

        await repository.updateAuthUser(profileData);
        await repository.updateProfile(user.id, {
          ...profileData,
          'foto_profile': googlePhotoUrl.value,
        });
      } else {
        await repository.signUp(
          email: email,
          password: passwordController.text.trim(),
          data: profileData,
        );
      }

      await clearDraftData();
      final fullName = "${firstNameController.text.trim()} ${lastNameController.text.trim()}".trim();
      await saveLoginStatus(email, fullName);
      uiHandler.navigateToHome();
    } catch (e) {
      uiHandler.showSnackbar('Gagal', e.toString().replaceAll("Exception:", "").trim(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveLoginStatus(String email, String fullName) async {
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
      googleAuthService.signOut();
    }
    super.onClose();
  }
}
