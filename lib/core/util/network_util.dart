import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HttpUtil {
  // Base URL of the API
  final String baseUrl;

  HttpUtil(this.baseUrl);

  // Get token from SharedPreferences
  Future<String?> _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<String?> _getFCMToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('fcmToken');
  }

  // Make an HTTP GET request
  Future<http.Response> get(String endpoint,
      {bool authenticated = true}) async {
    String url = '$baseUrl$endpoint';
    Map<String, String> headers = {};

    if (authenticated) {
      String? token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    headers['Content-Type'] = 'application/json';

    return await http.get(Uri.parse(url), headers: headers);
  }

  // Make an HTTP POST request
  Future<http.Response> post(String endpoint, Map<String, dynamic>? body,
      {bool authenticated = true}) async {
    String url = '$baseUrl$endpoint';
    Map<String, String> headers = {};

    if (authenticated) {
      String? token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    String? fcmToken = await _getFCMToken();
    if (fcmToken != null) {
      headers['deviceId'] = '$fcmToken';
    }

    headers['Content-Type'] = 'application/json';

    return await http.post(Uri.parse(url),
        headers: headers, body: jsonEncode(body));
  }
}
