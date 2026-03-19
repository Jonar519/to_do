import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_env.dart';

class SupabaseBootstrap {
  static bool _configured = false;

  static Future<void> init() async {
    final url = AppEnv.supabaseUrl.trim();
    final anonKey = AppEnv.supabaseAnonKey.trim();
    if (url.isEmpty || anonKey.isEmpty) {
      _configured = false;
      return;
    }
    await Supabase.initialize(url: url, anonKey: anonKey);
    _configured = true;
  }

  static bool get isConfigured => _configured;

  static SupabaseClient get client {
    if (!_configured) {
      throw StateError(
        'Supabase no está configurado. Añade SUPABASE_URL y SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }
}
