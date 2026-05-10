import 'dart:convert';
import 'package:shelf/shelf.dart';
import '../utils/auth_utils.dart';

class AuthMiddleware {
  static Middleware get requireAuth => (innerHandler) {
    return (request) async {
      final authHeader = request.headers['Authorization'];

      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return Response.forbidden(jsonEncode({'error': 'Missing or invalid Authorization header'}));
      }

      final token = authHeader.substring(7);
      final userId = AuthUtils.verifyJwt(token);

      if (userId == null) {
        return Response.forbidden(jsonEncode({'error': 'Invalid or expired token'}));
      }

      // Add userId to context
      final updatedRequest = request.change(context: {'userId': userId});

      return await innerHandler(updatedRequest);
    };
  };
}
