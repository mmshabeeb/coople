import '../../../data/models.dart';

enum WhenFilter {
  any('All'),
  today('Today'),
  tomorrow('Tomorrow'),
  weekend('Weekend');

  const WhenFilter(this.label);
  final String label;
}

enum TimeOfDayFilter {
  earlyMorning('early_morning', 'Early morning'),
  afternoon('afternoon', 'Afternoon'),
  evening('evening', 'Evening'),
  night('night', 'Night');

  const TimeOfDayFilter(this.dbValue, this.label);
  final String dbValue;
  final String label;
}

enum FormatFilter {
  oneOnOne('1+1', '1+1'),
  smallGroup('small_group', 'Small group'),
  bigGroup('big_group', 'Big group');

  const FormatFilter(this.dbValue, this.label);
  final String dbValue;
  final String label;
}

class DiscoveryFilterState {
  const DiscoveryFilterState({
    this.when = WhenFilter.any,
    this.timeOfDay,
    this.vibeId,
    this.formats = const {},
    this.onlyMySpots = false,
    this.partnerOnly = false,
    this.seatsForMe = true, // ON by default per spec
    this.radiusKm = 15,
    this.minHostScore,
    this.zeroNoShows = false,
    this.age22To30 = false,
    this.selectedVenueId,
  });

  final WhenFilter when;
  final TimeOfDayFilter? timeOfDay;
  final int? vibeId;
  final Set<FormatFilter> formats;
  final bool onlyMySpots;
  final bool partnerOnly;
  final bool seatsForMe;
  final int radiusKm;
  final double? minHostScore;
  final bool zeroNoShows;
  final bool age22To30;
  final int? selectedVenueId;

  int get activeCount {
    var count = 0;
    if (when != WhenFilter.any) count++;
    if (timeOfDay != null) count++;
    if (vibeId != null) count++;
    if (formats.isNotEmpty) count++;
    if (onlyMySpots) count++;
    if (partnerOnly) count++;
    if (seatsForMe) count++;
    if (radiusKm != 15) count++;
    if (minHostScore != null) count++;
    if (zeroNoShows) count++;
    if (age22To30) count++;
    return count;
  }

  ({DateTime? from, DateTime? to}) computeDateWindow(DateTime now) {
    final startOfToday = DateTime(now.year, now.month, now.day);
    switch (when) {
      case WhenFilter.any:
        return (from: null, to: null);
      case WhenFilter.today:
        return (
          from: now,
          to: startOfToday.add(const Duration(days: 1)),
        );
      case WhenFilter.tomorrow:
        final tmr = startOfToday.add(const Duration(days: 1));
        return (
          from: tmr,
          to: tmr.add(const Duration(days: 1)),
        );
      case WhenFilter.weekend:
        // Next Saturday 00:00 -> Monday 00:00 (or today if already Sat/Sun)
        final wd = now.weekday; // Mon=1..Sun=7
        final sat = wd >= DateTime.saturday
            ? startOfToday
            : startOfToday.add(Duration(days: DateTime.saturday - wd));
        final daysUntilMon = wd == DateTime.sunday
            ? 1
            : (DateTime.monday + 7 - sat.weekday) % 7;
        final endMon = sat.add(Duration(days: daysUntilMon == 0 ? 2 : daysUntilMon));
        return (from: sat.isBefore(now) ? now : sat, to: endMon);
    }
  }

  DiscoveryFilterState copyWith({
    WhenFilter? when,
    TimeOfDayFilter? timeOfDay,
    bool clearTimeOfDay = false,
    int? vibeId,
    bool clearVibeId = false,
    Set<FormatFilter>? formats,
    bool? onlyMySpots,
    bool? partnerOnly,
    bool? seatsForMe,
    int? radiusKm,
    double? minHostScore,
    bool clearHostScore = false,
    bool? zeroNoShows,
    bool? age22To30,
    int? selectedVenueId,
    bool clearSelectedVenue = false,
  }) {
    return DiscoveryFilterState(
      when: when ?? this.when,
      timeOfDay: clearTimeOfDay ? null : (timeOfDay ?? this.timeOfDay),
      vibeId: clearVibeId ? null : (vibeId ?? this.vibeId),
      formats: formats ?? this.formats,
      onlyMySpots: onlyMySpots ?? this.onlyMySpots,
      partnerOnly: partnerOnly ?? this.partnerOnly,
      seatsForMe: seatsForMe ?? this.seatsForMe,
      radiusKm: radiusKm ?? this.radiusKm,
      minHostScore:
          clearHostScore ? null : (minHostScore ?? this.minHostScore),
      zeroNoShows: zeroNoShows ?? this.zeroNoShows,
      age22To30: age22To30 ?? this.age22To30,
      selectedVenueId: clearSelectedVenue
          ? null
          : (selectedVenueId ?? this.selectedVenueId),
    );
  }
}

class DiscoverySnapshot {
  const DiscoverySnapshot({
    required this.vibes,
    required this.venues,
    required this.meetups,
    this.allVenues = const [],
  });

  final List<Vibe> vibes;
  final List<MapVenue> venues;
  final List<FeedMeetup> meetups;
  final List<MapVenue> allVenues;
}

class SpotProfileItem {
  const SpotProfileItem({
    required this.userId,
    required this.name,
    required this.age,
    required this.verified,
    this.hostScore,
    this.homeArea,
    this.sharedVibes = const [],
  });

  final String userId;
  final String name;
  final int age;
  final bool verified;
  final double? hostScore;
  final String? homeArea;
  final List<String> sharedVibes;

  factory SpotProfileItem.fromMap(Map<String, dynamic> m) => SpotProfileItem(
        userId: m['user_id'] as String,
        name: m['name'] as String? ?? 'User',
        age: m['age'] as int? ?? 24,
        verified: m['verified'] as bool? ?? false,
        hostScore: (m['host_score'] as num?)?.toDouble(),
        homeArea: m['home_area'] as String?,
        sharedVibes: ((m['shared_vibes'] as List?) ?? []).cast<String>(),
      );
}

class SpotDetailData {
  const SpotDetailData({
    required this.venue,
    required this.spots,
    required this.meetups,
    required this.isFollowing,
    required this.alertsOn,
  });

  final Venue venue;
  final List<VenueSpot> spots;
  final List<SpotMeetup> meetups;
  final bool isFollowing;
  final bool alertsOn;
}
