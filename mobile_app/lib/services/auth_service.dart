import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class AuthService {
  // Override per platform with --dart-define=FREZO_API_BASE_URL=...
  static const String baseUrl = String.fromEnvironment(
    'FREZO_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 15));
    final data = _decode(response);
    if (response.statusCode != 201) throw Exception(_errorMessage(data));
    return data;
  }

static Future<void> login({
  required String username,
  required String password,
}) async {
  final response = await http.post(
    Uri.parse('$baseUrl/auth/login/'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'username': username.trim(),
      'password': password,
    }),
  ).timeout(const Duration(seconds: 20));

  final data = _decode(response);

  if (response.statusCode != 200) {
    throw Exception(_errorMessage(data));
  }

  final access = data['access'];
  final refresh = data['refresh'];

  if (access is! String || access.isEmpty ||
      refresh is! String || refresh.isEmpty) {
    throw Exception('Login failed: JWT tokens were not returned.');
  }

  final prefs = await SharedPreferences.getInstance();

  await prefs.setString('access_token', access);
  await prefs.setString('refresh_token', refresh);

  // Confirm that the access token was saved.
  final savedToken = prefs.getString('access_token');
  if (savedToken == null || savedToken.isEmpty) {
    throw Exception('Unable to save login session.');
  }
}


  static Future<Map<String, dynamic>> currentUser() async {
    final response = await _authorizedGet('/auth/me/');
    final data = _decode(response);
    if (response.statusCode != 200) throw Exception(_errorMessage(data));
    return data;
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await _authorizedGet('/profile/');
    final data = _decode(response);
    if (response.statusCode != 200) throw Exception(_errorMessage(data));
    return data;
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    final response = await _authorizedPatch('/profile/', {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
    });
    final data = _decode(response);
    if (response.statusCode != 200) throw Exception(_errorMessage(data));
    return data;
  }

  static Future<http.Response> _authorizedGet(String path) async {
    final token = await _accessToken();
    return http.get(Uri.parse('$baseUrl$path'),
      headers: {'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 15));
  }

  static Future<http.Response> _authorizedPatch(
      String path, Map<String, dynamic> body) async {
    final token = await _accessToken();
    return http.patch(Uri.parse('$baseUrl$path'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode(body)).timeout(const Duration(seconds: 15));
  }

  static Future<String> _accessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null) throw Exception('Please sign in again.');
    return token;
  }




static Future<Map<String, dynamic>> uploadFoodImage({
  required Uint8List bytes,
  required String filename,
}) async {
  if (bytes.isEmpty) {
    throw Exception('Selected image is empty.');
  }

  final token = await _accessToken();

  String? extension;
  String? mime;

  // Detect JPEG
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    extension = 'jpg';
    mime = 'image/jpeg';
  }

  // Detect PNG
  else if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    extension = 'png';
    mime = 'image/png';
  }

  // Detect WEBP
  else if (bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    extension = 'webp';
    mime = 'image/webp';
  }

  if (extension == null || mime == null) {
    throw Exception(
      'Invalid image data. Please select a valid JPG, PNG, or WEBP image.',
    );
  }

  final request = http.MultipartRequest(
    'POST',
    Uri.parse('$baseUrl/food-images/upload/'),
  );

  request.headers['Authorization'] = 'Bearer $token';

  request.files.add(
    http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: 'food_image.$extension',
      contentType: MediaType.parse(mime),
    ),
  );

  try {
    final streamed = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(streamed);
    final data = _decode(response);

    if (response.statusCode != 201) {
      throw Exception(_errorMessage(data));
    }

    return data;
  } on http.ClientException catch (e) {
    throw Exception('Network error: ${e.message}');
  } on TimeoutException {
    throw Exception('Upload timed out. Check your backend connection.');
  }
}


  static Future<Map<String, dynamic>> analyzeFoodImage(int imageId) async {
    final token = await _accessToken();
    final response = await http.post(
      Uri.parse('$baseUrl/food-images/$imageId/analyze/'),
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 100));
    final data = _decode(response);
    if (response.statusCode != 200) throw Exception(_errorMessage(data));
    return data;
  }

  

static Future<List<Map<String, dynamic>>> getFoodImageHistory() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('access_token');

  if (token == null || token.isEmpty) {
    throw Exception('Session expired. Please log in again.');
  }

  final response = await http.get(
    Uri.parse('$baseUrl/food-images/history/'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  ).timeout(const Duration(seconds: 20));

  if (response.statusCode == 401) {
    await logout();
    throw Exception('Your session expired. Please log in again.');
  }

  final data = _decode(response);

  if (response.statusCode != 200) {
    throw Exception(_errorMessage(data));
  }

  final results = data['results'];

  if (results is! List) return [];

  return results
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}


  static Future<void> deleteFoodImage(int imageId) async {
    final token = await _accessToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/food-images/$imageId/'),
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 204) {
      final data = _decode(response);
      throw Exception(_errorMessage(data));
    }
  }

  static Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token') != null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  static Map<String, dynamic> _decode(http.Response response) {
    if (response.body.trim().isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'detail': 'Unexpected server response.'};
    } on FormatException {
      return {'detail': 'The server returned an unreadable response. Please try again.'};
    }
  }

  static String _errorMessage(Map<String, dynamic> data) {
    if (data['detail'] is String) return data['detail'];
    return data.entries.map((e) => '${e.key}: ${e.value}').join('\n');
  }
}
