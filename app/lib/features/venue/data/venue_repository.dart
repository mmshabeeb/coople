import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models.dart';
import '../../../data/repo.dart';
import '../../trust/data/trust_repository.dart';

abstract class VenueRepository {
  Future<bool> recordArrival(String meetupId, double lat, double lng);
  Future<bool> insideVenue(String meetupId, double lat, double lng);
  Future<List<ArrivedMember>> arrivedMembers(String meetupId);
  Future<String?> signedPhotoUrl(String targetUserId, String storagePath);
  Future<({String url, String token})> voiceToken(String meetupId);
  Future<String> issueToken(String meetupId, String kind);
  Future<bool> tapMet(String meetupId, {String? otherToken});
  Future<TalkTimer?> talkTimer(String meetupId);
  Future<List<CheckedInMember>> checkedInMembers(String meetupId);
  Future<void> setDecision(String meetupId, String toUser, bool connect);
  Future<void> recordLeave(String meetupId);
  Future<List<MeetResult>> results(String meetupId);
  Future<void> submitRating(String meetupId, int stars);
}

class RepoVenueRepository implements VenueRepository {
  RepoVenueRepository(this._repo, this._trust);

  final CoopleRepo _repo;
  final TrustRepository _trust;

  @override
  Future<bool> recordArrival(String meetupId, double lat, double lng) =>
      _repo.recordArrival(meetupId, lat, lng);

  @override
  Future<bool> insideVenue(String meetupId, double lat, double lng) =>
      _repo.insideVenue(meetupId, lat, lng);

  @override
  Future<List<ArrivedMember>> arrivedMembers(String meetupId) =>
      _repo.arrivedMembers(meetupId);

  @override
  Future<String?> signedPhotoUrl(String targetUserId, String storagePath) =>
      _trust.signedPhotoUrl(
        targetUserId: targetUserId,
        storagePath: storagePath,
      );

  @override
  Future<({String url, String token})> voiceToken(String meetupId) =>
      _repo.voiceToken(meetupId);

  @override
  Future<String> issueToken(String meetupId, String kind) =>
      _repo.issueToken(meetupId, kind);

  @override
  Future<bool> tapMet(String meetupId, {String? otherToken}) =>
      _repo.tapMet(meetupId, otherToken: otherToken);

  @override
  Future<TalkTimer?> talkTimer(String meetupId) => _repo.talkTimer(meetupId);

  @override
  Future<List<CheckedInMember>> checkedInMembers(String meetupId) =>
      _repo.checkedInMembers(meetupId);

  @override
  Future<void> setDecision(String meetupId, String toUser, bool connect) =>
      _repo.decide(meetupId, toUser, connect);

  @override
  Future<void> recordLeave(String meetupId) => _repo.recordLeave(meetupId);

  @override
  Future<List<MeetResult>> results(String meetupId) => _repo.results(meetupId);

  @override
  Future<void> submitRating(String meetupId, int stars) =>
      _repo.submitRating(meetupId, stars);
}

class PreviewVenueRepository implements VenueRepository {
  bool _checkedIn = false;
  bool _left = false;
  final Map<String, String> _decisions = {};

  @override
  Future<bool> recordArrival(String meetupId, double lat, double lng) async =>
      true;

  @override
  Future<bool> insideVenue(String meetupId, double lat, double lng) async =>
      !_left;

  @override
  Future<List<ArrivedMember>> arrivedMembers(String meetupId) async => [
        ArrivedMember.fromMap({
          'user_id': 'u-host',
          'name': 'Neh***',
          'age': 25,
          'gender': 'woman',
          'photo_path': null,
          'met': _checkedIn,
          'ble_token': '00000000-0000-4000-8000-000000000001',
        }),
      ];

  @override
  Future<String?> signedPhotoUrl(
    String targetUserId,
    String storagePath,
  ) async =>
      null;

  @override
  Future<({String url, String token})> voiceToken(String meetupId) async =>
      (url: 'wss://preview.livekit.invalid', token: 'preview-token');

  @override
  Future<String> issueToken(String meetupId, String kind) async => kind == 'qr'
      ? 'preview-qr-token-1234'
      : '00000000-0000-4000-8000-000000000002';

  @override
  Future<bool> tapMet(String meetupId, {String? otherToken}) async {
    _checkedIn = true;
    return true;
  }

  @override
  Future<TalkTimer?> talkTimer(String meetupId) async => TalkTimer.fromMap({
        'talk_started_at': DateTime.now().toUtc().toIso8601String(),
        'seconds_left': 300,
      });

  @override
  Future<List<CheckedInMember>> checkedInMembers(String meetupId) async => [
        CheckedInMember.fromMap({
          'user_id': 'u-host',
          'name': 'Neh***',
          'age': 25,
          'gender': 'woman',
          'is_host': true,
          'checked_in': true,
          'method': 'ble',
          'my_decision': _decisions['u-host'],
        }),
        CheckedInMember.fromMap({
          'user_id': 'u-w2',
          'name': 'Div***',
          'age': 27,
          'gender': 'woman',
          'is_host': false,
          'checked_in': true,
          'method': 'qr',
          'my_decision': _decisions['u-w2'],
        }),
      ];

  @override
  Future<void> setDecision(String meetupId, String toUser, bool connect) async {
    _decisions[toUser] = connect ? 'connect' : 'pass';
  }

  @override
  Future<void> recordLeave(String meetupId) async {
    _left = true;
  }

  @override
  Future<List<MeetResult>> results(String meetupId) async {
    if (!_left) {
      return [MeetResult.fromMap({'status': 'pending'})];
    }
    final connectedAny = _decisions.values.any((v) => v == 'connect');
    if (!connectedAny) {
      return [MeetResult.fromMap({'status': 'no_match'})];
    }
    return [
      MeetResult.fromMap({
        'status': 'match',
        'match_id': 'match-1',
        'other_first_name': 'Neha',
        'coupon_code': 'COOP-7K2N9A',
        'coupon_offer': '[OFFER] off your next coffee for two',
      }),
    ];
  }

  @override
  Future<void> submitRating(String meetupId, int stars) async {}
}

final venueRepositoryProvider = Provider<VenueRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewVenueRepository();
  return RepoVenueRepository(repo, ref.watch(trustRepositoryProvider));
});
