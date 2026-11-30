import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/models.dart';
import '../../../data/repo.dart';

class CreateCatalogData {
  const CreateCatalogData({
    required this.vibes,
    this.interests = const [],
    required this.venues,
    required this.spotsByVenue,
    required this.myGender,
    required this.groupSizeCap,
    required this.depositInr,
  });

  final List<Vibe> vibes;
  final List<Interest> interests;
  final List<Venue> venues;
  final Map<int, List<VenueSpot>> spotsByVenue;
  final String myGender;
  final int groupSizeCap;
  final int depositInr;
}

abstract class MeetupRepository {
  Future<CreateCatalogData> loadCreateCatalog();
  Future<String> createMeetup({
    required int vibeId,
    required int venueId,
    int? spotId,
    required DateTime startsAt,
    required int size,
    String? note,
    bool approveEach = true,
    int minAge = 18,
    int maxAge = 60,
  });

  Future<MeetupDetail?> loadMeetupDetail(String meetupId);
  Future<List<SeatMember>> loadMeetupSeats(String meetupId);
  Future<List<PresetMessage>> loadPresets();
  Future<List<MeetupUpdate>> loadUpdates(String meetupId);
  Future<void> sendUpdate(String meetupId, String code, {String? replyTo});

  Future<String> requestSeat(String meetupId);
  Future<String> cancelMySeat(String meetupId);
  Future<String> hostDecideSeat(String seatId, bool approve);
  Future<void> shrinkMeetup(String meetupId, int newSize);
  Future<void> cancelMeetup(String meetupId);

  Future<List<FindCoopleCandidate>> findCoople(String meetupId);
  Future<InviteQuotaStatus> inviteQuotaStatus(String meetupId);
  Future<String> sendInvite(String meetupId, String userId);
  Future<void> cancelInvite(String inviteId);
  Future<String> respondInvite(String inviteId, bool accept);
  Future<List<RequestBoxItem>> loadRequestBox();

  Future<bool> getOpenToInvites();
  Future<void> setOpenToInvites(bool open);

  void Function() subscribeMeetup(String meetupId, void Function() onChange);
  void Function() subscribeUpdates(String meetupId, void Function() onChange);
  void Function() subscribeRequestBox(void Function() onChange);
}

class RepoMeetupRepository implements MeetupRepository {
  RepoMeetupRepository(this._repo);

  final CoopleRepo _repo;

  @override
  Future<CreateCatalogData> loadCreateCatalog() async {
    final results = await Future.wait([
      _repo.vibes(),
      _repo.interests(),
      _repo.venues(),
      _repo.myProfile(),
      _repo.appSettings(),
    ]);
    final vibes = results[0] as List<Vibe>;
    final interests = results[1] as List<Interest>;
    final venues = results[2] as List<Venue>;
    final profile = results[3] as Map<String, dynamic>?;
    final settings = results[4] as Map<String, int>;

    final spotsByVenue = <int, List<VenueSpot>>{};
    final spotLists = await Future.wait([
      for (final v in venues) _repo.venueSpots(v.id),
    ]);
    for (var i = 0; i < venues.length; i++) {
      spotsByVenue[venues[i].id] = spotLists[i];
    }

    return CreateCatalogData(
      vibes: vibes,
      interests: interests,
      venues: venues,
      spotsByVenue: spotsByVenue,
      myGender: (profile?['gender'] as String?) ?? 'man',
      groupSizeCap: settings['group_size_cap'] ?? 5,
      depositInr: settings['deposit_inr'] ?? 99,
    );
  }

  @override
  Future<String> createMeetup({
    required int vibeId,
    required int venueId,
    int? spotId,
    required DateTime startsAt,
    required int size,
    String? note,
    bool approveEach = true,
    int minAge = 18,
    int maxAge = 60,
  }) =>
      _repo.createMeetup(
        vibeId: vibeId,
        venueId: venueId,
        spotId: spotId,
        startsAt: startsAt,
        size: size,
        note: note,
        approveEach: approveEach,
        minAge: minAge,
        maxAge: maxAge,
      );

