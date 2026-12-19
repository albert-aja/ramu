import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/ramu_supabase.dart';
import '../models/user_profile_dto.dart';
import '../providers/core_providers.dart';

class AuthSessionState {
  const AuthSessionState({
    this.accessToken,
    this.profile,
    this.isLoading = false,
    this.errorMessage,
  });

  final String? accessToken;
  final MeResponseDto? profile;
  final bool isLoading;
  final String? errorMessage;

  bool get isAuthenticated =>
      accessToken != null && accessToken!.isNotEmpty && profile != null;

  AuthSessionState copyWith({
    String? accessToken,
    MeResponseDto? profile,
    bool? isLoading,
    String? errorMessage,
    bool clearSession = false,
    bool clearError = false,
  }) {
    return AuthSessionState(
      accessToken: clearSession ? null : (accessToken ?? this.accessToken),
      profile: clearSession ? null : (profile ?? this.profile),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState();

  Future<void> signInWithSupabase({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authResponse = await Supabase.instance.client.auth
          .signInWithPassword(email: email.trim(), password: password);
      final token = authResponse.session?.accessToken;
      if (token == null || token.isEmpty) {
        throw StateError('No session token returned from Supabase');
      }
      state = state.copyWith(accessToken: token, isLoading: true);
      final me = await ref.read(ramuApiClientProvider).fetchMe();
      state = AuthSessionState(accessToken: token, profile: me);
    } catch (e) {
      state = AuthSessionState(errorMessage: e.toString());
    }
  }

  Future<void> signUpWithSupabase({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authResponse = await Supabase.instance.client.auth
          .signUp(email: email.trim(), password: password);
      final token = authResponse.session?.accessToken;
      if (token == null || token.isEmpty) {
        state = const AuthSessionState();
        return;
      }
      state = state.copyWith(accessToken: token, isLoading: true);
      final me = await ref.read(ramuApiClientProvider).fetchMe();
      state = AuthSessionState(accessToken: token, profile: me);
    } catch (e) {
      state = AuthSessionState(errorMessage: e.toString());
    }
  }

  Future<void> signInDev(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final tokenRes =
          await ref.read(ramuApiClientProvider).devLogin(email.trim());
      state = state.copyWith(accessToken: tokenRes.accessToken, isLoading: true);
      final me = await ref.read(ramuApiClientProvider).fetchMe();
      state = AuthSessionState(accessToken: tokenRes.accessToken, profile: me);
    } catch (e) {
      state = AuthSessionState(errorMessage: e.toString());
    }
  }

  Future<void> signOut() async {
    if (RamuSupabase.isInitialized) {
      await Supabase.instance.client.auth.signOut();
    }
    state = const AuthSessionState();
  }
}
