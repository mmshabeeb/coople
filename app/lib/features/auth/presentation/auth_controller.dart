import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/error_formatter.dart';
import '../data/auth_repository.dart';

class PhoneAuthState {
  const PhoneAuthState({
    this.phoneInput = '',
    this.otpSent = false,
    this.loading = false,
    this.error,
  });

  final String phoneInput;
  final bool otpSent;
  final bool loading;
  final String? error;

  PhoneAuthState copyWith({
    String? phoneInput,
    bool? otpSent,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return PhoneAuthState(
      phoneInput: phoneInput ?? this.phoneInput,
      otpSent: otpSent ?? this.otpSent,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class PhoneAuthController extends Notifier<PhoneAuthState> {
  @override
  PhoneAuthState build() => const PhoneAuthState();

  /// Normalizes a 10-digit Indian phone number or full E.164 string.
  static String? normalizePhone(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.startsWith('+') && RegExp(r'^\+\d{10,15}$').hasMatch(cleaned)) {
      return cleaned;
    }
    if (RegExp(r'^\d{10}$').hasMatch(cleaned)) {
      return '+91$cleaned';
    }
    if (RegExp(r'^91\d{10}$').hasMatch(cleaned)) {
      return '+$cleaned';
    }
    return null;
  }

  Future<bool> sendOtp(String rawPhone) async {
    final normalized = normalizePhone(rawPhone);
    if (normalized == null) {
      state = state.copyWith(
        error: 'Enter a valid 10-digit mobile number or +country code.',
      );
      return false;
    }

    state = state.copyWith(loading: true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).sendPhoneOtp(normalized);
      state = state.copyWith(
        phoneInput: normalized,
        otpSent: true,
        loading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: formatAppError(e),
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String code) async {
    final trimmed = code.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
      state = state.copyWith(error: 'Enter the 6-digit OTP.');
      return false;
    }

    state = state.copyWith(loading: true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).verifyPhoneOtp(
            phoneE164: state.phoneInput,
            token: trimmed,
          );
      state = state.copyWith(loading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: formatAppError(e),
      );
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final launched =
          await ref.read(authRepositoryProvider).signInWithGoogle();
      state = state.copyWith(loading: false);
      return launched;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: formatAppError(e),
      );
      return false;
    }
  }

  void editNumber() {
    state = state.copyWith(otpSent: false, clearError: true);
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final phoneAuthControllerProvider =
    NotifierProvider<PhoneAuthController, PhoneAuthState>(
  PhoneAuthController.new,
);
