import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../config/ramu_env.dart';
import '../config/ramu_supabase.dart';
import '../models/health_response.dart';
import '../network/ramu_api_client.dart';

final ramuEnvProvider = Provider<RamuEnv>((ref) => RamuEnv.fromEnvironment());

final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));

final authControllerProvider =
    NotifierProvider<AuthController, AuthSessionState>(AuthController.new);

final ramuApiClientProvider = Provider<RamuApiClient>((ref) {
  final env = ref.watch(ramuEnvProvider);
  return RamuApiClient(
    env: env,
    tokenProvider: () =>
        ref.read(authControllerProvider).accessToken ??
        RamuSupabase.currentAccessToken(),
  );
});

final apiHealthProvider = FutureProvider<HealthResponse>((ref) async {
  final client = ref.watch(ramuApiClientProvider);
  return client.checkHealth();
});