  @override
  Future<MeetupDetail?> loadMeetupDetail(String meetupId) =>
      _repo.meetupDetail(meetupId);

  @override
  Future<List<SeatMember>> loadMeetupSeats(String meetupId) =>
      _repo.meetupSeats(meetupId);

  @override
  Future<List<PresetMessage>> loadPresets() => _repo.presets();

  @override
  Future<List<MeetupUpdate>> loadUpdates(String meetupId) =>
      _repo.updates(meetupId);

  @override
  Future<void> sendUpdate(String meetupId, String code, {String? replyTo}) =>
      _repo.sendUpdate(meetupId, code, replyTo: replyTo);

  @override
  Future<String> requestSeat(String meetupId) => _repo.requestSeat(meetupId);

  @override
  Future<String> cancelMySeat(String meetupId) => _repo.cancelMySeat(meetupId);

  @override
  Future<String> hostDecideSeat(String seatId, bool approve) =>
      _repo.hostDecideSeat(seatId, approve);

  @override
  Future<void> shrinkMeetup(String meetupId, int newSize) =>
      _repo.shrinkMeetup(meetupId, newSize);

  @override
  Future<void> cancelMeetup(String meetupId) => _repo.cancelMeetup(meetupId);

  @override
  Future<List<FindCoopleCandidate>> findCoople(String meetupId) =>
      _repo.findCoople(meetupId);

  @override
  Future<InviteQuotaStatus> inviteQuotaStatus(String meetupId) async =>
      (await _repo.inviteQuotaStatus(meetupId)) ??
      InviteQuotaStatus.fromMap(const <String, dynamic>{});

  @override
  Future<String> sendInvite(String meetupId, String userId) =>
      _repo.sendInvite(meetupId, userId);

  @override
  Future<void> cancelInvite(String inviteId) => _repo.cancelInvite(inviteId);

  @override
  Future<String> respondInvite(String inviteId, bool accept) =>
      _repo.respondInvite(inviteId, accept);

  @override
  Future<List<RequestBoxItem>> loadRequestBox() => _repo.requestBoxItems();

  @override
  Future<bool> getOpenToInvites() => _repo.myOpenToInvites();

  @override
  Future<void> setOpenToInvites(bool open) => _repo.setOpenToInvites(open);

  @override
  void Function() subscribeMeetup(String meetupId, void Function() onChange) {
    final RealtimeChannel ch = _repo.onMeetupChanged(meetupId, onChange);
    return () => ch.unsubscribe();
  }

  @override
  void Function() subscribeUpdates(String meetupId, void Function() onChange) {
    final RealtimeChannel ch = _repo.onUpdates(meetupId, onChange);
    return () => ch.unsubscribe();
  }

  @override
  void Function() subscribeRequestBox(void Function() onChange) {
    final RealtimeChannel ch = _repo.onRequestBoxChanged(onChange);
    return () => ch.unsubscribe();
  }
}

/// Offline preview implementation used when `--dart-define` Supabase keys are omitted.
class PreviewMeetupRepository implements MeetupRepository {
  bool _openToInvites = false;
  final Map<String, MeetupDetail> _meetups = {};
  final Map<String, List<SeatMember>> _seats = {};
  final Map<String, List<MeetupUpdate>> _updates = {};
  final Map<String, String?> _invitedStatus = {'c2': 'pending', 'c4': 'declined'};

