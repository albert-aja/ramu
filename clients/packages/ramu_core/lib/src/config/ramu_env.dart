class RamuEnv {
  const RamuEnv({
    required this.apiBaseUrl,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  factory RamuEnv.fromEnvironment() {
    return const RamuEnv(
      apiBaseUrl: String.fromEnvironment(
        'RAMU_API_BASE_URL',
        defaultValue: 'http://localhost:8080/api/v1',
      ),
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  final String apiBaseUrl;
  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
