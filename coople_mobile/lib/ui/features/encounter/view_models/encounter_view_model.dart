import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../domain/models/encounter_state.dart';
import '../../../../domain/models/venue.dart';
import '../../../../domain/models/meet_model.dart';
import '../../../../data/services/proximity_service.dart';

class EncounterViewModel extends ChangeNotifier {
  EncounterStage _stage = EncounterStage.home;
  EncounterStage get stage => _stage;

  // Active Meet Context (if meeting launched from a Meet card)
  Meet? activeMeet;

  // Current User
  String userName = 'Maya Sen';
  int userAge = 26;
  String userProfession = 'Lead UX Designer';
  String userPhone = '+91 98451 22334';
  bool isOtpVerified = true;
  bool isBiometricVerified = true;

  // Peer Match
  final String peerName = 'Leo Varma';
  final int peerAge = 28;
  final String peerProfession = 'Urban Architect';

  // Intent
  String selectedVibe = 'Espresso & Work';
  String selectedTimeSlot = 'Today, 5:30 PM – 7:00 PM';
  Venue selectedVenue = const Venue(
    id: 'ven_cafe_koz_014',
    name: 'The Roastery & Artisan Lab',
    city: 'Kozhikode',
    address: 'Beach Road Cultural District',
    currentPerk: '15% Flat Off on Artisanal Brews',
    macroBufferRadiusMeters: 50,
    capacityUtilizationPct: 42,
    activePairs: 2,
  );

  void setActiveMeet(Meet meet) {
    activeMeet = meet;
    selectedVenue = Venue(
      id: meet.id,
      name: meet.location,
      city: 'Kozhikode',
      address: meet.location,
      currentPerk: meet.perkBadge.isNotEmpty ? meet.perkBadge : '15% Flat Off on Bills',
      macroBufferRadiusMeters: 50,
      capacityUtilizationPct: ((meet.attendees.length / meet.totalCapacity) * 100).round(),
      activePairs: (meet.attendees.length / 2).floor(),
    );
    selectedVibe = meet.purpose;
    _stage = EncounterStage.arrived;
    notifyListeners();
  }

  // Proximity & BLE Handshake
  double _distanceMeters = 8.0;
  double get distanceMeters => _distanceMeters;

  int _rssi = -78;
  int get rssi => _rssi;

  double _handshakeProgress = 0.0;
  double get handshakeProgress => _handshakeProgress;

  bool _isOpticalFallback = false;
  bool get isOpticalFallback => _isOpticalFallback;

  final String opticalPin = '4829';
  Timer? _handshakeTimer;

  // Lockout Buffer (15:00 minutes)
  int _lockoutSecondsRemaining = 900; // 15 mins = 900 seconds
  int get lockoutSecondsRemaining => _lockoutSecondsRemaining;

  Timer? _lockoutTimer;

  // Rating Decisions
  RatingDecision _myDecision = RatingDecision.none;
  RatingDecision get myDecision => _myDecision;

  RatingDecision _peerDecision = RatingDecision.connect; // Mock peer agrees
  RatingDecision get peerDecision => _peerDecision;

  bool get isMatchConfirmed =>
      _myDecision == RatingDecision.connect && _peerDecision == RatingDecision.connect;

  // Unlocked Chat
  final List<ChatMessage> _messages = [
    ChatMessage(
      sender: 'system',
      text: 'Mutual interest confirmed! Encrypted chat unlocked.',
      timestamp: DateTime.now(),
    ),
    ChatMessage(
      sender: 'peer',
      text: 'Hey Maya! Really enjoyed our conversation about pedestrian urban design.',
      timestamp: DateTime.now(),
    ),
  ];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void setStage(EncounterStage newStage) {
    _stage = newStage;
    notifyListeners();
  }

  void goToHome() {
    _stage = EncounterStage.home;
    notifyListeners();
  }

