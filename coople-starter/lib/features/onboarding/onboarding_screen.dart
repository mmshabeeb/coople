import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../app/ui.dart';
import '../../data/models.dart';
import '../../data/repo.dart';

/// Onboarding asks only what the feed needs: basics, vibes (5+), favourite spots (2+), free times.
/// Photos and selfie + ID verification follow in their own flow before someone can join a meetup.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final d = ProfileDraft();
  final _name = TextEditingController();
  int step = 0;
  bool busy = false;
  List<Vibe> vibes = [];
  List<Venue> venues = [];

  static const languages = ['Malayalam', 'English', 'Hindi', 'Arabic', 'Tamil', 'Other'];
  static const intents = {'friends': 'New friends', 'dating': 'Dating', 'serious': 'Serious relationship', 'not_sure': 'Not sure yet'};
  static const times = {'weekday_morning': 'Weekday mornings', 'weekday_evening': 'Weekday evenings', 'weekend': 'Weekends'};

  @override
  void initState() {
    super.initState();
    final repo = ref.read(repoProvider);
    repo.vibes().then((v) => setState(() => vibes = v));
    repo.venues().then((v) => setState(() => venues = v));
  }

  bool get canNext => switch (step) {
        0 => _name.text.trim().length >= 2 && _age >= 18,
        1 => d.vibeIds.length >= 5,
        2 => d.spotIds.length >= 2 && d.freeTimes.isNotEmpty,
        _ => false,
      };

  int get _age {
    final now = DateTime.now();
    var a = now.year - d.dob.year;
    if (now.month < d.dob.month || (now.month == d.dob.month && now.day < d.dob.day)) a--;
    return a;
  }

  String get _masked {
    final n = _name.text.trim();
    if (n.isEmpty) return '***';
    return '${n.substring(0, n.length <= 3 ? (n.length < 2 ? n.length : 2) : 3)}***';
  }

  Future<void> _next() async {
    if (step < 2) return setState(() => step++);
    setState(() => busy = true);
    try {
      d.firstName = _name.text.trim();
      await ref.read(repoProvider).createProfile(d);
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _chips<T>(Map<T, String> options, bool Function(T) isOn, void Function(T) toggle) => Wrap(
        spacing: 8, runSpacing: 8,
        children: [
          for (final e in options.entries)
            FilterChip(label: Text(e.value), selected: isOn(e.key), onSelected: (_) => setState(() => toggle(e.key))),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pages = [
      // Step 1: basics
      ListView(padding: const EdgeInsets.all(20), children: [
        Text('The basics', style: t.headlineMedium),
        const SizedBox(height: 16),
        TextField(controller: _name, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'First name')),
        const SizedBox(height: 6),
        Text('Shown as $_masked until you both connect. Your number is never shown.',
            style: const TextStyle(color: C.muted, fontSize: 12)),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context, initialDate: d.dob,
              firstDate: DateTime(now.year - 70), lastDate: DateTime(now.year - 18, now.month, now.day),
            );
            if (picked != null) setState(() => d.dob = picked);
          },
          child: Text('Date of birth: ${DateFormat('d MMM yyyy').format(d.dob)}'),
        ),
        const SizedBox(height: 16),
        const Text('I am a', style: TextStyle(color: C.muted)),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: const [ButtonSegment(value: 'woman', label: Text('Woman')), ButtonSegment(value: 'man', label: Text('Man'))],
          selected: {d.gender},
          onSelectionChanged: (s) => setState(() => d.gender = s.first),
        ),
        const SizedBox(height: 4),
        const Text("Confirmed by your ID. Can't be changed later.", style: TextStyle(color: C.muted, fontSize: 11)),
        const SizedBox(height: 16),
        TextField(onChanged: (v) => d.homeArea = v, decoration: const InputDecoration(labelText: 'Home area (e.g. Nadakkavu)')),
        const SizedBox(height: 16),
        const Text('Languages I speak', style: TextStyle(color: C.muted)),
        const SizedBox(height: 6),
        _chips({for (final l in languages) l: l}, d.languages.contains,
            (l) {
          if (!d.languages.remove(l)) d.languages.add(l);
        }),
        const SizedBox(height: 16),
        const Text("I'm here for", style: TextStyle(color: C.muted)),
        const SizedBox(height: 6),
        _chips(intents, (k) => d.intent == k, (k) => d.intent = k),
      ]),
      // Step 2: vibes
      ListView(padding: const EdgeInsets.all(20), children: [
        Text('Your vibes', style: t.headlineMedium),
        const SizedBox(height: 4),
        Text('Pick at least 5 (${d.vibeIds.length} picked)', style: const TextStyle(color: C.muted)),
        const SizedBox(height: 16),
        _chips({for (final v in vibes) v.id: v.name}, d.vibeIds.contains,
            (id) {
          if (!d.vibeIds.remove(id)) d.vibeIds.add(id);
        }),
      ]),
      // Step 3: favourite spots + free times
      ListView(padding: const EdgeInsets.all(20), children: [
        Text('Favourite spots', style: t.headlineMedium),
        const SizedBox(height: 4),
        const Text("Pick at least 2. We'll tell you when a meetup opens there.", style: TextStyle(color: C.muted)),
        const SizedBox(height: 12),
        for (final v in venues)
          CheckboxListTile(
            value: d.spotIds.contains(v.id), title: Text(v.name), subtitle: Text('${v.type} · ${v.area}'),
            onChanged: (on) => setState(() => on == true ? d.spotIds.add(v.id) : d.spotIds.remove(v.id)),
          ),
        const SizedBox(height: 16),
        const Text('When are you free?', style: TextStyle(color: C.muted)),
        const SizedBox(height: 6),
        _chips(times, d.freeTimes.contains, (k) {
          if (!d.freeTimes.remove(k)) d.freeTimes.add(k);
        }),
      ]),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: step > 0 ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => step--)) : null,
        title: LinearProgressIndicator(value: (step + 1) / 3, color: C.pink, backgroundColor: C.border),
      ),
      body: pages[step],
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton(onPressed: canNext && !busy ? _next : null, child: Text(step < 2 ? 'Continue' : 'Finish')),
        ),
      ),
    );
  }
}
