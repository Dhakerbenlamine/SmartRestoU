class Reservation {
  const Reservation({
    required this.dateTime,
    required this.guestCount,
    this.restaurantName = 'Resto U Central',
    this.id,
  });

  final String? id;
  final DateTime dateTime;
  final int guestCount;
  final String restaurantName;

  bool get isPast => !dateTime.isAfter(DateTime.now());

  factory Reservation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rawDateTime = json['dateTime'];
    final dateTime = rawDateTime is String
        ? DateTime.tryParse(rawDateTime)
        : null;
    final guestCount = json['guestCount'];
    final restaurantName = json['restaurantName'];
    if (id is! String ||
        dateTime == null ||
        guestCount is! int ||
        restaurantName is! String) {
      throw const FormatException('Réservation reçue invalide.');
    }

    return Reservation(
      id: id,
      dateTime: dateTime.toLocal(),
      guestCount: guestCount,
      restaurantName: restaurantName,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'dateTime': dateTime.toUtc().toIso8601String(),
    'guestCount': guestCount,
    'restaurantName': restaurantName,
  };
}
