import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

final repoProvider = Provider((_) => CoopleRepo(Supabase.instance.client));

/// Every write goes through a database function. The app never decides
/// ratio, seats, masking or matching on its own.
class CoopleRepo {
  CoopleRepo(this.db);
  final SupabaseClient db;

  String? get uid => db.auth.currentUser?.id;

  // ---- Auth (phone OTP) ----
  Future<void> sendOtp(String phone) => db.auth.signInWithOtp(phone: phone);
  Future<void> verifyOtp(String phone, String code) =>
      db.auth.verifyOTP(phone: phone, token: code, type: OtpType.sms);

  // ---- Profile ----
  Future<Map<String, dynamic>?> myProfile() async =>
      uid == null ? null : await db.from('profiles').select().eq('id', uid!).maybeSingle();

  Future<void> createProfile(ProfileDraft d) async {
    await db.from('profiles').insert({
      'id': uid,
      'first_name': d.firstName.trim(),
      'dob': d.dob.toIso8601String().substring(0, 10),
      'gender': d.gender,
      'home_area': d.homeArea,
      'languages': d.languages,
      'intent': d.intent,
      'free_times': d.freeTimes,
    });
    if (d.vibeIds.isNotEmpty) {
      await db.from('user_vibes').insert([for (final v in d.vibeIds) {'user_id': uid, 'vibe_id': v}]);
    }
    if (d.spotIds.isNotEmpty) {
      await db.from('favourite_spots').insert([for (final s in d.spotIds) {'user_id': uid, 'venue_id': s, 'notify': true}]);
    }
  }

  Future<List<Vibe>> vibes() async =>
      (await db.from('vibes').select().order('id') as List).map((e) => Vibe.fromMap(e)).toList();

  Future<List<Venue>> venues() async =>
      (await db.from('venues').select('id,name,type,area').order('id') as List).map((e) => Venue.fromMap(e)).toList();

  // ---- Discovery ----
  Future<List<FeedMeetup>> feed({required double lat, required double lng, int? vibeId, bool seatsForMe = false}) async {
    final rows = await db.rpc('feed_meetups', params: {
      'p_lat': lat, 'p_lng': lng, 'p_radius_km': 15, 'p_vibe_id': vibeId, 'p_seats_for_me': seatsForMe,
    }) as List;
    return rows.map((e) => FeedMeetup.fromMap(e)).toList();
  }

  Future<List<MapVenue>> mapVenues(double minLng, double minLat, double maxLng, double maxLat,
      {int? vibeId, bool onlyMySpots = false}) async {
    final rows = await db.rpc('map_venues', params: {
      'p_min_lng': minLng, 'p_min_lat': minLat, 'p_max_lng': maxLng, 'p_max_lat': maxLat,
      'p_vibe_id': vibeId, 'p_only_my_spots': onlyMySpots,
    }) as List;
    return rows.map((e) => MapVenue.fromMap(e)).toList();
  }

  Future<void> followSpot(int venueId, bool follow) async {
    if (follow) {
      await db.from('favourite_spots').upsert({'user_id': uid, 'venue_id': venueId, 'notify': true});
    } else {
      await db.from('favourite_spots').delete().match({'user_id': uid!, 'venue_id': venueId});
    }
  }

  // ---- Meetups and seats ----
  Future<String> createMeetup({
    required int vibeId, required int venueId, int? spotId, required DateTime startsAt, required int size, String? note,
  }) async =>
      await db.rpc('create_meetup', params: {
        'p_vibe_id': vibeId, 'p_venue_id': venueId, 'p_spot_id': spotId,
        'p_starts_at': startsAt.toUtc().toIso8601String(), 'p_size': size, 'p_note': note,
      }) as String;

  Future<String> requestSeat(String meetupId) async =>
      await db.rpc('request_seat', params: {'p_meetup': meetupId}) as String;

  Future<String> cancelMySeat(String meetupId) async =>
      await db.rpc('cancel_my_seat', params: {'p_meetup': meetupId}) as String;

  // ---- Preset updates (no typing before meeting) ----
  Future<List<PresetMessage>> presets() async =>
      (await db.from('preset_messages').select().order('code') as List).map((e) => PresetMessage.fromMap(e)).toList();

  Future<List<MeetupUpdate>> updates(String meetupId) async =>
      (await db.rpc('meetup_updates_feed', params: {'p_meetup': meetupId}) as List)
          .map((e) => MeetupUpdate.fromMap(e)).toList();

  Future<void> sendUpdate(String meetupId, String code, {String? replyTo}) =>
      db.rpc('send_update', params: {'p_meetup': meetupId, 'p_code': code, 'p_reply_to': replyTo});

  RealtimeChannel onUpdates(String meetupId, void Function() changed) => db
      .channel('updates:$meetupId')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert, schema: 'public', table: 'meetup_updates',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'meetup_id', value: meetupId),
        callback: (_) => changed(),
      )
      .subscribe();

  // ---- At the venue ----
  Future<bool> recordArrival(String meetupId, double lat, double lng) async =>
      await db.rpc('record_arrival', params: {'p_meetup': meetupId, 'p_lat': lat, 'p_lng': lng}) as bool;

  Future<List<ArrivedMember>> arrivedMembers(String meetupId) async =>
      (await db.rpc('arrived_members', params: {'p_meetup': meetupId}) as List)
          .map((e) => ArrivedMember.fromMap(e)).toList();

  Future<String> issueToken(String meetupId, String kind) async =>
      await db.rpc('issue_proximity_token', params: {'p_meetup': meetupId, 'p_kind': kind}) as String;

  Future<bool> tapMet(String meetupId, {String? otherToken}) async =>
      await db.rpc('tap_met', params: {'p_meetup': meetupId, 'p_other_token': otherToken}) as bool;

  Future<TalkTimer?> talkTimer(String meetupId) async {
    final rows = await db.rpc('talk_timer', params: {'p_meetup': meetupId}) as List;
    return rows.isEmpty ? null : TalkTimer.fromMap(rows.first);
  }

  Future<void> decide(String meetupId, String toUser, bool connect) => db.rpc('set_decision', params: {
        'p_meetup': meetupId, 'p_to_user': toUser, 'p_choice': connect ? 'connect' : 'pass',
      });

  Future<void> recordLeave(String meetupId) => db.rpc('record_leave', params: {'p_meetup': meetupId});

  Future<List<MeetResult>> results(String meetupId) async =>
      (await db.rpc('my_results', params: {'p_meetup': meetupId}) as List).map((e) => MeetResult.fromMap(e)).toList();

  /// Voice token for Tap & Talk, from the `voice-token` edge function (checks can_tap_talk).
  Future<({String url, String token})> voiceToken(String meetupId) async {
    final res = await db.functions.invoke('voice-token', body: {'meetup_id': meetupId});
    final data = res.data as Map<String, dynamic>;
    return (url: data['url'] as String, token: data['token'] as String);
  }
}
