import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get/get.dart';

class AnalyticsService extends GetxService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  FirebaseAnalyticsObserver getObserver() => FirebaseAnalyticsObserver(analytics: _analytics);

  /// Track screen views manually if needed, though GetObserver handles most.
  Future<void> logScreenView({required String screenName, String? screenClass}) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
  }

  /// Custom event for playing Quran audio
  Future<void> logPlayQuranAudio(String surahName) async {
    await _analytics.logEvent(
      name: 'play_quran_audio',
      parameters: {'surah_name': surahName},
    );
  }

  /// Custom event for reading Quran surah
  Future<void> logReadSurah(String surahName) async {
    await _analytics.logEvent(
      name: 'read_surah',
      parameters: {'surah_name': surahName},
    );
  }

  /// Custom event for searching Quran verses
  Future<void> logSearchAyat(String query) async {
    await _analytics.logEvent(
      name: 'search_ayat',
      parameters: {'query': query},
    );
  }

  /// Custom event for using Quran Semantic search
  Future<void> logUseQuranSemantic(String query) async {
    await _analytics.logEvent(
      name: 'use_quran_semantic',
      parameters: {'query': query},
    );
  }

  /// Custom event for viewing Doa
  Future<void> logViewDoa(String doaName) async {
    await _analytics.logEvent(
      name: 'view_doa',
      parameters: {'doa_name': doaName},
    );
  }

  /// Custom event for checking Qibla
  Future<void> logCheckQibla() async {
    await _analytics.logEvent(name: 'check_qibla');
  }

  /// Custom event for checking prayer times
  Future<void> logCheckJadwalSholat(String city) async {
    await _analytics.logEvent(
      name: 'check_jadwal_sholat',
      parameters: {'city': city},
    );
  }

  /// Custom event for viewing Asmaul Husna
  Future<void> logViewAsmaulHusna() async {
    await _analytics.logEvent(name: 'view_asmaul_husna');
  }

  /// Custom event for viewing Hadist
  Future<void> logViewHadist(String book) async {
    await _analytics.logEvent(
      name: 'view_hadist',
      parameters: {'book': book},
    );
  }

  /// Custom event for using Chat AI
  Future<void> logUseChatAI() async {
    await _analytics.logEvent(name: 'use_chat_ai');
  }

  /// Custom event for viewing Hijri calendar
  Future<void> logCheckKalenderHijriyah() async {
    await _analytics.logEvent(name: 'check_kalender_hijriyah');
  }

  /// Custom event for viewing activity detail
  Future<void> logViewActivityDetail(String activityId, String activityTitle) async {
    await _analytics.logEvent(
      name: 'view_activity_detail',
      parameters: {
        'activity_id': activityId,
        'activity_title': activityTitle,
      },
    );
  }

  /// Custom event for clicking donation
  Future<void> logClickDonation(String donationId, String donationName) async {
    await _analytics.logEvent(
      name: 'click_donation',
      parameters: {
        'donation_id': donationId,
        'donation_name': donationName,
      },
    );
  }

  /// Custom event for viewing UMKM detail
  Future<void> logViewUmkmDetail(String umkmId, String umkmName) async {
    await _analytics.logEvent(
      name: 'view_umkm_detail',
      parameters: {
        'umkm_id': umkmId,
        'umkm_name': umkmName,
      },
    );
  }

  /// Custom event for downloading report
  Future<void> logDownloadReport(String reportName) async {
    await _analytics.logEvent(
      name: 'download_report',
      parameters: {'report_name': reportName},
    );
  }

  /// Custom event for using search
  Future<void> logUseSearch(String searchTerm, String searchCategory) async {
    await _analytics.logEvent(
      name: 'use_search',
      parameters: {
        'search_term': searchTerm,
        'search_category': searchCategory,
      },
    );
  }

  /// Auth events
  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  /// Logout event
  Future<void> logLogout() async {
    await _analytics.logEvent(name: 'logout');
  }

  /// Activity interaction
  Future<void> logSubmitKehadiran(String activityId, String status) async {
    await _analytics.logEvent(
      name: 'submit_kehadiran',
      parameters: {
        'activity_id': activityId,
        'status': status,
      },
    );
  }

  /// Activity feedback
  Future<void> logSubmitFeedback(String activityId) async {
    await _analytics.logEvent(
      name: 'submit_feedback',
      parameters: {'activity_id': activityId},
    );
  }

  /// UMKM interaction
  Future<void> logClickUmkmMaps(String umkmName) async {
    await _analytics.logEvent(
      name: 'click_umkm_maps',
      parameters: {'umkm_name': umkmName},
    );
  }

  Future<void> logClickUmkmSocialMedia(String umkmName, String platform) async {
    await _analytics.logEvent(
      name: 'click_umkm_social_media',
      parameters: {
        'umkm_name': umkmName,
        'platform': platform,
      },
    );
  }

  /// Donation success
  Future<void> logDonationSuccess(String donationName, double amount) async {
    await _analytics.logEvent(
      name: 'donation_success',
      parameters: {
        'donation_name': donationName,
        'amount': amount,
      },
    );
  }

  /// Generic custom event
  Future<void> logCustomEvent(String name, Map<String, dynamic>? parameters) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters?.cast<String, Object>(),
    );
  }

  /// Set User ID
  Future<void> setUserId(String? userId) async {
    await _analytics.setUserId(id: userId);
  }

  /// Set User Property
  Future<void> setUserProperty({required String name, required String value}) async {
    await _analytics.setUserProperty(name: name, value: value);
  }
}
