import '../../../data/models.dart';

enum HomeCardMode { fresh, booked, dayOf }

class ReadyCheckStatus {
  const ReadyCheckStatus({
    required this.locationReady,
    required this.bluetoothReady,
    required this.batteryNote,
  });

  final bool locationReady;
  final bool bluetoothReady;
  final String batteryNote;
}

class HomeDashboardData {
  const HomeDashboardData({
    required this.summary,
    required this.vibeCounts,
    required this.openMeetups,
    required this.mySpots,
    required this.invitesWaiting,
    required this.requestsWaiting,
    required this.depositsWaiting,
    required this.readyCheck,
  });

  final HomeSummary summary;
  final List<VibeWeekCount> vibeCounts;
  final List<FeedMeetup> openMeetups;
  final List<SpotSummary> mySpots;
  final int invitesWaiting;
  final int requestsWaiting;
  final int depositsWaiting;
  final ReadyCheckStatus readyCheck;

  int get totalPending => invitesWaiting + requestsWaiting + depositsWaiting;

  HomeCardMode get cardMode {
    final nextStart = summary.nextStartsAt;
    if (nextStart == null) return HomeCardMode.fresh;
    final now = DateTime.now();
    final sameDay = nextStart.year == now.year &&
        nextStart.month == now.month &&
        nextStart.day == now.day;
    if (sameDay || nextStart.difference(now) <= const Duration(hours: 4)) {
      return HomeCardMode.dayOf;
    }
    return HomeCardMode.booked;
  }
}
