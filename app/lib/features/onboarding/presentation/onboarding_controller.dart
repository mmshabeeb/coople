import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/error_formatter.dart';
import '../data/onboarding_repository.dart';
import '../domain/onboarding_models.dart';

class OnboardingState {
  const OnboardingState({
    this.firstName = '',
    this.dob,
    this.gender = CoopleGender.woman,
    this.homeArea = 'Nadakkavu, Calicut',
    this.languages = const ['Malayalam', 'English'],
    this.intent = CoopleIntent.dating,
    this.selectedVibeIds = const [],
    this.selectedInterestIds = const [],
    this.spotAlerts = const {},
    this.freeTimes = const [
      FreeTimeSlot.weekdayEvening,
      FreeTimeSlot.weekend,
    ],
    this.saving = false,
    this.error,
  });

  final String firstName;
  final DateTime? dob;
  final CoopleGender gender;
  final String homeArea;
  final List<String> languages;
  final CoopleIntent intent;
  final List<int> selectedVibeIds;
  final List<int> selectedInterestIds;
  final Map<int, bool> spotAlerts;
  final List<FreeTimeSlot> freeTimes;
  final bool saving;
  final String? error;

  OnboardingState copyWith({
    String? firstName,
    DateTime? dob,
    CoopleGender? gender,
    String? homeArea,
    List<String>? languages,
    CoopleIntent? intent,
    List<int>? selectedVibeIds,
    List<int>? selectedInterestIds,
    Map<int, bool>? spotAlerts,
    List<FreeTimeSlot>? freeTimes,
    bool? saving,
    String? error,
    bool clearError = false,
  }) {
    return OnboardingState(
      firstName: firstName ?? this.firstName,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      homeArea: homeArea ?? this.homeArea,
      languages: languages ?? this.languages,
      intent: intent ?? this.intent,
      selectedVibeIds: selectedVibeIds ?? this.selectedVibeIds,
      selectedInterestIds: selectedInterestIds ?? this.selectedInterestIds,
      spotAlerts: spotAlerts ?? this.spotAlerts,
      freeTimes: freeTimes ?? this.freeTimes,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class OnboardingController extends Notifier<OnboardingState> {
  static final _nameRegex = RegExp(r'^[A-Za-z][A-Za-z\- ]{1,29}$');

  @override
  OnboardingState build() => const OnboardingState();

  void setFirstName(String value) {
    state = state.copyWith(firstName: value, clearError: true);
  }

  void setDob(DateTime value) {
    state = state.copyWith(dob: value, clearError: true);
  }

  void setGender(CoopleGender gender) {
    state = state.copyWith(gender: gender, clearError: true);
  }

  void setHomeArea(String area) {
    state = state.copyWith(homeArea: area, clearError: true);
  }

  void toggleLanguage(String lang) {
    final next = List<String>.from(state.languages);
    if (next.contains(lang)) {
      if (next.length > 1) next.remove(lang);
    } else {
      next.add(lang);
    }
    state = state.copyWith(languages: next, clearError: true);
  }

  void setIntent(CoopleIntent intent) {
    state = state.copyWith(intent: intent, clearError: true);
  }

  bool validateBasics() {
    final name = state.firstName.trim();
    if (!_nameRegex.hasMatch(name)) {
      state = state.copyWith(
        error: 'Enter a first name (2–30 letters, spaces or hyphens only).',
      );
      return false;
    }
    final dob = state.dob;
    if (dob == null || !_isAdult(dob)) {
      state = state.copyWith(error: 'You must be 18 or older to join Coople.');
      return false;
    }
    if (state.homeArea.trim().isEmpty) {
      state = state.copyWith(error: 'Pick or enter your home area.');
      return false;
    }
    state = state.copyWith(clearError: true);
    return true;
  }

  static bool _isAdult(DateTime dob) {
    final now = DateTime.now();
    final cutoff = DateTime(now.year - 18, now.month, now.day);
    return !dob.isAfter(cutoff);
  }

  void toggleVibe(int vibeId) {
    final next = List<int>.from(state.selectedVibeIds);
    if (next.contains(vibeId)) {
      next.remove(vibeId);
    } else {
      next.add(vibeId);
    }
    state = state.copyWith(selectedVibeIds: next, clearError: true);
  }

  void toggleInterest(
    InterestOption option,
    List<InterestOption> allInterests,
  ) {
    final next = List<int>.from(state.selectedInterestIds);
    if (next.contains(option.id)) {
      next.remove(option.id);
    } else {
      final categoryCount = allInterests
          .where((i) => i.category == option.category && next.contains(i.id))
          .length;
      if (categoryCount >= 5) {
        state = state.copyWith(
          error: 'Pick up to 5 interests in ${option.categoryLabel}.',
        );
        return;
      }
      next.add(option.id);
    }
    state = state.copyWith(selectedInterestIds: next, clearError: true);
  }

  bool validateVibes() {
    if (state.selectedVibeIds.length < 5) {
      state = state.copyWith(
        error: 'Pick at least 5 vibes so we can match meetups to you.',
      );
      return false;
    }
    state = state.copyWith(clearError: true);
    return true;
  }

  void toggleSpot(int venueId) {
    final next = Map<int, bool>.from(state.spotAlerts);
    if (next.containsKey(venueId)) {
      next.remove(venueId);
    } else {
      next[venueId] = true;
    }
    state = state.copyWith(spotAlerts: next, clearError: true);
  }

  void toggleSpotAlert(int venueId) {
    if (!state.spotAlerts.containsKey(venueId)) return;
    final next = Map<int, bool>.from(state.spotAlerts);
    next[venueId] = !(next[venueId] ?? false);
    state = state.copyWith(spotAlerts: next, clearError: true);
  }

  void toggleFreeTime(FreeTimeSlot slot) {
    final next = List<FreeTimeSlot>.from(state.freeTimes);
    if (next.contains(slot)) {
      next.remove(slot);
    } else {
      next.add(slot);
    }
    state = state.copyWith(freeTimes: next, clearError: true);
  }

  Future<bool> submit() async {
    if (!validateBasics() || !validateVibes()) return false;
    if (state.spotAlerts.length < 2) {
      state = state.copyWith(
        error: 'Pick at least 2 favourite spots.',
      );
      return false;
    }

    state = state.copyWith(saving: true, clearError: true);
    try {
      await ref.read(onboardingRepositoryProvider).saveOnboarding(
            OnboardingSubmission(
              firstName: state.firstName,
              dob: state.dob!,
              gender: state.gender,
              homeArea: state.homeArea,
              languages: state.languages,
              intent: state.intent,
              vibeIds: state.selectedVibeIds,
              interestIds: state.selectedInterestIds,
              spotAlerts: state.spotAlerts,
              freeTimes: state.freeTimes,
            ),
          );
      state = state.copyWith(saving: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        saving: false,
        error: formatAppError(e),
      );
      return false;
    }
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);

final onboardingCatalogProvider = FutureProvider<OnboardingCatalog>((ref) {
  return ref.watch(onboardingRepositoryProvider).fetchCatalog();
});
