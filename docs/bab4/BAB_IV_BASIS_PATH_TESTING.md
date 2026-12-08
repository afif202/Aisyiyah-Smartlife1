# Bab IV — Hasil dan Pembahasan (Basis Path Testing)
**Judul Skripsi:** Pengujian White Box Menggunakan Basis Path Testing pada Modul Autentikasi Multi-Role dan Transaksi Donasi Aplikasi 'Aisyiyah Smartlife  
**Branch Kode Sumber:** `skripsi`  
**Metode:** Ekstraksi Kode Sumber → Pemetaan Simpul (Node Mapping) → Flowchart (SVG) → Control Flow Graph / CFG (SVG) → Cyclomatic Complexity $V(G) = E - N + 2P$ → Independent Path → Draft Matriks Kasus Uji

---

## Rekapitulasi Cyclomatic Complexity Seluruh Fungsi Uji

| No | Modul | Fitur / Controller | Fungsi / Method | $N$ | $E$ | $P$ | $V(G)$ | Jumlah Test Case | Flowchart | CFG |
| :-: | :--- | :--- | :--- | :-: | :-: | :-: | :-: | :-: | :--- | :--- |
| 01 | Autentikasi | Splash Screen | `_checkLoginStatus()` | 7 | 8 | 1 | **3** | 3 | [SVG](svg/01_splash_checkLoginStatus_flowchart.svg) | [SVG](svg/01_splash_checkLoginStatus_cfg.svg) |
| 02 | Autentikasi | Login | `handleLogin()` | 18 | 26 | 1 | **10** | 10 | [SVG](svg/02_login_handleLogin_flowchart.svg) | [SVG](svg/02_login_handleLogin_cfg.svg) |
| 03 | Autentikasi | Sign Up | `nextStep()` | 28 | 41 | 1 | **15** | 15 | [SVG](svg/03_signup_nextStep_flowchart.svg) | [SVG](svg/03_signup_nextStep_cfg.svg) |
| 04 | Autentikasi | Sign Up | `handleSignUp()` | 11 | 15 | 1 | **6** | 6 | [SVG](svg/04_signup_handleSignUp_flowchart.svg) | [SVG](svg/04_signup_handleSignUp_cfg.svg) |
| 05 | Autentikasi | Forgot Password | `sendOtpCode()` | 10 | 13 | 1 | **5** | 5 | [SVG](svg/05_forgot_sendOtpCode_flowchart.svg) | [SVG](svg/05_forgot_sendOtpCode_cfg.svg) |
| 06 | Autentikasi | Forgot Password | `verifyOtpCode()` | 11 | 15 | 1 | **6** | 6 | [SVG](svg/06_forgot_verifyOtpCode_flowchart.svg) | [SVG](svg/06_forgot_verifyOtpCode_cfg.svg) |
| 07 | Autentikasi | Forgot Password | `createNewPassword()` | 12 | 16 | 1 | **6** | 6 | [SVG](svg/07_forgot_createNewPassword_flowchart.svg) | [SVG](svg/07_forgot_createNewPassword_cfg.svg) |
| 08 | Autentikasi | Profile | `fetchLayananData()` | 24 | 35 | 1 | **13** | 13 | [SVG](svg/08_profile_fetchLayananData_flowchart.svg) | [SVG](svg/08_profile_fetchLayananData_cfg.svg) |
| 09 | Autentikasi | Profile | `handleLogout()` | 6 | 6 | 1 | **2** | 2 | [SVG](svg/09_profile_handleLogout_flowchart.svg) | [SVG](svg/09_profile_handleLogout_cfg.svg) |
| | | **Subtotal Autentikasi** | **9 Fungsi** | **127** | **175** | — | **66** | **66** | | |
| 10 | Donasi | Donasi (Role Guard) | `checkPimpinanStatus()` | 7 | 10 | 1 | **5** | 5 | [SVG](svg/10_donasi_checkPimpinanStatus_flowchart.svg) | [SVG](svg/10_donasi_checkPimpinanStatus_cfg.svg) |
| 11 | Donasi | Donasi (List Bayar) | `processPayment()` & `_executePaymentToApi()` | 13 | 18 | 1 | **7** | 7 | [SVG](svg/11_donasi_processPayment_flowchart.svg) | [SVG](svg/11_donasi_processPayment_cfg.svg) |
| 12 | Donasi | Detail Donasi | `bayarDonasi()` | 13 | 18 | 1 | **7** | 7 | [SVG](svg/12_donasi_bayarDonasi_flowchart.svg) | [SVG](svg/12_donasi_bayarDonasi_cfg.svg) |
| 13 | Donasi | Riwayat Donasi | `continuePayment()` | 4 | 4 | 1 | **2** | 2 | [SVG](svg/13_donasi_continuePayment_flowchart.svg) | [SVG](svg/13_donasi_continuePayment_cfg.svg) |
| 14 | Donasi | Form Donasi (CRUD) | `saveDonasi()` | 25 | 38 | 1 | **15** | 15 | [SVG](svg/14_donasi_saveDonasi_flowchart.svg) | [SVG](svg/14_donasi_saveDonasi_cfg.svg) |
| | | **Subtotal Donasi** | **5 Fungsi** | **62** | **88** | — | **36** | **36** | | |
| | | **TOTAL KESELURUHAN** | **14 Fungsi Inti** | **189** | **263** | — | **102** | **102** | **14 Flowchart** | **14 CFG** |

---

# BAGIAN I — MODUL AUTENTIKASI MULTI-ROLE

