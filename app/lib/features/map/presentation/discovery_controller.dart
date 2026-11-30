import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models.dart';
import '../data/discovery_repository.dart';
import '../domain/map_models.dart';

class DiscoveryFilterNotifier extends Notifier<DiscoveryFilterState> {
  @override
  DiscoveryFilterState build() => const DiscoveryFilterState();

  void setWhen(WhenFilter when) {
    state = state.copyWith(when: when, clearSelectedVenue: true);
  }

  void toggleTimeOfDay(TimeOfDayFilter tod) {
    state = state.timeOfDay == tod
        ? state.copyWith(clearTimeOfDay: true, clearSelectedVenue: true)
        : state.copyWith(timeOfDay: tod, clearSelectedVenue: true);
  }

  void setVibeId(int? vibeId) {
    state = vibeId == null
        ? state.copyWith(clearVibeId: true, clearSelectedVenue: true)
        : state.copyWith(vibeId: vibeId, clearSelectedVenue: true);
  }

  void toggleFormat(FormatFilter fmt) {
    final next = Set<FormatFilter>.from(state.formats);
    if (next.contains(fmt)) {
      next.remove(fmt);
    } else {
      next.add(fmt);
    }
    state = state.copyWith(formats: next, clearSelectedVenue: true);
  }

  void setQuickFormat(Set<FormatFilter> formats) {
    state = state.copyWith(formats: formats, clearSelectedVenue: true);
  }

  void toggleMySpots() {
    state = state.copyWith(
      onlyMySpots: !state.onlyMySpots,
      clearSelectedVenue: true,
    );
  }

  void togglePartnerOnly() {
    state = state.copyWith(
      partnerOnly: !state.partnerOnly,
      clearSelectedVenue: true,
    );
  }

  void toggleSeatsForMe() {
    state = state.copyWith(
      seatsForMe: !state.seatsForMe,
      clearSelectedVenue: true,
    );
  }

  void setRadiusKm(int km) {
    state = state.copyWith(radiusKm: km, clearSelectedVenue: true);
  }

  void toggleMinHostScore() {
    state = state.minHostScore == null
        ? state.copyWith(minHostScore: 4.5, clearSelectedVenue: true)
        : state.copyWith(clearHostScore: true, clearSelectedVenue: true);
  }

  void toggleZeroNoShows() {
    state = state.copyWith(
      zeroNoShows: !state.zeroNoShows,
      clearSelectedVenue: true,
    );
  }

  void toggleAge22To30() {
    state = state.copyWith(
      age22To30: !state.age22To30,
      clearSelectedVenue: true,
    );
  }

  void selectVenue(int? venueId) {
    if (venueId == null || state.selectedVenueId == venueId) {
      state = state.copyWith(clearSelectedVenue: true);
    } else {
      state = state.copyWith(selectedVenueId: venueId);
    }
  }

  void reset() {
    state = const DiscoveryFilterState();
  }
}

final discoveryFilterProvider =
    NotifierProvider<DiscoveryFilterNotifier, DiscoveryFilterState>(
  DiscoveryFilterNotifier.new,
);

final discoverySnapshotProvider = FutureProvider<DiscoverySnapshot>((ref) {
  final filters = ref.watch(discoveryFilterProvider);
  return ref.watch(discoveryRepositoryProvider).loadExplore(filters);
});

final spotDetailProvider = FutureProvider.family<SpotDetailData, int>(
  (ref, venueId) =>
      ref.watch(discoveryRepositoryProvider).loadSpotDetail(venueId),
);

final spotProfilesProvider =
    FutureProvider.autoDispose.family<List<SpotProfileItem>, int>(
  (ref, venueId) =>
      ref.watch(discoveryRepositoryProvider).loadSpotProfiles(venueId),
);

final mySpotsAlertsProvider = FutureProvider<List<SpotSummary>>(
  (ref) => ref.watch(discoveryRepositoryProvider).loadMySpots(),
);
