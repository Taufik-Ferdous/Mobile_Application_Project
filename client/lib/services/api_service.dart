import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media.dart';
import '../models/user.dart';
import '../models/calendar_entry.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8080';
  static const String _tokenKey = 'jwt_token';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Auth Methods
  Future<User?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['token']);
      return User.fromJson(data['user']);
    }
    throw Exception('Failed to login: ${response.body}');
  }

  Future<User?> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['token']);
      return User.fromJson(data['user']);
    }
    throw Exception('Failed to register: ${response.body}');
  }

  // Media Methods
  Future<List<Media>> getTrending() async {
    final response = await http.get(Uri.parse('$baseUrl/media'), headers: await _headers());
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Media.fromJson(e)).take(4).toList();
    }
    return [];
  }

  Future<List<Media>> getMediaByType(String type) async {
    final response = await http.get(Uri.parse('$baseUrl/media?type=$type'), headers: await _headers());
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Media.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<Media>> searchMedia({String? type, int? year, String? query}) async {
    var url = '$baseUrl/media?';
    if (type != null && type != 'All') url += 'type=${type.toLowerCase()}&';
    if (year != null) url += 'year=$year&';
    if (query != null && query.isNotEmpty) url += 'search=$query&';
    
    final response = await http.get(Uri.parse(url), headers: await _headers());
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Media.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> updateMediaStatus(int mediaId, String status) async {
    final response = await http.post(
      Uri.parse('$baseUrl/media/secure/status/update'),
      headers: await _headers(),
      body: jsonEncode({'media_id': mediaId, 'status': status}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update status: ${response.body}');
    }
  }

  Future<Media> addMedia(String title, String type, String? yearStr, String? imageUrl, String? description) async {
    final response = await http.post(
      Uri.parse('$baseUrl/media/secure'),
      headers: await _headers(),
      body: jsonEncode({
        'title': title,
        'type': type.toLowerCase(),
        'year': yearStr,
        'image_url': imageUrl,
        'description': description,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Media.fromJson(data['media']);
    }
    throw Exception('Failed to add media: ${response.body}');
  }

  Future<void> deleteMedia(int mediaId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/media/secure/$mediaId'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete media: ${response.body}');
    }
  }

  // Calendar Methods
  Future<List<CalendarEntry>> getCalendarEntries() async {
    return [];
  }

  Future<List<Media>> getUserList(int userId, String listType) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/$userId/${listType.toLowerCase()}'),
      headers: await _headers(),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Media.fromJson(e)).toList();
    }
    return [];
  }
}
