// Plain data classes for rows returned by the database functions.

class Vibe {
  Vibe(
    this.id,
    this.name,
    this.minSize,
    this.maxSize, {
    this.icon = 'coffee',
    this.venueTypes = const [],
    this.windowStart = '07:00',
    this.windowEnd = '22:00',
  });

  final int id;
  final String name;
  final String icon;
  final int minSize;
  final int maxSize;
  final List<String> venueTypes;
  final String windowStart;
  final String windowEnd;

  factory Vibe.fromMap(Map<String, dynamic> m) => Vibe(
        m['id'] as int,
        m['name'] as String,
        m['min_size'] as int? ?? 1,
        m['max_size'] as int? ?? 5,
        icon: (m['icon'] as String?) ?? 'coffee',
        venueTypes: ((m['venue_types'] as List?) ?? []).cast<String>(),
        windowStart: (m['window_start'] as String?) ?? '07:00',
        windowEnd: (m['window_end'] as String?) ?? '22:00',
      );
}

class Venue {
  Venue(
    this.id,
    this.name,
    this.type,
    this.area, {
    this.partner = false,
  });

  final int id;
  final String name;
  final String type;
  final String area;
  final bool partner;

  factory Venue.fromMap(Map<String, dynamic> m) => Venue(
        m['id'] as int,
        m['name'] as String,
        m['type'] as String,
        m['area'] as String,
        partner: m['partner'] as bool? ?? false,
      );
}

class VenueSpot {
  VenueSpot(this.id, this.venueId, this.name);

  final int id;
  final int venueId;
  final String name;

  factory VenueSpot.fromMap(Map<String, dynamic> m) => VenueSpot(
        m['id'] as int,
        m['venue_id'] as int,
        m['name'] as String,
      );
}

class Interest {
  Interest(this.id, this.category, this.name);

  final int id;
  final String category;
  final String name;

  factory Interest.fromMap(Map<String, dynamic> m) => Interest(
        m['id'] as int,
        m['category'] as String,
        m['name'] as String,
      );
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
  Set<int> interestIds = {};
  Map<int, bool> spotAlerts = {};
}

class VibeWeekCount {
  VibeWeekCount.fromMap(Map<String, dynamic> m)
      : vibeId = m['vibe_id'] as int,
        name = m['name'] as String,
        icon = (m['icon'] as String?) ?? 'coffee',
        meetups = m['meetups'] as int? ?? 0,
        seatsForMe = m['seats_for_me'] as int? ?? 0,
        label = (m['label'] as String?) ?? 'New';

  final int vibeId;
  final String name;
  final String icon;
  final int meetups;
  final int seatsForMe;
  final String label;
}

class HomeSummary {
  HomeSummary.fromMap(Map<String, dynamic> m)
      : firstName = m['first_name'] as String? ?? 'Friend',
        homeArea = m['home_area'] as String? ?? 'Calicut',
        meetupsAttended = m['meetups_attended'] as int? ?? 0,
        noShows = m['no_shows'] as int? ?? 0,
        nextMeetupId = m['next_meetup_id'] as String?,
        nextVibe = m['next_vibe'] as String?,
        nextVibeIcon = m['next_vibe_icon'] as String?,
        nextVenueName = m['next_venue_name'] as String?,
        nextSpotName = m['next_spot_name'] as String?,
        nextStartsAt = m['next_starts_at'] == null
            ? null
            : DateTime.parse(m['next_starts_at'] as String).toLocal(),
        nextSizePerGender = m['next_size_per_gender'] as int?,
        nextPartnerName = m['next_partner_name'] as String?,
        nextPartnerAge = m['next_partner_age'] as int?,
        nextUpdatesCount = m['next_updates_count'] as int? ?? 0;

  final String firstName;
  final String homeArea;
  final int meetupsAttended;
  final int noShows;
  final String? nextMeetupId;
  final String? nextVibe;
  final String? nextVibeIcon;
  final String? nextVenueName;
  final String? nextSpotName;
  final DateTime? nextStartsAt;
  final int? nextSizePerGender;
  final String? nextPartnerName;
  final int? nextPartnerAge;
  final int nextUpdatesCount;

  bool get isReliable => meetupsAttended >= 1 && noShows == 0;
}

