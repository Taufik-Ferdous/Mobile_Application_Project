import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

class AuthUtils {
  static const String _secretKey = 'super_secret_jwt_key_for_media_tracker';

  static String hashPassword(String password) {
    // In a real application, you should also add a unique salt per user.
    // For simplicity, we are doing a basic SHA-256 hash here.
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  static String generateJwt(int userId) {
    final jwt = JWT(
      {
        'id': userId,
      },
    );

    return jwt.sign(SecretKey(_secretKey), expiresIn: Duration(days: 30));
  }

  static int? verifyJwt(String token) {
    try {
      final jwt = JWT.verify(token, SecretKey(_secretKey));
      return jwt.payload['id'] as int?;
    } catch (e) {
      return null;
    }
  }
}