  List<Vibe> get _vibes => [
        Vibe(1, 'Coffee meetup', 1, 3,
            icon: 'coffee', venueTypes: ['cafe'], windowStart: '07:00', windowEnd: '22:00'),
        Vibe(2, 'Morning walk', 1, 5,
            icon: 'walk', venueTypes: ['beach', 'park'], windowStart: '05:30', windowEnd: '08:30'),
        Vibe(3, 'Football', 3, 5,
            icon: 'ball', venueTypes: ['turf'], windowStart: '06:00', windowEnd: '22:30'),
        Vibe(4, 'Sunday brunch', 1, 4,
            icon: 'brunch', venueTypes: ['restaurant'], windowStart: '09:30', windowEnd: '14:00'),
        Vibe(5, 'Night drive', 1, 3,
            icon: 'car', venueTypes: ['start_point'], windowStart: '19:00', windowEnd: '23:00'),
        Vibe(6, 'Weekend party', 3, 5,
            icon: 'party', venueTypes: ['partner_venue'], windowStart: '18:00', windowEnd: '23:30'),
        Vibe(7, 'Board games', 2, 4,
            icon: 'dice', venueTypes: ['cafe'], windowStart: '10:00', windowEnd: '22:00'),
        Vibe(8, 'Beach sunset', 1, 5,
            icon: 'sunset', venueTypes: ['beach'], windowStart: '16:30', windowEnd: '19:00'),
      ];

  List<Venue> get _venues => [
        Venue(1, 'Calicut Beach, lighthouse end', 'beach', 'Calicut Beach'),
        Venue(2, 'Mananchira Square', 'park', 'Mananchira'),
        Venue(3, '[Partner cafe], Beach Road', 'cafe', 'Beach Road', partner: true),
        Venue(4, '[Partner turf], Mavoor Road', 'turf', 'Mavoor Road', partner: true),
        Venue(5, '[Partner restaurant], SM Street', 'restaurant', 'SM Street', partner: true),
        Venue(6, '[Night drive start point]', 'start_point', 'Beach Road'),
      ];

  void _ensureSample(String meetupId) {
    if (_meetups.containsKey(meetupId)) return;
    final starts = DateTime.now().add(const Duration(days: 1, hours: 6));
    final isGroup = meetupId.contains('grp') || meetupId == 'm-2';
    _meetups[meetupId] = MeetupDetail.fromMap({
      'meetup_id': meetupId,
      'vibe_id': isGroup ? 2 : 1,
      'vibe': isGroup ? 'Morning walk' : 'Coffee meetup',
      'vibe_icon': isGroup ? 'walk' : 'coffee',
      'venue_id': isGroup ? 1 : 3,
      'venue_name': isGroup ? 'Calicut Beach, lighthouse end' : '[Partner cafe], Beach Road',
      'venue_area': isGroup ? 'Calicut Beach' : 'Beach Road',
      'spot_id': isGroup ? 1 : 4,
      'spot_name': isGroup ? 'Lighthouse gate' : 'Table by the front window',
      'starts_at': starts.toUtc().toIso8601String(),
      'cutoff_at': starts.subtract(const Duration(hours: 3)).toUtc().toIso8601String(),
      'size_per_gender': isGroup ? 3 : 1,
      'note': 'Easy pace, see you at the spot.',
      'approve_each': true,
      'min_age': 21,
      'max_age': 32,
      'talk_minutes': isGroup ? 15 : 5,
      'status': 'open',
      'is_host': meetupId.startsWith('host'),
      'host_name': 'Neh***',
      'host_age': 25,
      'host_verified': true,
      'host_score': 4.8,
      'host_no_shows': 0,
      'my_seat_id': null,
      'my_seat_state': null,
      'men_confirmed': isGroup ? 2 : 0,
      'women_confirmed': isGroup ? 3 : 1,
      'men_waitlisted': 0,
      'women_waitlisted': isGroup ? 2 : 0,
      'my_gender': 'man',
      'deposit_inr': 99,
    });
    _seats[meetupId] = [
      SeatMember.fromMap({
        'seat_id': 's-host',
        'user_id': 'u-host',
        'name': 'Neh***',
        'age': 25,
        'gender': 'woman',
        'state': 'confirmed',
        'is_host': true,
        'verified': true,
        'host_score': 4.8,
        'meetups_attended': 6,
        'no_shows': 0,
        'shared_vibes': ['Coffee meetup', 'Morning walk'],
      }),
      SeatMember.fromMap({
        'seat_id': 's-req-1',
        'user_id': 'u-req-1',
        'name': 'Rah***',
        'age': 27,
        'gender': 'man',
        'state': meetupId.startsWith('host') ? 'requested' : 'confirmed',
        'is_host': false,
        'verified': true,
        'host_score': 4.7,
        'meetups_attended': 3,
        'no_shows': 0,
        'shared_vibes': ['Coffee meetup', 'Board games'],
      }),
    ];
    _updates[meetupId] = [
      MeetupUpdate.fromMap({
        'id': 'u-1',
        'sender_name': 'Neh***',
        'is_host': true,
        'text': 'See you tomorrow',
        'reply_to': null,
        'reply_codes': ['count_me_in'],
        'created_at': DateTime.now().subtract(const Duration(minutes: 20)).toUtc().toIso8601String(),
      }),
    ];
  }

