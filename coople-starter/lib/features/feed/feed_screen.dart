import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../app/ui.dart';
import '../../data/models.dart';
import '../../data/repo.dart';
import '../../services/location_service.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});
  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  List<Vibe> vibes = [];
  int? vibeId;
  bool seatsForMe = false;
  Future<List<FeedMeetup>>? _future;

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).vibes().then((v) => setState(() => vibes = v));
    _load();
  }

  void _load() {
    setState(() {
      _future = LocationService.current().then((p) =>
          ref.read(repoProvider).feed(lat: p.lat, lng: p.lng, vibeId: vibeId, seatsForMe: seatsForMe));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('coople', style: t.titleLarge?.copyWith(fontSize: 26, fontWeight: FontWeight.w700)),
        actions: [IconButton(tooltip: 'Map', icon: const Icon(Icons.map_outlined), onPressed: () => context.push('/map'))],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Align(alignment: Alignment.centerLeft, child: Text('Meet first. Match later.', style: t.headlineMedium)),
        ),
        SizedBox(
          height: 52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
            Padding(padding: const EdgeInsets.all(4), child: FilterChip(
              label: const Text('Seats for me'), selected: seatsForMe,
              onSelected: (v) { seatsForMe = v; _load(); })),
            Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(
              label: const Text('All'), selected: vibeId == null, onSelected: (_) { vibeId = null; _load(); })),
            for (final v in vibes)
              Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(
                label: Text(v.name), selected: vibeId == v.id, onSelected: (_) { vibeId = v.id; _load(); })),
          ]),
        ),
        Expanded(
          child: FutureBuilder<List<FeedMeetup>>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('Could not load meetups', style: TextStyle(color: C.muted)));
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final items = snap.data!;
              if (items.isEmpty) {
                return const Center(child: Text('No meetups nearby yet. Create one!', style: TextStyle(color: C.muted)));
              }
              return RefreshIndicator(
                onRefresh: () async => _load(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _MeetupCard(m: items[i]),
                ),
              );
            },
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: C.pink, foregroundColor: C.bg,
        tooltip: 'Create meetup',
        // TODO: create-meetup flow (vibe -> venue -> time -> size) calling repo.createMeetup
        onPressed: () => ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Create meetup is the next screen to build'))),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _MeetupCard extends StatelessWidget {
  const _MeetupCard({required this.m});
  final FeedMeetup m;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/meetup/${m.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${m.vibe.toUpperCase()} · ${m.sizeLabel}',
                    style: const TextStyle(color: C.peach, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6)),
                const SizedBox(height: 4),
                Text(m.venueName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
                Text('${m.venueArea} · ${(m.distanceM / 1000).toStringAsFixed(1)} km', style: const TextStyle(color: C.muted, fontSize: 13)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(DateFormat('EEE').format(m.startsAt), style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(DateFormat('h:mm a').format(m.startsAt), style: const TextStyle(color: C.muted, fontSize: 13)),
              ]),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: SeatDots(label: 'MEN', taken: m.men, size: m.size, color: C.lavender)),
              const SizedBox(width: 10),
              Expanded(child: SeatDots(label: 'WOMEN', taken: m.women, size: m.size, color: C.peach)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.verified_user_outlined, size: 14, color: C.green),
              const SizedBox(width: 6),
              Text('Hosted by ${m.hostName}, ${m.hostAge}', style: const TextStyle(color: C.muted, fontSize: 12)),
              const Spacer(),
              if (m.mySeat != null) Text(m.mySeat!, style: const TextStyle(color: C.green, fontSize: 12)),
            ]),
          ]),
        ),
      ),
    );
  }
}
