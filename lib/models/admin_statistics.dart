class AdminStatistics {
  const AdminStatistics({
    required this.totalUsers,
    required this.totalMenus,
    required this.availableMenus,
    required this.totalReservations,
    required this.confirmedReservations,
    required this.completedReservations,
    required this.cancelledReservations,
  });

  final int totalUsers;
  final int totalMenus;
  final int availableMenus;
  final int totalReservations;
  final int confirmedReservations;
  final int completedReservations;
  final int cancelledReservations;

  factory AdminStatistics.fromJson(Map<String, dynamic> json) {
    return AdminStatistics(
      totalUsers: _requiredCount(json, 'totalUsers'),
      totalMenus: _requiredCount(json, 'totalMenus'),
      availableMenus: _requiredCount(json, 'availableMenus'),
      totalReservations: _requiredCount(json, 'totalReservations'),
      confirmedReservations: _requiredCount(json, 'confirmedReservations'),
      completedReservations: _requiredCount(json, 'completedReservations'),
      cancelledReservations: _requiredCount(json, 'cancelledReservations'),
    );
  }
}

int _requiredCount(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int && value >= 0) return value;
  throw FormatException('Statistique $key invalide.');
}