  @override
  Future<CreateCatalogData> loadCreateCatalog() async => CreateCatalogData(
        vibes: _vibes,
        interests: [
          Interest(1, 'Creative', 'Photography'),
          Interest(2, 'Food & Drink', 'Specialty coffee'),
          Interest(3, 'Outdoors', 'Beach walks'),
          Interest(4, 'Culture', 'Cinema & indie film'),
        ],
        venues: _venues,
        spotsByVenue: {
          1: [VenueSpot(1, 1, 'Lighthouse gate'), VenueSpot(2, 1, 'Main beach entrance')],
          2: [VenueSpot(3, 2, 'Main gate')],
          3: [VenueSpot(4, 3, 'Table by the front window')],
          4: [VenueSpot(5, 4, 'Turf entrance')],
          5: [VenueSpot(6, 5, 'Reception desk')],
          6: [VenueSpot(7, 6, 'Parking bay near the pier')],
        },
        myGender: 'man',
        groupSizeCap: 5,
        depositInr: 99,
      );

  @override
  Future<String> createMeetup({
    required int vibeId,
    required int venueId,
    int? spotId,
    required DateTime startsAt,
    required int size,
    String? note,
    bool approveEach = true,
    int minAge = 18,
    int maxAge = 60,
  }) async {
    final id = 'host-${DateTime.now().millisecondsSinceEpoch}';
    final vibe = _vibes.firstWhere((v) => v.id == vibeId, orElse: () => _vibes.first);
    final venue = _venues.firstWhere((v) => v.id == venueId, orElse: () => _venues.first);
    _meetups[id] = MeetupDetail.fromMap({
      'meetup_id': id,
      'vibe_id': vibe.id,
      'vibe': vibe.name,
      'vibe_icon': vibe.icon,
      'venue_id': venue.id,
      'venue_name': venue.name,
      'venue_area': venue.area,
      'spot_id': spotId,
      'spot_name': 'Meeting spot',
      'starts_at': startsAt.toUtc().toIso8601String(),
      'cutoff_at': startsAt.subtract(const Duration(hours: 3)).toUtc().toIso8601String(),
      'size_per_gender': size,
      'note': note,
      'approve_each': approveEach,
      'min_age': minAge,
      'max_age': maxAge,
      'talk_minutes': size == 1 ? 5 : 15,
      'status': 'open',
      'is_host': true,
      'host_name': 'Rah***',
      'host_age': 27,
      'host_verified': true,
      'host_score': 4.8,
      'host_no_shows': 0,
      'my_seat_id': 's-me',
      'my_seat_state': 'confirmed',
      'men_confirmed': 1,
      'women_confirmed': 0,
      'men_waitlisted': 0,
      'women_waitlisted': 0,
      'my_gender': 'man',
      'deposit_inr': 99,
    });
    _seats[id] = [];
    _updates[id] = [];
    return id;
  }

