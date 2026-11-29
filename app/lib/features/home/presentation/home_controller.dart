import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/home_repository.dart';
import '../domain/home_models.dart';

class SelectedHomeVibeNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void toggle(int vibeId) {
    state = state == vibeId ? null : vibeId;
  }

  void clear() => state = null;
}

final selectedHomeVibeProvider =
    NotifierProvider<SelectedHomeVibeNotifier, int?>(
  SelectedHomeVibeNotifier.new,
);

final homeDashboardProvider = FutureProvider<HomeDashboardData>((ref) {
  final selectedVibe = ref.watch(selectedHomeVibeProvider);
  return ref.watch(homeRepositoryProvider).loadDashboard(vibeId: selectedVibe);
});
