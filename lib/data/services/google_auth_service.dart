import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GoogleAuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  GoogleSignIn _getGoogleSignIn() {
    return GoogleSignIn(
      clientId: dotenv.env['GOOGLE_IOS_CLIENT_ID'],
      serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID'],
    );
  }

  /// Melakukan proses Sign In ke Google dan mengembalikan data user Google
  Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = _getGoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      return googleUser;
    } catch (e) {
      print("Error GoogleAuthService (signInWithGoogle): $e");
      rethrow;
    }
  }

  /// Melakukan pertukaran token Google ke Supabase Auth
  Future<AuthResponse> loginToSupabase(GoogleSignInAccount googleUser) async {
    try {
      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw 'ID Token tidak ditemukan.';
      }

      return await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
    } catch (e) {
      print("Error GoogleAuthService (loginToSupabase): $e");
      rethrow;
    }
  }

  /// Sign Out dari Google dan Supabase
  Future<void> signOut() async {
    try {
      await _getGoogleSignIn().signOut();
      await _supabase.auth.signOut();
    } catch (e) {
      print("Error GoogleAuthService (signOut): $e");
    }
  }
}
