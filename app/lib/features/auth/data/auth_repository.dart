import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';

abstract class AuthRepository {
  bool get isConfigured;
  String? get currentUserId;
  Stream<String?> get authUserIdChanges;

  Future<void> sendPhoneOtp(String phoneE164);
  Future<void> verifyPhoneOtp({
    required String phoneE164,
    required String token,
  });
  Future<bool> signInWithGoogle();
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  bool get isConfigured => true;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> get authUserIdChanges =>
      _client.auth.onAuthStateChange.map((event) => event.session?.user.id);

  @override
  Future<void> sendPhoneOtp(String phoneE164) async {
    await _client.auth.signInWithOtp(phone: phoneE164);
  }

  @override
  Future<void> verifyPhoneOtp({
    required String phoneE164,
    required String token,
  }) async {
    await _client.auth.verifyOTP(
      phone: phoneE164,
      token: token,
      type: OtpType.sms,
    );
  }

  @override
  Future<bool> signInWithGoogle() async {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: AppConfig.authRedirectUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}

/// Used only when `--dart-define=SUPABASE_URL` / `SUPABASE_ANON_KEY` are omitted.
/// Surfaces an explicit message instead of faking backend auth.
class UnconfiguredAuthRepository implements AuthRepository {
  final _controller = StreamController<String?>.broadcast();

  @override
  bool get isConfigured => false;

  @override
  String? get currentUserId => null;

  @override
  Stream<String?> get authUserIdChanges => _controller.stream;

  @override
  Future<void> sendPhoneOtp(String phoneE164) async {
    throw const FormatException(
      'Supabase is not configured. Launch with --dart-define=SUPABASE_URL=... '
      'and --dart-define=SUPABASE_ANON_KEY=...',
    );
  }

  @override
  Future<void> verifyPhoneOtp({
    required String phoneE164,
    required String token,
  }) async {
    throw const FormatException(
      'Supabase is not configured. Launch with --dart-define=SUPABASE_URL=... '
      'and --dart-define=SUPABASE_ANON_KEY=...',
    );
  }

  @override
  Future<bool> signInWithGoogle() async {
    throw const FormatException(
      'Supabase is not configured. Launch with --dart-define=SUPABASE_URL=... '
      'and --dart-define=SUPABASE_ANON_KEY=...',
    );
  }

  @override
  Future<void> signOut() async {}
}

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!AppConfig.isSupabaseConfigured) return null;
  return Supabase.instance.client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return UnconfiguredAuthRepository();
  }
  return SupabaseAuthRepository(client);
});
