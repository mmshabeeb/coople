import 'package:flutter/material.dart';
import 'package:coople_mobile/domain/models/user_profile.dart';
import 'package:coople_mobile/domain/models/meet_model.dart';
import 'package:coople_mobile/data/services/mock_meets_data.dart';
import 'package:coople_mobile/data/services/matching_service.dart';
import 'package:coople_mobile/data/services/api_service.dart';

class MeetsViewModel extends ChangeNotifier {
  UserProfile _currentUser = MockMeetsData.defaultCurrentUser;
  UserProfile get currentUser => _currentUser;

  List<Meet> _meets = [];
  List<Meet> get meets => _meets;

  String _activeFilter = 'All';
  String get activeFilter => _activeFilter;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Selected Meet for details view
  Meet? _selectedMeet;
  Meet? get selectedMeet => _selectedMeet;

  MeetsViewModel() {
    _initMeets();
  }

  void _initMeets() {
    final initialList = MockMeetsData.getInitialMeets();
    _applyMeets(initialList);
    // Fetch live persisted meets from SQLite backend
    loadFromBackend();
  }

  Future<void> loadFromBackend() async {
    try {
      final liveMeets = await ApiService.getMeets();
      if (liveMeets.isNotEmpty) {
        _applyMeets(liveMeets);
        notifyListeners();
      }
    } catch (_) {}
  }

  void _applyMeets(List<Meet> list) {
    _meets = list.map((meet) {
      final calc = MatchingService.calculateMatch(
        user: _currentUser,
        meet: meet,
      );
      return meet.copyWith(matchScore: calc.scorePct);
    }).toList();

    // Sort by match score descending
    _meets.sort((a, b) => b.matchScore.compareTo(a.matchScore));
  }

  void setFilter(String filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void selectMeet(Meet meet) {
    _selectedMeet = meet;
    notifyListeners();
  }

  void clearSelectedMeet() {
    _selectedMeet = null;
    notifyListeners();
  }

  List<Meet> get filteredMeets {
    switch (_activeFilter) {
      case '1 on 1':
        return _meets.where((m) => m.format == MeetFormat.oneOnOne).toList();
      case '2M + 2F':
        return _meets
            .where((m) => m.format == MeetFormat.twoMaleTwoFemale)
            .toList();
      case 'Equal Group':
        return _meets.where((m) => m.format == MeetFormat.equalGroup).toList();
      case 'Top Matches':
        return _meets.where((m) => m.matchScore >= 80.0).toList();
      default:
        return _meets;
    }
  }

  MatchCalculation getMatchFor(Meet meet) {
    return MatchingService.calculateMatch(
      user: _currentUser,
      meet: meet,
    );
  }

  void updateUserProfile(UserProfile updated) {
    _currentUser = updated;
    // Re-score all meets with updated profile interests/location
    _meets = _meets.map((meet) {
      final calc = MatchingService.calculateMatch(
        user: _currentUser,
        meet: meet,
      );
      return meet.copyWith(matchScore: calc.scorePct);
    }).toList();

    _meets.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    notifyListeners();
  }

  bool joinMeet(String meetId) {
    final index = _meets.indexWhere((m) => m.id == meetId);
    if (index == -1) return false;

    final target = _meets[index];
    if (!target.isSlotAvailableFor(_currentUser.gender)) {
      return false;
    }

    // Check if user already in attendees
    final alreadyJoined =
        target.attendees.any((a) => a.userId == _currentUser.id);
    if (alreadyJoined) return true;

    final newAttendee = MeetAttendee(
      userId: _currentUser.id,
      name: _currentUser.name,
      gender: _currentUser.gender,
      avatarUrl: _currentUser.avatarUrl,
      isHost: false,
      age: _currentUser.age,
    );

    final updatedAttendees = List<MeetAttendee>.from(target.attendees)
      ..add(newAttendee);

    final updatedMeet = target.copyWith(attendees: updatedAttendees);
    _meets[index] = updatedMeet;
    if (_selectedMeet?.id == meetId) {
      _selectedMeet = updatedMeet;
    }

    notifyListeners();
    return true;
  }

  void createNewMeet({
    required String title,
    required String purpose,
    required String category,
    required String spotName,
    required String spotAddress,
    required double distanceKm,
    required String scheduledTime,
    required MeetFormat format,
    required int equalCapacityPerGender, // e.g. 1 for 1on1, 2 for 2M+2F, 3+ for groups
    required List<String> requiredInterests,
    required String perkBadge,
  }) {
    final hostAttendee = MeetAttendee(
      userId: _currentUser.id,
      name: _currentUser.name,
      gender: _currentUser.gender,
      avatarUrl: _currentUser.avatarUrl,
      isHost: true,
      age: _currentUser.age,
    );

    final newMeet = Meet(
      id: 'meet_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      purpose: purpose,
      category: category,
      spotName: spotName,
      spotAddress: spotAddress,
      distanceKm: distanceKm,
      scheduledTime: scheduledTime,
      format: format,
      maleCapacity: equalCapacityPerGender,
      femaleCapacity: equalCapacityPerGender,
      attendees: [hostAttendee],
      requiredInterests: requiredInterests,
      perkBadge: perkBadge,
      host: hostAttendee,
    );

    final calc = MatchingService.calculateMatch(
      user: _currentUser,
      meet: newMeet,
    );

    final finalizedMeet = newMeet.copyWith(matchScore: calc.scorePct);
    _meets.insert(0, finalizedMeet);
    notifyListeners();

    // Persist asynchronously to SQLite database backend
    String formatKey = '1on1';
    if (format == MeetFormat.twoMaleTwoFemale) formatKey = '2m2f';
    if (format == MeetFormat.equalGroup) formatKey = 'equalGroup';

    ApiService.createMeet(
      title: title,
      purpose: purpose,
      category: category,
      spotName: spotName,
      spotAddress: spotAddress,
      formatKey: formatKey,
      maxAttendees: equalCapacityPerGender * 2,
      creatorId: _currentUser.id,
    );
  }
}
