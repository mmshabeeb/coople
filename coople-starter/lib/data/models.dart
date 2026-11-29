// Plain data classes for rows returned by the database functions.

class Vibe {
  Vibe(this.id, this.name, this.minSize, this.maxSize);
  final int id;
  final String name;
  final int minSize, maxSize;
  factory Vibe.fromMap(Map<String, dynamic> m) =>
      Vibe(m['id'] as int, m['name'] as String, m['min_size'] as int, m['max_size'] as int);
}

class Venue {
  Venue(this.id, this.name, this.type, this.area);
  final int id;
  final String name, type, area;
  factory Venue.fromMap(Map<String, dynamic> m) =>
      Venue(m['id'] as int, m['name'] as String, m['type'] as String, m['area'] as String);
}

class ProfileDraft {
  String firstName = '';
  DateTime dob = DateTime(2000, 1, 1);
  String gender = 'woman';
  String? homeArea;
  List<String> languages = ['Malayalam', 'English'];
  String intent = 'not_sure';
  List<String> freeTimes = [];
  Set<int> vibeIds = {};
  Set<int> spotIds = {};
}

class FeedMeetup {
  FeedMeetup.fromMap(Map<String, dynamic> m)
      : id = m['meetup_id'] as String,
        vibe = m['vibe'] as String,
        venueName = m['venue_name'] as String,
        venueArea = m['venue_area'] as String,
        startsAt = DateTime.parse(m['starts_at'] as String).toLocal(),
        size = m['size_per_gender'] as int,
        men = m['men_confirmed'] as int,
        women = m['women_confirmed'] as int,
        hostName = m['host_name'] as String,
        hostAge = m['host_age'] as int,
        hostScore = (m['host_score'] as num?)?.toDouble(),
        distanceM = m['distance_m'] as int,
        seatOpenForMe = m['seat_open_for_me'] as bool? ?? false,
        mySeat = m['my_seat'] as String?;

  final String id, vibe, venueName, venueArea, hostName;
  final DateTime startsAt;
  final int size, men, women, hostAge, distanceM;
  final double? hostScore;
  final bool seatOpenForMe;
  final String? mySeat;

  String get sizeLabel => '$size+$size';
  int get menOpen => size - men;
  int get womenOpen => size - women;
}

class MapVenue {
  MapVenue.fromMap(Map<String, dynamic> m)
      : id = m['venue_id'] as int,
        name = m['name'] as String,
        type = m['type'] as String,
        lng = (m['lng'] as num).toDouble(),
        lat = (m['lat'] as num).toDouble(),
        openMeetups = m['open_meetups'] as int,
        vibeIds = ((m['vibe_ids'] as List?) ?? []).cast<int>(),
        isMySpot = m['is_my_spot'] as bool;
  final int id, openMeetups;
  final String name, type;
  final double lat, lng;
  final List<int> vibeIds;
  final bool isMySpot;
}

class PresetMessage {
  PresetMessage.fromMap(Map<String, dynamic> m)
      : code = m['code'] as String,
        text = m['text'] as String,
        hostOnly = m['sender_role'] == 'host',
        replyCodes = ((m['reply_codes'] as List?) ?? []).cast<String>(),
        replyOnly = m['is_reply_only'] as bool,
        needsZone = m['needs_zone'] as bool;
  final String code, text;
  final bool hostOnly, replyOnly, needsZone;
  final List<String> replyCodes;
}

class MeetupUpdate {
  MeetupUpdate.fromMap(Map<String, dynamic> m)
      : id = m['id'] as String,
        senderName = m['sender_name'] as String,
        isHost = m['is_host'] as bool,
        text = m['text'] as String,
        replyTo = m['reply_to'] as String?,
        replyCodes = ((m['reply_codes'] as List?) ?? []).cast<String>(),
        at = DateTime.parse(m['created_at'] as String).toLocal();
  final String id, senderName, text;
  final bool isHost;
  final String? replyTo;
  final List<String> replyCodes;
  final DateTime at;
}

class ArrivedMember {
  ArrivedMember.fromMap(Map<String, dynamic> m)
      : userId = m['user_id'] as String,
        name = m['name'] as String,
        age = m['age'] as int,
        gender = m['gender'] as String,
        photoPath = m['photo_path'] as String?,
        met = m['met'] as bool,
        bleToken = m['ble_token'] as String?;
  final String userId, name, gender;
  final int age;
  final String? photoPath, bleToken;
  final bool met;
}

class TalkTimer {
  TalkTimer.fromMap(Map<String, dynamic> m)
      : startedAt = m['talk_started_at'] == null ? null : DateTime.parse(m['talk_started_at'] as String),
        secondsLeft = m['seconds_left'] as int? ?? 0;
  final DateTime? startedAt;
  final int secondsLeft;
}

class MeetResult {
  MeetResult.fromMap(Map<String, dynamic> m)
      : status = m['status'] as String,
        matchId = m['match_id'] as String?,
        otherFirstName = m['other_first_name'] as String?,
        couponCode = m['coupon_code'] as String?,
        couponOffer = m['coupon_offer'] as String?;
  final String status; // pending | match | no_match
  final String? matchId, otherFirstName, couponCode, couponOffer;
}