  @override
  Future<MeetupDetail?> loadMeetupDetail(String meetupId) async {
    _ensureSample(meetupId);
    return _meetups[meetupId];
  }

  @override
  Future<List<SeatMember>> loadMeetupSeats(String meetupId) async {
    _ensureSample(meetupId);
    return _seats[meetupId] ?? [];
  }

  @override
  Future<List<PresetMessage>> loadPresets() async => [
        PresetMessage.fromMap({
          'code': 'on_my_way',
          'text': 'On my way',
          'sender_role': 'anyone',
          'reply_codes': ['see_you_soon'],
          'is_reply_only': false,
          'needs_zone': false,
        }),
        PresetMessage.fromMap({
          'code': 'late_10',
          'text': 'Running 10 min late',
          'sender_role': 'anyone',
          'reply_codes': ['no_problem', 'here_already', 'late_too'],
          'is_reply_only': false,
          'needs_zone': false,
        }),
        PresetMessage.fromMap({
          'code': 'see_you_soon',
          'text': 'See you soon',
          'sender_role': 'anyone',
          'reply_codes': <String>[],
          'is_reply_only': true,
          'needs_zone': false,
        }),
        PresetMessage.fromMap({
          'code': 'count_me_in',
          'text': 'Count me in',
          'sender_role': 'anyone',
          'reply_codes': <String>[],
          'is_reply_only': true,
          'needs_zone': false,
        }),
      ];

  @override
  Future<List<MeetupUpdate>> loadUpdates(String meetupId) async {
    _ensureSample(meetupId);
    return _updates[meetupId] ?? [];
  }

  @override
  Future<void> sendUpdate(String meetupId, String code, {String? replyTo}) async {
    _ensureSample(meetupId);
    final presets = await loadPresets();
    final p = presets.firstWhere(
      (e) => e.code == code,
      orElse: () => presets.first,
    );
    _updates[meetupId] = [
      ...?_updates[meetupId],
      MeetupUpdate.fromMap({
        'id': 'u-${DateTime.now().millisecondsSinceEpoch}',
        'sender_name': 'You',
        'is_host': false,
        'text': p.text,
        'reply_to': replyTo,
        'reply_codes': p.replyCodes,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      }),
    ];
  }

  @override
  Future<String> requestSeat(String meetupId) async {
    _ensureSample(meetupId);
    final cur = _meetups[meetupId]!;
    final nextState = cur.approveEach ? 'requested' : 'approved';
    _meetups[meetupId] = MeetupDetail.fromMap({
      'meetup_id': cur.meetupId,
      'vibe_id': cur.vibeId,
      'vibe': cur.vibe,
      'vibe_icon': cur.vibeIcon,
      'venue_id': cur.venueId,
      'venue_name': cur.venueName,
      'venue_area': cur.venueArea,
      'spot_id': cur.spotId,
      'spot_name': cur.spotName,
      'starts_at': cur.startsAt.toUtc().toIso8601String(),
      'cutoff_at': cur.cutoffAt.toUtc().toIso8601String(),
      'size_per_gender': cur.sizePerGender,
      'note': cur.note,
      'approve_each': cur.approveEach,
      'min_age': cur.minAge,
      'max_age': cur.maxAge,
      'talk_minutes': cur.talkMinutes,
      'status': cur.status,
      'is_host': cur.isHost,
      'host_name': cur.hostName,
      'host_age': cur.hostAge,
      'host_verified': cur.hostVerified,
      'host_score': cur.hostScore,
      'host_no_shows': cur.hostNoShows,
      'my_seat_id': 's-mine',
      'my_seat_state': nextState,
      'my_offer_expires_at': nextState == 'approved'
          ? DateTime.now().add(const Duration(minutes: 15)).toUtc().toIso8601String()
          : null,
      'men_confirmed': cur.menConfirmed,
      'women_confirmed': cur.womenConfirmed,
      'men_waitlisted': cur.menWaitlisted,
      'women_waitlisted': cur.womenWaitlisted,
      'my_gender': cur.myGender,
      'deposit_inr': cur.depositInr,
    });
    return nextState;
  }

