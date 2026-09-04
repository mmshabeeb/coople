class Venue {
  final String id;
  final String name;
  final String city;
  final String address;
  final String currentPerk;
  final int macroBufferRadiusMeters;
  final int capacityUtilizationPct;
  final int activePairs;

  const Venue({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.currentPerk,
    required this.macroBufferRadiusMeters,
    required this.capacityUtilizationPct,
    required this.activePairs,
  });
}
