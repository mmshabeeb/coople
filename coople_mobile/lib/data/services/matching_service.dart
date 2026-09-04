import 'dart:math';
import '../../domain/models/user_profile.dart';
import '../../domain/models/meet_model.dart';

class MatchCalculation {
  final double scorePct; // 0.0 to 100.0
  final List<String> sharedInterests;
  final String rationale;
  final bool isEligible;

  const MatchCalculation({
    required this.scorePct,
    required this.sharedInterests,
    required this.rationale,
    required this.isEligible,
  });
}

class MatchingService {
  /// Computes a multidimensional match score for a given User against a Meet
  static MatchCalculation calculateMatch({
    required UserProfile user,
    required Meet meet,
  }) {
    // 1. Gender slot availability
    final bool slotAvailable = meet.isSlotAvailableFor(user.gender);
    final double genderWeight = slotAvailable ? 1.0 : 0.0;

    // 2. Interest Overlap (Jaccard similarity style)
    final userInterestsLower =
        user.interests.map((i) => i.trim().toLowerCase()).toSet();
    final meetInterestsLower =
        meet.requiredInterests.map((i) => i.trim().toLowerCase()).toSet();

    final sharedLower = userInterestsLower.intersection(meetInterestsLower);
    final sharedInterests = meet.requiredInterests
        .where((i) => sharedLower.contains(i.trim().toLowerCase()))
        .toList();

    double interestScore = 0.4; // baseline curiosity
    if (meet.requiredInterests.isNotEmpty) {
      final ratio = sharedLower.length / meet.requiredInterests.length;
      interestScore = (ratio * 0.7) + 0.3; // between 0.3 and 1.0
    }

    // 3. Proximity / Distance Affinity
    // Proximity decay curve: sub-2km is optimal, decays past 10km
    double proximityScore = 1.0;
    if (meet.distanceKm <= 2.0) {
      proximityScore = 1.0;
    } else if (meet.distanceKm <= 5.0) {
      proximityScore = 0.85;
    } else if (meet.distanceKm <= 10.0) {
      proximityScore = 0.65;
    } else {
      proximityScore = max(0.2, 1.0 - (meet.distanceKm / 20.0));
    }

    // 4. Combined weighted score
    // Interest: 50%, Proximity: 35%, Slot Availability: 15%
    double weightedScore = (interestScore * 0.50) +
        (proximityScore * 0.35) +
        (genderWeight * 0.15);

    // Apply multiplier and clamp
    double finalScore = (weightedScore * 100).clamp(35.0, 98.0);
    if (!slotAvailable) {
      finalScore = min(finalScore, 48.0);
    }

    // 5. Build friendly contextual rationale
    String rationale;
    if (sharedInterests.isNotEmpty) {
      rationale =
          'You both love ${sharedInterests.join(', ')} • ${meet.spotName} is only ${meet.distanceKm} km away';
    } else {
      rationale =
          'Trending meet nearby in ${user.city} • Open ${user.gender.label} slot available';
    }

    return MatchCalculation(
      scorePct: double.parse(finalScore.toStringAsFixed(1)),
      sharedInterests: sharedInterests,
      rationale: rationale,
      isEligible: slotAvailable,
    );
  }
}
