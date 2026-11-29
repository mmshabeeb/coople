import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../../services/location_service.dart';
import '../../../services/proximity_service.dart';
import '../../../services/voice_service.dart';
import '../../meetup/data/meetup_repository.dart';
import '../data/venue_repository.dart';

enum _OneStage { talk, wait, timer, decide, sent, match, noMatch }

class TapTalkScreen extends ConsumerStatefulWidget {
  const TapTalkScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<TapTalkScreen> createState() => _TapTalkScreenState();
}

class _TapTalkScreenState extends ConsumerState<TapTalkScreen> {
  final _proximity = ProximityService();
  final _voice = VoiceService();

  MeetupDetail? _detail;
  List<ArrivedMember> _arrived = const [];
  final Map<String, String> _signedUrls = {};
  Map<String, Closeness> _closeness = const {};
  StreamSubscription<Map<String, Closeness>>? _bleSub;

  _OneStage _stage = _OneStage.talk;
  bool _loading = true;
  bool _talking = false;
  bool _busy = false;
  int _secondsLeft = 300;
  Timer? _countdown;
  String? _choiceLabel;
  MeetResult? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _bleSub = _proximity.closeness.listen((map) {
      if (mounted) setState(() => _closeness = map);
    });
    _initVenue();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _bleSub?.cancel();
    _proximity.dispose();
    _voice.leave();
    super.dispose();
  }

  Future<void> _initVenue() async {
    try {
      final meetupRepo = ref.read(meetupRepositoryProvider);
      final venueRepo = ref.read(venueRepositoryProvider);
      final results = await Future.wait([
        meetupRepo.loadMeetupDetail(widget.meetupId),
        venueRepo.arrivedMembers(widget.meetupId),
      ]);
      final detail = results[0] as MeetupDetail?;
      final arrived = results[1] as List<ArrivedMember>;

      if (!mounted) return;
      setState(() {
        _detail = detail;
        _arrived = arrived;
        _secondsLeft = (detail?.talkMinutes ?? 5) * 60;
        _loading = false;
      });

      // Best-effort BLE, LiveKit & private photos in background so UI opens immediately
      unawaited(() async {
        try {
          final myBle = await venueRepo.issueToken(widget.meetupId, 'ble');
          await _proximity.advertise(myBle);
          final tokens = arrived
              .map((a) => a.bleToken)
              .whereType<String>()
              .toList();
          await _proximity.scanFor(tokens);
        } catch (_) {}
      }());

      unawaited(() async {
        try {
          final vt = await venueRepo.voiceToken(widget.meetupId);
          await _voice.join(vt.url, vt.token);
        } catch (_) {}
      }());

      for (final a in arrived) {
        if (a.photoPath != null) {
          final url = await venueRepo.signedPhotoUrl(a.userId, a.photoPath!);
          if (url != null && mounted) {
            setState(() => _signedUrls[a.userId] = url);
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = formatAppError(e);
        _loading = false;
      });
    }
  }

  Future<void> _startTalk() async {
    setState(() => _talking = true);
    try {
      await _voice.startTalking(
        onCapped: () {
          if (mounted) setState(() => _talking = false);
        },
      );
    } catch (_) {}
  }

  Future<void> _stopTalk() async {
    if (_talking) {
      setState(() => _talking = false);
    }
    try {
      await _voice.stopTalking();
    } catch (_) {}
  }

  Future<void> _onWeveMet() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final venueRepo = ref.read(venueRepositoryProvider);
      String? bleToken;
      for (final m in _arrived) {
        final tok = m.bleToken;
        if (tok != null && _proximity.steadyVeryClose(tok)) {
          bleToken = tok;
          break;
        }
      }
      final checkedIn =
          await venueRepo.tapMet(widget.meetupId, otherToken: bleToken);
      unawaited(_voice.leave().catchError((_) {}));
      unawaited(_proximity.stop().catchError((_) {}));

      if (!mounted) return;
      if (!(_detail?.isOneOnOne ?? true)) {
        context.go('/meetup/${widget.meetupId}/timer');
        return;
      }

      if (checkedIn) {
        final timer = await venueRepo.talkTimer(widget.meetupId);
        _startLocalCountdown(timer?.secondsLeft ?? 300);
      } else {
        setState(() => _stage = _OneStage.wait);
      }
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startLocalCountdown(int seconds) {
    _countdown?.cancel();
    setState(() {
      _secondsLeft = seconds;
      _stage = _OneStage.timer;
    });
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _secondsLeft = 0;
          _stage = _OneStage.decide;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _openQrFallback() async {
    final venueRepo = ref.read(venueRepositoryProvider);
    String qrToken = '';
    try {
      qrToken = await venueRepo.issueToken(widget.meetupId, 'qr');
    } catch (e) {
      setState(() => _error = formatAppError(e));
      return;
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CoopleColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'QR check-in (expires in 2 min)',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CoopleColors.text,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: qrToken,
                size: 160,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 160,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: MobileScanner(
                  onDetect: (capture) async {
                    final code = capture.barcodes.firstOrNull?.rawValue;
                    if (code == null || code.isEmpty) return;
                    Navigator.of(ctx).pop();
                    final ok = await venueRepo.tapMet(
                      widget.meetupId,
                      otherToken: code,
                    );
                    if (!mounted) return;
                    if (!(_detail?.isOneOnOne ?? true)) {
                      context.go('/meetup/${widget.meetupId}/timer');
                    } else if (ok) {
                      _startLocalCountdown(300);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _decide(bool connect) async {
    if (_arrived.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(venueRepositoryProvider)
          .setDecision(widget.meetupId, _arrived.first.userId, connect);
      if (!mounted) return;
      setState(() {
        _choiceLabel = connect ? 'Connect' : 'Pass';
        _stage = _OneStage.sent;
      });
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkLeaveAndResults() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final venueRepo = ref.read(venueRepositoryProvider);
      final pos = await LocationService.current();
      final stillInside =
          await venueRepo.insideVenue(widget.meetupId, pos.lat, pos.lng);
      if (!stillInside) {
        await venueRepo.recordLeave(widget.meetupId);
      } else {
        await venueRepo.recordLeave(widget.meetupId);
      }
      final res = await venueRepo.results(widget.meetupId);
      if (!mounted) return;
      if (res.isEmpty || res.first.status == 'pending') {
        setState(() {
          _error = 'Results release after both leave the venue or in 1 hour.';
        });
      } else if (res.first.status == 'match') {
        setState(() {
          _result = res.first;
          _stage = _OneStage.match;
        });
      } else {
        setState(() => _stage = _OneStage.noMatch);
      }
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _closenessText(String? bleToken) {
    if (bleToken == null) return 'Nearby';
    return switch (_closeness[bleToken]) {
      Closeness.veryClose => 'Very close',
      Closeness.nearby => 'Nearby',
      Closeness.far => 'Far',
      null => 'Scanning…',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: CoopleColors.pink),
        ),
      );
    }

    final d = _detail;
    final isGroup = !(d?.isOneOnOne ?? true);
    final stageIndex = switch (_stage) {
      _OneStage.talk => 0,
      _OneStage.wait => 1,
      _OneStage.timer => 2,
      _OneStage.decide => 3,
      _OneStage.sent || _OneStage.match || _OneStage.noMatch => 4,
    };
    final mm = _secondsLeft ~/ 60;
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CoopleBackButton(
                    size: 44,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${(d?.vibe ?? 'Meetup').toUpperCase()} · ${d?.sizeLabel ?? '1+1'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CoopleColors.peach,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/safety'),
                    child: const Text(
                      'Report',
                      style: TextStyle(color: CoopleColors.peach),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!isGroup)
                CoopleProgressBars(activeStep: stageIndex + 1, totalSteps: 5),
              const SizedBox(height: 14),
              if (_error != null) ...[
                CoopleErrorBanner(message: _error!),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: switch (_stage) {
                  _OneStage.talk => _buildTalkStage(theme, d, isGroup),
                  _OneStage.wait => _buildWaitStage(theme),
                  _OneStage.timer => _buildTimerStage(theme, mm, ss),
                  _OneStage.decide => _buildDecideStage(theme),
                  _OneStage.sent => _buildSentStage(theme),
                  _OneStage.match => _buildMatchStage(theme),
                  _OneStage.noMatch => _buildNoMatchStage(theme),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTalkStage(ThemeData theme, MeetupDetail? d, bool isGroup) {
    final partner = _arrived.isNotEmpty ? _arrived.first : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: CoopleColors.greenBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            isGroup
                ? '${_arrived.length} arrived · Tap & Talk open'
                : '${partner?.name ?? 'Member'} has arrived · ${_closenessText(partner?.bleToken)}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: CoopleColors.green,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isGroup ? 'Find your group' : 'Find each other',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 14),
        if (!isGroup)
          Row(
            children: [
              Expanded(
                child: _PhotoTile(
                  name: partner != null ? '${partner.name}, ${partner.age}' : 'Waiting',
                  sub: 'Verified photo',
                  color: const Color(0xFF7A4A5E),
                  ring: CoopleColors.peach,
                  signedUrl: partner != null ? _signedUrls[partner.userId] : null,
                  initial: partner?.name.substring(0, 1).toUpperCase() ?? '?',
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _PhotoTile(
                  name: 'You',
                  sub: 'Verified photo',
                  color: Color(0xFF5B4478),
                  ring: CoopleColors.lavender,
                  signedUrl: null,
                  initial: 'Y',
                ),
              ),
            ],
          )
        else
          Expanded(
            child: GridView.builder(
              itemCount: _arrived.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (_, i) {
                final m = _arrived[i];
                return _PhotoTile(
                  name: m.name,
                  sub: _closenessText(m.bleToken),
                  color: m.gender == 'woman'
                      ? const Color(0xFF7A4A5E)
                      : const Color(0xFF5B4478),
                  ring: m.gender == 'woman'
                      ? CoopleColors.peach
                      : CoopleColors.lavender,
                  signedUrl: _signedUrls[m.userId],
                  initial: m.name.substring(0, 1).toUpperCase(),
                );
              },
            ),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CoopleColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CoopleColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: CoopleColors.pink,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Meeting spot: ${d?.spotName ?? d?.venueName ?? 'Spot'}. Group signal colour.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: CoopleColors.subtext,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Center(
          child: Column(
            children: [
              Listener(
                onPointerDown: (_) => _startTalk(),
                onPointerUp: (_) => _stopTalk(),
                onPointerCancel: (_) => _stopTalk(),
                child: Semantics(
                  button: true,
                  label: 'Hold to talk',
                  child: Container(
                    key: const Key('hold_to_talk_btn'),
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: _talking ? CoopleColors.green : CoopleColors.pink,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.mic,
                      size: 36,
                      color: CoopleColors.bg,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _talking ? 'Talking… let go to send' : 'Hold to talk',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                'Voice only · 20 sec per message · not recorded',
                style: TextStyle(fontSize: 12, color: CoopleColors.muted),
              ),
            ],
          ),
        ),
        const Spacer(),
        CooplePrimaryButton(
          key: const Key('weve_met_btn'),
          label: isGroup ? "We've met the group" : "We've met",
          loading: _busy,
          onPressed: _onWeveMet,
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: _openQrFallback,
            child: const Text(
              'Bluetooth not working? Scan QR',
              style: TextStyle(color: CoopleColors.peach),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWaitStage(ThemeData theme) {
    return Column(
      children: [
        const Spacer(),
        Text(
          'Waiting for ${_arrived.isNotEmpty ? _arrived.first.name : 'them'} to tap',
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Bluetooth is checking that your phones are within 5 m.',
          style: TextStyle(fontSize: 14, color: CoopleColors.subtext),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: _openQrFallback,
            style: OutlinedButton.styleFrom(
              foregroundColor: CoopleColors.text,
              side: const BorderSide(color: CoopleColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Bluetooth not working? Scan QR'),
          ),
        ),
      ],
    );
  }

  Widget _buildTimerStage(ThemeData theme, int mm, String ss) {
    return Column(
      children: [
        Text(
          'Enjoy the conversation',
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        const Text(
          "Phones down. You'll get a gentle buzz at 0:00.",
          style: TextStyle(fontSize: 14, color: CoopleColors.subtext),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        SizedBox(
          width: 220,
          height: 220,
          child: CustomPaint(
            painter: _RingPainter(
              progress: _secondsLeft / math.max(1, (_detail?.talkMinutes ?? 5) * 60),
            ),
            child: Center(
              child: Text(
                '$mm:$ss',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () {
            _countdown?.cancel();
            setState(() => _stage = _OneStage.decide);
          },
          child: const Text('Continue to Connect or Pass'),
        ),
      ],
    );
  }

  Widget _buildDecideStage(ThemeData theme) {
    final name = _arrived.isNotEmpty ? _arrived.first.name : 'your match';
    return Column(
      children: [
        Text(
          'Connect with $name?',
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          "Only you see this. They find out only if you both connect, after you've both left.",
          style: TextStyle(fontSize: 14, color: CoopleColors.subtext),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        Container(
          width: 180,
          height: 200,
          decoration: BoxDecoration(
            color: const Color(0xFF7A4A5E),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CoopleColors.peach, width: 3),
          ),
          alignment: Alignment.center,
          child: Text(
            name[0].toUpperCase(),
            style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w600),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _decide(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: CoopleColors.text,
                    side: const BorderSide(color: CoopleColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Pass',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CooplePrimaryButton(
                key: const Key('one_connect_btn'),
                label: 'Connect',
                height: 56,
                loading: _busy,
                onPressed: () => _decide(true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSentStage(ThemeData theme) {
    return Column(
      children: [
        const Spacer(),
        Text('Choice saved', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'You chose ${_choiceLabel ?? ''}. Results arrive when you leave the venue, or in 1 hour.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: CoopleColors.subtext),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => setState(() => _stage = _OneStage.decide),
          child: const Text('Change my choice'),
        ),
        const Spacer(),
        CooplePrimaryButton(
          key: const Key('check_results_btn'),
          label: 'Check results after leaving',
          loading: _busy,
          onPressed: _checkLeaveAndResults,
        ),
      ],
    );
  }

  Widget _buildMatchStage(ThemeData theme) {
    final other = _result?.otherFirstName ?? 'Your Coople';
    return Column(
      children: [
        Text(
          "It's a Coople",
          style: theme.textTheme.headlineLarge?.copyWith(
            color: CoopleColors.pink,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'You and $other both connected. Full profile and chat are now open.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: CoopleColors.subtext),
        ),
        const SizedBox(height: 20),
        if (_result?.couponCode != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: CoopleColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CoopleColors.peach, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR SHARED COUPON',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: CoopleColors.peach,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _result!.couponOffer ?? '[OFFER]',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: CoopleColors.surfaceLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _result!.couponCode!,
                    style: const TextStyle(
                      fontSize: 18,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const Spacer(),
        CooplePrimaryButton(
          label: 'Say hi to $other',
          onPressed: () {
            if (_result?.matchId != null) {
              context.go('/chat/${_result!.matchId}');
            } else {
              context.go('/home');
            }
          },
        ),
      ],
    );
  }

  Widget _buildNoMatchStage(ThemeData theme) {
    return Column(
      children: [
        const Spacer(),
        Text('No match this time', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Thanks for showing up. Rate the meetup to keep Coople safe and fun.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: CoopleColors.subtext),
        ),
        const Spacer(),
        CooplePrimaryButton(
          label: 'Find another meetup',
          onPressed: () => context.go('/map'),
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.name,
    required this.sub,
    required this.color,
    required this.ring,
    required this.signedUrl,
    required this.initial,
  });

  final String name;
  final String sub;
  final Color color;
  final Color ring;
  final String? signedUrl;
  final String initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ring, width: 3),
            image: signedUrl != null
                ? DecorationImage(
                    image: NetworkImage(signedUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: signedUrl == null
              ? Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: CoopleColors.green),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = CoopleColors.border
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = CoopleColors.pink
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