## 01. `Splashscreen_controller._checkLoginStatus()`
**File:** `lib/splash_screen/controllers/splashscreen_controller.dart` (L49–L64)  
**Diagram:** [Flowchart](svg/01_splash_checkLoginStatus_flowchart.svg) | [CFG](svg/01_splash_checkLoginStatus_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L50–53 | Ambil `SharedPreferences`, baca `isLoggedIn` (default `false`), `email`, dan inisialisasi `NotificationService`. |
| 2 | L56a | Keputusan: `isLoggedIn == true`? |
| 3 | L56b | Keputusan: `email != null`? |
| 4 | L57–58 | `Get.offAllNamed(Routes.HOME)` dan `notif.checkTerminatedNotification()`. |
| 5 | L59–60 | `Get.offAllNamed(Routes.MY_QURAN)` (Tamu / Guest). |
| 6 | L61–62 | `Get.offAllNamed(Routes.LOGIN)`. |
| 7 | L64 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 7, E = 8, P = 1 \Rightarrow V(G) = 8 - 7 + 2(1) = 3$
1. **Path 1:** `1 → 2 → 3 → 4 → 7`
2. **Path 2:** `1 → 2 → 3 → 5 → 7`
3. **Path 3:** `1 → 2 → 6 → 7`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-SPL-01 | `_checkLoginStatus()` | P1 | `isLoggedIn: true`, `email: "kader@aisyiyah.org"` | Sesi Anggota/Pengurus aktif | Navigasi ke `Routes.HOME` & `checkTerminatedNotification()` dipanggil |
| TC-SPL-02 | `_checkLoginStatus()` | P2 | `isLoggedIn: true`, `email: null` | Sesi Tamu (Guest) | Navigasi ke `Routes.MY_QURAN` |
| TC-SPL-03 | `_checkLoginStatus()` | P3 | `isLoggedIn: false`, `email: null` | Belum login | Navigasi ke `Routes.LOGIN` |

---

## 02. `LoginController.handleLogin()`
**File:** `lib/login/controllers/login_controller.dart` (L26–L81)  
**Diagram:** [Flowchart](svg/02_login_handleLogin_flowchart.svg) | [CFG](svg/02_login_handleLogin_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L27–28 | Ambil dan `trim()` `email` serta `password`. |
| 2 | L30 | Keputusan: `email.isEmpty \|\| password.isEmpty`? |
| 3 | L31–32 | Snackbar `"Email dan password harus diisi"`, `return`. |
| 4 | L35 | Keputusan: `!GetUtils.isEmail(email)`? |
| 5 | L36–37 | Snackbar `"Format email tidak valid"`, `return`. |
| 6 | L40 | Keputusan: `lockoutUntil != null && now.isBefore(lockoutUntil!)`? |
| 7 | L41–44 | Hitung sisa blokir, snackbar `"Terblokir"`, `return`. |
| 8 | L47–52 | `isLoading = true`; `supabase.auth.signInWithPassword().timeout(2s)` [try]. |
| 9 | L54 | Keputusan: `response.user == null`? (Ya → `throw AuthException`). |
| 10 | L56–61 | Reset `failedAttempts = 0`, `lockoutUntil = null`, `logLogin`, query `profiles.maybeSingle().timeout(2s)`. |
| 11 | L62 | Keputusan: `profile == null`? (Ya → `throw AuthException`). |
| 12 | L64–67 | Susun `fullName`, `_saveLoginStatus(...)`, `Get.offAllNamed(Routes.HOME)`. |
| 13 | L68–70 | `on AuthException`: `failedAttempts++`; Keputusan: `failedAttempts >= 3`? |
| 14 | L71–72 | Set `lockoutUntil = now + 2 menit`, snackbar `"Terblokir"`. |
| 15 | L74 | Snackbar `"Gagal Login (Percobaan: X/3)"`. |
| 16 | L76–77 | `catch (e)`: snackbar `"Terjadi kesalahan sistem."`. |
| 17 | L78–79 | `finally`: `isLoading = false`. |
| 18 | L81 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 18, E = 26, P = 1 \Rightarrow V(G) = 26 - 18 + 2(1) = 10$
1. **Path 1:** `1 → 2 → 3 → 18`
2. **Path 2:** `1 → 2 → 4 → 5 → 18`
3. **Path 3:** `1 → 2 → 4 → 6 → 7 → 18`
4. **Path 4:** `1 → 2 → 4 → 6 → 8 → 13 → 15 → 17 → 18`
5. **Path 5:** `1 → 2 → 4 → 6 → 8 → 13 → 14 → 17 → 18`
6. **Path 6:** `1 → 2 → 4 → 6 → 8 → 16 → 17 → 18`
7. **Path 7:** `1 → 2 → 4 → 6 → 8 → 9 → 13 → 15 → 17 → 18`
8. **Path 8:** `1 → 2 → 4 → 6 → 8 → 9 → 10 → 16 → 17 → 18`
9. **Path 9:** `1 → 2 → 4 → 6 → 8 → 9 → 10 → 11 → 13 → 15 → 17 → 18`
10. **Path 10:** `1 → 2 → 4 → 6 → 8 → 9 → 10 → 11 → 12 → 17 → 18`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-LGN-01 | `handleLogin()` | P1 | `email: ""`, `password: ""` | Input kosong | Snackbar error kosong, proses berhenti |
| TC-LGN-02 | `handleLogin()` | P2 | `email: "user.invalid"`, `password: "Pass1234"` | Format email salah | Snackbar format email tidak valid |
| TC-LGN-03 | `handleLogin()` | P3 | `email: "a@b.com"`, `lockoutUntil: now + 90s` | Masih dalam masa blokir | Snackbar `"Terblokir"` dengan sisa waktu |
| TC-LGN-04 | `handleLogin()` | P4 | `failedAttempts: 0`, Mock auth throw `AuthException` | Kredensial salah (< 3x) | `failedAttempts == 1`, snackbar `1/3`, `isLoading == false` |
| TC-LGN-05 | `handleLogin()` | P5 | `failedAttempts: 2`, Mock auth throw `AuthException` | Kredensial salah ke-3 | `failedAttempts == 3`, `lockoutUntil` diset +2 menit, snackbar `"Terblokir"` |
| TC-LGN-06 | `handleLogin()` | P6 | Mock `signInWithPassword` throw `TimeoutException` | Timeout jaringan auth (> 2s) | Snackbar `"Terjadi kesalahan sistem."`, `isLoading == false` |
| TC-LGN-07 | `handleLogin()` | P7 | Mock `signInWithPassword` → `AuthResponse(user: null)` | User null dari Supabase | Lempar `AuthException`, `failedAttempts++`, snackbar `"Gagal Login"` |
| TC-LGN-08 | `handleLogin()` | P8 | Mock auth sukses, query `profiles` throw `TimeoutException` | Timeout query `profiles` | `failedAttempts == 0`, snackbar `"Terjadi kesalahan sistem."` |
| TC-LGN-09 | `handleLogin()` | P9 | Mock auth sukses, query `profiles` → `null` | Baris profil tidak ada | Lempar `AuthException`, snackbar `"Gagal Login"` |
| TC-LGN-10 | `handleLogin()` | P10 | Mock auth & `profiles` lengkap | Login sukses penuh | `logLogin`, simpan `SharedPreferences`, navigasi `Routes.HOME` |

---

## 03. `SignUp_controller.nextStep()`
**File:** `lib/signup/controllers/signup_controller.dart` (L162–L218)  
**Diagram:** [Flowchart](svg/03_signup_nextStep_flowchart.svg) | [CFG](svg/03_signup_nextStep_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L163 | Ambil `type = getStepType(currentStep.value)`. |
| 2 | L165 | Keputusan: `type == 'email'`? |
| 3 | L166–167 | Trim `email`; Keputusan: `email.isEmpty \|\| !GetUtils.isEmail(email)`? |
| 4 | L168–169 | Snackbar `"Masukkan email yang valid"`, `return`. |
| 5 | L172–176 | `checkEmailExists(email)`; Keputusan: `exists == true`? |
| 6 | L177–178 | Snackbar `"Email sudah terdaftar"`, `return`. |
| 7 | L180 | `_saveDraftData()`. |
| 8 | L181 | Keputusan: `type == 'name'`? |
| 9 | L182 | Keputusan: `firstName.trim().length < 3`? |
| 10 | L183–184 | Snackbar `"Nama depan minimal 3 karakter"`, `return`. |
| 11 | L186 | Keputusan: `firstName.trim().length > 50`? |
| 12 | L187–188 | Snackbar `"Nama depan maksimal 50 karakter"`, `return`. |
| 13 | L190 | `_saveDraftData()`. |
| 14 | L191 | Keputusan: `type == 'phone'`? |
| 15 | L192–193 | Keputusan: `phone.length < 8 \|\| phone.length > 15 \|\| !RegExp(r'^[0-9]+$').hasMatch(phone)`? |
| 16 | L194–195 | Snackbar `"Nomor telepon harus 8-15 digit angka"`, `return`. |
| 17 | L197 | `_saveDraftData()`. |
| 18 | L198 | Keputusan: `type == 'location'`? |
| 19 | L199 | Keputusan: `wilayah == null \|\| daerah == null \|\| cabang == null`? |
| 20 | L200–201 | Snackbar `"Mohon lengkapi lokasi keanggotaan"`, `return`. |
| 21 | L203 | Keputusan: `type == 'password'`? |
| 22 | L204–205 | Keputusan: `password.length < 8 \|\| !RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)`? |
| 23 | L206–207 | Snackbar syarat password, `return`. |
| 24 | L209 | Keputusan: `password != confirmPasswordController.text`? |
| 25 | L210–211 | Snackbar `"Konfirmasi password tidak cocok"`, `return`. |
| 26 | L215 | Keputusan: `currentStep.value < totalSteps`? |
| 27 | L216 | `currentStep.value++`. |
| 28 | L218 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 28, E = 41, P = 1 \Rightarrow V(G) = 41 - 28 + 2(1) = 15$
1. **P1:** `1 → 2 → 3 → 4 → 28`
2. **P2:** `1 → 2 → 3 → 5 → 6 → 28`
3. **P3:** `1 → 2 → 3 → 5 → 7 → 26 → 27 → 28`
4. **P4:** `1 → 2 → 8 → 9 → 10 → 28`
5. **P5:** `1 → 2 → 8 → 9 → 11 → 12 → 28`
6. **P6:** `1 → 2 → 8 → 9 → 11 → 13 → 26 → 27 → 28`
7. **P7:** `1 → 2 → 8 → 14 → 15 → 16 → 28`
8. **P8:** `1 → 2 → 8 → 14 → 15 → 17 → 26 → 27 → 28`
9. **P9:** `1 → 2 → 8 → 14 → 18 → 19 → 20 → 28`
10. **P10:** `1 → 2 → 8 → 14 → 18 → 19 → 26 → 27 → 28`
11. **P11:** `1 → 2 → 8 → 14 → 18 → 21 → 22 → 23 → 28`
12. **P12:** `1 → 2 → 8 → 14 → 18 → 21 → 22 → 24 → 25 → 28`
13. **P13:** `1 → 2 → 8 → 14 → 18 → 21 → 22 → 24 → 26 → 27 → 28`
14. **P14:** `1 → 2 → 8 → 14 → 18 → 21 → 26 → 27 → 28`
15. **P15:** `1 → 2 → 8 → 14 → 18 → 21 → 26 → 28`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-SGN-01 | `nextStep()` | P1 | Step `email`, `email: "invalid"` | Email kosong/salah | Snackbar validasi email, step tetap |
| TC-SGN-02 | `nextStep()` | P2 | Step `email`, Mock `checkEmailExists` → `true` | Email sudah terdaftar | Snackbar `"Email sudah terdaftar"`, step tetap |
| TC-SGN-03 | `nextStep()` | P3 | Step `email`, Mock `checkEmailExists` → `false` | Email valid & tersedia | Draft tersimpan, `currentStep++` |
| TC-SGN-04 | `nextStep()` | P4 | Step `name`, `firstName: "Ai"` | Nama < 3 karakter | Snackbar min 3 karakter, step tetap |
| TC-SGN-05 | `nextStep()` | P5 | Step `name`, `firstName` 51 char | Nama > 50 karakter | Snackbar maks 50 karakter, step tetap |
| TC-SGN-06 | `nextStep()` | P6 | Step `name`, `firstName: "Aisyah"` | Nama valid (3–50 char) | Draft tersimpan, `currentStep++` |
| TC-SGN-07 | `nextStep()` | P7 | Step `phone`, `phone: "0812ab"` | Telepon bukan 8–15 digit | Snackbar format telepon, step tetap |
| TC-SGN-08 | `nextStep()` | P8 | Step `phone`, `phone: "081234567890"` | Telepon valid | Draft tersimpan, `currentStep++` |
| TC-SGN-09 | `nextStep()` | P9 | Step `location`, `cabangId: null` | Lokasi belum lengkap | Snackbar lengkapi lokasi, step tetap |
| TC-SGN-10 | `nextStep()` | P10 | Step `location`, wilayah/daerah/cabang terisi | Lokasi lengkap | `currentStep++` |
| TC-SGN-11 | `nextStep()` | P11 | Step `password`, `password: "lemah12"` | Password lemah | Snackbar syarat password, step tetap |
| TC-SGN-12 | `nextStep()` | P12 | Step `password`, `"Kuat1234"` vs `"Beda1234"` | Konfirmasi tidak cocok | Snackbar konfirmasi beda, step tetap |
| TC-SGN-13 | `nextStep()` | P13 | Step `password`, `"Kuat1234"` & cocok | Password valid & cocok | `currentStep++` |
| TC-SGN-14 | `nextStep()` | P14 | Step `membership`, `currentStep < totalSteps` | Step non-validasi | Langsung `currentStep++` |
| TC-SGN-15 | `nextStep()` | P15 | Step `success`, `currentStep == totalSteps` | Sudah di step terakhir | `currentStep` tidak berubah |

---

## 04. `SignUp_controller.handleSignUp()`
**File:** `lib/signup/controllers/signup_controller.dart` (L281–L342)  
**Diagram:** [Flowchart](svg/04_signup_handleSignUp_flowchart.svg) | [CFG](svg/04_signup_handleSignUp_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L282 | Keputusan: `!ConnectivityService.isConnected.value` (offline)? |
| 2 | L283–284 | Snackbar `"Offline"`, `return`. |
| 3 | L287–289 | `isLoading = true`; trim `email`; masuk `try`. |
| 4 | L291 | Keputusan: `isGoogleAuth.value == true`? |
| 5 | L292–293 | Ambil `user = currentUser`; Keputusan: `user == null`? (Ya → `throw`). |
| 6 | L295–316 | `auth.updateUser().timeout(2s)` dan `profiles.update().timeout(2s)`. |
| 7 | L318–330 | `auth.signUp(email, password, data).timeout(2s)`. |
| 8 | L333–336 | `_clearDraftData()`, `_saveLoginStatus()`, `Get.offAllNamed(Routes.HOME)`. |
| 9 | L337–338 | `catch (e)`: snackbar `"Gagal"`. |
| 10 | L339–340 | `finally`: `isLoading = false`. |
| 11 | L342 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 11, E = 15, P = 1 \Rightarrow V(G) = 15 - 11 + 2(1) = 6$
1. **P1:** `1 → 2 → 11`
2. **P2:** `1 → 3 → 4 → 5 → 9 → 10 → 11`
3. **P3:** `1 → 3 → 4 → 5 → 6 → 9 → 10 → 11`
4. **P4:** `1 → 3 → 4 → 5 → 6 → 8 → 10 → 11`
5. **P5:** `1 → 3 → 4 → 7 → 9 → 10 → 11`
6. **P6:** `1 → 3 → 4 → 7 → 8 → 10 → 11`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-REG-01 | `handleSignUp()` | P1 | Mock `isConnected = false` | Perangkat offline | Snackbar `"Offline"`, berhenti |
| TC-REG-02 | `handleSignUp()` | P2 | `isGoogleAuth = true`, Mock `currentUser = null` | Sesi Google Auth hilang | Snackbar `"Gagal"`, `isLoading == false` |
| TC-REG-03 | `handleSignUp()` | P3 | `isGoogleAuth = true`, Mock `updateUser`/`profiles.update` throw `TimeoutException` | Timeout/error update Google | Masuk `catch`, snackbar `"Gagal"`, `isLoading == false` |
| TC-REG-04 | `handleSignUp()` | P4 | `isGoogleAuth = true`, Mock update sukses | Registrasi Google sukses | Draft terhapus, sesi tersimpan, navigasi `HOME` |
| TC-REG-05 | `handleSignUp()` | P5 | `isGoogleAuth = false`, Mock `auth.signUp` throw error/timeout | Gagal daftar email/password | Masuk `catch`, snackbar `"Gagal"`, `isLoading == false` |
| TC-REG-06 | `handleSignUp()` | P6 | `isGoogleAuth = false`, Mock `auth.signUp` sukses | Daftar email/password sukses | Draft terhapus, sesi tersimpan, navigasi `HOME` |

---

## 05. `ForgotPasswordController.sendOtpCode()`
**File:** `lib/forgot_password/controllers/forgot_password_controller.dart` (L24–L48)  
**Diagram:** [Flowchart](svg/05_forgot_sendOtpCode_flowchart.svg) | [CFG](svg/05_forgot_sendOtpCode_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L25 | Keputusan: `!ConnectivityService.isConnected.value` (offline)? |
| 2 | L26–27 | Snackbar `"Offline"`, `return`. |
| 3 | L30 | Keputusan: `emailController.text.isEmpty \|\| !GetUtils.isEmail(...)`? |
| 4 | L31–32 | Snackbar `"Masukkan email yang valid"`, `return`. |
| 5 | L35–37 | `isLoading = true`; `supabase.auth.resetPasswordForEmail(email).timeout(2s)` [try]. |
| 6 | L38–40 | `logCustomEvent('forgot_password_request')`, snackbar `"Sukses"`, `Get.toNamed(Routes.VERIFY_OTP)`. |
| 7 | L41–42 | `on AuthException`: snackbar `"Gagal"`. |
| 8 | L43–44 | `catch (e)`: snackbar `"Terjadi kesalahan sistem"`. |
| 9 | L45–46 | `finally`: `isLoading = false`. |
| 10 | L48 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 10, E = 13, P = 1 \Rightarrow V(G) = 13 - 10 + 2(1) = 5$
1. **P1:** `1 → 2 → 10`
2. **P2:** `1 → 3 → 4 → 10`
3. **P3:** `1 → 3 → 5 → 6 → 9 → 10`
4. **P4:** `1 → 3 → 5 → 7 → 9 → 10`
5. **P5:** `1 → 3 → 5 → 8 → 9 → 10`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-FGP-01 | `sendOtpCode()` | P1 | Mock `isConnected = false` | Offline | Snackbar `"Offline"`, tidak panggil Supabase |
| TC-FGP-02 | `sendOtpCode()` | P2 | `isConnected = true`, `email: "salah"` | Email kosong/tidak valid | Snackbar `"Masukkan email yang valid"` |
| TC-FGP-03 | `sendOtpCode()` | P3 | `email: "user@aisyiyah.org"`, Mock sukses | Pengiriman OTP berhasil | Log analytics, snackbar `"Sukses"`, navigasi `Routes.VERIFY_OTP` |
| TC-FGP-04 | `sendOtpCode()` | P4 | Mock `resetPasswordForEmail` throw `AuthException` | Rate limit / error Auth | Snackbar `"Gagal"`, `isLoading == false` |
| TC-FGP-05 | `sendOtpCode()` | P5 | Mock `resetPasswordForEmail` throw `TimeoutException` | Timeout jaringan (> 2s) | Snackbar `"Terjadi kesalahan sistem"`, `isLoading == false` |

---

## 06. `ForgotPasswordController.verifyOtpCode()`
**File:** `lib/forgot_password/controllers/forgot_password_controller.dart` (L51–L82)  
**Diagram:** [Flowchart](svg/06_forgot_verifyOtpCode_flowchart.svg) | [CFG](svg/06_forgot_verifyOtpCode_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L52 | Keputusan: `!ConnectivityService.isConnected.value` (offline)? |
| 2 | L53–54 | Snackbar `"Offline"`, `return`. |
| 3 | L57–58 | Trim `otp`; Keputusan: `otp.isEmpty \|\| otp.length > 10 \|\| !RegExp(r'^[0-9]+$').hasMatch(otp)`? |
| 4 | L59–60 | Snackbar format OTP angka 1–10 digit, `return`. |
| 5 | L63–69 | `isLoading = true`; `supabase.auth.verifyOTP(recovery).timeout(2s)` [try]. |
| 6 | L71 | Keputusan: `response.session != null`? |
| 7 | L72–73 | Snackbar `"OTP Valid"`, `Get.toNamed(Routes.RESET_PASSWORD)`. |
| 8 | L75–76 | `on AuthException`: snackbar `"OTP Salah"`. |
| 9 | L77–78 | `catch (e)`: snackbar `"Gagal memverifikasi OTP"`. |
| 10 | L79–80 | `finally`: `isLoading = false`. |
| 11 | L82 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 11, E = 15, P = 1 \Rightarrow V(G) = 15 - 11 + 2(1) = 6$
1. **P1:** `1 → 2 → 11`
2. **P2:** `1 → 3 → 4 → 11`
3. **P3:** `1 → 3 → 5 → 6 → 7 → 10 → 11`
4. **P4:** `1 → 3 → 5 → 6 → 10 → 11`
5. **P5:** `1 → 3 → 5 → 8 → 10 → 11`
6. **P6:** `1 → 3 → 5 → 9 → 10 → 11`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-OTP-01 | `verifyOtpCode()` | P1 | Mock `isConnected = false` | Offline | Snackbar `"Offline"` |
| TC-OTP-02 | `verifyOtpCode()` | P2 | `otp: "12AB"` / `""` / 11 digit | Format OTP tidak valid | Snackbar error format OTP |
| TC-OTP-03 | `verifyOtpCode()` | P3 | `otp: "123456"`, Mock `session != null` | OTP valid | Snackbar `"OTP Valid"`, navigasi `Routes.RESET_PASSWORD` |
| TC-OTP-04 | `verifyOtpCode()` | P4 | `otp: "123456"`, Mock `AuthResponse(session: null)` | Respons tanpa session (silent fail) | Tidak navigasi, `isLoading == false` *(temuan UX)* |
| TC-OTP-05 | `verifyOtpCode()` | P5 | Mock `verifyOTP` throw `AuthException("Token expired")` | OTP salah/kedaluwarsa | Snackbar `"OTP Salah"`, `isLoading == false` |
| TC-OTP-06 | `verifyOtpCode()` | P6 | Mock `verifyOTP` throw `TimeoutException` | Timeout verifikasi (> 2s) | Snackbar `"Gagal memverifikasi OTP"`, `isLoading == false` |

---

## 07. `ForgotPasswordController.createNewPassword()`
**File:** `lib/forgot_password/controllers/forgot_password_controller.dart` (L85–L117)  
**Diagram:** [Flowchart](svg/07_forgot_createNewPassword_flowchart.svg) | [CFG](svg/07_forgot_createNewPassword_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L86 | Keputusan: `!ConnectivityService.isConnected.value` (offline)? |
| 2 | L87–88 | Snackbar `"Offline"`, `return`. |
| 3 | L91–92 | Keputusan: `password.length < 8 \|\| !RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)`? |
| 4 | L93–94 | Snackbar syarat password, `return`. |
| 5 | L97 | Keputusan: `password != confirmPasswordController.text`? |
| 6 | L98–99 | Snackbar `"Konfirmasi password tidak cocok"`, `return`. |
| 7 | L102–106 | `isLoading = true`; `supabase.auth.updateUser(UserAttributes(password)).timeout(2s)` [try]. |
| 8 | L108–109 | Snackbar `"Sukses"`, `Get.offAllNamed(Routes.LOGIN)`. |
| 9 | L110–111 | `on AuthException`: snackbar `"Gagal"`. |
| 10 | L112–113 | `catch (e)`: snackbar `"Gagal memperbarui password"`. |
| 11 | L114–115 | `finally`: `isLoading = false`. |
| 12 | L117 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 12, E = 16, P = 1 \Rightarrow V(G) = 16 - 12 + 2(1) = 6$
1. **P1:** `1 → 2 → 12`
2. **P2:** `1 → 3 → 4 → 12`
3. **P3:** `1 → 3 → 5 → 6 → 12`
4. **P4:** `1 → 3 → 5 → 7 → 8 → 11 → 12`
5. **P5:** `1 → 3 → 5 → 7 → 9 → 11 → 12`
6. **P6:** `1 → 3 → 5 → 7 → 10 → 11 → 12`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-RST-01 | `createNewPassword()` | P1 | Mock `isConnected = false` | Offline | Snackbar `"Offline"` |
| TC-RST-02 | `createNewPassword()` | P2 | `password: "abc123"` | Password < 8 char / tanpa kapital | Snackbar syarat password |
| TC-RST-03 | `createNewPassword()` | P3 | `password: "Baru1234"`, `confirm: "Beda1234"` | Konfirmasi berbeda | Snackbar `"Konfirmasi password tidak cocok"` |
| TC-RST-04 | `createNewPassword()` | P4 | `password: "Baru1234"`, cocok, Mock sukses | Update password berhasil | Snackbar `"Sukses"`, navigasi `Routes.LOGIN` |
| TC-RST-05 | `createNewPassword()` | P5 | Mock `updateUser` throw `AuthException` | Error autentikasi / password sama | Snackbar `"Gagal"`, `isLoading == false` |
| TC-RST-06 | `createNewPassword()` | P6 | Mock `updateUser` throw `TimeoutException` | Timeout (> 2s) | Snackbar `"Gagal memperbarui password"`, `isLoading == false` |

---

## 08. `Profile_controller.fetchLayananData()`
**File:** `lib/profile/controllers/Profile_controller.dart` (L149–L220)  
**Diagram:** [Flowchart](svg/08_profile_fetchLayananData_flowchart.svg) | [CFG](svg/08_profile_fetchLayananData_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L151 | Keputusan: `!ConnectivityService.isConnected.value` (offline)? |
| 2 | L153–159 | Init `conditions = []`; Keputusan: `userRantingId != null`? |
| 3 | L160 | Tambah filter `ranting_id.eq.$userRantingId`. |
| 4 | L164 | Keputusan: `userCabangId != null`? |
| 5 | L165 | Tambah filter `and(cabang_id.eq...,ranting_id.is.null)`. |
| 6 | L169 | Keputusan: `userDaerahId != null`? |
| 7 | L170 | Tambah filter `and(daerah_id.eq...,cabang_id.is.null)`. |
| 8 | L174 | Keputusan: `userWilayahId != null`? |
| 9 | L175 | Tambah filter `and(wilayah_id.eq...,daerah_id.is.null)`. |
| 10 | L178 | Keputusan: `conditions.isEmpty`? |
| 11 | L179–180 | Print warning lokasi kosong, `return`. |
| 12 | L184–195 | Query `layanan.select().or(...).timeout(2s)` [try]; clear 4 list observable. |
| 13 | L198 | Loop `for (var rawItem in data)`: masih ada item? |
| 14 | L199–200 | Keputusan: `item['ranting_id'] != null`? |
| 15 | L201 | Tambah ke `layananRantingList`. |
| 16 | L202 | Keputusan: `item['cabang_id'] != null`? |
| 17 | L203 | Tambah ke `layananCabangList`. |
| 18 | L204 | Keputusan: `item['daerah_id'] != null`? |
| 19 | L205 | Tambah ke `layananDaerahList`. |
| 20 | L206 | Keputusan: `item['wilayah_id'] != null`? |
| 21 | L207 | Tambah ke `layananWilayahList`. |
| 22 | L211–216 | Simpan hasil grouping ke Hive `_cacheBox.put('layanan_data', ...)`. |
| 23 | L217–218 | `catch (e)`: print `"Error fetching layanan"`. |
| 24 | L220 | Selesai. |

### Cyclomatic Complexity & Independent Paths (Terverifikasi Rank Linear = 13/13)
$N = 24, E = 35, P = 1 \Rightarrow V(G) = 35 - 24 + 2(1) = 13$
1. **P1:** `1 → 24`
2. **P2:** `1 → 2 → 4 → 6 → 8 → 10 → 11 → 24`
3. **P3:** `1 → 2 → 3 → 4 → 6 → 8 → 10 → 12 → 23 → 24`
4. **P4:** `1 → 2 → 3 → 4 → 6 → 8 → 10 → 12 → 13 → 22 → 24`
5. **P5:** `1 → 2 → 4 → 5 → 6 → 8 → 10 → 12 → 13 → 22 → 24`
6. **P6:** `1 → 2 → 4 → 6 → 7 → 8 → 10 → 12 → 13 → 22 → 24`
7. **P7:** `1 → 2 → 4 → 6 → 8 → 9 → 10 → 12 → 13 → 22 → 24`
8. **P8:** `1 → 2 → 3 → 4 → 5 → 6 → 8 → 10 → 12 → 13 → 22 → 24`
9. **P9:** `1 → 2 → 3 → 4 → 6 → 8 → 10 → 12 → 13 → 14 → 15 → 13 → 22 → 24`
10. **P10:** `1 → 2 → 4 → 5 → 6 → 8 → 10 → 12 → 13 → 14 → 16 → 17 → 13 → 22 → 24`
11. **P11:** `1 → 2 → 4 → 6 → 7 → 8 → 10 → 12 → 13 → 14 → 16 → 18 → 19 → 13 → 22 → 24`
12. **P12:** `1 → 2 → 4 → 6 → 8 → 9 → 10 → 12 → 13 → 14 → 16 → 18 → 20 → 21 → 13 → 22 → 24`
13. **P13:** `1 → 2 → 4 → 6 → 8 → 9 → 10 → 12 → 13 → 14 → 16 → 18 → 20 → 13 → 22 → 24`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-PRF-01 | `fetchLayananData()` | P1 | Mock `isConnected = false` | Offline | Langsung berhenti, pertahankan cache |
| TC-PRF-02 | `fetchLayananData()` | P2 | `W,D,C,R = null` semua | User tanpa ID hierarki | `conditions.isEmpty`, tidak query Supabase |
| TC-PRF-03 | `fetchLayananData()` | P3 | `rantingId: "R1"`, Mock query throw `TimeoutException` | Timeout query `layanan` | Masuk `catch`, tidak crash |
| TC-PRF-04 | `fetchLayananData()` | P4 | `rantingId: "R1"`, Mock data `[]` | Filter Ranting, hasil kosong | 4 list kosong & tersimpan ke Hive |
| TC-PRF-05 | `fetchLayananData()` | P5 | `cabangId: "C1"`, Mock data `[]` | Filter Cabang, hasil kosong | Filter `cabang_id` dieksekusi, simpan Hive |
| TC-PRF-06 | `fetchLayananData()` | P6 | `daerahId: "D1"`, Mock data `[]` | Filter Daerah, hasil kosong | Filter `daerah_id` dieksekusi, simpan Hive |
| TC-PRF-07 | `fetchLayananData()` | P7 | `wilayahId: "W1"`, Mock data `[]` | Filter Wilayah, hasil kosong | Filter `wilayah_id` dieksekusi, simpan Hive |
| TC-PRF-08 | `fetchLayananData()` | P8 | `rantingId: "R1"`, `cabangId: "C1"`, Mock `[]` | Kombinasi multi-level OR | Query `.or(...)` berisi 2 klausa, simpan Hive |
| TC-PRF-09 | `fetchLayananData()` | P9 | `rantingId: "R1"`, Mock `[{ranting_id: "R1"}]` | Grouping item Ranting | `layananRantingList.length == 1`, tersimpan di Hive |
| TC-PRF-10 | `fetchLayananData()` | P10 | `cabangId: "C1"`, Mock `[{cabang_id: "C1"}]` | Grouping item Cabang | `layananCabangList.length == 1`, tersimpan di Hive |
| TC-PRF-11 | `fetchLayananData()` | P11 | `daerahId: "D1"`, Mock `[{daerah_id: "D1"}]` | Grouping item Daerah | `layananDaerahList.length == 1`, tersimpan di Hive |
| TC-PRF-12 | `fetchLayananData()` | P12 | `wilayahId: "W1"`, Mock `[{wilayah_id: "W1"}]` | Grouping item Wilayah | `layananWilayahList.length == 1`, tersimpan di Hive |
| TC-PRF-13 | `fetchLayananData()` | P13 | `wilayahId: "W1"`, Mock `[{}]` (semua ID item null) | Item tanpa kolom lokasi | Item dilewati, ke-4 list tetap kosong, simpan Hive |

---

## 09. `Profile_controller.handleLogout()`
**File:** `lib/profile/controllers/Profile_controller.dart` (L222–L239)  
**Diagram:** [Flowchart](svg/09_profile_handleLogout_flowchart.svg) | [CFG](svg/09_profile_handleLogout_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L223–224 | Set `isLoading = true`; ambil `SharedPreferences`. |
| 2 | L226–231 | Blok `try`: `logLogout()`, `unsubscribeFromAllTopics()`, `supabase.auth.signOut()`, `prefs.clear()`. |
| 3 | L232–233 | `Get.offAllNamed(Routes.LOGIN)`, snackbar `"Berhasil: Anda telah logout"`. |
| 4 | L234–235 | `catch (e)`: snackbar `"Error: Gagal logout"`. |
| 5 | L236–237 | `finally`: `isLoading = false`. |
| 6 | L239 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 6, E = 6, P = 1 \Rightarrow V(G) = 6 - 6 + 2(1) = 2$
1. **P1:** `1 → 2 → 3 → 5 → 6`
2. **P2:** `1 → 2 → 4 → 5 → 6`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-LGO-01 | `handleLogout()` | P1 | Mock `unsubscribe`, `signOut`, `prefs.clear` sukses | Logout normal | Sesi & prefs terhapus, navigasi `Routes.LOGIN`, `isLoading == false` |
| TC-LGO-02 | `handleLogout()` | P2 | Mock `signOut()` throw `Exception` | Gagal saat sign out | Snackbar `"Error: Gagal logout"`, `isLoading == false` |

---

# BAGIAN II — MODUL TRANSAKSI DONASI

## 10. `Donasi_controller.checkPimpinanStatus()` (Role Guard Donasi)
**File:** `lib/donasi/controllers/Donasi_controller.dart` (L112–L139)  
**Diagram:** [Flowchart](svg/10_donasi_checkPimpinanStatus_flowchart.svg) | [CFG](svg/10_donasi_checkPimpinanStatus_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L114–115 | Ambil `user = currentUser`; Keputusan: `user == null`? |
| 2 | L118–122 | Query `profiles.select('role:role_id (tipe)').eq('id', user.id).maybeSingle()` [try]. |
| 3 | L124 | Keputusan: `response != null && response['role'] != null`? |
| 4 | L125–132 | Ambil `tipeRole` lowercase; Keputusan: mengandung `wilayah`/`daerah`/`cabang`/`ranting`/`admin`? |
| 5 | L133 | Set `isPimpinan.value = true`. |
| 6 | L136–137 | `catch (e)`: print `"Error checking pimpinan status"`. |
| 7 | L139 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 7, E = 10, P = 1 \Rightarrow V(G) = 10 - 7 + 2(1) = 5$
1. **P1:** `1 → 7`
2. **P2:** `1 → 2 → 6 → 7`
3. **P3:** `1 → 2 → 3 → 7`
4. **P4:** `1 → 2 → 3 → 4 → 7`
5. **P5:** `1 → 2 → 3 → 4 → 5 → 7`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-DRL-01 | `checkPimpinanStatus()` | P1 | Mock `currentUser = null` | Pengguna Tamu / belum login | `isPimpinan` tetap `false`, tidak query DB |
| TC-DRL-02 | `checkPimpinanStatus()` | P2 | Mock query `profiles` throw `Exception` | Gagal koneksi DB | Masuk `catch`, `isPimpinan` tetap `false` |
| TC-DRL-03 | `checkPimpinanStatus()` | P3 | Mock query return `null` / `{role: null}` | Role belum diset | `isPimpinan` tetap `false` |
| TC-DRL-04 | `checkPimpinanStatus()` | P4 | Mock `{role: {tipe: "Anggota"}}` | Peran Anggota biasa | `isPimpinan` tetap `false` (read-only) |
| TC-DRL-05 | `checkPimpinanStatus()` | P5 | Mock `{role: {tipe: "Pimpinan Daerah"}}` | Peran Pengurus (Wilayah/Daerah/Cabang/Ranting/Admin) | `isPimpinan.value == true` (akses Kelola Donasi terbuka) |

---

## 11. `Donasi_controller.processPayment()` & `_executePaymentToApi()`
**File:** `lib/donasi/controllers/Donasi_controller.dart` (L185–L253)  
**Diagram:** [Flowchart](svg/11_donasi_processPayment_flowchart.svg) | [CFG](svg/11_donasi_processPayment_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L187 | Keputusan: `_supabase.auth.currentUser == null`? |
| 2 | L188–190 | Snackbar `"Akses Ditolak: Silakan login terlebih dahulu"`, `return`. |
| 3 | L193–198 | Ambil `isFix`, `logClickDonation(...)`; Keputusan: `isFix == true`? |
| 4 | L200–201 | Parse nominal fix `data['nominal']`. |
| 5 | L204–212 | Buka `DonasiNominalDialog_view`, terima `inputAmount` dari callback `onNominalSubmitted`. |
| 6 | L220–232 | Tampilkan loading dialog; panggil `_supabase.functions.invoke('xendit-payment', body: ...)` [try]. |
| 7 | L234–237 | Tutup loading (`Get.back()`); Keputusan: `resData['error'] != null`? (Ya → `throw`). |
| 8 | L240 | Keputusan: `resData['invoice_url'] != null`? |
| 9 | L241–245 | Navigasi `Get.to(() => XenditWebView_view(url: invoice_url, ...))`. |
| 10 | L248–249 | `catch (e)`: Keputusan `Get.isDialogOpen ?? false`? |
| 11 | L249 | Tutup loading dialog (`Get.back()`). |
| 12 | L250–251 | Snackbar `"Gagal: Error: $e"`. |
| 13 | L253 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 13, E = 18, P = 1 \Rightarrow V(G) = 18 - 13 + 2(1) = 7$
1. **P1:** `1 → 2 → 13`
2. **P2:** `1 → 3 → 4 → 6 → 7 → 8 → 9 → 13`
3. **P3:** `1 → 3 → 5 → 6 → 7 → 8 → 9 → 13`
4. **P4:** `1 → 3 → 4 → 6 → 7 → 8 → 13`
5. **P5:** `1 → 3 → 4 → 6 → 7 → 10 → 12 → 13`
6. **P6:** `1 → 3 → 4 → 6 → 10 → 11 → 12 → 13`
7. **P7:** `1 → 3 → 4 → 6 → 10 → 12 → 13`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-DPY-01 | `processPayment()` | P1 | Mock `currentUser = null` | Belum login | Snackbar `"Akses Ditolak"`, Edge Function tidak dipanggil |
| TC-DPY-02 | `processPayment()` | P2 | `fix_amount: true`, `nominal: 50000`, Mock `invoke` → `{invoice_url: "https://checkout.xendit.co/..."}` | Donasi nominal tetap sukses | Loading ditutup, buka `XenditWebView_view` dengan `invoice_url` |
| TC-DPY-03 | `processPayment()` | P3 | `fix_amount: false`, dialog submit `25000`, Mock `invoke` sukses | Donasi nominal bebas sukses | Dialog nominal muncul, kirim `25000`, buka `XenditWebView_view` |
| TC-DPY-04 | `processPayment()` | P4 | `fix_amount: true`, Mock `invoke` → `{}` (`invoice_url: null`) | Respons kosong tanpa error/URL | Loading ditutup, tidak membuka WebView |
| TC-DPY-05 | `processPayment()` | P5 | Mock `invoke` → `{error: "Xendit API 500"}` (`isDialogOpen: false`) | Server mengembalikan field `error` | Lempar error, snackbar `"Gagal: Error: Xendit API 500"` |
| TC-DPY-06 | `processPayment()` | P6 | Mock `invoke` throw `TimeoutException` (`isDialogOpen: true`) | Timeout/error saat dialog loading terbuka | Loading ditutup paksa via `Get.back()`, snackbar `"Gagal"` |
| TC-DPY-07 | `processPayment()` | P7 | Mock `invoke` throw `FunctionException(500)` (`isDialogOpen: false`) | Error 500 tanpa dialog terbuka | Langsung tampilkan snackbar `"Gagal"` |

---

## 12. `DetailDonasi_controller.bayarDonasi()`
**File:** `lib/donasi/controllers/DetailDonasi_controller.dart` (L66–L134)  
**Diagram:** [Flowchart](svg/12_donasi_bayarDonasi_flowchart.svg) | [CFG](svg/12_donasi_bayarDonasi_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L67–68 | Ambil `user = currentUser`; Keputusan: `user == null`? |
| 2 | L69–71 | Snackbar `"Login Diperlukan"`, `return`. |
| 3 | L74 | Keputusan: `data.value == null`? (Ya → `return`). |
| 4 | L77–80 | Ambil `isFix = data['fix_amount'] ?? false`; Keputusan: `!isFix`? |
| 5 | L82–85 | Bersihkan & parse `nominalController.text`; Keputusan: `inputAmount < 10000`? |
| 6 | L86–88 | Snackbar `"Nominal Kurang: Minimal donasi adalah Rp 10.000"`, `return`. |
| 7 | L90–93 | Parse nominal fix `data['nominal']`. |
| 8 | L97–107 | `isPaying = true`; panggil `_supabase.functions.invoke('xendit-payment', body: ...)` [try]. |
| 9 | L109–112 | Ambil `resData`; Keputusan: `functionResponse.status != 200 \|\| resData['error'] != null`? (Ya → `throw`). |
| 10 | L117–127 | Ambil `invoiceUrl`; navigasi `Get.to(() => XenditWebView_view(...))`. |
| 11 | L128–130 | `catch (e)`: snackbar `"Gagal memproses pembayaran: $e"`. |
| 12 | L131–133 | `finally`: `isPaying = false`. |
| 13 | L134 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 13, E = 18, P = 1 \Rightarrow V(G) = 18 - 13 + 2(1) = 7$
1. **P1:** `1 → 2 → 13`
2. **P2:** `1 → 3 → 13`
3. **P3:** `1 → 3 → 4 → 5 → 6 → 13`
4. **P4:** `1 → 3 → 4 → 5 → 8 → 9 → 10 → 12 → 13`
5. **P5:** `1 → 3 → 4 → 7 → 8 → 9 → 10 → 12 → 13`
6. **P6:** `1 → 3 → 4 → 5 → 8 → 9 → 11 → 12 → 13`
7. **P7:** `1 → 3 → 4 → 5 → 8 → 11 → 12 → 13`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-DBD-01 | `bayarDonasi()` | P1 | Mock `currentUser = null` | Belum login | Snackbar `"Login Diperlukan"`, tidak invoke API |
| TC-DBD-02 | `bayarDonasi()` | P2 | `currentUser != null`, `data.value = null` | Detail donasi belum termuat | Langsung berhenti (`isPaying == false`) |
| TC-DBD-03 | `bayarDonasi()` | P3 | `fix_amount: false`, `nominalController: "5000"` | Nominal di bawah Rp10.000 | Snackbar `"Nominal Kurang"`, tidak invoke API |
| TC-DBD-04 | `bayarDonasi()` | P4 | `fix_amount: false`, `nominalController: "Rp 20.000"`, Mock status `200` + `invoice_url` | Donasi bebas valid (≥ Rp10.000) | Invoke `xendit-payment` (`20000`), buka `XenditWebView_view`, `isPaying == false` |
| TC-DBD-05 | `bayarDonasi()` | P5 | `fix_amount: true`, `nominal: 50000`, Mock status `200` + `invoice_url` | Donasi paket tetap | Invoke `xendit-payment` (`50000`), buka `XenditWebView_view`, `isPaying == false` |
| TC-DBD-06 | `bayarDonasi()` | P6 | Mock `FunctionResponse(status: 500, data: {'error': 'Internal Server Error'})` | Status HTTP 500 / error server | Masuk `catch`, snackbar `"Gagal memproses pembayaran"`, `isPaying == false` |
| TC-DBD-07 | `bayarDonasi()` | P7 | Mock `functions.invoke` throw `TimeoutException` / `SocketException` | Gangguan jaringan / timeout | Masuk `catch`, snackbar `"Gagal memproses pembayaran"`, `isPaying == false` |

---

## 13. `RiwayatDonasi_controller.continuePayment()`
**File:** `lib/donasi/controllers/RiwayatDonasi_controller.dart` (L51–L58)  
**Diagram:** [Flowchart](svg/13_donasi_continuePayment_flowchart.svg) | [CFG](svg/13_donasi_continuePayment_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L52 | Keputusan: `paymentLink != null && paymentLink.isNotEmpty`? |
| 2 | L53 | Navigasi `Get.to(() => XenditWebView_view(url: paymentLink))`. |
| 3 | L55–56 | Snackbar `"Gagal: Link pembayaran tidak valid atau kadaluarsa"`. |
| 4 | L58 | Selesai. |

### Cyclomatic Complexity & Independent Paths
$N = 4, E = 4, P = 1 \Rightarrow V(G) = 4 - 4 + 2(1) = 2$
1. **P1:** `1 → 2 → 4`
2. **P2:** `1 → 3 → 4`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-DRW-01 | `continuePayment()` | P1 | `paymentLink: "https://checkout.xendit.co/v2/abc"` | Link pembayaran `PENDING` valid | Membuka `XenditWebView_view` dengan URL tersebut |
| TC-DRW-02 | `continuePayment()` | P2 | `paymentLink: null` atau `""` | Link null / kosong | Snackbar `"Gagal: Link pembayaran tidak valid atau kadaluarsa"` |

---

## 14. `FormDonasi_controller.saveDonasi()` (CRUD Pengurus)
**File:** `lib/donasi/controllers/FormDonasi_controller.dart` (L88–L191)  
**Diagram:** [Flowchart](svg/14_donasi_saveDonasi_flowchart.svg) | [CFG](svg/14_donasi_saveDonasi_cfg.svg)

### Pemetaan Simpul (Node Mapping)
| Node | Baris | Logika |
| :-: | :-: | :--- |
| 1 | L89 | Keputusan: `isLoading.value == true`? (Guard double click). |
| 2 | L92 | Keputusan: `selectedImage == null && currentImageUrl.isEmpty`? |
| 3 | L93–95 | Snackbar `"Foto program donasi wajib diunggah"`, `return`. |
| 4 | L98–99 | Trim `nama`; Keputusan: `nama.isEmpty`? |
| 5 | L100–101 | Snackbar `"Nama donasi wajib diisi"`, `return`. |
| 6 | L104 | Keputusan: `nama.length < 3 \|\| nama.length > 50`? |
| 7 | L105–107 | Snackbar `"Nama program harus antara 3 sampai 50 karakter"`, `return`. |
| 8 | L110–111 | Trim `deskripsi`; Keputusan: `deskripsi.isNotEmpty && deskripsi.length < 10`? |
| 9 | L112–114 | Snackbar `"Jika diisi, deskripsi program minimal 10 karakter"`, `return`. |
| 10 | L117 | Keputusan: `fixAmount.value == true`? |
| 11 | L118–119 | Keputusan: `nominalStr.isEmpty`? |
| 12 | L120–122 | Snackbar `"Nominal wajib diisi"`, `return`. |
| 13 | L124–130 | Keputusan: bukan angka (`^[0-9]+$`) atau `nominalValue < 0`? |
| 14 | L125–133 | Snackbar validasi nominal, `return`. |
| 15 | L137–140 | `isLoading = true`; [try] ambil `user = currentUser`; Keputusan: `user == null`? |
| 16 | L141–142 | Snackbar `"Sesi berakhir"`, `return` (masuk `finally`). |
| 17 | L145–148 | Inisialisasi `imageUrl`; Keputusan: `selectedImage.value != null`? |
| 18 | L149–155 | Upload file ke bucket `'donasi-gambar'` & ambil `publicUrl`. |
| 19 | L158–167 | Susun payload `data`; Keputusan: `editId != null`? |
| 20 | L168 | `supabase.from('donasi_rk').update(data).eq('id', editId!)`. |
| 21 | L170 | `supabase.from('donasi_rk').insert(data)`. |
| 22 | L174–184 | `Get.back(result: true)` dan snackbar `"Sukses"`. |
| 23 | L185–187 | `catch (e)`: print error & snackbar `"Gagal menyimpan data"`. |
| 24 | L188–189 | `finally`: `isLoading = false`. |
| 25 | L191 | Selesai. |

### Cyclomatic Complexity & Independent Paths (Terverifikasi Rank Linear = 15/15)
$N = 25, E = 38, P = 1 \Rightarrow V(G) = 38 - 25 + 2(1) = 15$
1. **P1:** `1 → 25`
2. **P2:** `1 → 2 → 3 → 25`
3. **P3:** `1 → 2 → 4 → 5 → 25`
4. **P4:** `1 → 2 → 4 → 6 → 7 → 25`
5. **P5:** `1 → 2 → 4 → 6 → 8 → 9 → 25`
6. **P6:** `1 → 2 → 4 → 6 → 8 → 10 → 11 → 12 → 25`
7. **P7:** `1 → 2 → 4 → 6 → 8 → 10 → 11 → 13 → 14 → 25`
8. **P8:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 16 → 24 → 25`
9. **P9:** `1 → 2 → 4 → 6 → 8 → 10 → 11 → 13 → 15 → 16 → 24 → 25`
10. **P10:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 17 → 18 → 23 → 24 → 25`
11. **P11:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 17 → 18 → 19 → 20 → 22 → 24 → 25`
12. **P12:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 17 → 19 → 20 → 22 → 24 → 25`
13. **P13:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 17 → 19 → 20 → 23 → 24 → 25`
14. **P14:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 17 → 19 → 21 → 22 → 24 → 25`
15. **P15:** `1 → 2 → 4 → 6 → 8 → 10 → 15 → 17 → 19 → 21 → 23 → 24 → 25`

### Draft Matriks Kasus Uji
| Kode Uji | Fungsi | Path | Data Masukan (Input & Mock) | Kondisi Uji | Expected Result |
| :--- | :--- | :-: | :--- | :--- | :--- |
| TC-DFM-01 | `saveDonasi()` | P1 | `isLoading = true` | Guard double click | Langsung berhenti |
| TC-DFM-02 | `saveDonasi()` | P2 | `selectedImage = null`, `currentImageUrl = ""` | Foto kosong | Snackbar foto wajib diunggah |
| TC-DFM-03 | `saveDonasi()` | P3 | Foto ada, `nama = ""` | Nama kosong | Snackbar nama wajib diisi |
| TC-DFM-04 | `saveDonasi()` | P4 | `nama = "AB"` / 51 char | Nama di luar 3–50 char | Snackbar validasi panjang nama |
| TC-DFM-05 | `saveDonasi()` | P5 | `nama = "Infaq"`, `deskripsi = "Pendek"` (6 char) | Deskripsi diisi < 10 char | Snackbar deskripsi min 10 karakter |
| TC-DFM-06 | `saveDonasi()` | P6 | `fixAmount = true`, `nominal = ""` | Nominal fix kosong | Snackbar nominal wajib diisi |
| TC-DFM-07 | `saveDonasi()` | P7 | `fixAmount = true`, `nominal = "abc"` | Nominal bukan angka | Snackbar nominal harus angka |
| TC-DFM-08 | `saveDonasi()` | P8 | `fixAmount = false`, Mock `currentUser = null` | Sesi berakhir (nominal bebas) | Snackbar `"Sesi berakhir"`, `isLoading == false` |
| TC-DFM-09 | `saveDonasi()` | P9 | `fixAmount = true`, `nominal = "50000"`, Mock `currentUser = null` | Sesi berakhir (nominal tetap) | Snackbar `"Sesi berakhir"`, `isLoading == false` |
| TC-DFM-10 | `saveDonasi()` | P10 | `selectedImage != null`, Mock storage upload throw error | Gagal upload gambar | Masuk `catch`, snackbar `"Gagal menyimpan data"`, `isLoading == false` |
| TC-DFM-11 | `saveDonasi()` | P11 | `selectedImage != null`, `editId = "D1"`, Mock upload & update sukses | Edit donasi + ganti gambar | Upload gambar, update `donasi_rk`, `Get.back(result: true)`, snackbar `"Sukses"` |
| TC-DFM-12 | `saveDonasi()` | P12 | `selectedImage = null`, `currentImageUrl != ""`, `editId = "D1"`, Mock update sukses | Edit donasi tanpa ganti gambar | Lewati upload, update `donasi_rk`, snackbar `"Sukses"` |
| TC-DFM-13 | `saveDonasi()` | P13 | `editId = "D1"`, Mock `update` throw DB error | Gagal update DB | Masuk `catch`, snackbar `"Gagal"`, `isLoading == false` |
| TC-DFM-14 | `saveDonasi()` | P14 | `editId = null`, `currentImageUrl != ""`, Mock `insert` sukses | Tambah donasi baru sukses | Insert `donasi_rk`, `Get.back(result: true)`, snackbar `"Sukses"` |
| TC-DFM-15 | `saveDonasi()` | P15 | `editId = null`, Mock `insert` throw DB error | Gagal insert DB | Masuk `catch`, snackbar `"Gagal"`, `isLoading == false` |

---

## Catatan Temuan White-Box & Batasan Sistem (Bahan Pembahasan Bab IV)

1. **Integrasi Xendit di Sisi Klien:** Pemanggilan Supabase Edge Function `xendit-payment` pada [Donasi_controller.dart](../../lib/donasi/controllers/Donasi_controller.dart#L225) dan [DetailDonasi_controller.dart](../../lib/donasi/controllers/DetailDonasi_controller.dart#L100) dilakukan melalui SDK `_supabase.functions.invoke(...)` (bukan `Dio`), dan source code Edge Function server-side tidak berada di repositori klien Flutter ini.
2. **Ketiadaan Timeout, Retry, & Idempotency pada `xendit-payment`:** Berbeda dengan query Auth/DB lain yang memakai `.timeout(Duration(seconds: 2))`, pemanggilan `functions.invoke('xendit-payment')` belum menerapkan `timeout`, mekanisme percobaan ulang otomatis (`retry`), maupun `idempotency_key` untuk mencegah transaksi ganda akibat koneksi terputus.
3. **Temuan Cacat Logika Hasil Analisis White-Box:**
   - **`LoginController.handleLogin()`:** Setelah masa lockout 2 menit berakhir, `failedAttempts` tidak di-reset ke `0` sehingga 1x kegagalan berikutnya langsung memicu lockout kembali.
   - **`ForgotPasswordController.verifyOtpCode()`:** Jalur `P4` (`response.session == null` tanpa exception) berakhir secara diam (*silent fail*) tanpa umpan balik snackbar ke pengguna.
   - **`DetailDonasi_controller.bayarDonasi()` & `DetailDonasi_view.dart`:** Controller memvalidasi `nominalController.text >= 10000` untuk donasi nominal bebas, namun tampilan detail tidak menyediakan input nominal sehingga jalur `P3` selalu terpicu dari UI.
   - **`SignUp_controller` & `SignUp_view`:** Pada langkah pertama (`isMember == null`), `totalSteps = 1` mengakibatkan ekspresi `totalSteps - 1 = 0` (pembagian nol pada progress indicator).
   - **`FormDonasi_controller.saveDonasi()`:** Validasi `nominalValue < 0` mengizinkan nominal tetap `Rp 0`, belum konsisten dengan batas minimum pembayaran Xendit Rp10.000.
   - **Timeout 2 Detik Terlalu Ketat:** Pemakaian `.timeout(const Duration(seconds: 2))` di hampir seluruh panggilan Supabase Auth & Database rawan memicu kegagalan semu pada jaringan seluler nyata.
   - **Unreachable Dead Code pada `FormDonasi_controller.saveDonasi()`:** Pemeriksaan `if (nominalValue < 0)` pada baris 133 tidak pernah dapat dieksekusi (*dead code*, 0 hit di LCOV) karena karakter tanda minus (`-`) sudah ditolak sebelumnya oleh regex `^[0-9]+$`.

---

## Hasil Eksekusi Pengujian Otomatis (`flutter_test`) & LCOV Coverage

Seluruh **102 kasus uji Basis Path** telah diimplementasikan menggunakan `flutter_test` dan `mocktail` dengan *Test Doubles* (Mock `SupabaseClient`, `GoTrueClient`, `FunctionsClient`, `SupabaseStorageClient`, `AnalyticsService`, `NotificationService`, serta Fake `ConnectivityService`, `Hive Box`, `PostgrestBuilder`, dan `SharedPreferences`).

**Perintah eksekusi:**
```bash
flutter test --no-test-assets --coverage \
  test/01_splash_screen_basis_path_test.dart \
  test/02_login_basis_path_test.dart \
  test/03_signup_basis_path_test.dart \
  test/04_forgot_password_basis_path_test.dart \
  test/05_profile_basis_path_test.dart \
  test/06_donasi_controller_basis_path_test.dart \
  test/07_detail_donasi_basis_path_test.dart \
  test/08_riwayat_donasi_basis_path_test.dart \
  test/09_form_donasi_basis_path_test.dart
```

### Tabel Hasil Eksekusi & Cakupan Baris (Statement Coverage) per Fungsi Inti

| No | File Pengujian | Fungsi Inti yang Diuji | $V(G)$ | Kasus Uji | Lulus (Pass) | Gagal (Fail) | Line Coverage Fungsi (LCOV) |
| :-: | :--- | :--- | :-: | :-: | :-: | :-: | :-: |
| 01 | `01_splash_screen_basis_path_test.dart` | `_checkLoginStatus()` | 3 | 3 | **3** | 0 | **100,0%** (9/9) |
| 02 | `02_login_basis_path_test.dart` | `handleLogin()` | 10 | 10 | **10** | 0 | **100,0%** (30/30) |
| 03 | `03_signup_basis_path_test.dart` | `nextStep()` | 15 | 15 | **15** | 0 | **100,0%** (33/33) |
| 04 | `03_signup_basis_path_test.dart` | `handleSignUp()` | 6 | 6 | **6** | 0 | **100,0%** (45/45) |
| 05 | `04_forgot_password_basis_path_test.dart` | `sendOtpCode()` | 5 | 5 | **5** | 0 | **100,0%** (14/14) |
| 06 | `04_forgot_password_basis_path_test.dart` | `verifyOtpCode()` | 6 | 6 | **6** | 0 | **100,0%** (17/17) |
| 07 | `04_forgot_password_basis_path_test.dart` | `createNewPassword()` | 6 | 6 | **6** | 0 | **100,0%** (18/18) |
| 08 | `05_profile_basis_path_test.dart` | `fetchLayananData()` | 13 | 13 | **13** | 0 | **100,0%** (39/39) |
| 09 | `05_profile_basis_path_test.dart` | `handleLogout()` | 2 | 2 | **2** | 0 | **100,0%** (11/11) |
| 10 | `06_donasi_controller_basis_path_test.dart` | `checkPimpinanStatus()` | 5 | 5 | **5** | 0 | **100,0%** (16/16) |
| 11 | `06_donasi_controller_basis_path_test.dart` | `processPayment()` & `_executePaymentToApi()` | 7 | 7 | **7** | 0 | **100,0%** logika* |
| 12 | `07_detail_donasi_basis_path_test.dart` | `bayarDonasi()` | 7 | 7 | **7** | 0 | **100,0%** logika* |
| 13 | `08_riwayat_donasi_basis_path_test.dart` | `continuePayment()` | 2 | 2 | **2** | 0 | **100,0%** logika* |
| 14 | `09_form_donasi_basis_path_test.dart` | `saveDonasi()` | 15 | 15 | **15** | 0 | **97,8%** (45/46)** |
| | **TOTAL** | **14 Fungsi Inti** | **102** | **102** | **102 (100%)** | **0** | **All tests passed!** |

\* *Baris yang tidak tereksekusi pada fungsi 11–13 hanyalah fallback widget UI default (`XenditWebView_view` / `DonasiNominalDialog_view`) yang diinjeksi dengan callback test double agar dapat diuji secara headless tanpa WebView platform native.*  
\*\* *Satu baris tidak tercapai di `saveDonasi()` (`nominalValue < 0`) merupakan **unreachable dead code** akibat validasi regex `^[0-9]+$` di baris sebelumnya.*

