enum Gender {
  male,
  female,
  other,
}

extension GenderExtension on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case Gender.male:
        return '♂';
      case Gender.female:
        return '♀';
      case Gender.other:
        return '⚧';
    }
  }
}

/// Rich media item in profile gallery
class ProfileMedia {
  final String mediaUrl;
  final int orderIndex;
  final String mediaType; // 'image' | 'video'
  final bool isPrimary;
  final String? caption;

  const ProfileMedia({
    required this.mediaUrl,
    required this.orderIndex,
    this.mediaType = 'image',
    this.isPrimary = false,
    this.caption,
  });

  ProfileMedia copyWith({
    String? mediaUrl,
    int? orderIndex,
    String? mediaType,
    bool? isPrimary,
    String? caption,
  }) {
    return ProfileMedia(
      mediaUrl: mediaUrl ?? this.mediaUrl,
      orderIndex: orderIndex ?? this.orderIndex,
      mediaType: mediaType ?? this.mediaType,
      isPrimary: isPrimary ?? this.isPrimary,
      caption: caption ?? this.caption,
    );
  }
}

/// Voice prompt note
class VoicePrompt {
  final String audioUrl;
  final int durationSeconds;
  final String promptQuestion;

  const VoicePrompt({
    required this.audioUrl,
    required this.durationSeconds,
    required this.promptQuestion,
  });
}

/// Written prompt Q&A
class ProfilePrompt {
  final String promptId;
  final String promptQuestion;
  final String responseText;

  const ProfilePrompt({
    required this.promptId,
    required this.promptQuestion,
    required this.responseText,
  });

  ProfilePrompt copyWith({
    String? promptId,
    String? promptQuestion,
    String? responseText,
  }) {
    return ProfilePrompt(
      promptId: promptId ?? this.promptId,
      promptQuestion: promptQuestion ?? this.promptQuestion,
      responseText: responseText ?? this.responseText,
    );
  }
}

/// Personality & Lifestyle Attributes
class LifestyleAttributes {
  final int? heightCm;
  final String jobTitle;
  final String company;
  final bool hideCompany;
  final String? college;
  final String? degree;
  final String childrenStatus; // "Have kids", "Don't have kids", "Want kids", "Don't want kids", "Open"
  final String drinking;       // "Frequently", "Socially", "Rarely", "Never", "Sober"
  final String smoking;        // "Yes", "Socially", "Never"
  final String exercise;       // "Active", "Sometimes", "Rarely"
  final String religion;       // e.g. "Spiritual", "Agnostic", "Hindu", "Muslim", "Christian"
  final String politics;       // "Liberal", "Moderate", "Conservative", "Apolitical", "Other"
  final String zodiacSign;     // Computed automatically from birth date

  const LifestyleAttributes({
    this.heightCm = 172,
    this.jobTitle = 'Lead UX Designer',
    this.company = 'Studio Craft',
    this.hideCompany = false,
    this.college = 'NIT Calicut',
    this.degree = 'B.Arch',
    this.childrenStatus = 'Open',
    this.drinking = 'Socially',
    this.smoking = 'Never',
    this.exercise = 'Active',
    this.religion = 'Spiritual',
    this.politics = 'Moderate',
    this.zodiacSign = 'Virgo ♍',
  });

  LifestyleAttributes copyWith({
    int? heightCm,
    String? jobTitle,
    String? company,
    bool? hideCompany,
    String? college,
    String? degree,
    String? childrenStatus,
    String? drinking,
    String? smoking,
    String? exercise,
    String? religion,
    String? politics,
    String? zodiacSign,
  }) {
    return LifestyleAttributes(
      heightCm: heightCm ?? this.heightCm,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      hideCompany: hideCompany ?? this.hideCompany,
      college: college ?? this.college,
      degree: degree ?? this.degree,
      childrenStatus: childrenStatus ?? this.childrenStatus,
      drinking: drinking ?? this.drinking,
      smoking: smoking ?? this.smoking,
      exercise: exercise ?? this.exercise,
      religion: religion ?? this.religion,
      politics: politics ?? this.politics,
      zodiacSign: zodiacSign ?? this.zodiacSign,
    );
  }
}

