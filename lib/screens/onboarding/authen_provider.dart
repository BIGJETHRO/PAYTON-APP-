import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:payton/constants/url_constants.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/providers/local_storage.dart';
import 'package:payton/screens/home/home_screen.dart';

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
  final bool verified;
  final String user_tag;
  final bool pin_set;
  final String id;

  UserDet({
    required this.fullname,
    required this.phone,
    required this.email,
    required this.wallet,
    required this.verified,
    required this.user_tag,
    required this.pin_set,
    required this.id,
  });

  // Factory method to create UserData from a map (i.e., API response)
  factory UserDet.fromJson(Map<String, dynamic> json) {
    return UserDet(
      fullname: json['fullname'],
      phone: json['phone'],
      email: json['email'],
      wallet: json['wallet'].toString(),
      verified: json['verified_email'],
      user_tag: json["user_tag"],
      pin_set: json["pin_set"],
      id: json["id"].toString(),
    );
  }

  // CopyWith method to create a new instance with updated values
  UserDet copyWith({
    String? fullname,
    String? phone,
    String? email,
    String? wallet,
    bool? verified,
    String? user_tag,
    bool? pin_set,
    String? id,
  }) {
    return UserDet(
      fullname: fullname ?? this.fullname,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      wallet: wallet ?? this.wallet,
      verified: verified ?? this.verified,
      user_tag: user_tag ?? this.user_tag,
      pin_set: pin_set ?? this.pin_set,
      id: id ?? this.id,
    );
  }
}

class TransactionResponse {
  final bool success;
  final String message;

  TransactionResponse({required this.message, required this.success});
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
      Uri.parse('$baseUrl/auth/user/signup'),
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
      Uri.parse('$baseUrl/auth/user/signin'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      saveLoginData(responseBody["token"], responseBody["user"]);

      print(responseBody);

      final User = UserDet.fromJson(responseBody['user']);

      // Store the user data in the provider
      ref.read(userDetailsProvider.notifier).state = User;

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
      Uri.parse('$baseUrl/auth/user/verifyotp'),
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
    final response = await HttpUtil(baseUrl)
        .post("/auth/user/reset-password", {"email": email});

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

  Future<dynamic> changePassword(
      Map<String, dynamic> data, WidgetRef ref) async {
    final response =
        await HttpUtil(baseUrl).post("/auth/user/set-password", data);

    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final stat = responseBody['status'] ?? 'Password successfully reset';
      return stat;
    } else {
      // Handle the error and print the error message
      final error = responseBody['message'] ?? 'Process failed';
      return error;
    }
  }

  // Function to sign in an existing user
  Future<TransactionResponse> setTransactionPin(
      Map<String, dynamic> data, WidgetRef ref) async {
    try {
      final response =
          await HttpUtil(baseUrl).post("/auth/user/transaction-pin", data);
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;

      print(responseBody);

      if (response.statusCode == 200) {
        final status =
            responseBody['status'] as String? ?? 'Pin successfully set';

        // Safely update user data
        ref.read(userDetailsProvider.notifier).update((state) {
          if (state != null) {
            return state.copyWith(pin_set: true);
          }
          return state;
        });

        final response = TransactionResponse(message: status, success: true);

        return response;
      } else {
        return TransactionResponse(
            message: responseBody['message'] as String? ?? 'Process failed',
            success: false);
      }
    } catch (e) {
      // Handle network or other errors
      return TransactionResponse(
          message: 'An error occurred while setting the PIN', success: false);
    }
  }


  Future<TransactionResponse> updateTransactionPin(
      Map<String, dynamic> data, WidgetRef ref) async {
    try {
      final response =
      await HttpUtil(baseUrl).post("/auth/user/transaction-pin/update", data);
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;

      print(responseBody);

      if (response.statusCode == 200) {
        final status =
            responseBody['message'] as String? ?? 'Pin successfully updated';



        final response = TransactionResponse(message: status, success: true);

        return response;
      } else {
        return TransactionResponse(
            message: responseBody['message'] as String? ?? 'Process failed',
            success: false);
      }
    } catch (e) {
      // Handle network or other errors
      return TransactionResponse(
          message: 'An error occurred while updating the PIN', success: false);
    }
  }
}


