import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/data/auth_repository.dart';
import 'models.dart';

final repoProvider = Provider<CoopleRepo?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return CoopleRepo(client);
});

/// Every write goes through a database function or RLS-protected table.
/// The app never decides ratio, seats, masking or matching on its own.
class CoopleRepo {
  CoopleRepo(this.db);

  final SupabaseClient db;

  String? get uid => db.auth.currentUser?.id;

  // ---- Auth (phone OTP) ----
  Future<void> sendOtp(String phone) => db.auth.signInWithOtp(phone: phone);

  Future<void> verifyOtp(String phone, String code) =>
      db.auth.verifyOTP(phone: phone, token: code, type: OtpType.sms);

  // ---- Profile ----
  Future<Map<String, dynamic>?> myProfile() async => uid == null
      ? null
      : await db.from('profiles').select().eq('id', uid!).maybeSingle();

  Future<void> upsertProfile(ProfileDraft d) async {
    final userId = uid;
    if (userId == null) {
      throw const FormatException('Please sign in with your phone number first.');
    }

    final existing = await db
        .from('profiles')
        .select('id, verified_at')
        .eq('id', userId)
        .maybeSingle();

    final dobIso = d.dob.toIso8601String().substring(0, 10);
    final payload = <String, dynamic>{
      'first_name': d.firstName.trim(),
      'home_area': d.homeArea?.trim(),
      'languages': d.languages,
      'intent': d.intent,
      'free_times': d.freeTimes,
    };

    if (existing == null) {
      await db.from('profiles').insert({
        'id': userId,
        'dob': dobIso,
        'gender': d.gender,
        ...payload,
      });
    } else {
      if (existing['verified_at'] == null) {
        payload['dob'] = dobIso;
        payload['gender'] = d.gender;
      }
      await db.from('profiles').update(payload).eq('id', userId);
    }

    await db.from('user_vibes').delete().eq('user_id', userId);
    if (d.vibeIds.isNotEmpty) {
      await db.from('user_vibes').insert([
        for (final v in d.vibeIds) {'user_id': userId, 'vibe_id': v},
      ]);
    }

    await db.from('user_interests').delete().eq('user_id', userId);
    if (d.interestIds.isNotEmpty) {
      await db.from('user_interests').insert([
        for (final i in d.interestIds) {'user_id': userId, 'interest_id': i},
      ]);
    }

    await db.from('favourite_spots').delete().eq('user_id', userId);
    if (d.spotAlerts.isNotEmpty) {
      await db.from('favourite_spots').insert([
        for (final entry in d.spotAlerts.entries)
          {'user_id': userId, 'venue_id': entry.key, 'notify': entry.value},
      ]);
    }
  }

  Future<List<Vibe>> vibes() async =>
      ((await db.from('vibes').select().eq('active', true).order('id')) as List)
          .map((e) => Vibe.fromMap(e as Map<String, dynamic>))
          .toList();

  Future<List<Interest>> interests() async =>
      ((await db.from('interests').select().eq('active', true).order('id'))
              as List)
          .map((e) => Interest.fromMap(e as Map<String, dynamic>))
          .toList();

  Future<List<Venue>> venues() async => ((await db
              .from('venues')
              .select('id,name,type,area,partner')
              .eq('active', true)
              .order('id')) as List)
          .map((e) => Venue.fromMap(e as Map<String, dynamic>))
          .toList();

  Future<List<VenueSpot>> venueSpots(int venueId) async => ((await db
              .from('venue_spots')
              .select('id,venue_id,name')
              .eq('venue_id', venueId)
              .eq('active', true)
              .order('id')) as List)
          .map((e) => VenueSpot.fromMap(e as Map<String, dynamic>))
          .toList();

  // ---- Home & Discovery ----
  Future<HomeSummary?> homeSummary() async {
    final rows = await db.rpc('home_summary') as List;
    if (rows.isEmpty) return null;
    return HomeSummary.fromMap(rows.first as Map<String, dynamic>);
  }