/// Discovery & Matching Filters
class DiscoverySettings {
  final List<String> interestedIn;     // "Men", "Women", "Everyone", "Non-binary"
  final int maxDistanceKm;            // 5–100 km
  final int minAgePreference;         // e.g. 21
  final int maxAgePreference;         // e.g. 33
  final String relationshipIntent;    // "Long-term partner", "Casual dating", "Marriage", "Short-term fun", "New friends", "Figuring it out"
  final bool isIncognito;             // Ghost mode
  final bool hideAge;                 // Premium toggle
  final bool hideDistance;            // Premium toggle
  final bool isTravelMode;            // Global / Travel Mode
  final String? travelLocation;

  const DiscoverySettings({
    this.interestedIn = const ['Men', 'Women'],
    this.maxDistanceKm = 30,
    this.minAgePreference = 22,
    this.maxAgePreference = 32,
    this.relationshipIntent = 'Long-term partner',
    this.isIncognito = false,
    this.hideAge = false,
    this.hideDistance = false,
    this.isTravelMode = false,
    this.travelLocation,
  });

  DiscoverySettings copyWith({
    List<String>? interestedIn,
    int? maxDistanceKm,
    int? minAgePreference,
    int? maxAgePreference,
    String? relationshipIntent,
    bool? isIncognito,
    bool? hideAge,
    bool? hideDistance,
    bool? isTravelMode,
    String? travelLocation,
  }) {
    return DiscoverySettings(
      interestedIn: interestedIn ?? this.interestedIn,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minAgePreference: minAgePreference ?? this.minAgePreference,
      maxAgePreference: maxAgePreference ?? this.maxAgePreference,
      relationshipIntent: relationshipIntent ?? this.relationshipIntent,
      isIncognito: isIncognito ?? this.isIncognito,
      hideAge: hideAge ?? this.hideAge,
      hideDistance: hideDistance ?? this.hideDistance,
      isTravelMode: isTravelMode ?? this.isTravelMode,
      travelLocation: travelLocation ?? this.travelLocation,
    );
  }
}

/// Helper: Calculates dynamic age from YYYY-MM-DD
int calculateAgeFromDob(String dob) {
  try {
    final parts = dob.split('-');
    if (parts.length != 3) return 26;
    final birthDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final today = DateTime.now();
    var age = today.year - birthDate.year;
    if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  } catch (_) {
    return 26;
  }
}

/// Helper: Computes Western Zodiac Sign from YYYY-MM-DD
String calculateZodiacSign(String dob) {
  try {
    final parts = dob.split('-');
    if (parts.length != 3) return 'Virgo ♍';
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);

    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) return 'Aries ♈';
    if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) return 'Taurus ♉';
    if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) return 'Gemini ♊';
    if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) return 'Cancer ♋';
    if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return 'Leo ♌';
    if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) return 'Virgo ♍';
    if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) return 'Libra ♎';
    if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) return 'Scorpio ♏';
    if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) return 'Sagittarius ♐';
    if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) return 'Capricorn ♑';
    if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) return 'Aquarius ♒';
    return 'Pisces ♓';
  } catch (_) {
    return 'Virgo ♍';
  }
}

/// Standard Comprehensive Dating Profile Model
class UserProfile {
  // Core Identity & System (Private)
  final String id;
  final String accountId;
  final String phoneNumber;
  final String email;
  final String oauthProvider;
  final String dateOfBirth; // YYYY-MM-DD (stored private, never displayed raw)
  final String verificationStatus; // 'unverified', 'pending', 'verified'
  final bool hasPhoneVerified;
  final bool hasIdCheckBadge;
  final bool isShadowbanned;
  final int reportCount;
  final DateTime? createdAt;
  final DateTime? lastActive;

  // Basic Discovery & Matching (Public)
  final String name; // Display Name (First name only or preferred moniker)
  final int _age;
  final Gender gender;
  final String genderIdentity; // Man, Woman, Non-binary, etc.
  final String occupation;
  final String bio;
  final String neighborhood;
  final String city;
  final double latitude;
  final double longitude;

  // Rich Media Gallery & Voice Prompts
  final String avatarUrl;
  final List<ProfileMedia> mediaGallery;
  final VoicePrompt? voicePrompt;

  // Personality & Lifestyle
  final LifestyleAttributes lifestyle;

  // Engagement & Conversation Starters
  final List<ProfilePrompt> writtenPrompts;
  final List<String> interests;
  final List<String> languagesSpoken;
  final String? spotifyAnthem;
  final String? instagramHandle;

