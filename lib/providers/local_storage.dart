import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// Function to save token and user details
Future<void> saveLoginData(
    String token, Map<String, dynamic> userDetails) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  // Save token
  await prefs.setString('token', token);

  // Save user details as JSON string
  String userJson = jsonEncode(userDetails);
  await prefs.setString('user', userJson);
}

Future<void> saveUserData(Map<String, dynamic> userDetails) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  // Save token

  // Save user details as JSON string
  String userJson = jsonEncode(userDetails);
  await prefs.setString('user', userJson);
}

// Function to retrieve token and user details
Future<Map<String, dynamic>?> getLoginData() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  String? token = prefs.getString('token');
  String? userJson = prefs.getString('user');

  if (token != null && userJson != null) {
    Map<String, dynamic> userDetails = jsonDecode(userJson);
    return {
      'token': token,
      'user': userDetails,
    };
  }
  return null;
}
