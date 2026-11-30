import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/map_style.dart';
import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_bottom_nav.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../meetup/data/meetup_repository.dart';
import '../../post/data/post_repository.dart';
import '../data/discovery_repository.dart';
import '../domain/map_models.dart';
import 'discovery_controller.dart';
import 'spot_marker_helper.dart';

enum _MapMode { spots, openMeetups }

class MapExploreScreen extends ConsumerStatefulWidget {
  const MapExploreScreen({super.key});

  @override
  ConsumerState<MapExploreScreen> createState() => _MapExploreScreenState();
}

class _MapExploreScreenState extends ConsumerState<MapExploreScreen> {
  _MapMode _mode = _MapMode.spots;
  GoogleMapController? _mapController;
  List<MapVenue>? _viewportVenues;
  LatLngBounds? _lastBounds;

  Future<void> _loadViewportBounds(LatLngBounds bounds) async {
    _lastBounds = bounds;
    final filters = ref.read(discoveryFilterProvider);
    final venues = await ref.read(discoveryRepositoryProvider).loadVenuesInBounds(
          swLat: bounds.southwest.latitude,
          swLng: bounds.southwest.longitude,
          neLat: bounds.northeast.latitude,
          neLng: bounds.northeast.longitude,
          filters: filters,
          onlyOpenMeetups: _mode == _MapMode.openMeetups,
        );
    if (!mounted) return;
    setState(() {
      _viewportVenues = _mode == _MapMode.openMeetups
          ? venues.where((v) => v.openMeetups > 0).toList()
          : venues;
    });
  }

  void _refreshCurrentBounds() {
    final bounds = _lastBounds;
    if (bounds != null) {
      _loadViewportBounds(bounds);
    } else if (_mapController != null) {
      _mapController!.getVisibleRegion().then((b) {
        if (mounted) _loadViewportBounds(b);
      });
    }
  }

