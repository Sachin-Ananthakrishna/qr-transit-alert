class TravelHistoryEntry {
  final String fromStopName;
  final String toStopName;
  final DateTime dateTime;

  TravelHistoryEntry({
    required this.fromStopName,
    required this.toStopName,
    required this.dateTime,
  });

  factory TravelHistoryEntry.fromMap(Map<String, dynamic> map) {
    return TravelHistoryEntry(
      fromStopName: map['fromStopName'] ?? '',
      toStopName: map['toStopName'] ?? '',
      dateTime: DateTime.parse(map['dateTime']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromStopName': fromStopName,
      'toStopName': toStopName,
      'dateTime': dateTime.toIso8601String(),
    };
  }
}