  Future<List<VibeWeekCount>> vibeWeekCounts({
    required double lat,
    required double lng,
    int radiusKm = 15,
  }) async {
    final rows = await db.rpc('vibe_week_counts', params: {
      'p_lat': lat,
      'p_lng': lng,
      'p_radius_km': radiusKm,
    }) as List;
    return rows
        .map((e) => VibeWeekCount.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SpotSummary>> mySpotsSummary() async {
    final rows = await db.rpc('my_spots_summary') as List;
    return rows
        .map((e) => SpotSummary.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SpotMeetup>> spotMeetups(int venueId) async {
    final rows = await db.rpc('spot_meetups', params: {
      'p_venue_id': venueId,
    }) as List;
    return rows
        .map((e) => SpotMeetup.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> requestBox() async {
    final rows = await db.rpc('request_box') as List;
    return rows.cast<Map<String, dynamic>>();
  }

  Future<List<FeedMeetup>> feed({
    required double lat,
    required double lng,
    int radiusKm = 15,
    int? vibeId,
    bool seatsForMe = true,
    int limit = 50,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? timeOfDay,
    List<String>? formats,
    bool onlyMySpots = false,
    bool partnerOnly = false,
    double? minHostScore,
    bool zeroNoShows = false,
    int? minAge,
    int? maxAge,
  }) async {
    final rows = await db.rpc('feed_meetups', params: {
      'p_lat': lat,
      'p_lng': lng,
      'p_radius_km': radiusKm,
      'p_vibe_id': vibeId,
      'p_seats_for_me': seatsForMe,
      'p_limit': limit,
      'p_date_from': dateFrom?.toUtc().toIso8601String(),
      'p_date_to': dateTo?.toUtc().toIso8601String(),
      'p_time_of_day': timeOfDay,
      'p_formats': formats == null || formats.isEmpty ? null : formats,
      'p_only_my_spots': onlyMySpots,
      'p_partner_only': partnerOnly,
      'p_min_host_score': minHostScore,
      'p_zero_no_shows': zeroNoShows,
      'p_min_age': minAge,
      'p_max_age': maxAge,
    }) as List;
    return rows
        .map((e) => FeedMeetup.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MapVenue>> mapVenues(
    double minLng,
    double minLat,
    double maxLng,
    double maxLat, {
    int? vibeId,
    bool onlyMySpots = false,
    bool seatsForMe = true,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? timeOfDay,
    List<String>? formats,
    bool partnerOnly = false,
    double? minHostScore,
    bool zeroNoShows = false,
  }) async {
    final rows = await db.rpc('map_venues', params: {
      'p_min_lng': minLng,
      'p_min_lat': minLat,
      'p_max_lng': maxLng,
      'p_max_lat': maxLat,
      'p_vibe_id': vibeId,
      'p_only_my_spots': onlyMySpots,
      'p_seats_for_me': seatsForMe,
      'p_date_from': dateFrom?.toUtc().toIso8601String(),
      'p_date_to': dateTo?.toUtc().toIso8601String(),
      'p_time_of_day': timeOfDay,
      'p_formats': formats == null || formats.isEmpty ? null : formats,
      'p_partner_only': partnerOnly,
      'p_min_host_score': minHostScore,
      'p_zero_no_shows': zeroNoShows,
    }) as List;
    return rows
        .map((e) => MapVenue.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> followSpot(
    int venueId,
    bool follow, {
    bool notify = true,
  }) async {
    if (follow) {
      await db.from('favourite_spots').upsert({
        'user_id': uid,
        'venue_id': venueId,
        'notify': notify,
      });
    } else {
      await db
          .from('favourite_spots')
          .delete()
          .match({'user_id': uid!, 'venue_id': venueId});
    }
  }

  // ---- Meetups and seats ----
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
  }) async =>
      await db.rpc('create_meetup', params: {
        'p_vibe_id': vibeId,
        'p_venue_id': venueId,
        'p_spot_id': spotId,
        'p_starts_at': startsAt.toUtc().toIso8601String(),
        'p_size': size,
        'p_note': note,
        'p_approve_each': approveEach,
        'p_min_age': minAge,
        'p_max_age': maxAge,
      }) as String;

  Future<Map<String, int>> appSettings() async {
    final rows = await db.from('app_settings').select('key,value') as List;
    return {
      for (final r in rows)
        r['key'] as String: int.tryParse('${r['value']}') ?? 0,
    };
  }

  Future<MeetupDetail?> meetupDetail(String meetupId) async {
    final rows = await db.rpc('meetup_detail', params: {'p_meetup': meetupId})
        as List;
    if (rows.isEmpty) return null;
    return MeetupDetail.fromMap(rows.first as Map<String, dynamic>);
  }

  Future<List<SeatMember>> meetupSeats(String meetupId) async {
    final rows =
        await db.rpc('meetup_seats_view', params: {'p_meetup': meetupId})
            as List;
    return rows
        .map((e) => SeatMember.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> hostDecideSeat(String seatId, bool approve) async =>
      await db.rpc('host_decide_seat', params: {
        'p_seat': seatId,
        'p_approve': approve,
      }) as String;

  Future<void> shrinkMeetup(String meetupId, int newSize) => db.rpc(
        'shrink_meetup',
        params: {'p_meetup': meetupId, 'p_new_size': newSize},
      );

  Future<void> cancelMeetup(String meetupId) =>
      db.rpc('cancel_meetup', params: {'p_meetup': meetupId});

  Future<List<FindCoopleCandidate>> findCoople(
    String meetupId, {
    int limit = 20,
  }) async {
    final rows = await db.rpc('find_coople', params: {
      'p_meetup': meetupId,
      'p_limit': limit,
    }) as List;
    return rows
        .map((e) => FindCoopleCandidate.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<InviteQuotaStatus?> inviteQuotaStatus(String meetupId) async {
    final rows = await db.rpc(
      'invite_quota_status',
      params: {'p_meetup': meetupId},
    ) as List;
    if (rows.isEmpty) return null;
    return InviteQuotaStatus.fromMap(rows.first as Map<String, dynamic>);
  }

  Future<String> sendInvite(String meetupId, String userId) async =>
      await db.rpc('send_invite', params: {
        'p_meetup': meetupId,
        'p_user': userId,
      }) as String;

  Future<void> cancelInvite(String inviteId) =>
      db.rpc('cancel_invite', params: {'p_invite': inviteId});

  Future<String> respondInvite(String inviteId, bool accept) async =>
      await db.rpc('respond_invite', params: {
        'p_invite': inviteId,
        'p_accept': accept,
      }) as String;

  Future<List<RequestBoxItem>> requestBoxItems() async {
    final rows = await requestBox();
    return rows.map(RequestBoxItem.fromMap).toList();
  }

  Future<bool> myOpenToInvites() async {
    if (uid == null) return false;
    final row = await db
        .from('profiles')
        .select('open_to_invites')
        .eq('id', uid!)
        .maybeSingle();
    return (row?['open_to_invites'] as bool?) ?? false;
  }

  Future<void> setOpenToInvites(bool open) async {
    if (uid == null) return;
    await db
        .from('profiles')
        .update({'open_to_invites': open}).eq('id', uid!);
  }

  RealtimeChannel onMeetupChanged(String meetupId, void Function() changed) =>
      db
          .channel('meetup:$meetupId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'seats',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'meetup_id',
              value: meetupId,
            ),
            callback: (_) => changed(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'meetups',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: meetupId,
            ),
            callback: (_) => changed(),
          )
          .subscribe();

  RealtimeChannel onRequestBoxChanged(void Function() changed) => db
      .channel('inbox:${uid ?? 'anon'}')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'invites',
        callback: (_) => changed(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'seats',
        callback: (_) => changed(),
      )
      .subscribe();

  Future<String> requestSeat(String meetupId) async =>
      await db.rpc('request_seat', params: {'p_meetup': meetupId}) as String;

  Future<String> cancelMySeat(String meetupId) async =>
      await db.rpc('cancel_my_seat', params: {'p_meetup': meetupId}) as String;

  // ---- Preset updates (no typing before meeting) ----
  Future<List<PresetMessage>> presets() async =>
      ((await db.from('preset_messages').select().order('code')) as List)
          .map((e) => PresetMessage.fromMap(e as Map<String, dynamic>))
          .toList();

  Future<List<MeetupUpdate>> updates(String meetupId) async => ((await db
          .rpc('meetup_updates_feed', params: {'p_meetup': meetupId})) as List)
      .map((e) => MeetupUpdate.fromMap(e as Map<String, dynamic>))
      .toList();

  Future<void> sendUpdate(String meetupId, String code, {String? replyTo}) =>
      db.rpc('send_update', params: {
        'p_meetup': meetupId,
        'p_code': code,
        'p_reply_to': replyTo,
      });

  RealtimeChannel onUpdates(String meetupId, void Function() changed) => db
      .channel('updates:$meetupId')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'meetup_updates',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'meetup_id',
          value: meetupId,
        ),
        callback: (_) => changed(),
      )
      .subscribe();

  // ---- At the venue ----
  Future<bool> insideVenue(String meetupId, double lat, double lng) async =>
      await db.rpc('inside_venue', params: {
        'p_meetup': meetupId,
        'p_lat': lat,
        'p_lng': lng,
      }) as bool;

  Future<List<CheckedInMember>> checkedInMembers(String meetupId) async =>
      ((await db.rpc('checked_in_members', params: {'p_meetup': meetupId}))
              as List)
          .map((e) => CheckedInMember.fromMap(e as Map<String, dynamic>))
          .toList();

  Future<void> submitRating(String meetupId, int stars) async {
    if (uid == null) return;
    await db.from('ratings').upsert({
      'meetup_id': meetupId,
      'user_id': uid,
      'stars': stars,
    });
  }

  Future<bool> recordArrival(String meetupId, double lat, double lng) async =>
      await db.rpc('record_arrival', params: {
        'p_meetup': meetupId,
        'p_lat': lat,
        'p_lng': lng,
      }) as bool;

  Future<List<ArrivedMember>> arrivedMembers(String meetupId) async => ((await db
          .rpc('arrived_members', params: {'p_meetup': meetupId})) as List)
      .map((e) => ArrivedMember.fromMap(e as Map<String, dynamic>))
      .toList();

  Future<String> issueToken(String meetupId, String kind) async =>
      await db.rpc('issue_proximity_token', params: {
        'p_meetup': meetupId,
        'p_kind': kind,
      }) as String;

  Future<bool> tapMet(String meetupId, {String? otherToken}) async =>
      await db.rpc('tap_met', params: {
        'p_meetup': meetupId,
        'p_other_token': otherToken,
      }) as bool;

  Future<TalkTimer?> talkTimer(String meetupId) async {
    final rows =
        await db.rpc('talk_timer', params: {'p_meetup': meetupId}) as List;
    return rows.isEmpty
        ? null
        : TalkTimer.fromMap(rows.first as Map<String, dynamic>);
  }

  Future<void> decide(String meetupId, String toUser, bool connect) =>
      db.rpc('set_decision', params: {
        'p_meetup': meetupId,
        'p_to_user': toUser,
        'p_choice': connect ? 'connect' : 'pass',
      });

  Future<void> recordLeave(String meetupId) =>
      db.rpc('record_leave', params: {'p_meetup': meetupId});

  Future<List<MeetResult>> results(String meetupId) async =>
      ((await db.rpc('my_results', params: {'p_meetup': meetupId})) as List)
          .map((e) => MeetResult.fromMap(e as Map<String, dynamic>))
          .toList();

  /// Voice token for Tap & Talk, from the `voice-token` edge function.
  Future<({String url, String token})> voiceToken(String meetupId) async {
    final res = await db.functions.invoke(
      'voice-token',
      body: {'meetup_id': meetupId},
    );
    final data = res.data as Map<String, dynamic>;
    return (url: data['url'] as String, token: data['token'] as String);
  }
}
