import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/models.dart';
import '../../../data/repo.dart';

class ChatHeader {
  const ChatHeader({
    required this.matchId,
    required this.meetupId,
    required this.otherUserId,
    required this.otherFirstName,
    required this.otherAge,
    required this.vibe,
    required this.venueName,
    required this.startsAt,
    this.couponCode,
    this.couponOffer,
  });

  final String matchId;
  final String meetupId;
  final String otherUserId;
  final String otherFirstName;
  final int otherAge;
  final String vibe;
  final String venueName;
  final DateTime startsAt;
  final String? couponCode;
  final String? couponOffer;

  factory ChatHeader.fromMap(Map<String, dynamic> m) => ChatHeader(
        matchId: m['match_id'] as String,
        meetupId: m['meetup_id'] as String,
        otherUserId: m['other_user_id'] as String,
        otherFirstName: m['other_first_name'] as String? ?? 'Match',
        otherAge: m['other_age'] as int? ?? 25,
        vibe: m['vibe'] as String? ?? 'Meetup',
        venueName: m['venue_name'] as String? ?? 'Venue',
        startsAt: DateTime.parse(m['starts_at'] as String),
        couponCode: m['coupon_code'] as String?,
        couponOffer: m['coupon_offer'] as String?,
      );
}

class ChatMessageItem {
  const ChatMessageItem({
    required this.id,
    required this.senderId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String body;
  final DateTime createdAt;

  factory ChatMessageItem.fromMap(Map<String, dynamic> m) => ChatMessageItem(
        id: m['id'] as String,
        senderId: m['sender_id'] as String,
        body: m['body'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

class MyMeetupItem {
  const MyMeetupItem({
    required this.tab,
    required this.meetupId,
    required this.vibe,
    required this.sizePerGender,
    required this.startsAt,
    required this.venueName,
    this.spotName,
    required this.seatState,
    required this.meetupStatus,
    required this.isHost,
    this.payBy,
    required this.confirmedTotal,
    required this.pendingRequests,
    required this.matchCount,
  });

  final String tab; // upcoming | hosting | waitlist | past
  final String meetupId;
  final String vibe;
  final int sizePerGender;
  final DateTime startsAt;
  final String venueName;
  final String? spotName;
  final String seatState;
  final String meetupStatus;
  final bool isHost;
  final DateTime? payBy;
  final int confirmedTotal;
  final int pendingRequests;
  final int matchCount;

  String get sizeLabel => '$sizePerGender+$sizePerGender';
  int get totalSeats => sizePerGender * 2;

  factory MyMeetupItem.fromMap(Map<String, dynamic> m) => MyMeetupItem(
        tab: m['tab'] as String? ?? 'upcoming',
        meetupId: m['meetup_id'] as String,
        vibe: m['vibe'] as String? ?? 'Meetup',
        sizePerGender: m['size_per_gender'] as int? ?? 1,
        startsAt: DateTime.parse(m['starts_at'] as String),
        venueName: m['venue_name'] as String? ?? '',
        spotName: m['spot_name'] as String?,
        seatState: m['seat_state'] as String? ?? 'requested',
        meetupStatus: m['meetup_status'] as String? ?? 'open',
        isHost: m['is_host'] as bool? ?? false,
        payBy: m['pay_by'] != null ? DateTime.parse(m['pay_by'] as String) : null,
        confirmedTotal: m['confirmed_total'] as int? ?? 0,
        pendingRequests: m['pending_requests'] as int? ?? 0,
        matchCount: m['match_count'] as int? ?? 0,
      );
}

class ProfilePromptEntry {
  const ProfilePromptEntry({
    required this.promptId,
    required this.question,
    required this.answer,
  });

  final int promptId;
  final String question;
  final String answer;
}

class FullProfileData {
  const FullProfileData({
    required this.firstName,
    required this.maskedName,
    required this.age,
    required this.verified,
    required this.intent,
    required this.languages,
    required this.hostScore,
    required this.homeArea,
    required this.jobTitle,
    required this.heightCm,
    required this.diet,
    required this.drinks,
    required this.smokes,
    required this.vibes,
    required this.interests,
    required this.prompts,
    required this.spots,
    required this.photoCount,
  });

  final String firstName;
  final String maskedName;
  final int age;
  final bool verified;
  final String intent;
  final List<String> languages;
  final double? hostScore;
  final String? homeArea;
  final String? jobTitle;
  final int? heightCm;
  final String? diet;
  final String? drinks;
  final String? smokes;
  final List<String> vibes;
  final List<String> interests;
  final List<ProfilePromptEntry> prompts;
  final List<String> spots;
  final int photoCount;

  int get completenessPercent {
    var score = 40;
    if (verified) score += 15;
    if (photoCount >= 2) score += 15;
    if (prompts.isNotEmpty) score += 15;
    if (jobTitle != null && jobTitle!.isNotEmpty) score += 15;
    return score.clamp(0, 100);
  }
}

abstract class PostRepository {
  String get currentUserId;
  Future<ChatHeader> loadChatHeader(String matchId);
  Future<List<ChatMessageItem>> loadMessages(String matchId);
  Future<void> sendMessage(String matchId, String body);
  RealtimeChannel? subscribeMessages(String matchId, void Function() onChange);

  Future<List<MyMeetupItem>> loadMyMeetups();
  Future<FullProfileData> loadMyFullProfile();
  Future<void> updateProfileDetails({
    String? jobTitle,
    int? heightCm,
    String? diet,
    String? drinks,
    String? smokes,
    String? homeArea,
  });
  Future<List<Vibe>> loadAvailableVibes();
  Future<List<Interest>> loadAvailableInterests();
  Future<List<({int id, String text})>> loadAvailablePrompts();
  Future<void> updateMyVibes(Set<int> vibeIds);
  Future<void> updateMyInterests(Set<int> interestIds);
  Future<void> saveMyPrompt(int promptId, String answer);
}

class RepoPostRepository implements PostRepository {
  RepoPostRepository(this._repo);

  final CoopleRepo _repo;

  @override
  String get currentUserId => _repo.uid ?? '';

  @override
  Future<ChatHeader> loadChatHeader(String matchId) async {
    final rows = await _repo.db
        .rpc('match_chat_header', params: {'p_match_id': matchId}) as List;
    if (rows.isEmpty) {
      throw StateError('Match not found');
    }
    return ChatHeader.fromMap(rows.first as Map<String, dynamic>);
  }

  @override
  Future<List<ChatMessageItem>> loadMessages(String matchId) async {
    final rows = await _repo.db
        .from('messages')
        .select('id, sender_id, body, created_at')
        .eq('match_id', matchId)
        .order('created_at') as List;
    return rows
        .map((e) => ChatMessageItem.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> sendMessage(String matchId, String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    await _repo.db.from('messages').insert({
      'match_id': matchId,
      'sender_id': currentUserId,
      'body': trimmed,
    });
  }

  @override
  RealtimeChannel? subscribeMessages(String matchId, void Function() onChange) {
    return _repo.db
        .channel('chat:$matchId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'match_id',
            value: matchId,
          ),
          callback: (_) => onChange(),
        )
        .subscribe();
  }

  @override
  Future<List<MyMeetupItem>> loadMyMeetups() async {
    final rows = await _repo.db.rpc('my_meetups') as List;
    return rows
        .map((e) => MyMeetupItem.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FullProfileData> loadMyFullProfile() async {
    final uid = currentUserId;
    final profile = await _repo.myProfile();
    if (profile == null) {
      throw StateError('Profile not created yet');
    }
    final dob = DateTime.parse(profile['dob'] as String);
    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }

    final vibesRes = await _repo.db
        .from('user_vibes')
        .select('vibes(name)')
        .eq('user_id', uid) as List;
    final interestsRes = await _repo.db
        .from('user_interests')
        .select('interests(name)')
        .eq('user_id', uid) as List;
    final promptsRes = await _repo.db
        .from('profile_prompts')
        .select('prompt_id, answer, prompts(text)')
        .eq('user_id', uid) as List;
    final spotsRes = await _repo.db
        .from('favourite_spots')
        .select('venues(name)')
        .eq('user_id', uid) as List;
    final photosRes =
        await _repo.db.from('photos').select('id').eq('user_id', uid) as List;

    final firstName = profile['first_name'] as String;
    final masked = firstName.length <= 3
        ? '${firstName.substring(0, 1)}***'
        : '${firstName.substring(0, 3)}***';

    return FullProfileData(
      firstName: firstName,
      maskedName: masked,
      age: age,
      verified: profile['verified_at'] != null,
      intent: profile['intent'] as String? ?? 'not_sure',
      languages: ((profile['languages'] as List?) ?? []).cast<String>(),
      hostScore: (profile['host_score'] as num?)?.toDouble(),
      homeArea: profile['home_area'] as String?,
      jobTitle: profile['job_title'] as String?,
      heightCm: profile['height_cm'] as int?,
      diet: profile['diet'] as String?,
      drinks: profile['drinks'] as String?,
      smokes: profile['smokes'] as String?,
      vibes: vibesRes
          .map((r) => (r['vibes'] as Map<String, dynamic>?)?['name'] as String?)
          .whereType<String>()
          .toList(),
      interests: interestsRes
          .map(
            (r) =>
                (r['interests'] as Map<String, dynamic>?)?['name'] as String?,
          )
          .whereType<String>()
          .toList(),
      prompts: promptsRes
          .map(
            (r) => ProfilePromptEntry(
              promptId: r['prompt_id'] as int,
              question:
                  (r['prompts'] as Map<String, dynamic>?)?['text']
                          as String? ??
                      '',
              answer: r['answer'] as String,
            ),
          )
          .toList(),
      spots: spotsRes
          .map(
            (r) => (r['venues'] as Map<String, dynamic>?)?['name'] as String?,
          )
          .whereType<String>()
          .toList(),
      photoCount: photosRes.length,
    );
  }

  @override
  Future<void> updateProfileDetails({
    String? jobTitle,
    int? heightCm,
    String? diet,
    String? drinks,
    String? smokes,
    String? homeArea,
  }) =>
      _repo.db.rpc('update_my_profile', params: {
        'p_job_title': jobTitle,
        'p_height_cm': heightCm,
        'p_diet': diet,
        'p_drinks': drinks,
        'p_smokes': smokes,
        'p_home_area': homeArea,
      });

  @override
  Future<List<Vibe>> loadAvailableVibes() => _repo.vibes();

  @override
  Future<List<Interest>> loadAvailableInterests() => _repo.interests();

  @override
  Future<List<({int id, String text})>> loadAvailablePrompts() async {
    final rows = await _repo.db
        .from('prompts')
        .select('id, text')
        .eq('active', true)
        .order('id') as List;
    return rows
        .map((e) => (
              id: e['id'] as int,
              text: e['text'] as String,
            ))
        .toList();
  }

  @override
  Future<void> updateMyVibes(Set<int> vibeIds) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;
    await _repo.db.from('user_vibes').delete().eq('user_id', uid);
    if (vibeIds.isNotEmpty) {
      await _repo.db.from('user_vibes').insert([
        for (final id in vibeIds) {'user_id': uid, 'vibe_id': id},
      ]);
    }
  }

  @override
  Future<void> updateMyInterests(Set<int> interestIds) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;
    await _repo.db.from('user_interests').delete().eq('user_id', uid);
    if (interestIds.isNotEmpty) {
      await _repo.db.from('user_interests').insert([
        for (final id in interestIds) {'user_id': uid, 'interest_id': id},
      ]);
    }
  }

  @override
  Future<void> saveMyPrompt(int promptId, String answer) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;
    final trimmed = answer.trim();
    if (trimmed.isEmpty) return;
    await _repo.db.from('profile_prompts').upsert({
      'user_id': uid,
      'prompt_id': promptId,
      'answer': trimmed,
    });
  }
}

class PreviewPostRepository implements PostRepository {
  @override
  String get currentUserId => 'user-123';

  final Map<String, List<ChatMessageItem>> _chats = {
    'match-1': [
      ChatMessageItem(
        id: 'm1',
        senderId: 'u-rahul',
        body: 'That walk was fun. You were right about the chai stall.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      ChatMessageItem(
        id: 'm2',
        senderId: 'user-123',
        body: 'Told you! Same time next Sunday?',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      ChatMessageItem(
        id: 'm3',
        senderId: 'u-rahul',
        body: 'Only if we race to the lighthouse this time.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
    ],
  };

  String? _jobTitle = 'UX designer';
  int? _heightCm = 163;
  String? _diet = 'Non-veg';
  String? _drinks = 'No';
  String? _smokes = 'No';
  String? _homeArea = 'Beach Road';

  @override
  Future<ChatHeader> loadChatHeader(String matchId) async => ChatHeader(
        matchId: matchId,
        meetupId: 'm-grp-1',
        otherUserId: 'u-rahul',
        otherFirstName: 'Rahul',
        otherAge: 29,
        vibe: 'Sunrise walk',
        venueName: 'Calicut Beach',
        startsAt: DateTime.now().subtract(const Duration(hours: 3)),
        couponCode: 'COOP-7K2N9A',
        couponOffer: '[OFFER] off your next coffee for two',
      );

  @override
  Future<List<ChatMessageItem>> loadMessages(String matchId) async =>
      List.unmodifiable(_chats[matchId] ?? const []);

  @override
  Future<void> sendMessage(String matchId, String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    final list = List<ChatMessageItem>.from(_chats[matchId] ?? const []);
    list.add(
      ChatMessageItem(
        id: 'msg-${list.length + 1}',
        senderId: currentUserId,
        body: trimmed,
        createdAt: DateTime.now(),
      ),
    );
    _chats[matchId] = list;
  }

  @override
  RealtimeChannel? subscribeMessages(String matchId, void Function() onChange) =>
      null;

  @override
  Future<List<MyMeetupItem>> loadMyMeetups() async {
    final now = DateTime.now();
    return [
      MyMeetupItem(
        tab: 'upcoming',
        meetupId: 'm-open-1',
        vibe: 'Coffee meetup',
        sizePerGender: 1,
        startsAt: now.add(const Duration(days: 1, hours: 3)),
        venueName: '[Partner cafe], Beach Road',
        spotName: 'Table by front window',
        seatState: 'approved',
        meetupStatus: 'open',
        isHost: false,
        payBy: now.add(const Duration(minutes: 12)),
        confirmedTotal: 1,
        pendingRequests: 0,
        matchCount: 0,
      ),
      MyMeetupItem(
        tab: 'upcoming',
        meetupId: 'm-walk-1',
        vibe: 'Morning walk',
        sizePerGender: 3,
        startsAt: now.add(const Duration(days: 2)),
        venueName: 'Calicut Beach',
        spotName: 'Lighthouse gate',
        seatState: 'confirmed',
        meetupStatus: 'full',
        isHost: false,
        confirmedTotal: 6,
        pendingRequests: 0,
        matchCount: 0,
      ),
      MyMeetupItem(
        tab: 'hosting',
        meetupId: 'host-grp-1',
        vibe: 'Board games',
        sizePerGender: 2,
        startsAt: now.add(const Duration(days: 1, hours: 5)),
        venueName: '[Partner cafe], Beach Road',
        seatState: 'confirmed',
        meetupStatus: 'open',
        isHost: true,
        confirmedTotal: 3,
        pendingRequests: 2,
        matchCount: 0,
      ),
      MyMeetupItem(
        tab: 'waitlist',
        meetupId: 'm-wait-1',
        vibe: 'Weekend party',
        sizePerGender: 5,
        startsAt: now.add(const Duration(days: 3)),
        venueName: '[Partner lounge], Beach Road',
        seatState: 'waitlisted',
        meetupStatus: 'full',
        isHost: false,
        confirmedTotal: 10,
        pendingRequests: 0,
        matchCount: 0,
      ),
      MyMeetupItem(
        tab: 'past',
        meetupId: 'm-past-1',
        vibe: 'Morning walk',
        sizePerGender: 3,
        startsAt: now.subtract(const Duration(days: 4)),
        venueName: 'Calicut Beach',
        seatState: 'confirmed',
        meetupStatus: 'done',
        isHost: false,
        confirmedTotal: 6,
        pendingRequests: 0,
        matchCount: 1,
      ),
    ];
  }

  List<String> _vibes = [
    'Coffee meetup',
    'Morning walk',
    'Sunday brunch',
    'Board games',
    'Beach sunset',
  ];
  List<String> _interests = [
    'Malabar biryani',
    'Photography',
    'Malayalam cinema',
    'Wayanad',
  ];
  List<ProfilePromptEntry> _prompts = [
    const ProfilePromptEntry(
      promptId: 1,
      question: 'My perfect Sunday in Calicut…',
      answer:
          'Sunrise at the beach, biryani by noon, a long nap, then sulaimani with friends.',
    ),
  ];

  @override
  Future<FullProfileData> loadMyFullProfile() async => FullProfileData(
        firstName: 'Neha',
        maskedName: 'Neh***',
        age: 25,
        verified: true,
        intent: 'dating',
        languages: const ['Malayalam', 'English'],
        hostScore: 4.8,
        homeArea: _homeArea,
        jobTitle: _jobTitle,
        heightCm: _heightCm,
        diet: _diet,
        drinks: _drinks,
        smokes: _smokes,
        vibes: _vibes,
        interests: _interests,
        prompts: _prompts,
        spots: const ['Calicut Beach', 'Cafes on Beach Road'],
        photoCount: 2,
      );

  @override
  Future<void> updateProfileDetails({
    String? jobTitle,
    int? heightCm,
    String? diet,
    String? drinks,
    String? smokes,
    String? homeArea,
  }) async {
    _jobTitle = jobTitle ?? _jobTitle;
    _heightCm = heightCm ?? _heightCm;
    _diet = diet ?? _diet;
    _drinks = drinks ?? _drinks;
    _smokes = smokes ?? _smokes;
    _homeArea = homeArea ?? _homeArea;
  }

  @override
  Future<List<Vibe>> loadAvailableVibes() async => [
        Vibe(1, 'Coffee meetup', 1, 3),
        Vibe(2, 'Morning walk', 1, 5),
        Vibe(3, 'Football', 3, 5),
        Vibe(4, 'Sunday brunch', 1, 4),
        Vibe(5, 'Board games', 2, 4),
        Vibe(6, 'Beach sunset', 1, 5),
      ];

  @override
  Future<List<Interest>> loadAvailableInterests() async => [
        Interest(1, 'food', 'Malabar biryani'),
        Interest(2, 'hobbies', 'Photography'),
        Interest(3, 'movies', 'Malayalam cinema'),
        Interest(4, 'travel', 'Wayanad'),
      ];

  @override
  Future<List<({int id, String text})>> loadAvailablePrompts() async => const [
        (id: 1, text: 'My perfect Sunday in Calicut…'),
        (id: 2, text: "I'll pick the cafe if you…"),
      ];

  @override
  Future<void> updateMyVibes(Set<int> vibeIds) async {
    final all = await loadAvailableVibes();
    _vibes = all.where((v) => vibeIds.contains(v.id)).map((v) => v.name).toList();
  }

  @override
  Future<void> updateMyInterests(Set<int> interestIds) async {
    final all = await loadAvailableInterests();
    _interests =
        all.where((i) => interestIds.contains(i.id)).map((i) => i.name).toList();
  }

  @override
  Future<void> saveMyPrompt(int promptId, String answer) async {
    final all = await loadAvailablePrompts();
    final q = all.firstWhere((p) => p.id == promptId, orElse: () => all.first);
    _prompts = [
      ..._prompts.where((p) => p.promptId != promptId),
      ProfilePromptEntry(promptId: promptId, question: q.text, answer: answer),
    ];
  }
}

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewPostRepository();
  return RepoPostRepository(repo);
});