  void completeOnboarding() {
    _stage = EncounterStage.home;
    notifyListeners();
  }

  void setVibe(String vibe) {
    selectedVibe = vibe;
    notifyListeners();
  }

  void setTimeSlot(String slot) {
    selectedTimeSlot = slot;
    notifyListeners();
  }

  void setVenue(Venue venue) {
    selectedVenue = venue;
    notifyListeners();
  }

  void confirmIntent() {
    _stage = EncounterStage.arrived;
    notifyListeners();
  }

  void startBleScanning() {
    _stage = EncounterStage.proximity;
    _distanceMeters = 7.5;
    _rssi = ProximityService.calculateRssi(_distanceMeters);
    _handshakeProgress = 0.0;
    notifyListeners();
  }

  void updateProximityDistance(double distance) {
    _distanceMeters = distance;
    _rssi = ProximityService.calculateRssi(distance);

    if (_distanceMeters <= 3.0) {
      if (_handshakeTimer == null || !_handshakeTimer!.isActive) {
        _handshakeTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
          _handshakeProgress += 0.25;
          if (_handshakeProgress >= 1.0) {
            _handshakeProgress = 1.0;
            timer.cancel();
            notifyListeners();

            // Auto-advance to mandatory lockout
            Future.delayed(const Duration(milliseconds: 600), () {
              startLockoutTimer();
            });
          }
          notifyListeners();
        });
      }
    } else {
      _handshakeTimer?.cancel();
      _handshakeProgress = 0.0;
    }
    notifyListeners();
  }

  void toggleOpticalFallback() {
    _isOpticalFallback = !_isOpticalFallback;
    notifyListeners();
  }

  void confirmOpticalPin() {
    startLockoutTimer();
  }

  void startLockoutTimer() {
    _stage = EncounterStage.lockout;
    _lockoutSecondsRemaining = 900;
    _lockoutTimer?.cancel();

    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lockoutSecondsRemaining <= 1) {
        _lockoutSecondsRemaining = 0;
        timer.cancel();
        _stage = EncounterStage.rating;
        notifyListeners();
      } else {
        _lockoutSecondsRemaining--;
        notifyListeners();
      }
    });

    notifyListeners();
  }

  void fastForwardLockout() {
    _lockoutTimer?.cancel();
    _lockoutSecondsRemaining = 0;
    _stage = EncounterStage.rating;
    notifyListeners();
  }

  void submitRating(RatingDecision decision, {bool mockPeerPass = false}) {
    _myDecision = decision;
    _peerDecision = mockPeerPass ? RatingDecision.pass : RatingDecision.connect;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 700), () {
      _stage = EncounterStage.resolved;
      notifyListeners();
    });
  }

  void openChat() {
    _stage = EncounterStage.chat;
    notifyListeners();
  }

  void sendChatMessage(String text) {
    if (text.trim().isEmpty) return;
    _messages.add(ChatMessage(
      sender: 'me',
      text: text.trim(),
      timestamp: DateTime.now(),
    ));
    notifyListeners();

    // Mock quick reply from Leo
    Future.delayed(const Duration(seconds: 1), () {
      _messages.add(ChatMessage(
        sender: 'peer',
        text: 'Let\'s get a coffee refill with that 15% discount perk!',
        timestamp: DateTime.now(),
      ));
      notifyListeners();
    });
  }

  void resetEncounter() {
    _handshakeTimer?.cancel();
    _lockoutTimer?.cancel();
    _stage = EncounterStage.intent;
    _distanceMeters = 8.0;
    _rssi = -78;
    _handshakeProgress = 0.0;
    _isOpticalFallback = false;
    _lockoutSecondsRemaining = 900;
    _myDecision = RatingDecision.none;
    _peerDecision = RatingDecision.connect;
    notifyListeners();
  }

  @override
  void dispose() {
    _handshakeTimer?.cancel();
    _lockoutTimer?.cancel();
    super.dispose();
  }
}
