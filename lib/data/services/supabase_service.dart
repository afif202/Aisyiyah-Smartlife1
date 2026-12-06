import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService extends GetxService {
  Future<SupabaseService> init() async {
    await Supabase.initialize(
        url     : dotenv.env['SUPABASE_URL']??'',
        anonKey : dotenv.env['SUPABASE_ANON_KEY']??''

    );
      return this;
    }
  }