class SpotSummary {
  SpotSummary.fromMap(Map<String, dynamic> m)
      : venueId = m['venue_id'] as int,
        name = m['name'] as String,
        type = m['type'] as String,
        area = m['area'] as String,
        notify = m['notify'] as bool? ?? true,
        meetupsThisWeek = m['meetups_this_week'] as int? ?? 0,
        label = (m['label'] as String?) ?? 'New';

  final int venueId;
  final String name;
  final String type;
  final String area;
  final bool notify;
  final int meetupsThisWeek;
  final String label;
}

class SpotMeetup {
  SpotMeetup.fromMap(Map<String, dynamic> m)
      : meetupId = m['meetup_id'] as String,
        vibe = m['vibe'] as String,
        vibeIcon = (m['vibe_icon'] as String?) ?? 'coffee',
        spotName = m['spot_name'] as String?,
        startsAt = DateTime.parse(m['starts_at'] as String).toLocal(),
        sizePerGender = m['size_per_gender'] as int,
        menConfirmed = m['men_confirmed'] as int,
        womenConfirmed = m['women_confirmed'] as int,
        seatOpenForMe = m['seat_open_for_me'] as bool? ?? false;

  final String meetupId;
  final String vibe;
  final String vibeIcon;
  final String? spotName;
  final DateTime startsAt;
  final int sizePerGender;
  final int menConfirmed;
  final int womenConfirmed;
  final bool seatOpenForMe;

  String get sizeLabel => '$sizePerGender+$sizePerGender';
  int get menOpen => sizePerGender - menConfirmed;
  int get womenOpen => sizePerGender - womenConfirmed;
}

class FeedMeetup {
  FeedMeetup.fromMap(Map<String, dynamic> m)
      : id = m['meetup_id'] as String,
        vibe = m['vibe'] as String,
        vibeId = m['vibe_id'] as int? ?? 1,
        vibeIcon = (m['vibe_icon'] as String?) ?? 'coffee',
        venueId = m['venue_id'] as int? ?? 1,
        venueName = m['venue_name'] as String,
        venueArea = m['venue_area'] as String,
        spotName = m['spot_name'] as String?,
        startsAt = DateTime.parse(m['starts_at'] as String).toLocal(),
        size = m['size_per_gender'] as int,
        men = m['men_confirmed'] as int,
        women = m['women_confirmed'] as int,
        hostName = m['host_name'] as String,
        hostAge = m['host_age'] as int,
        hostScore = (m['host_score'] as num?)?.toDouble(),
        distanceM = m['distance_m'] as int,
        seatOpenForMe = m['seat_open_for_me'] as bool? ?? false,
        mySeat = m['my_seat'] as String?,
        partnerVenue = m['partner_venue'] as bool? ?? false;

  final String id;
  final String vibe;
  final int vibeId;
  final String vibeIcon;
  final int venueId;
  final String venueName;
  final String venueArea;
  final String? spotName;
  final String hostName;
  final DateTime startsAt;
  final int size;
  final int men;
  final int women;
  final int hostAge;
  final int distanceM;
  final double? hostScore;
  final bool seatOpenForMe;
  final String? mySeat;
  final bool partnerVenue;

  String get sizeLabel => '$size+$size';
  int get menOpen => size - men;
  int get womenOpen => size - women;
}

class MapVenue {
  MapVenue.fromMap(Map<String, dynamic> m)
      : id = m['venue_id'] as int,
        name = m['name'] as String,
        type = m['type'] as String,
        area = (m['area'] as String?) ?? '',
        partner = m['partner'] as bool? ?? false,
        lng = (m['lng'] as num).toDouble(),
        lat = (m['lat'] as num).toDouble(),
        openMeetups = m['open_meetups'] as int,
        vibeIds = ((m['vibe_ids'] as List?) ?? []).cast<int>(),
        isMySpot = m['is_my_spot'] as bool;

  final int id;
  final int openMeetups;
  final String name;
  final String type;
  final String area;
  final bool partner;
  final double lat;
  final double lng;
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

  final String code;
  final String text;
  final bool hostOnly;
  final bool replyOnly;
  final bool needsZone;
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

  final String id;
  final String senderName;
  final String text;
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

  final String userId;
  final String name;
  final String gender;
  final int age;
  final String? photoPath;
  final String? bleToken;
  final bool met;
}

