import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repo.dart';

class SafetySummary {
  const SafetySummary({
    required this.openToInvites,
    required this.shareLiveTrip,
    required this.safeCheckEnabled,
    required this.hideNearHome,
    required this.trustedContactName,
    required this.trustedContactPhone,
    required this.strikes,
    required this.meetupsAttended,
    required this.hostScore,
    required this.blockedCount,
    this.activeTripMeetupId,
    this.activeTripToken,
  });

  final bool openToInvites;
  final bool shareLiveTrip;
  final bool safeCheckEnabled;
  final bool hideNearHome;
  final String? trustedContactName;
  final String? trustedContactPhone;
  final int strikes;
  final int meetupsAttended;
  final double? hostScore;
  final int blockedCount;
  final String? activeTripMeetupId;
  final String? activeTripToken;

  SafetySummary copyWith({
    bool? openToInvites,
    bool? shareLiveTrip,
    bool? safeCheckEnabled,
    bool? hideNearHome,
    String? trustedContactName,
    String? trustedContactPhone,
    int? blockedCount,
    String? activeTripMeetupId,
    String? activeTripToken,
  }) =>
      SafetySummary(
        openToInvites: openToInvites ?? this.openToInvites,
        shareLiveTrip: shareLiveTrip ?? this.shareLiveTrip,
        safeCheckEnabled: safeCheckEnabled ?? this.safeCheckEnabled,
        hideNearHome: hideNearHome ?? this.hideNearHome,
        trustedContactName: trustedContactName ?? this.trustedContactName,
        trustedContactPhone: trustedContactPhone ?? this.trustedContactPhone,
        strikes: strikes,
        meetupsAttended: meetupsAttended,
        hostScore: hostScore,
        blockedCount: blockedCount ?? this.blockedCount,
        activeTripMeetupId: activeTripMeetupId ?? this.activeTripMeetupId,
        activeTripToken: activeTripToken ?? this.activeTripToken,
      );

  factory SafetySummary.fromMap(Map<String, dynamic> m) => SafetySummary(
        openToInvites: m['open_to_invites'] as bool? ?? false,
        shareLiveTrip: m['share_live_trip'] as bool? ?? true,
        safeCheckEnabled: m['safe_check_enabled'] as bool? ?? true,
        hideNearHome: m['hide_near_home'] as bool? ?? false,
        trustedContactName: m['trusted_contact_name'] as String?,
        trustedContactPhone: m['trusted_contact_phone'] as String?,
        strikes: m['strikes'] as int? ?? 0,
        meetupsAttended: m['meetups_attended'] as int? ?? 0,
        hostScore: (m['host_score'] as num?)?.toDouble(),
        blockedCount: m['blocked_count'] as int? ?? 0,
        activeTripMeetupId: m['active_trip_meetup_id'] as String?,
        activeTripToken: m['active_trip_token'] as String?,
      );
}

class BlockedUserItem {
  const BlockedUserItem({
    required this.userId,
    required this.maskedName,
    required this.blockedAt,
  });

  final String userId;
  final String maskedName;
  final DateTime blockedAt;

  factory BlockedUserItem.fromMap(Map<String, dynamic> m) => BlockedUserItem(
        userId: m['user_id'] as String,
        maskedName: m['masked_name'] as String? ?? 'Member',
        blockedAt: DateTime.parse(m['blocked_at'] as String),
      );
}

abstract class SafetyRepository {
  Future<SafetySummary> loadSummary();
  Future<void> updateSettings({
    bool? openToInvites,
    bool? shareLiveTrip,
    bool? safeCheckEnabled,
    bool? hideNearHome,
    String? trustedContactName,
    String? trustedContactPhone,
  });
  Future<String> startLiveTrip(String meetupId);
  Future<void> confirmImSafe(String meetupId);
  Future<String> triggerSos({String? meetupId, bool isTest = false});
  Future<String> fileReport({
    required String reportedUserId,
    required String reason,
    String? details,
    String? meetupId,
    bool urgent = false,
  });
  Future<List<BlockedUserItem>> blockedUsers();
  Future<void> blockUser(String userId);
  Future<void> unblockUser(String userId);
}

class RepoSafetyRepository implements SafetyRepository {
  RepoSafetyRepository(this._repo);

  final CoopleRepo _repo;

  @override
  Future<SafetySummary> loadSummary() async {
    final rows = await _repo.db.rpc('my_safety_summary') as List;
    if (rows.isEmpty) {
      return const SafetySummary(
        openToInvites: false,
        shareLiveTrip: true,
        safeCheckEnabled: true,
        hideNearHome: false,
        trustedContactName: null,
        trustedContactPhone: null,
        strikes: 0,
        meetupsAttended: 0,
        hostScore: null,
        blockedCount: 0,
      );
    }
    return SafetySummary.fromMap(rows.first as Map<String, dynamic>);
  }

