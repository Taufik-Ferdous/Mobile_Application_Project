import '../db/database.dart';
import '../models/user.dart';
import '../utils/auth_utils.dart';
import 'package:sqlite3/sqlite3.dart';

class UserService {
  final Database _db = DatabaseHelper().db;

  User? registerUser(String name, String email, String password) {
    try {
      final hashedPassword = AuthUtils.hashPassword(password);
      
      final stmt = _db.prepare('INSERT INTO users (name, email, password) VALUES (?, ?, ?)');
      stmt.execute([name, email, hashedPassword]);
      stmt.close();
      
      final id = _db.lastInsertRowId;
      return User(id: id, name: name, email: email, password: hashedPassword);
    } on SqliteException {
      // e.g., UNIQUE constraint failed (email already exists)
      return null;
    }
  }

  User? loginUser(String email, String password) {
    final hashedPassword = AuthUtils.hashPassword(password);
    
    final stmt = _db.prepare('SELECT * FROM users WHERE email = ? AND password = ?');
    final result = stmt.select([email, hashedPassword]);
    stmt.close();

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  User? getUserById(int id) {
    final stmt = _db.prepare('SELECT * FROM users WHERE id = ?');
    final result = stmt.select([id]);
    stmt.close();

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }
}