class TalkTimer {
  TalkTimer.fromMap(Map<String, dynamic> m)
      : startedAt = m['talk_started_at'] == null
            ? null
            : DateTime.parse(m['talk_started_at'] as String),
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
  final String? matchId;
  final String? otherFirstName;
  final String? couponCode;
  final String? couponOffer;
}

class MeetupDetail {
  MeetupDetail.fromMap(Map<String, dynamic> m)
      : meetupId = m['meetup_id'] as String,
        vibeId = m['vibe_id'] as int,
        vibe = m['vibe'] as String,
        vibeIcon = (m['vibe_icon'] as String?) ?? 'coffee',
        venueId = m['venue_id'] as int,
        venueName = m['venue_name'] as String,
        venueArea = m['venue_area'] as String,
        spotId = m['spot_id'] as int?,
        spotName = m['spot_name'] as String?,
        startsAt = DateTime.parse(m['starts_at'] as String).toLocal(),
        cutoffAt = DateTime.parse(m['cutoff_at'] as String).toLocal(),
        sizePerGender = m['size_per_gender'] as int,
        note = m['note'] as String?,
        approveEach = m['approve_each'] as bool? ?? true,
        minAge = m['min_age'] as int? ?? 18,
        maxAge = m['max_age'] as int? ?? 60,
        talkMinutes = m['talk_minutes'] as int? ?? 5,
        status = m['status'] as String,
        isHost = m['is_host'] as bool? ?? false,
        hostName = m['host_name'] as String,
        hostAge = m['host_age'] as int,
        hostVerified = m['host_verified'] as bool? ?? false,
        hostScore = (m['host_score'] as num?)?.toDouble(),
        hostNoShows = m['host_no_shows'] as int? ?? 0,
        mySeatId = m['my_seat_id'] as String?,
        mySeatState = m['my_seat_state'] as String?,
        myOfferExpiresAt = m['my_offer_expires_at'] == null
            ? null
            : DateTime.parse(m['my_offer_expires_at'] as String).toLocal(),
        menConfirmed = m['men_confirmed'] as int? ?? 0,
        womenConfirmed = m['women_confirmed'] as int? ?? 0,
        menWaitlisted = m['men_waitlisted'] as int? ?? 0,
        womenWaitlisted = m['women_waitlisted'] as int? ?? 0,
        myGender = (m['my_gender'] as String?) ?? 'man',
        depositInr = m['deposit_inr'] as int? ?? 99;

  final String meetupId;
  final int vibeId;
  final String vibe;
  final String vibeIcon;
  final int venueId;
  final String venueName;
  final String venueArea;
  final int? spotId;
  final String? spotName;
  final DateTime startsAt;
  final DateTime cutoffAt;
  final int sizePerGender;
  final String? note;
  final bool approveEach;
  final int minAge;
  final int maxAge;
  final int talkMinutes;
  final String status;
  final bool isHost;
  final String hostName;
  final int hostAge;
  final bool hostVerified;
  final double? hostScore;
  final int hostNoShows;
  final String? mySeatId;
  final String? mySeatState;
  final DateTime? myOfferExpiresAt;
  final int menConfirmed;
  final int womenConfirmed;
  final int menWaitlisted;
  final int womenWaitlisted;
  final String myGender;
  final int depositInr;

  String get sizeLabel => '$sizePerGender+$sizePerGender';
  int get menOpen => sizePerGender - menConfirmed;
  int get womenOpen => sizePerGender - womenConfirmed;
  bool get isOneOnOne => sizePerGender == 1;
}

class SeatMember {
  SeatMember.fromMap(Map<String, dynamic> m)
      : seatId = m['seat_id'] as String,
        userId = m['user_id'] as String,
        name = m['name'] as String,
        age = m['age'] as int,
        gender = m['gender'] as String,
        state = m['state'] as String,
        isHost = m['is_host'] as bool? ?? false,
        verified = m['verified'] as bool? ?? false,
        hostScore = (m['host_score'] as num?)?.toDouble(),
        meetupsAttended = m['meetups_attended'] as int? ?? 0,
        noShows = m['no_shows'] as int? ?? 0,
        sharedVibes = ((m['shared_vibes'] as List?) ?? []).cast<String>();

