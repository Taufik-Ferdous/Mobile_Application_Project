import '../db/database.dart';
import '../models/calendar_entry.dart';

class CalendarService {
  final _db = DatabaseHelper().db;

  CalendarEntry addCalendarEntry(int userId, int mediaId, String date, String status) {
    final stmt = _db.prepare('INSERT INTO calendar_entries (user_id, media_id, date, status) VALUES (?, ?, ?, ?)');
    stmt.execute([userId, mediaId, date, status]);
    stmt.close();

    final id = _db.lastInsertRowId;
    return CalendarEntry(id: id, userId: userId, mediaId: mediaId, date: date, status: status);
  }

  List<CalendarEntry> getCalendarEntriesForUser(int userId) {
    final stmt = _db.prepare('SELECT * FROM calendar_entries WHERE user_id = ? ORDER BY date ASC');
    final result = stmt.select([userId]);
    stmt.close();

    return result.map((row) => CalendarEntry.fromMap(row)).toList();
  }

  bool deleteCalendarEntry(int entryId, int userId) {
    // Only delete if it belongs to the user
    final stmt = _db.prepare('DELETE FROM calendar_entries WHERE id = ? AND user_id = ?');
    stmt.execute([entryId, userId]);
    final changes = _db.updatedRows; // This gets the number of updated/deleted rows
    stmt.close();

    return changes > 0;
  }
}