  // Discovery & Privacy
  final DiscoverySettings discoverySettings;
  final List<String> preferredFormats;
  final bool isVerified;
  final int trustScore;

  const UserProfile({
    required this.id,
    this.accountId = 'acc_uuid_8192a0b1',
    this.phoneNumber = '+91 98470 12345',
    this.email = 'maya.sen@design.co',
    this.oauthProvider = 'Apple',
    this.dateOfBirth = '1998-08-28',
    this.verificationStatus = 'verified',
    this.hasPhoneVerified = true,
    this.hasIdCheckBadge = true,
    this.isShadowbanned = false,
    this.reportCount = 0,
    this.createdAt,
    this.lastActive,
    required this.name,
    int age = 26,
    required this.gender,
    this.genderIdentity = 'Woman',
    required this.occupation,
    required this.bio,
    required this.neighborhood,
    this.city = 'Kozhikode',
    this.latitude = 11.2588,
    this.longitude = 75.7804,
    required this.avatarUrl,
    this.mediaGallery = const [],
    this.voicePrompt,
    this.lifestyle = const LifestyleAttributes(),
    this.writtenPrompts = const [],
    required this.interests,
    this.languagesSpoken = const ['English', 'Malayalam', 'Hindi'],
    this.spotifyAnthem = 'Coldplay • Yellow',
    this.instagramHandle = '@mayasen.design',
    this.discoverySettings = const DiscoverySettings(),
    required this.preferredFormats,
    this.isVerified = true,
    this.trustScore = 96,
  }) : _age = age;

  /// Dynamic age computed from dateOfBirth if valid, otherwise fallback
  int get age => dateOfBirth.isNotEmpty ? calculateAgeFromDob(dateOfBirth) : _age;

  /// Zodiac computed dynamically from dateOfBirth
  String get zodiac => calculateZodiacSign(dateOfBirth);

  UserProfile copyWith({
    String? id,
    String? accountId,
    String? phoneNumber,
    String? email,
    String? oauthProvider,
    String? dateOfBirth,
    String? verificationStatus,
    bool? hasPhoneVerified,
    bool? hasIdCheckBadge,
    bool? isShadowbanned,
    int? reportCount,
    DateTime? createdAt,
    DateTime? lastActive,
    String? name,
    int? age,
    Gender? gender,
    String? genderIdentity,
    String? occupation,
    String? bio,
    String? neighborhood,
    String? city,
    double? latitude,
    double? longitude,
    String? avatarUrl,
    List<ProfileMedia>? mediaGallery,
    VoicePrompt? voicePrompt,
    LifestyleAttributes? lifestyle,
    List<ProfilePrompt>? writtenPrompts,
    List<String>? interests,
    List<String>? languagesSpoken,
    String? spotifyAnthem,
    String? instagramHandle,
    DiscoverySettings? discoverySettings,
    List<String>? preferredFormats,
    bool? isVerified,
    int? trustScore,
  }) {
    return UserProfile(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      oauthProvider: oauthProvider ?? this.oauthProvider,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      hasPhoneVerified: hasPhoneVerified ?? this.hasPhoneVerified,
      hasIdCheckBadge: hasIdCheckBadge ?? this.hasIdCheckBadge,
      isShadowbanned: isShadowbanned ?? this.isShadowbanned,
      reportCount: reportCount ?? this.reportCount,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      genderIdentity: genderIdentity ?? this.genderIdentity,
      occupation: occupation ?? this.occupation,
      bio: bio ?? this.bio,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      mediaGallery: mediaGallery ?? this.mediaGallery,
      voicePrompt: voicePrompt ?? this.voicePrompt,
      lifestyle: lifestyle ?? this.lifestyle,
      writtenPrompts: writtenPrompts ?? this.writtenPrompts,
      interests: interests ?? this.interests,
      languagesSpoken: languagesSpoken ?? this.languagesSpoken,
      spotifyAnthem: spotifyAnthem ?? this.spotifyAnthem,
      instagramHandle: instagramHandle ?? this.instagramHandle,
      discoverySettings: discoverySettings ?? this.discoverySettings,
      preferredFormats: preferredFormats ?? this.preferredFormats,
      isVerified: isVerified ?? this.isVerified,
      trustScore: trustScore ?? this.trustScore,
    );
  }
}
