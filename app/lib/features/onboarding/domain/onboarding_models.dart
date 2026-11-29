enum CoopleGender {
  woman('woman', 'Woman'),
  man('man', 'Man');

  const CoopleGender(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static CoopleGender fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value, orElse: () => woman);
}

enum CoopleIntent {
  friends('friends', 'New friends'),
  dating('dating', 'Dating'),
  serious('serious', 'Serious relationship'),
  notSure('not_sure', 'Not sure yet');

  const CoopleIntent(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static CoopleIntent fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value, orElse: () => notSure);
}

enum FreeTimeSlot {
  weekdayMorning('weekday_morning', 'Weekday mornings'),
  weekdayEvening('weekday_evening', 'Weekday evenings'),
  weekend('weekend', 'Weekends');

  const FreeTimeSlot(this.dbValue, this.label);
  final String dbValue;
  final String label;
}

class VibeOption {
  const VibeOption({
    required this.id,
    required this.name,
    required this.icon,
  });

  final int id;
  final String name;
  final String icon;

  factory VibeOption.fromJson(Map<String, dynamic> json) => VibeOption(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        icon: (json['icon'] as String?) ?? 'coffee',
      );
}

class InterestOption {
  const InterestOption({
    required this.id,
    required this.category,
    required this.name,
  });

  final int id;
  final String category;
  final String name;

  String get categoryLabel {
    if (category.isEmpty) return category;
    return category[0].toUpperCase() + category.substring(1);
  }

  factory InterestOption.fromJson(Map<String, dynamic> json) => InterestOption(
        id: (json['id'] as num).toInt(),
        category: json['category'] as String,
        name: json['name'] as String,
      );
}

class VenueOption {
  const VenueOption({
    required this.id,
    required this.name,
    required this.type,
    required this.area,
    this.partner = false,
  });

  final int id;
  final String name;
  final String type;
  final String area;
  final bool partner;

  String get meta => '${_cap(type)} · $area';

  static String _cap(String s) {
    if (s.isEmpty) return s;
    final clean = s.replaceAll('_', ' ');
    return clean[0].toUpperCase() + clean.substring(1);
  }

  factory VenueOption.fromJson(Map<String, dynamic> json) => VenueOption(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        type: json['type'] as String,
        area: json['area'] as String,
        partner: (json['partner'] as bool?) ?? false,
      );
}

class OnboardingCatalog {
  const OnboardingCatalog({
    required this.vibes,
    required this.interests,
    required this.venues,
  });

  final List<VibeOption> vibes;
  final List<InterestOption> interests;
  final List<VenueOption> venues;

  /// Seed-aligned fallback used ONLY when `--dart-define` Supabase keys are
  /// omitted (UI preview / offline widget tests).
  factory OnboardingCatalog.offlineSeed() => const OnboardingCatalog(
        vibes: [
          VibeOption(id: 1, name: 'Coffee meetup', icon: 'coffee'),
          VibeOption(id: 2, name: 'Morning walk', icon: 'walk'),
          VibeOption(id: 3, name: 'Football', icon: 'ball'),
          VibeOption(id: 4, name: 'Sunday brunch', icon: 'brunch'),
          VibeOption(id: 5, name: 'Night drive', icon: 'car'),
          VibeOption(id: 6, name: 'Weekend party', icon: 'party'),
          VibeOption(id: 7, name: 'Board games', icon: 'dice'),
          VibeOption(id: 8, name: 'Beach sunset', icon: 'sunset'),
        ],
        interests: [
          InterestOption(id: 1, category: 'hobbies', name: 'Photography'),
          InterestOption(id: 2, category: 'hobbies', name: 'Reading'),
          InterestOption(id: 3, category: 'hobbies', name: 'Cooking'),
          InterestOption(id: 4, category: 'hobbies', name: 'Painting'),
          InterestOption(id: 5, category: 'hobbies', name: 'Gaming'),
          InterestOption(id: 6, category: 'hobbies', name: 'Dancing'),
          InterestOption(id: 7, category: 'food', name: 'Malabar biryani'),
          InterestOption(id: 8, category: 'food', name: 'Street food'),
          InterestOption(id: 9, category: 'food', name: 'Filter coffee'),
          InterestOption(id: 10, category: 'food', name: 'Sea food'),
          InterestOption(id: 11, category: 'food', name: 'Desserts'),
          InterestOption(id: 12, category: 'food', name: 'Arabic food'),
          InterestOption(id: 13, category: 'music', name: 'Malayalam hits'),
          InterestOption(id: 14, category: 'music', name: 'Sufi'),
          InterestOption(id: 15, category: 'music', name: 'Indie'),
          InterestOption(id: 16, category: 'music', name: 'Hip-hop'),
          InterestOption(id: 17, category: 'music', name: 'Classical'),
          InterestOption(id: 18, category: 'music', name: 'Ghazals'),
          InterestOption(id: 19, category: 'sports', name: 'Football'),
          InterestOption(id: 20, category: 'sports', name: 'Cricket'),
          InterestOption(id: 21, category: 'sports', name: 'Gym'),
          InterestOption(id: 22, category: 'sports', name: 'Running'),
          InterestOption(id: 23, category: 'sports', name: 'Badminton'),
          InterestOption(id: 24, category: 'sports', name: 'Yoga'),
          InterestOption(id: 25, category: 'movies', name: 'Malayalam cinema'),
          InterestOption(id: 26, category: 'movies', name: 'Thrillers'),
          InterestOption(id: 27, category: 'movies', name: 'Comedy'),
          InterestOption(id: 28, category: 'movies', name: 'Anime'),
          InterestOption(id: 29, category: 'movies', name: 'K-drama'),
          InterestOption(id: 30, category: 'travel', name: 'Wayanad'),
          InterestOption(id: 31, category: 'travel', name: 'Beaches'),
          InterestOption(id: 32, category: 'travel', name: 'Road trips'),
          InterestOption(id: 33, category: 'travel', name: 'Hill stations'),
          InterestOption(id: 34, category: 'travel', name: 'Camping'),
        ],
        venues: [
          VenueOption(
            id: 1,
            name: 'Calicut Beach, lighthouse end',
            type: 'beach',
            area: 'Calicut Beach',
          ),
          VenueOption(
            id: 2,
            name: 'Mananchira Square',
            type: 'park',
            area: 'Mananchira',
          ),
          VenueOption(
            id: 3,
            name: '[Partner cafe], Beach Road',
            type: 'cafe',
            area: 'Beach Road',
            partner: true,
          ),
          VenueOption(
            id: 4,
            name: '[Partner turf], Mavoor Road',
            type: 'turf',
            area: 'Mavoor Road',
            partner: true,
          ),
          VenueOption(
            id: 5,
            name: '[Partner restaurant], SM Street',
            type: 'restaurant',
            area: 'SM Street',
            partner: true,
          ),
          VenueOption(
            id: 6,
            name: '[Night drive start point]',
            type: 'start_point',
            area: 'Beach Road',
          ),
        ],
      );
}

class OnboardingSubmission {
  const OnboardingSubmission({
    required this.firstName,
    required this.dob,
    required this.gender,
    required this.homeArea,
    required this.languages,
    required this.intent,
    required this.vibeIds,
    required this.interestIds,
    required this.spotAlerts,
    required this.freeTimes,
  });

  final String firstName;
  final DateTime dob;
  final CoopleGender gender;
  final String homeArea;
  final List<String> languages;
  final CoopleIntent intent;
  final List<int> vibeIds;
  final List<int> interestIds;
  final Map<int, bool> spotAlerts; // venue_id -> notify
  final List<FreeTimeSlot> freeTimes;
}
