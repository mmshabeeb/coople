import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../services/location_service.dart';
import '../domain/onboarding_models.dart';
import 'onboarding_controller.dart';

class OnbBasicsScreen extends ConsumerStatefulWidget {
  const OnbBasicsScreen({super.key});

  @override
  ConsumerState<OnbBasicsScreen> createState() => _OnbBasicsScreenState();
}

class _OnbBasicsScreenState extends ConsumerState<OnbBasicsScreen> {
  static const _languages = [
    'Malayalam',
    'English',
    'Hindi',
    'Arabic',
    'Tamil',
    'Other',
  ];

  static const _calicutAreas = [
    'Nadakkavu, Calicut',
    'Beach Road, Calicut',
    'Mavoor Road, Calicut',
    'Mananchira, Calicut',
    'West Hill, Calicut',
    'Kallai, Calicut',
    'Eranhipalam, Calicut',
    'Thondayad, Calicut',
  ];

  static const _areaCoords = <String, ({double lat, double lng})>{
    'Nadakkavu, Calicut': (lat: 11.2705, lng: 75.7755),
    'Beach Road, Calicut': (lat: 11.2601, lng: 75.7712),
    'Mavoor Road, Calicut': (lat: 11.2620, lng: 75.7950),
    'Mananchira, Calicut': (lat: 11.2513, lng: 75.7806),
    'West Hill, Calicut': (lat: 11.2870, lng: 75.7680),
    'Kallai, Calicut': (lat: 11.2390, lng: 75.7890),
    'Eranhipalam, Calicut': (lat: 11.2742, lng: 75.7885),
    'Thondayad, Calicut': (lat: 11.2484, lng: 75.8336),
  };

  late final TextEditingController _nameController;
  bool _detectingGps = false;

  @override
  void initState() {
    super.initState();
    final initialName = ref.read(onboardingControllerProvider).firstName;
    _nameController = TextEditingController(text: initialName);
    WidgetsBinding.instance.addPostFrameCallback((_) => _detectGpsArea());
  }

  Future<void> _detectGpsArea() async {
    if (_detectingGps || !mounted) return;
    setState(() => _detectingGps = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return;
      }
      final pos = await LocationService.current();
      String bestArea = _calicutAreas.first;
      var bestDist = double.infinity;
      for (final entry in _areaCoords.entries) {
        final d = Geolocator.distanceBetween(
          pos.lat,
          pos.lng,
          entry.value.lat,
          entry.value.lng,
        );
        if (d < bestDist) {
          bestDist = d;
          bestArea = entry.key;
        }
      }
      if (mounted) {
        ref.read(onboardingControllerProvider.notifier).setHomeArea(bestArea);
      }
    } catch (_) {
      // Fallback silently to default Calicut area if GPS unavailable
    } finally {
      if (mounted) setState(() => _detectingGps = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDob(DateTime? current) async {
    final now = DateTime.now();
    final maxDate = DateTime(now.year - 18, now.month, now.day);
    final initial = current != null && !current.isAfter(maxDate)
        ? current
        : DateTime(now.year - 24, 3, 14);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940, 1, 1),
      lastDate: maxDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: CoopleColors.pink,
              onPrimary: CoopleColors.bg,
              surface: CoopleColors.surface,
              onSurface: CoopleColors.text,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ref.read(onboardingControllerProvider.notifier).setDob(picked);
    }
  }

  Future<void> _pickArea(String current) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: CoopleColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Home area',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final area in _calicutAreas)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minVerticalPadding: 10,
                  title: Text(area),
                  trailing: area == current
                      ? const CoopleIcon(
                          svgPath: CoopleSvgPaths.check,
                          color: CoopleColors.pink,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(area),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) {
      ref.read(onboardingControllerProvider.notifier).setHomeArea(chosen);
    }
  }

  void _onContinue() {
    final ok = ref.read(onboardingControllerProvider.notifier).validateBasics();
    if (ok) {
      context.go('/onboarding/vibes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final theme = Theme.of(context);
    final dobText = state.dob == null
        ? 'DD / MM / YYYY'
        : DateFormat('dd / MM / yyyy').format(state.dob!);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CoopleProgressBars(activeStep: 2),
                    const SizedBox(height: 14),
                    const Text(
                      'Step 2 of 8',
                      style: TextStyle(fontSize: 12, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'The basics',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'First name',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                key: const Key('basics_first_name'),
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: controller.setFirstName,
                                decoration: const InputDecoration(
                                  hintText: 'Neha',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Date of birth',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                key: const Key('basics_dob_button'),
                                onTap: () => _pickDob(state.dob),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CoopleColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: CoopleColors.border),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    dobText,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: state.dob == null
                                          ? CoopleColors.muted
                                          : CoopleColors.text,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Shown as Neh*** until you both connect. Your number is never shown.',
                      style: TextStyle(fontSize: 11, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'I am a',
                      style: TextStyle(fontSize: 12, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (final g in CoopleGender.values) ...[
                          Expanded(
                            child: CoopleSelectChip(
                              key: Key('gender_${g.dbValue}'),
                              label: g.label,
                              selected: state.gender == g,
                              onTap: () => controller.setGender(g),
                            ),
                          ),
                          if (g == CoopleGender.woman)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Confirmed by your ID. Can't be changed later.",
                      style: TextStyle(fontSize: 11, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Home area',
                          style:
                              TextStyle(fontSize: 12, color: CoopleColors.muted),
                        ),
                        InkWell(
                          onTap: _detectingGps ? null : _detectGpsArea,
                          child: Text(
                            _detectingGps ? 'Detecting GPS…' : 'Use GPS',
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoopleColors.peach,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      key: const Key('basics_home_area'),
                      onTap: () => _pickArea(state.homeArea),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: CoopleColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: CoopleColors.border),
                        ),
                        child: Row(
                          children: [
                            const CoopleIcon(
                              svgPath: CoopleSvgPaths.pin,
                              size: 16,
                              color: CoopleColors.peach,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.homeArea,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: CoopleColors.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Languages I speak',
                      style: TextStyle(fontSize: 12, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final lang in _languages)
                          CoopleSelectChip(
                            label: lang,
                            selected: state.languages.contains(lang),
                            onTap: () => controller.toggleLanguage(lang),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "I'm here for",
                      style: TextStyle(fontSize: 12, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 6),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 3.1,
                      children: [
                        for (final intent in CoopleIntent.values)
                          CoopleSelectChip(
                            label: intent.label,
                            selected: state.intent == intent,
                            onTap: () => controller.setIntent(intent),
                          ),
                      ],
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: 12),
                      CoopleErrorBanner(message: state.error!),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
              child: CooplePrimaryButton(
                label: 'Continue',
                onPressed: _onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
