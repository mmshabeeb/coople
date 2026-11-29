import 'dart:async';

import 'package:livekit_client/livekit_client.dart';

/// Tap & Talk: push-to-talk voice over mobile data (LiveKit), never Bluetooth.
/// One room per meetup; the server only issues a token while can_tap_talk() is true.
class VoiceService {
  Room? _room;
  Timer? _cap;
  static const maxMessage = Duration(seconds: 20);

  bool get connected => _room != null;

  Future<void> join(String url, String token) async {
    if (url.isEmpty || url.contains('.invalid')) return;
    final room = Room();
    await room.connect(url, token);
    await room.localParticipant?.setMicrophoneEnabled(false);
    _room = room;
  }

  /// Hold to talk. Auto-stops after 20 seconds.
  Future<void> startTalking({void Function()? onCapped}) async {
    await _room?.localParticipant?.setMicrophoneEnabled(true);
    _cap?.cancel();
    _cap = Timer(maxMessage, () {
      stopTalking();
      onCapped?.call();
    });
  }

  Future<void> stopTalking() async {
    _cap?.cancel();
    await _room?.localParticipant?.setMicrophoneEnabled(false);
  }

  Future<void> leave() async {
    _cap?.cancel();
    await _room?.disconnect();
    _room = null;
  }
}
