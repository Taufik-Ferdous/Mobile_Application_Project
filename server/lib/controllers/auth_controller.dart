import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/user_service.dart';
import '../utils/auth_utils.dart';

class AuthController {
  final UserService _userService = UserService();

  Router get router {
    final router = Router();

    router.post('/register', _register);
    router.post('/login', _login);

    return router;
  }

  Future<Response> _register(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);

      final name = data['name'];
      final email = data['email'];
      final password = data['password'];

      if (name == null || email == null || password == null) {
        return Response.badRequest(body: jsonEncode({'error': 'Missing fields'}));
      }

      final user = _userService.registerUser(name, email, password);
      
      if (user == null) {
        return Response.badRequest(body: jsonEncode({'error': 'User registration failed. Email might already exist.'}));
      }

      final token = AuthUtils.generateJwt(user.id!);

      return Response.ok(
        jsonEncode({'message': 'User registered', 'token': token, 'user': user.toMap()}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
    }
  }

  Future<Response> _login(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);

      final email = data['email'];
      final password = data['password'];

      if (email == null || password == null) {
        return Response.badRequest(body: jsonEncode({'error': 'Missing email or password'}));
      }

      final user = _userService.loginUser(email, password);

      if (user == null) {
        return Response.forbidden(jsonEncode({'error': 'Invalid email or password'}));
      }

      final token = AuthUtils.generateJwt(user.id!);

      return Response.ok(
        jsonEncode({'message': 'Login successful', 'token': token, 'user': user.toMap()}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
    }
  }
}
