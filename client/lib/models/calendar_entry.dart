class CalendarEntry {
  final int id;
  final int mediaId;
  final String date;
  final String status; // watched, reading, planned
  final String? title; // added for convenience in UI
  final String? type; // added for convenience in UI

  CalendarEntry({
    required this.id,
    required this.mediaId,
    required this.date,
    required this.status,
    this.title,
    this.type,
  });

  factory CalendarEntry.fromJson(Map<String, dynamic> json) {
    return CalendarEntry(
      id: json['id'],
      mediaId: json['media_id'],
      date: json['date'],
      status: json['status'],
      title: json['title'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'media_id': mediaId,
      'date': date,
      'status': status,
      'title': title,
      'type': type,
    };
  }
}
