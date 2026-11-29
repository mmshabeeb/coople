import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models.dart';
import '../../../data/repo.dart';
import '../domain/onboarding_models.dart';

abstract class OnboardingRepository {
  Future<OnboardingCatalog> fetchCatalog();
  Future<bool> hasProfile();
  Future<void> saveOnboarding(OnboardingSubmission submission);
}

class RepoOnboardingRepository implements OnboardingRepository {
  RepoOnboardingRepository(this._repo);

  final CoopleRepo _repo;

  @override
  Future<OnboardingCatalog> fetchCatalog() async {
    final results = await Future.wait([
      _repo.vibes(),
      _repo.interests(),
      _repo.venues(),
    ]);

    final vibes = (results[0] as List<Vibe>)
        .map((v) => VibeOption(id: v.id, name: v.name, icon: v.icon))
        .toList();
    final interests = (results[1] as List<Interest>)
        .map((i) => InterestOption(id: i.id, category: i.category, name: i.name))
        .toList();
    final venues = (results[2] as List<Venue>)
        .map(
          (v) => VenueOption(
            id: v.id,
            name: v.name,
            type: v.type,
            area: v.area,
            partner: v.partner,
          ),
        )
        .toList();

    return OnboardingCatalog(
      vibes: vibes,
      interests: interests,
      venues: venues,
    );
  }

  @override
  Future<bool> hasProfile() async => (await _repo.myProfile()) != null;

  @override
  Future<void> saveOnboarding(OnboardingSubmission submission) async {
    final draft = ProfileDraft()
      ..firstName = submission.firstName
      ..dob = submission.dob
      ..gender = submission.gender.dbValue
      ..homeArea = submission.homeArea
      ..languages = submission.languages
      ..intent = submission.intent.dbValue
      ..freeTimes = submission.freeTimes.map((e) => e.dbValue).toList()
      ..vibeIds = submission.vibeIds.toSet()
      ..interestIds = submission.interestIds.toSet()
      ..spotAlerts = submission.spotAlerts;

    await _repo.upsertProfile(draft);
  }
}

class UnconfiguredOnboardingRepository implements OnboardingRepository {
  @override
  Future<OnboardingCatalog> fetchCatalog() async =>
      OnboardingCatalog.offlineSeed();

  @override
  Future<bool> hasProfile() async => false;

  @override
  Future<void> saveOnboarding(OnboardingSubmission submission) async {
    throw const FormatException(
      'Supabase is not configured. Launch with --dart-define=SUPABASE_URL=... '
      'and --dart-define=SUPABASE_ANON_KEY=... to save onboarding to the database.',
    );
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) {
    return UnconfiguredOnboardingRepository();
  }
  return RepoOnboardingRepository(repo);
});
