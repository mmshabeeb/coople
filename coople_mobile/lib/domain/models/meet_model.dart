import 'user_profile.dart';

enum MeetFormat {
  oneOnOne,
  twoMaleTwoFemale,
  equalGroup,
}

extension MeetFormatExtension on MeetFormat {
  String get label {
    switch (this) {
      case MeetFormat.oneOnOne:
        return '1 on 1 Meet';
      case MeetFormat.twoMaleTwoFemale:
        return '2 Male + 2 Female';
      case MeetFormat.equalGroup:
        return 'Equal M/F Group';
    }
  }

  String get shortBadge {
    switch (this) {
      case MeetFormat.oneOnOne:
        return '1 on 1';
      case MeetFormat.twoMaleTwoFemale:
        return '2M + 2F';
      case MeetFormat.equalGroup:
        return 'Equal Group';
    }
  }

  String get description {
    switch (this) {
      case MeetFormat.oneOnOne:
        return 'Private one-on-one encounter';
      case MeetFormat.twoMaleTwoFemale:
        return 'Double-date quad format (2M + 2F)';
      case MeetFormat.equalGroup:
        return 'Balanced social group with 50/50 gender ratio';
    }
  }
}

class MeetAttendee {
  final String userId;
  final String name;
  final Gender gender;
  final String avatarUrl;
  final bool isHost;
  final int age;

  const MeetAttendee({
    required this.userId,
    required this.name,
    required this.gender,
    required this.avatarUrl,
    this.isHost = false,
    this.age = 25,
  });
}

class Meet {
  final String id;
  final String title;
  final String purpose;
  final String category; // 'Coffee', 'Walk', 'Drive', 'Movie', 'Dining'
  final String spotName;
  final String spotAddress;
  final double distanceKm;
  final String scheduledTime;
  final MeetFormat format;
  final int maleCapacity;
  final int femaleCapacity;
  final List<MeetAttendee> attendees;
  final List<String> requiredInterests;
  final String perkBadge;
  final MeetAttendee host;
  final double matchScore; // Dynamic match score for current user

  const Meet({
    required this.id,
    required this.title,
    required this.purpose,
    required this.category,
    required this.spotName,
    required this.spotAddress,
    required this.distanceKm,
    required this.scheduledTime,
    required this.format,
    required this.maleCapacity,
    required this.femaleCapacity,
    required this.attendees,
    required this.requiredInterests,
    required this.perkBadge,
    required this.host,
    this.matchScore = 0.0,
  });

  int get totalCapacity => maleCapacity + femaleCapacity;

  int get maleAttendeesCount =>
      attendees.where((a) => a.gender == Gender.male).length;

  int get femaleAttendeesCount =>
      attendees.where((a) => a.gender == Gender.female).length;

  bool isSlotAvailableFor(Gender gender) {
    if (gender == Gender.male) {
      return maleAttendeesCount < maleCapacity;
    } else if (gender == Gender.female) {
      return femaleAttendeesCount < femaleCapacity;
    }
    return attendees.length < totalCapacity;
  }

  bool get isFull => attendees.length >= totalCapacity;

  String get location => spotName;
  String get formatLabel => format.label;

  Meet copyWith({
    String? id,
    String? title,
    String? purpose,
    String? category,
    String? spotName,
    String? spotAddress,
    double? distanceKm,
    String? scheduledTime,
    MeetFormat? format,
    int? maleCapacity,
    int? femaleCapacity,
    List<MeetAttendee>? attendees,
    List<String>? requiredInterests,
    String? perkBadge,
    MeetAttendee? host,
    double? matchScore,
  }) {
    return Meet(
      id: id ?? this.id,
      title: title ?? this.title,
      purpose: purpose ?? this.purpose,
      category: category ?? this.category,
      spotName: spotName ?? this.spotName,
      spotAddress: spotAddress ?? this.spotAddress,
      distanceKm: distanceKm ?? this.distanceKm,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      format: format ?? this.format,
      maleCapacity: maleCapacity ?? this.maleCapacity,
      femaleCapacity: femaleCapacity ?? this.femaleCapacity,
      attendees: attendees ?? this.attendees,
      requiredInterests: requiredInterests ?? this.requiredInterests,
      perkBadge: perkBadge ?? this.perkBadge,
      host: host ?? this.host,
      matchScore: matchScore ?? this.matchScore,
    );
  }
}
