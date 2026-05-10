class CalendarEntry {
  final int? id;
  final int userId;
  final int mediaId;
  final String date;
  final String status; // watched, reading, planned

  CalendarEntry({
    this.id,
    required this.userId,
    required this.mediaId,
    required this.date,
    required this.status,
  });

  factory CalendarEntry.fromMap(Map<String, dynamic> map) {
    return CalendarEntry(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      mediaId: map['media_id'] as int,
      date: map['date'] as String,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'media_id': mediaId,
      'date': date,
      'status': status,
    };
  }
}
