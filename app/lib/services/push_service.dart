import 'package:supabase_flutter/supabase_flutter.dart';

/// Push notification categories handled by `send-push` edge function.
abstract final class CooplePushKind {
  static const spotAlert = 'spot_alert';
  static const seatApproved = 'seat_approved';
  static const talkReady = 'talk_ready';
  static const resultsReady = 'results_ready';
  static const sos = 'sos';
}

/// Registers FCM/device push tokens against `register_device_token` RPC.
class PushService {
  PushService(this._db);

  final SupabaseClient? _db;

  Future<void> registerToken(
    String token, {
    String platform = 'android',
  }) async {
    if (_db == null || token.trim().length < 8) return;
    await _db.rpc(
      'register_device_token',
      params: {'p_token': token.trim(), 'p_platform': platform},
    );
  }
}