  void _recenterCalicut() {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        const CameraPosition(target: LatLng(11.2588, 75.7804), zoom: 13.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(discoveryFilterProvider);
    final filterCtrl = ref.read(discoveryFilterProvider.notifier);
    final snapshotAsync = ref.watch(discoverySnapshotProvider);
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (filters.selectedVenueId != null) {
          filterCtrl.selectVenue(null);
          return;
        }
        context.go('/home');
      },
      child: Scaffold(
        bottomNavigationBar: const CoopleBottomNav(activeIndex: 1),
        body: SafeArea(
        bottom: false,
        child: snapshotAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: CoopleColors.pink),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: CoopleErrorBanner(message: err.toString()),
          ),
          data: (snapshot) {
            final registeredSpots = snapshot.allVenues.isNotEmpty
                ? snapshot.allVenues
                : snapshot.venues;
            final openVenueIds =
                snapshot.meetups.map((m) => m.venueId).toSet();
            final openVenues = snapshot.venues
                .where(
                  (v) => v.openMeetups > 0 && openVenueIds.contains(v.id),
                )
                .toList();

            final fallbackVenues =
                _mode == _MapMode.spots ? registeredSpots : openVenues;
            final activeVenues = _viewportVenues ?? fallbackVenues;

            final shownMeetups = filters.selectedVenueId == null
                ? snapshot.meetups
                : snapshot.meetups
                    .where((m) => m.venueId == filters.selectedVenueId)
                    .toList();

            MapVenue? selectedVenue;
            if (filters.selectedVenueId != null) {
              for (final v in activeVenues) {
                if (v.id == filters.selectedVenueId) selectedVenue = v;
              }
            }

            return Stack(
              children: [
                // Full-screen clean map
                Positioned.fill(
                  child: AppConfig.hasMapsApiKey
                      ? _GoogleVenueMap(
                          venues: activeVenues,
                          vibes: snapshot.vibes,
                          mode: _mode,
                          onMapCreated: (c) => _mapController = c,
                          onViewportChanged: _loadViewportBounds,
                          onSelectVenue: filterCtrl.selectVenue,
                        )
                      : _FallbackCalicutMap(
                          venues: activeVenues,
                          vibes: snapshot.vibes,
                          selectedVenueId: selectedVenue?.id,
                          onSelectVenue: filterCtrl.selectVenue,
                        ),
                ),

                // Top navigation: Spots | Open meetups (+ compact filters in Open meetups mode)
                Positioned(
                  left: 14,
                  right: 14,
                  top: 10,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141118).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x40000000),
                              blurRadius: 14,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            _RoundMapIconBtn(
                              label: 'List view',
                              svgPath: CoopleSvgPaths.list,
                              onTap: () => context.go('/home'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        key: const Key('map_mode_spots'),
                                        onTap: () {
                                          setState(() => _mode = _MapMode.spots);
                                          filterCtrl.selectVenue(null);
                                          _refreshCurrentBounds();
                                        },
                                        borderRadius: BorderRadius.circular(9),
                                        child: Container(
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: _mode == _MapMode.spots
                                                ? CoopleColors.pink
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            'Spots',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: _mode == _MapMode.spots
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: _mode == _MapMode.spots
                                                  ? CoopleColors.bg
                                                  : CoopleColors.text,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: InkWell(
                                        key: const Key('map_mode_meetups'),
                                        onTap: () {
                                          setState(
                                            () => _mode = _MapMode.openMeetups,
                                          );
                                          filterCtrl.selectVenue(null);
                                          _refreshCurrentBounds();
                                        },
                                        borderRadius: BorderRadius.circular(9),
                                        child: Container(
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color:
                                                _mode == _MapMode.openMeetups
                                                    ? CoopleColors.pink
                                                    : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            'Open meetups',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight:
                                                  _mode == _MapMode.openMeetups
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                              color:
                                                  _mode == _MapMode.openMeetups
                                                      ? CoopleColors.bg
                                                      : CoopleColors.text,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                _RoundMapIconBtn(
                                  key: const Key('map_all_filters_btn'),
                                  label: 'All filters',
                                  svgPath: CoopleSvgPaths.sliders,
                                  onTap: () => context.push('/map/filters'),
                                ),
                                Positioned(
                                  top: -2,
                                  right: -2,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 18,
                                      minHeight: 18,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: CoopleColors.pink,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${filters.activeCount}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: CoopleColors.bg,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_mode == _MapMode.openMeetups) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CoopleColors.bg.withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: SizedBox(
                            height: 32,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _QuickChip(
                                  key: const Key('map_seats_for_me_chip'),
                                  label: 'Seats for me',
                                  selected: filters.seatsForMe,
                                  onTap: filterCtrl.toggleSeatsForMe,
                                ),
                                const SizedBox(width: 6),
                                for (final w in const [
                                  WhenFilter.today,
                                  WhenFilter.tomorrow,
                                  WhenFilter.weekend,
                                ]) ...[
                                  _QuickChip(
                                    label: w.label,
                                    selected: filters.when == w,
                                    onTap: () => filterCtrl.setWhen(
                                      filters.when == w ? WhenFilter.any : w,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                _QuickChip(
                                  label: '1+1',
                                  selected: filters.formats
                                          .contains(FormatFilter.oneOnOne) &&
                                      filters.formats.length == 1,
                                  onTap: () => filterCtrl.setQuickFormat(
                                    filters.formats
                                            .contains(FormatFilter.oneOnOne)
                                        ? {}
                                        : {FormatFilter.oneOnOne},
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _QuickChip(
                                  label: 'Groups',
                                  selected: filters.formats
                                          .contains(FormatFilter.smallGroup) ||
                                      filters.formats
                                          .contains(FormatFilter.bigGroup),
                                  onTap: () => filterCtrl.setQuickFormat(
                                    (filters.formats.contains(
                                                FormatFilter.smallGroup) ||
                                            filters.formats
                                                .contains(FormatFilter.bigGroup))
                                        ? {}
                                        : {
                                            FormatFilter.smallGroup,
                                            FormatFilter.bigGroup,
                                          },
                                  ),
                                ),
                                for (final v in snapshot.vibes) ...[
                                  const SizedBox(width: 6),
                                  _VibeChip(
                                    label: v.name.split(' ').first,
                                    color: CoopleSvgPaths.vibeColor(v.icon),
                                    selected: filters.vibeId == v.id,
                                    onTap: () => filterCtrl.setVibeId(
                                      filters.vibeId == v.id ? null : v.id,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Floating right-side quick buttons (matching reference layout)
                if (selectedVenue == null)
                  Positioned(
                    right: 14,
                    bottom: 28,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _FloatingMapActionBtn(
                          icon: Icons.my_location,
                          tooltip: 'Center on Calicut',
                          onTap: _recenterCalicut,
                        ),
                        const SizedBox(height: 10),
                        _FloatingMapActionBtn(
                          icon: _mode == _MapMode.spots
                              ? Icons.event_available_outlined
                              : Icons.place_outlined,
                          tooltip: _mode == _MapMode.spots
                              ? 'Open meetups'
                              : 'Registered spots',
                          onTap: () {
                            setState(() {
                              _mode = _mode == _MapMode.spots
                                  ? _MapMode.openMeetups
                                  : _MapMode.spots;
                            });
                            filterCtrl.selectVenue(null);
                          },
                        ),
                        const SizedBox(height: 10),
                        _FloatingMapActionBtn(
                          icon: Icons.verified_user_outlined,
                          tooltip: 'Safety',
                          onTap: () => context.push('/safety'),
                        ),
                      ],
                    ),
                  ),

                // Bottom sheet when a spot pin is tapped
                if (selectedVenue != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _mode == _MapMode.spots
                        ? _SpotProfilesSheet(
                            venue: selectedVenue,
                            onClose: () => filterCtrl.selectVenue(null),
                          )
                        : _OpenMeetupsSheet(
                            venue: selectedVenue,
                            meetups: shownMeetups,
                            theme: theme,
                            onClose: () => filterCtrl.selectVenue(null),
                          ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
    );
  }
}

class _FloatingMapActionBtn extends StatelessWidget {
  const _FloatingMapActionBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3F3F5),
      elevation: 4,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: const Color(0xFF1D1B20), size: 22),
          ),
        ),
      ),
    );
  }
}

class _SpotProfilesSheet extends ConsumerStatefulWidget {
  const _SpotProfilesSheet({
    required this.venue,
    required this.onClose,
  });

  final MapVenue venue;
  final VoidCallback onClose;

  @override
  ConsumerState<_SpotProfilesSheet> createState() => _SpotProfilesSheetState();
}

class _SpotProfilesSheetState extends ConsumerState<_SpotProfilesSheet> {
  final Set<String> _invited = {};
  String? _busyUserId;
  String? _feedback;

  Future<void> _inviteProfile(SpotProfileItem profile) async {
    setState(() {
      _busyUserId = profile.userId;
      _feedback = null;
    });
    try {
      final postRepo = ref.read(postRepositoryProvider);
      final myMeetups = await postRepo.loadMyMeetups();
      final openHostedOneOnOne = myMeetups
          .where((m) =>
              m.isHost &&
              m.tab != 'past' &&
              m.sizePerGender == 1 &&
              m.meetupStatus == 'open')
          .toList();

      if (openHostedOneOnOne.isEmpty) {
        if (!mounted) return;
        setState(() => _busyUserId = null);
        context.push('/create/one?venueId=${widget.venue.id}');
        return;
      }

      await ref
          .read(meetupRepositoryProvider)
          .sendInvite(openHostedOneOnOne.first.meetupId, profile.userId);
      if (!mounted) return;
      setState(() {
        _invited.add(profile.userId);
        _feedback = 'Invite sent to ${profile.name}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _feedback = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busyUserId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profilesAsync = ref.watch(spotProfilesProvider(widget.venue.id));
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 22),
      decoration: const BoxDecoration(
        color: CoopleColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: CoopleColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: CoopleColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.venue.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: CoopleColors.border,
                                  ),
                                ),
                                child: Text(
                                  widget.venue.type.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: CoopleColors.peach,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              Text(
                                '${widget.venue.area} · ${widget.venue.openMeetups} active check-ins',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close,
                          size: 18, color: CoopleColors.muted),
                      onPressed: widget.onClose,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () =>
                        context.push('/map/spot/${widget.venue.id}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CoopleColors.pink,
                      foregroundColor: CoopleColors.bg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Check-in / View Spot',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_feedback != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Text(
                _feedback!,
                style: const TextStyle(fontSize: 12, color: CoopleColors.peach),
              ),
            ),
          profilesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: CoopleColors.pink),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: CoopleErrorBanner(message: formatAppError(err)),
            ),
            data: (profiles) {
              if (profiles.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'No connected profiles here yet. Host a meetup at this spot!',
                          style: TextStyle(
                            fontSize: 13,
                            color: CoopleColors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => context
                            .push('/create/one?venueId=${widget.venue.id}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CoopleColors.pink,
                          foregroundColor: CoopleColors.bg,
                        ),
                        child: const Text('Host 1+1'),
                      ),
                    ],
                  ),
                );
              }
              return SizedBox(
                height: 152,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
                  scrollDirection: Axis.horizontal,
                  itemCount: profiles.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final p = profiles[index];
                    final isInvited = _invited.contains(p.userId);
                    final isBusy = _busyUserId == p.userId;
                    return Container(
                      width: 224,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CoopleColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CoopleColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${p.name}, ${p.age}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (p.verified)
                                const Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: Color(0xFF7EE0B0),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (p.homeArea != null && p.homeArea!.isNotEmpty)
                                p.homeArea!,
                              if (p.hostScore != null)
                                '★ ${p.hostScore!.toStringAsFixed(1)}',
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoopleColors.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p.sharedVibes.isNotEmpty
                                ? p.sharedVibes.join(' · ')
                                : 'Likes ${widget.venue.area}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoopleColors.subtext,
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            height: 36,
                            child: ElevatedButton(
                              onPressed: isInvited || isBusy
                                  ? null
                                  : () => _inviteProfile(p),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CoopleColors.pink,
                                foregroundColor: CoopleColors.bg,
                                disabledBackgroundColor: CoopleColors.border,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                isBusy
                                    ? 'Sending…'
                                    : isInvited
                                        ? 'Invited ✓'
                                        : 'Invite to meetup',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OpenMeetupsSheet extends StatelessWidget {
  const _OpenMeetupsSheet({
    required this.venue,
    required this.meetups,
    required this.theme,
    required this.onClose,
  });

  final MapVenue venue;
  final List<FeedMeetup> meetups;
  final ThemeData theme;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 22),
      decoration: const BoxDecoration(
        color: CoopleColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: CoopleColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: CoopleColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    venue.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                InkWell(
                  onTap: () => context.push('/map/spot/${venue.id}'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      'Open spot',
                      style: TextStyle(fontSize: 13, color: CoopleColors.peach),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close,
                      size: 18, color: CoopleColors.muted),
                  onPressed: onClose,
                ),
              ],
            ),
          ),
          if (meetups.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Text(
                'No open meetups at this spot.',
                style: TextStyle(fontSize: 13, color: CoopleColors.muted),
              ),
            )
          else
            SizedBox(
              height: 138,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                scrollDirection: Axis.horizontal,
                itemCount: meetups.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) => _MapMeetupCard(
                  meetup: meetups[index],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GoogleVenueMap extends StatefulWidget {
  const _GoogleVenueMap({
    required this.venues,
    required this.vibes,
    required this.mode,
    required this.onMapCreated,
    required this.onViewportChanged,
    required this.onSelectVenue,
  });

  final List<MapVenue> venues;
  final List<Vibe> vibes;
  final _MapMode mode;
  final ValueChanged<GoogleMapController> onMapCreated;
  final ValueChanged<LatLngBounds> onViewportChanged;
  final ValueChanged<int?> onSelectVenue;

  @override
  State<_GoogleVenueMap> createState() => _GoogleVenueMapState();
}

class _GoogleVenueMapState extends State<_GoogleVenueMap> {
  final SpotMarkerHelper _markerHelper = SpotMarkerHelper();
  GoogleMapController? _controller;
  Timer? _debounceTimer;
  bool _iconsPreloaded = false;

  @override
  void initState() {
    super.initState();
    // Pre-cache default DPR; refined on didChangeDependencies if needed.
    _preloadIcons(2.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iconsPreloaded) {
      _iconsPreloaded = true;
      final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
      _preloadIcons(dpr);
    }
  }

  Future<void> _preloadIcons(double dpr) async {
    await _markerHelper.preload(devicePixelRatio: dpr);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onCameraIdle() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      final ctrl = _controller;
      if (ctrl == null || !mounted) return;
      final bounds = await ctrl.getVisibleRegion();
      if (!mounted) return;
      widget.onViewportChanged(bounds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final markers = widget.venues.map((v) {
      final icon = _markerHelper.iconFor(v.type);
      final snippet = widget.mode == _MapMode.spots
          ? '${v.area} · ${v.openMeetups} active'
          : '${v.openMeetups} open meetups';
      return Marker(
        markerId: MarkerId('venue_${v.id}'),
        position: LatLng(v.lat, v.lng),
        icon: icon,
        infoWindow: InfoWindow(
          title: '${v.isMySpot ? '★ ' : ''}${v.name}',
          snippet: snippet,
        ),
        onTap: () => widget.onSelectVenue(v.id),
      );
    }).toSet();

    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(11.2588, 75.7804),
        zoom: 13.5,
      ),
      style: coopleMinimalMapStyle,
      markers: markers,
      mapToolbarEnabled: false,
      zoomControlsEnabled: false,
      compassEnabled: true,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      onMapCreated: (controller) async {
        _controller = controller;
        widget.onMapCreated(controller);
        final bounds = await controller.getVisibleRegion();
        if (mounted) widget.onViewportChanged(bounds);
      },
      onCameraIdle: _onCameraIdle,
      onTap: (_) => widget.onSelectVenue(null),
    );
  }
}

class _FallbackCalicutMap extends StatelessWidget {
  const _FallbackCalicutMap({
    required this.venues,
    required this.vibes,
    required this.selectedVenueId,
    required this.onSelectVenue,
  });

  final List<MapVenue> venues;
  final List<Vibe> vibes;
  final int? selectedVenueId;
  final ValueChanged<int?> onSelectVenue;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelectVenue(null),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              CustomPaint(
                size: Size(w, h),
                painter: _ExploreMapBgPainter(),
              ),
              for (final venue in venues) _buildPin(context, venue, w, h),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPin(
    BuildContext context,
    MapVenue venue,
    double w,
    double h,
  ) {
    final dx = ((venue.lng - 75.755) / 0.055).clamp(0.15, 0.88) * w;
    final dy = (1 - ((venue.lat - 11.245) / 0.030).clamp(0.28, 0.72)) * h;
    final firstVibeId = venue.vibeIds.isNotEmpty ? venue.vibeIds.first : 1;
    final vibe = vibes.firstWhere(
      (v) => v.id == firstVibeId,
      orElse: () => Vibe(1, 'Coffee meetup', 1, 3, icon: 'coffee'),
    );
    final pinColor = CoopleSvgPaths.vibeColor(vibe.icon);
    final selected = selectedVenueId == venue.id;

    return Positioned(
      left: dx - 28,
      top: dy - 18,
      child: Semantics(
        button: true,
        label: '${venue.name}, ${venue.openMeetups} meetups',
        child: InkWell(
          key: Key('map_pin_${venue.id}'),
          onTap: () => onSelectVenue(venue.id),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            constraints: const BoxConstraints(minWidth: 52, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: pinColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? CoopleColors.text : CoopleColors.bg,
                width: selected ? 3 : 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x59000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              '${venue.isMySpot ? '★ ' : ''}${venue.openMeetups}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: CoopleColors.bg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExploreMapBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF221236));
    final sea = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.20, 0)
      ..quadraticBezierTo(
        size.width * 0.16,
        size.height * 0.45,
        size.width * 0.18,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(sea, Paint()..color = const Color(0xFF1A2E4A));

    final road = Paint()
      ..color = CoopleColors.border
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * 0.22, size.height * 0.34),
      Offset(size.width, size.height * 0.34),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.22, size.height * 0.54),
      Offset(size.width, size.height * 0.54),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.48, size.height * 0.22),
      Offset(size.width * 0.48, size.height * 0.82),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.77, size.height * 0.22),
      Offset(size.width * 0.77, size.height * 0.82),
      road,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoundMapIconBtn extends StatelessWidget {
  const _RoundMapIconBtn({
    super.key,
    required this.label,
    required this.svgPath,
    required this.onTap,
  });

  final String label;
  final String svgPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: CoopleColors.surface,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: CoopleIcon(svgPath: svgPath, size: 17),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? CoopleColors.pink : CoopleColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? CoopleColors.pink : CoopleColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? CoopleColors.bg : CoopleColors.text,
          ),
        ),
      ),
    );
  }
}

class _VibeChip extends StatelessWidget {
  const _VibeChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? CoopleColors.text : CoopleColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? CoopleColors.text : color,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? CoopleColors.bg : CoopleColors.text,
          ),
        ),
      ),
    );
  }
}

class _MapMeetupCard extends StatelessWidget {
  const _MapMeetupCard({required this.meetup});

  final FeedMeetup meetup;

  @override
  Widget build(BuildContext context) {
    final color = CoopleSvgPaths.vibeColor(meetup.vibeIcon);
    final when = DateFormat('EEE h:mm a').format(meetup.startsAt);
    final menLabel = meetup.menOpen <= 0 ? 'full' : '${meetup.menOpen} open';
    final womenLabel =
        meetup.womenOpen <= 0 ? 'full' : '${meetup.womenOpen} open';

    return InkWell(
      onTap: () => context.push('/meetup/${meetup.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CoopleColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CoopleColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  meetup.vibe.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: CoopleColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    meetup.sizeLabel,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              when,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              meetup.venueName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
            ),
            const Spacer(),
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Men $menLabel',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoopleColors.lavender,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Women $womenLabel',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoopleColors.peach,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