  @override
  Future<String> cancelMySeat(String meetupId) async {
    _ensureSample(meetupId);
    final cur = _meetups[meetupId]!;
    _meetups[meetupId] = MeetupDetail.fromMap({
      'meetup_id': cur.meetupId,
      'vibe_id': cur.vibeId,
      'vibe': cur.vibe,
      'vibe_icon': cur.vibeIcon,
      'venue_id': cur.venueId,
      'venue_name': cur.venueName,
      'venue_area': cur.venueArea,
      'spot_id': cur.spotId,
      'spot_name': cur.spotName,
      'starts_at': cur.startsAt.toUtc().toIso8601String(),
      'cutoff_at': cur.cutoffAt.toUtc().toIso8601String(),
      'size_per_gender': cur.sizePerGender,
      'note': cur.note,
      'approve_each': cur.approveEach,
      'min_age': cur.minAge,
      'max_age': cur.maxAge,
      'talk_minutes': cur.talkMinutes,
      'status': cur.status,
      'is_host': cur.isHost,
      'host_name': cur.hostName,
      'host_age': cur.hostAge,
      'host_verified': cur.hostVerified,
      'host_score': cur.hostScore,
      'host_no_shows': cur.hostNoShows,
      'my_seat_id': null,
      'my_seat_state': null,
      'men_confirmed': cur.menConfirmed,
      'women_confirmed': cur.womenConfirmed,
      'men_waitlisted': cur.menWaitlisted,
      'women_waitlisted': cur.womenWaitlisted,
      'my_gender': cur.myGender,
      'deposit_inr': cur.depositInr,
    });
    return 'refund';
  }

  @override
  Future<String> hostDecideSeat(String seatId, bool approve) async =>
      approve ? 'approved' : 'declined';

  @override
  Future<void> shrinkMeetup(String meetupId, int newSize) async {}

  @override
  Future<void> cancelMeetup(String meetupId) async {}

  @override
  Future<List<FindCoopleCandidate>> findCoople(String meetupId) async => [
        FindCoopleCandidate.fromMap({
          'user_id': 'c1',
          'name': 'Fat***',
          'age': 26,
          'verified': true,
          'host_score': 4.9,
          'meetups_attended': 4,
          'no_shows': 0,
          'shared_vibes': ['Coffee meetup', 'Board games'],
          'likes_this_spot': true,
          'free_then': true,
          'shared_interests': 3,
          'already_invited': _invitedStatus['c1'],
        }),
        FindCoopleCandidate.fromMap({
          'user_id': 'c2',
          'name': 'San***',
          'age': 25,
          'verified': true,
          'host_score': 4.7,
          'meetups_attended': 2,
          'no_shows': 0,
          'shared_vibes': ['Coffee meetup', 'Beach sunset'],
          'likes_this_spot': false,
          'free_then': true,
          'shared_interests': 4,
          'already_invited': _invitedStatus['c2'],
        }),
        FindCoopleCandidate.fromMap({
          'user_id': 'c4',
          'name': 'Div***',
          'age': 27,
          'verified': true,
          'host_score': 4.6,
          'meetups_attended': 2,
          'no_shows': 0,
          'shared_vibes': ['Coffee meetup'],
          'likes_this_spot': false,
          'free_then': true,
          'shared_interests': 2,
          'already_invited': _invitedStatus['c4'],
        }),
      ];