  @override
  Future<void> updateSettings({
    bool? openToInvites,
    bool? shareLiveTrip,
    bool? safeCheckEnabled,
    bool? hideNearHome,
    String? trustedContactName,
    String? trustedContactPhone,
  }) =>
      _repo.db.rpc('update_safety_settings', params: {
        'p_open_to_invites': openToInvites,
        'p_share_live_trip': shareLiveTrip,
        'p_safe_check_enabled': safeCheckEnabled,
        'p_hide_near_home': hideNearHome,
        'p_trusted_contact_name': trustedContactName,
        'p_trusted_contact_phone': trustedContactPhone,
      });

  @override
  Future<String> startLiveTrip(String meetupId) async =>
      await _repo.db.rpc('start_live_trip', params: {'p_meetup': meetupId})
          as String;

  @override
  Future<void> confirmImSafe(String meetupId) =>
      _repo.db.rpc('confirm_im_safe', params: {'p_meetup': meetupId});

  @override
  Future<String> triggerSos({String? meetupId, bool isTest = false}) async =>
      await _repo.db.rpc('trigger_sos', params: {
        'p_meetup': meetupId,
        'p_is_test': isTest,
      }) as String;

  @override
  Future<String> fileReport({
    required String reportedUserId,
    required String reason,
    String? details,
    String? meetupId,
    bool urgent = false,
  }) async =>
      await _repo.db.rpc('file_report', params: {
        'p_reported_id': reportedUserId,
        'p_reason': reason,
        'p_details': details,
        'p_meetup_id': meetupId,
        'p_urgent': urgent,
      }) as String;

  @override
  Future<List<BlockedUserItem>> blockedUsers() async {
    final rows = await _repo.db.rpc('my_blocked_users') as List;
    return rows
        .map((e) => BlockedUserItem.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> blockUser(String userId) =>
      _repo.db.rpc('block_user', params: {'p_blocked_id': userId});

  @override
  Future<void> unblockUser(String userId) =>
      _repo.db.rpc('unblock_user', params: {'p_blocked_id': userId});
}

class PreviewSafetyRepository implements SafetyRepository {
  SafetySummary _summary = const SafetySummary(
    openToInvites: false,
    shareLiveTrip: true,
    safeCheckEnabled: true,
    hideNearHome: false,
    trustedContactName: 'Sister',
    trustedContactPhone: '+91 98765 43210',
    strikes: 0,
    meetupsAttended: 7,
    hostScore: 4.8,
    blockedCount: 0,
  );
  final List<BlockedUserItem> _blocked = [];
  bool lastSosWasTest = false;
  int reportsFiled = 0;

  @override
  Future<SafetySummary> loadSummary() async =>
      _summary.copyWith(blockedCount: _blocked.length);

  @override
  Future<void> updateSettings({
    bool? openToInvites,
    bool? shareLiveTrip,
    bool? safeCheckEnabled,
    bool? hideNearHome,
    String? trustedContactName,
    String? trustedContactPhone,
  }) async {
    _summary = _summary.copyWith(
      openToInvites: openToInvites,
      shareLiveTrip: shareLiveTrip,
      safeCheckEnabled: safeCheckEnabled,
      hideNearHome: hideNearHome,
      trustedContactName: trustedContactName,
      trustedContactPhone: trustedContactPhone,
    );
  }

  @override
  Future<String> startLiveTrip(String meetupId) async {
    _summary = _summary.copyWith(
      activeTripMeetupId: meetupId,
      activeTripToken: 'preview-trip-token',
    );
    return 'preview-trip-token';
  }

  @override
  Future<void> confirmImSafe(String meetupId) async {
    _summary = SafetySummary(
      openToInvites: _summary.openToInvites,
      shareLiveTrip: _summary.shareLiveTrip,
      safeCheckEnabled: _summary.safeCheckEnabled,
      hideNearHome: _summary.hideNearHome,
      trustedContactName: _summary.trustedContactName,
      trustedContactPhone: _summary.trustedContactPhone,
      strikes: _summary.strikes,
      meetupsAttended: _summary.meetupsAttended,
      hostScore: _summary.hostScore,
      blockedCount: _blocked.length,
    );
  }

  @override
  Future<String> triggerSos({String? meetupId, bool isTest = false}) async {
    lastSosWasTest = isTest;
    return isTest ? 'test-sos-1' : 'live-sos-1';
  }

  @override
  Future<String> fileReport({
    required String reportedUserId,
    required String reason,
    String? details,
    String? meetupId,
    bool urgent = false,
  }) async {
    reportsFiled++;
    await blockUser(reportedUserId);
    return 'rep-$reportsFiled';
  }

  @override
  Future<List<BlockedUserItem>> blockedUsers() async => List.unmodifiable(_blocked);

  @override
  Future<void> blockUser(String userId) async {
    if (_blocked.any((b) => b.userId == userId)) return;
    _blocked.add(
      BlockedUserItem(
        userId: userId,
        maskedName: 'Mem***',
        blockedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> unblockUser(String userId) async {
    _blocked.removeWhere((b) => b.userId == userId);
  }
}

final safetyRepositoryProvider = Provider<SafetyRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewSafetyRepository();
  return RepoSafetyRepository(repo);
});
