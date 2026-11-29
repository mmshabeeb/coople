import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/theme.dart';
import '../../app/ui.dart';
import '../../data/models.dart';
import '../../data/repo.dart';
import '../../services/location_service.dart';
import '../../services/proximity_service.dart';
import '../../services/voice_service.dart';

/// At the venue: arrival -> Tap & Talk (photos, voice) -> We've met -> talk timer
/// -> Connect or Pass -> results after leaving.
enum Phase { travelling, talk, waitingMet, timer, decide, saved, results }

class TapTalkScreen extends ConsumerStatefulWidget {
  const TapTalkScreen({super.key, required this.meetupId});
  final String meetupId;
  @override
  ConsumerState<TapTalkScreen> createState() => _TapTalkScreenState();
}

class _TapTalkScreenState extends ConsumerState<TapTalkScreen> {
  final proximity = ProximityService();
  final voice = VoiceService();
  Phase phase = Phase.travelling;
  String? myGender;
  List<ArrivedMember> members = [];
  Map<String, Closeness> closeness = {};
  final Map<String, bool> connectWith = {}; // userId -> connect?
  int secondsLeft = 0;
  bool allMet = false, talking = false, left = false, busy = false;
  List<MeetResult> results = [];

  StreamSubscription? _posSub, _closeSub;
  Timer? _poll, _tick, _rotate;

  CoopleRepo get repo => ref.read(repoProvider);
  String get id => widget.meetupId;

  @override
  void initState() {
    super.initState();
    repo.myProfile().then((p) => myGender = p?['gender'] as String?);
    _closeSub = proximity.closeness.listen((c) => setState(() => closeness = c));
    _posSub = LocationService.watch().listen(_onPosition);
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _closeSub?.cancel();
    _poll?.cancel();
    _tick?.cancel();
    _rotate?.cancel();
    proximity.dispose();
    voice.leave();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  // ---------------- location ----------------
  Future<void> _onPosition(dynamic p) async {
    if (phase == Phase.travelling) {
      await _guard(() async {
        if (await repo.recordArrival(id, p.latitude, p.longitude)) await _onArrived();
      });
    } else if (!left && (phase == Phase.decide || phase == Phase.saved)) {
      final inside = await repo.db.rpc('inside_venue', params: {'p_meetup': id, 'p_lat': p.latitude, 'p_lng': p.longitude});
      if (inside == false) {
        left = true;
        await _guard(() => repo.recordLeave(id)); // releases results
        _pollResults();
      }
    }
  }

  // ---------------- arrival + Tap & Talk ----------------
  Future<void> _onArrived() async {
    setState(() => phase = Phase.talk);
    await _broadcastToken();
    _rotate = Timer.periodic(const Duration(minutes: 9), (_) => _broadcastToken());
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => _refreshMembers());
    await _refreshMembers();
    await _guard(() async {
      final v = await repo.voiceToken(id);
      await voice.join(v.url, v.token);
    });
  }

  Future<void> _broadcastToken() => _guard(() async => proximity.advertise(await repo.issueToken(id, 'ble')));

  Future<void> _refreshMembers() => _guard(() async {
        final m = await repo.arrivedMembers(id);
        if (!mounted) return;
        setState(() => members = m);
        await proximity.scanFor(m.map((x) => x.bleToken).whereType<String>().toList());
      });

  // ---------------- We've met ----------------
  Future<void> _tapMet({String? qrToken}) async {
    setState(() => busy = true);
    await _guard(() async {
      // Prefer a Bluetooth proof: a member's token heard "very close" for 3 seconds.
      final heard = members.map((m) => m.bleToken).whereType<String>().where(proximity.steadyVeryClose).toList();
      final bleToken = heard.isEmpty ? null : heard.first;
      final token = qrToken ?? bleToken;
      if (token == null && phase == Phase.talk) {
        await _showQr();
        return;
      }
      final checkedIn = await repo.tapMet(id, otherToken: token);
      if (checkedIn) {
        await _startTimer();
      } else {
        setState(() => phase = Phase.waitingMet);
        _poll?.cancel();
        _poll = Timer.periodic(const Duration(seconds: 3), (_) async {
          if (await repo.tapMet(id)) await _startTimer();
        });
      }
    });
    if (mounted) setState(() => busy = false);
  }