  final String seatId;
  final String userId;
  final String name;
  final int age;
  final String gender;
  final String state;
  final bool isHost;
  final bool verified;
  final double? hostScore;
  final int meetupsAttended;
  final int noShows;
  final List<String> sharedVibes;
}

class FindCoopleCandidate {
  FindCoopleCandidate.fromMap(Map<String, dynamic> m)
      : userId = m['user_id'] as String,
        name = m['name'] as String,
        age = m['age'] as int,
        verified = m['verified'] as bool? ?? true,
        hostScore = (m['host_score'] as num?)?.toDouble(),
        meetupsAttended = m['meetups_attended'] as int? ?? 0,
        noShows = m['no_shows'] as int? ?? 0,
        sharedVibes = ((m['shared_vibes'] as List?) ?? []).cast<String>(),
        likesThisSpot = m['likes_this_spot'] as bool? ?? false,
        freeThen = m['free_then'] as bool? ?? false,
        sharedInterests = m['shared_interests'] as int? ?? 0,
        alreadyInvited = m['already_invited'] as String?;

  final String userId;
  final String name;
  final int age;
  final bool verified;
  final double? hostScore;
  final int meetupsAttended;
  final int noShows;
  final List<String> sharedVibes;
  final bool likesThisSpot;
  final bool freeThen;
  final int sharedInterests;
  final String? alreadyInvited;

  int get fitScore {
    final score = (likesThisSpot ? 30 : 0) +
        (sharedVibes.isNotEmpty ? 25 : 0) +
        (freeThen ? 25 : 0) +
        (sharedInterests.clamp(0, 4) * 5);
    return score.clamp(50, 99);
  }
}

class InviteQuotaStatus {
  InviteQuotaStatus.fromMap(Map<String, dynamic> m)
      : openForMeetup = m['open_for_meetup'] as int? ?? 0,
        maxForMeetup = m['max_for_meetup'] as int? ?? 3,
        sentToday = m['sent_today'] as int? ?? 0,
        maxPerDay = m['max_per_day'] as int? ?? 10,
        blockReason = m['block_reason'] as String?;

  final int openForMeetup;
  final int maxForMeetup;
  final int sentToday;
  final int maxPerDay;
  final String? blockReason;

  int get leftToday => (maxPerDay - sentToday).clamp(0, maxPerDay);
}

class CheckedInMember {
  CheckedInMember.fromMap(Map<String, dynamic> m)
      : userId = m['user_id'] as String,
        name = m['name'] as String,
        age = m['age'] as int,
        gender = m['gender'] as String,
        isHost = m['is_host'] as bool? ?? false,
        checkedIn = m['checked_in'] as bool? ?? false,
        method = m['method'] as String?,
        myDecision = m['my_decision'] as String?;

  final String userId;
  final String name;
  final int age;
  final String gender;
  final bool isHost;
  final bool checkedIn;
  final String? method;
  final String? myDecision;
}

class RequestBoxItem {
  RequestBoxItem.fromMap(Map<String, dynamic> m)
      : kind = m['kind'] as String,
        itemId = m['item_id'] as String,
        meetupId = m['meetup_id'] as String,
        vibe = m['vibe'] as String,
        venueName = m['venue_name'] as String,
        spotName = m['spot_name'] as String?,
        startsAt = DateTime.parse(m['starts_at'] as String).toLocal(),
        sizePerGender = m['size_per_gender'] as int,
        personName = m['person_name'] as String,
        personAge = m['person_age'] as int? ?? 0,
        sharedVibes = ((m['shared_vibes'] as List?) ?? []).cast<String>(),
        status = m['status'] as String,
        expiresAt = m['expires_at'] == null
            ? null
            : DateTime.parse(m['expires_at'] as String).toLocal(),
        createdAt = DateTime.parse(m['created_at'] as String).toLocal();

  final String kind; // invite_received | request_received | pay_deposit | invite_sent
  final String itemId;
  final String meetupId;
  final String vibe;
  final String venueName;
  final String? spotName;
  final DateTime startsAt;
  final int sizePerGender;
  final String personName;
  final int personAge;
  final List<String> sharedVibes;
  final String status;
  final DateTime? expiresAt;
  final DateTime createdAt;

  String get sizeLabel => '$sizePerGender+$sizePerGender';
}
