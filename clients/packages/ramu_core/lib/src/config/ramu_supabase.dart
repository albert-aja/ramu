import 'package:supabase_flutter/supabase_flutter.dart';

import 'ramu_env.dart';

class RamuSupabase {
  const RamuSupabase._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static Future<void> initializeIfConfigured(RamuEnv env) async {
    if (_initialized || !env.hasSupabaseConfig) {
      return;
    }
    await Supabase.initialize(
      url: env.supabaseUrl,
      publishableKey: env.supabaseAnonKey,
    );
    _initialized = true;
  }

  static String? currentAccessToken() {
    if (!_initialized) {
      return null;
    }
    return Supabase.instance.client.auth.currentSession?.accessToken;
  }
}
