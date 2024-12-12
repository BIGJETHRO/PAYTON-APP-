import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  final String fullname;
  final String email;
  final String password;
  final String phone;

  UserData({
    required this.fullname,
    required this.email,
    required this.password,
    required this.phone,
  });

  // Factory method to create UserData from a map (i.e., API response)
  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      fullname: json['fullname'],
      email: json['email'],
      password: json['password'],
      phone: json['phone'],
    );
  }
}

class UserDet {
  final String fullname;
  final String phone;
  final String email;
  final String wallet;
  final String verified;

  UserDet(
      {required this.fullname,
      required this.phone,
      required this.email,
      required this.wallet,
      required this.verified});

  // Factory method to create UserData from a map (i.e., API response)
  factory UserDet.fromJson(Map<String, dynamic> json) {
    return UserDet(
      fullname: json['fullname'],
      phone: json['phone'],
      email: json['email'],
      wallet: json['wallet'],
      verified: json['verified'],
    );
  }
}

// Define the provider
final authProvider =
    ChangeNotifierProvider<AuthProvider>((ref) => AuthProvider());

// Provider to store the user data globally
final userProvider = StateProvider<UserData?>((ref) => null);

final userPro = StateProvider<UserDet?>((ref) => null);

// Define the AuthProvider class
class AuthProvider with ChangeNotifier {
  String? _token;
  String? _userId;

  String? get token => _token;
  String? get userId => _userId;

  // Function to handle user registration
  Future<dynamic> registerUser(String fullName, String email,
      String phoneNumber, String password, WidgetRef ref) async {
    final response = await http.post(
      Uri.parse('http://paytonapi.live:2020/auth/user/signup'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fullname': fullName,
        'email': email,
        'phone': phoneNumber,
        'password': password,
      }),
    );

    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      // Parse userData from API response
      final userData = UserData.fromJson(responseBody['userData']);

      // Store the user data in the provider
      ref.read(userProvider.notifier).state = userData;

      // Print userData for debugging
      // print(
      //     'User Data: ${userData.fullname}, ${userData.email}, ${userData.phone}');

      return userData;
    } else {
      // Handle the error and print the error message
      final error = responseBody['message'] ?? 'Registration failed';
      return error;
    }
  }

  // Function to sign in an existing user
  Future<dynamic> signInUser(
      String email, String password, WidgetRef ref) async {

    final response = await http.post(
      Uri.parse('http://paytonapi.live:2020/auth/user/signin'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
print(response);
    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      var prefs = await SharedPreferences.getInstance();

      // Saving a string value
      prefs.setString('email', email);
      prefs.setString('password', password);
      // Parse userData from API response

      final User = UserDet.fromJson(responseBody['userData']);

      // Store the user data in the provider
      ref.read(userPro.notifier).state = User;

      // Print userData for debugging
      // print(
      //     'User Data: ${User.fullname}, ${User.email}, ${User.phone}, ${User.wallet}');
      print(User);

      return User;
    } else {
      // Handle the error and print the error message
      final error = responseBody['message'] ?? 'Registration failed';
      return error;
    }
  }

  // Function to confirm email OTP
  Future<dynamic> confirmEmailOtp(String otp, String email) async {
    final response = await http.post(
      Uri.parse('http://paytonapi.live:2020/auth/user/verifyotp'),
      headers: {
        'Content-Type': 'application/json',
        'email': email,
        'otp': otp,
      },
      // body: jsonEncode({
      //   'otp': otp,
      // }),
    );

    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return "okay";
    } else {
      // Handle the error and print the error message
      final error = responseBody['message'] ?? 'Registration failed';
      return error;
    }
  }

  // Function to sign in an existing user
  Future<dynamic> recoverPassword(String email, WidgetRef ref) async {
    final response = await http.post(
      Uri.parse('http://paytonapi.live:2020/auth/user/reset-password'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
      }),
    );

    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final stat = responseBody['status'] ?? 'Recovery email sent';
      return stat;
    } else {
      // Handle the error and print the error message
      final error = responseBody['message'] ?? 'Process failed';
      return error;
    }
  }
}
