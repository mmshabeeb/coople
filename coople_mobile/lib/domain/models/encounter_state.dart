enum EncounterStage {
  home,
  onboarding,
  intent,
  arrived,
  proximity,
  lockout,
  rating,
  resolved,
  chat,
}

enum RatingDecision {
  none,
  connect,
  pass,
}

class ChatMessage {
  final String sender; // 'me', 'peer', 'system'
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.timestamp,
  });
}