  Future<void> _showQr() async {
    final myQr = await repo.issueToken(id, 'qr');
    if (!mounted) return;
    await showModalBottomSheet(
      context: context, backgroundColor: C.bg, isScrollControlled: true,
      builder: (sheet) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text("Bluetooth couldn't confirm", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text('Let them scan your code, or scan theirs.', style: TextStyle(color: C.muted)),
          const SizedBox(height: 16),
          Container(color: C.text, padding: const EdgeInsets.all(12), child: QrImageView(data: myQr, size: 200)),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              Navigator.pop(sheet);
              final scanned = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const _ScanPage()));
              if (scanned != null) await _tapMet(qrToken: scanned);
            },
            child: const Text('Scan their code instead'),
          ),
        ]),
      )),
    );
    // Showing my code also counts as my tap: the scanner's tap pairs us.
    await _guard(() async {
      if (await repo.tapMet(id)) await _startTimer();
    });
  }

  // ---------------- talk timer ----------------
  Future<void> _startTimer() async {
    _poll?.cancel();
    await proximity.stop();
    await voice.leave();
    setState(() => phase = Phase.timer);
    Future<void> syncTimer() => _guard(() async {
          final t = await repo.talkTimer(id);
          if (!mounted) return;
          setState(() {
            allMet = t?.startedAt != null;
            if (allMet) secondsLeft = t!.secondsLeft;
          });
          if (allMet && secondsLeft == 0) _openDecisions();
        });
    await syncTimer();
    _poll = Timer.periodic(const Duration(seconds: 10), (_) => syncTimer());
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!allMet || secondsLeft <= 0) return;
      setState(() => secondsLeft--);
      if (secondsLeft == 0) _openDecisions();
    });
  }

  Future<void> _openDecisions() async {
    _poll?.cancel();
    _tick?.cancel();
    await _refreshMembers();
    setState(() => phase = Phase.decide);
  }

  List<ArrivedMember> get _candidates => members.where((m) => m.met && m.gender != myGender).toList();

  Future<void> _saveDecisions() async {
    setState(() => busy = true);
    await _guard(() async {
      for (final m in _candidates) {
        await repo.decide(id, m.userId, connectWith[m.userId] ?? false); // not picked = pass
      }
      setState(() => phase = Phase.saved);
      _pollResults();
    });
    if (mounted) setState(() => busy = false);
  }

  void _pollResults() {
    _poll?.cancel();
    Future<void> check() => _guard(() async {
          final r = await repo.results(id);
          if (!mounted || r.isEmpty || r.first.status == 'pending') return;
          _poll?.cancel();
          setState(() {
            results = r;
            phase = Phase.results;
          });
        });
    check();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => check());
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tap & Talk'),
        actions: [
          IconButton(
            tooltip: 'Report', icon: const Icon(Icons.flag_outlined, color: C.peach),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report flow: sends this meetup to the safety team'))),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: switch (phase) {
            Phase.travelling => _center(t, 'Head to the meeting spot',
                'Tap & Talk opens when you are within 150 m of the venue. Keep Coople open.'),
            Phase.talk => _talk(t),
            Phase.waitingMet => _center(t, 'Waiting for them to tap', 'Bluetooth is checking your phones are close.',
                extra: OutlinedButton(onPressed: _showQr, child: const Text('Use QR instead'))),
            Phase.timer => _timer(t),
            Phase.decide => _decide(t),
            Phase.saved => _center(t, 'Choice saved',
                'Results arrive when you leave the venue, or in 1 hour. You can change your mind until then.',
                extra: OutlinedButton(onPressed: () => setState(() => phase = Phase.decide), child: const Text('Change my choice'))),
            Phase.results => _results(t),
          },
        ),
      ),
    );
  }

  Widget _center(TextTheme t, String title, String body, {Widget? extra}) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: t.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(color: C.muted), textAlign: TextAlign.center),
          if (extra != null) ...[const SizedBox(height: 16), extra],
        ]),
      );

  Widget _talk(TextTheme t) {
    String label(String? token) => switch (token == null ? null : closeness[token]) {
          Closeness.veryClose => 'Very close',
          Closeness.nearby => 'Nearby',
          _ => 'Searching',
        };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(members.isEmpty ? "You're here. Waiting for others" : 'Find each other', style: t.headlineMedium),
      const SizedBox(height: 12),
      SizedBox(
        height: 200,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final m in members)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(children: [
                Container(
                  width: 140, height: 150,
                  decoration: BoxDecoration(
                    color: C.surface, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: m.gender == 'woman' ? C.peach : C.lavender, width: 3),
                  ),
                  alignment: Alignment.center,
                  // TODO: signed photo URL from a `photo-url` edge function (photos bucket is private)
                  child: Text(m.name.substring(0, 1), style: t.headlineMedium?.copyWith(fontSize: 40)),
                ),
                const SizedBox(height: 6),
                Text('${m.name}, ${m.age}', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(label(m.bleToken), style: const TextStyle(color: C.green, fontSize: 12)),
              ]),
            ),
        ]),
      ),
      const Spacer(),
      Center(
        child: Listener(
          onPointerDown: (_) {
            setState(() => talking = true);
            voice.startTalking(onCapped: () {
              if (mounted) setState(() => talking = false);
            });
          },
          onPointerUp: (_) { setState(() => talking = false); voice.stopTalking(); },
          onPointerCancel: (_) { setState(() => talking = false); voice.stopTalking(); },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 110, height: 110,
            decoration: BoxDecoration(shape: BoxShape.circle, color: talking ? C.green : C.pink),
            child: const Icon(Icons.mic, size: 42, color: C.bg),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(talking ? 'Talking… let go to send' : 'Hold to talk', textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      const Text('Voice only · 20 sec per message · not recorded', textAlign: TextAlign.center,
          style: TextStyle(color: C.muted, fontSize: 12)),
      const Spacer(),
      FilledButton(onPressed: busy ? null : () => _tapMet(), child: const Text("We've met")),
    ]);
  }

  Widget _timer(TextTheme t) {
    final mm = secondsLeft ~/ 60, ss = (secondsLeft % 60).toString().padLeft(2, '0');
    return _center(t, allMet ? 'Enjoy the conversation' : 'Waiting for everyone to tap',
        allMet ? 'Phones down. Connect or Pass opens at 0:00. The meetup carries on after.' : 'The timer starts once everyone has met.',
        extra: allMet ? Text('$mm:$ss', style: t.headlineMedium?.copyWith(fontSize: 64, fontWeight: FontWeight.w700)) : null);
  }

  Widget _decide(TextTheme t) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Connect or Pass', style: t.headlineMedium),
        const SizedBox(height: 6),
        const Text("Only you see this. They find out only if it's mutual, after you've both left.",
            style: TextStyle(color: C.muted)),
        const SizedBox(height: 16),
        for (final m in _candidates)
          SwitchListTile(
            value: connectWith[m.userId] ?? false,
            onChanged: (v) => setState(() => connectWith[m.userId] = v),
            title: Text('${m.name}, ${m.age}'),
            subtitle: Text((connectWith[m.userId] ?? false) ? 'Connect' : 'Pass'),
          ),
        const Spacer(),
        FilledButton(onPressed: busy || _candidates.isEmpty ? null : _saveDecisions, child: const Text('Save my choices')),
      ]);

  Widget _results(TextTheme t) {
    final matches = results.where((r) => r.status == 'match').toList();
    if (matches.isEmpty) {
      return _center(t, 'No match this time', 'Thanks for showing up. Rate the meetup to keep Coople safe and fun.',
          extra: FilledButton(onPressed: () => context.go('/'), child: const Text('Find another meetup')));
    }
    return ListView(children: [
      Text("It's a Coople", style: t.headlineMedium?.copyWith(color: C.pink, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      for (final m in matches)
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('You and ${m.otherFirstName} both connected', style: const TextStyle(fontWeight: FontWeight.w600)),
            if (m.couponCode != null) ...[
              const SizedBox(height: 10),
              Text(m.couponOffer ?? '', style: const TextStyle(color: C.peach)),
              Text('Code ${m.couponCode} · both must check in to use', style: const TextStyle(color: C.muted, fontSize: 12)),
            ],
            // TODO: open chat for m.matchId
          ]),
        )),
    ]);
  }
}

class _ScanPage extends StatelessWidget {
  const _ScanPage();
  @override
  Widget build(BuildContext context) {
    var done = false;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan their code')),
      body: MobileScanner(onDetect: (capture) {
        final v = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
        if (v != null && !done) {
          done = true;
          Navigator.pop(context, v);
        }
      }),
    );
  }
}
