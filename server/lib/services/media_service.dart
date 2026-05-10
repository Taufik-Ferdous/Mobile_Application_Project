import '../db/database.dart';
import '../models/media.dart';
import '../models/user_media_status.dart';

class MediaService {
  final _db = DatabaseHelper().db;

  List<Media> getAllMedia({String? type, int? year, String? search}) {
    String query = 'SELECT * FROM media WHERE 1=1';
    List<dynamic> params = [];

    if (type != null && type.isNotEmpty) {
      query += ' AND type = ?';
      params.add(type);
    }

    if (year != null) {
      query += ' AND year = ?';
      params.add(year);
    }

    if (search != null && search.isNotEmpty) {
      query += ' AND title LIKE ?';
      params.add('%$search%');
    }

    final stmt = _db.prepare(query);
    final result = stmt.select(params);
    stmt.close();

    return result.map((row) => Media.fromMap(row)).toList();
  }

  Media? getMediaById(int id) {
    final stmt = _db.prepare('SELECT * FROM media WHERE id = ?');
    final result = stmt.select([id]);
    stmt.close();

    if (result.isNotEmpty) {
      return Media.fromMap(result.first);
    }
    return null;
  }

  // Used to populate initial data or add new media
  Media addMedia(Media media) {
    final stmt = _db.prepare('INSERT INTO media (title, type, year, image_url, description) VALUES (?, ?, ?, ?, ?)');
    stmt.execute([media.title, media.type, media.year, media.imageUrl, media.description]);
    stmt.close();
    
    return Media(
      id: _db.lastInsertRowId,
      title: media.title,
      type: media.type,
      year: media.year,
      imageUrl: media.imageUrl,
      description: media.description,
    );
  }

  void deleteMedia(int id) {
    final stmt = _db.prepare('DELETE FROM media WHERE id = ?');
    stmt.execute([id]);
    stmt.close();
  }

  List<Media> getUserMediaList(int userId, String status) {
    final stmt = _db.prepare('''
      SELECT m.* FROM media m
      JOIN user_media_status ums ON m.id = ums.media_id
      WHERE ums.user_id = ? AND ums.status = ?
    ''');
    final result = stmt.select([userId, status]);
    stmt.close();

    return result.map((row) => Media.fromMap(row)).toList();
  }

  UserMediaStatus updateMediaStatus(int userId, int mediaId, String status) {
    // Upsert equivalent: Insert or Replace
    final stmt = _db.prepare('''
      INSERT INTO user_media_status (user_id, media_id, status)
      VALUES (?, ?, ?)
      ON CONFLICT(user_id, media_id) DO UPDATE SET status = excluded.status
    ''');
    stmt.execute([userId, mediaId, status]);
    stmt.close();

    // Fetch the updated/inserted record
    final fetchStmt = _db.prepare('SELECT * FROM user_media_status WHERE user_id = ? AND media_id = ?');
    final result = fetchStmt.select([userId, mediaId]);
    fetchStmt.close();

    return UserMediaStatus.fromMap(result.first);
  }

  void removeMediaStatus(int userId, int mediaId) {
    final stmt = _db.prepare('DELETE FROM user_media_status WHERE user_id = ? AND media_id = ?');
    stmt.execute([userId, mediaId]);
    stmt.close();
  }
}
