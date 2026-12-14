class Ticket {
  final double destinationLat;
  final double destinationLng;
  final String stopName;
  final String ticketId;

  Ticket({
    required this.destinationLat,
    required this.destinationLng,
    required this.stopName,
    required this.ticketId,
  });

  Map<String, dynamic> toMap() => {
    'destinationLat': destinationLat,
    'destinationLng': destinationLng,
    'stopName': stopName,
    'ticketId': ticketId,
  };

  factory Ticket.fromMap(Map<String, dynamic> map) => Ticket(
    destinationLat: map['destinationLat'],
    destinationLng: map['destinationLng'],
    stopName: map['stopName'],
    ticketId: map['ticketId'],
  );

  Ticket copyWith({
    double? destinationLat,
    double? destinationLng,
    String? stopName,
    String? ticketId,
  }) {
    return Ticket(
      destinationLat: destinationLat ?? this.destinationLat,
      destinationLng: destinationLng ?? this.destinationLng,
      stopName: stopName ?? this.stopName,
      ticketId: ticketId ?? this.ticketId,
    );
  }
}