  @override
  Future<InviteQuotaStatus> inviteQuotaStatus(String meetupId) async {
    final open = _invitedStatus.values.where((v) => v == 'pending').length;
    return InviteQuotaStatus.fromMap({
      'open_for_meetup': open,
      'max_for_meetup': 3,
      'sent_today': _invitedStatus.length,
      'max_per_day': 10,
      'block_reason': null,
    });
  }

  @override
  Future<String> sendInvite(String meetupId, String userId) async {
    _invitedStatus[userId] = 'pending';
    return 'inv-$userId';
  }

  @override
  Future<void> cancelInvite(String inviteId) async {
    _invitedStatus.removeWhere((k, _) => 'inv-$k' == inviteId);
  }

  @override
  Future<String> respondInvite(String inviteId, bool accept) async =>
      accept ? 'pay_deposit' : 'declined';

  @override
  Future<List<RequestBoxItem>> loadRequestBox() async {
    final now = DateTime.now();
    return [
      RequestBoxItem.fromMap({
        'kind': 'invite_received',
        'item_id': 'inv-1',
        'meetup_id': 'm-1',
        'vibe': 'Coffee meetup',
        'venue_name': '[Partner cafe], Beach Road',
        'spot_name': 'Table by the front window',
        'starts_at': now.add(const Duration(days: 1)).toUtc().toIso8601String(),
        'size_per_gender': 1,
        'person_name': 'Neh***',
        'person_age': 25,
        'shared_vibes': ['Coffee meetup', 'Board games'],
        'status': 'pending',
        'expires_at': now.add(const Duration(hours: 18)).toUtc().toIso8601String(),
        'created_at': now.subtract(const Duration(hours: 1)).toUtc().toIso8601String(),
      }),
      RequestBoxItem.fromMap({
        'kind': 'request_received',
        'item_id': 'seat-req-1',
        'meetup_id': 'host-1',
        'vibe': 'Coffee meetup',
        'venue_name': '[Partner cafe], Beach Road',
        'spot_name': 'Table by the front window',
        'starts_at': now.add(const Duration(days: 2)).toUtc().toIso8601String(),
        'size_per_gender': 1,
        'person_name': 'Div***',
        'person_age': 26,
        'shared_vibes': ['Coffee meetup'],
        'status': 'requested',
        'expires_at': now.add(const Duration(days: 2)).toUtc().toIso8601String(),
        'created_at': now.subtract(const Duration(minutes: 30)).toUtc().toIso8601String(),
      }),
      RequestBoxItem.fromMap({
        'kind': 'invite_sent',
        'item_id': 'inv-c4',
        'meetup_id': 'host-1',
        'vibe': 'Coffee meetup',
        'venue_name': '[Partner cafe], Beach Road',
        'spot_name': 'Table by the front window',
        'starts_at': now.add(const Duration(days: 2)).toUtc().toIso8601String(),
        'size_per_gender': 1,
        'person_name': 'Div***',
        'person_age': 27,
        'shared_vibes': <String>[],
        'status': 'not_available',
        'expires_at': now.add(const Duration(days: 2)).toUtc().toIso8601String(),
        'created_at': now.subtract(const Duration(hours: 3)).toUtc().toIso8601String(),
      }),
    ];
  }

  @override
  Future<bool> getOpenToInvites() async => _openToInvites;

  @override
  Future<void> setOpenToInvites(bool open) async {
    _openToInvites = open;
  }

  @override
  void Function() subscribeMeetup(String meetupId, void Function() onChange) =>
      () {};

  @override
  void Function() subscribeUpdates(String meetupId, void Function() onChange) =>
      () {};

  @override
  void Function() subscribeRequestBox(void Function() onChange) => () {};
}

final meetupRepositoryProvider = Provider<MeetupRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewMeetupRepository();
  return RepoMeetupRepository(repo);
});

final createCatalogProvider = FutureProvider<CreateCatalogData>(
  (ref) => ref.watch(meetupRepositoryProvider).loadCreateCatalog(),
);
