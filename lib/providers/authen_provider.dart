import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:payton/constants/url_constants.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/providers/local_storage.dart';
import 'package:payton/providers/state_notifier_provider/bank_provider.dart';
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
  final bool bank_set;

  UserDet(
      {required this.fullname,
      required this.phone,
      required this.email,
      required this.wallet,
      required this.verified,
      required this.user_tag,
      required this.pin_set,
      required this.id,
      required this.bank_set});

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
      bank_set: json["bank_set"],
    );
  }

  // CopyWith method to create a new instance with updated values
  UserDet copyWith(
      {String? fullname,
      String? phone,
      String? email,
      String? wallet,
      bool? verified,
      String? user_tag,
      bool? pin_set,
      String? id,
      bool? bank_set}) {
    return UserDet(
        fullname: fullname ?? this.fullname,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        wallet: wallet ?? this.wallet,
        verified: verified ?? this.verified,
        user_tag: user_tag ?? this.user_tag,
        pin_set: pin_set ?? this.pin_set,
        id: id ?? this.id,
        bank_set: bank_set ?? this.bank_set);
  }
}

class TransactionResponse {
  final bool success;
  final String message;

  TransactionResponse({required this.message, required this.success});
}

class SetTransactionResponse {
  final bool success;
  final String message;
  final bool bankSet;

  SetTransactionResponse(
      {required this.message, required this.success, required this.bankSet});
}

class BankResponseModel {
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String bankCode;
  final String recipientId;

  BankResponseModel(
      {required this.bankCode,
      required this.bankName,
      required this.accountName,
      required this.accountNumber,
      required this.recipientId});

  factory BankResponseModel.fromJson(Map<String, dynamic> json) {
    return BankResponseModel(
        bankName: json['bankName'] ?? '',
        bankCode: json['bankCode'] ?? '',
        accountNumber: json['accountNumber'] ?? "",
        // Just pass the data as is, no conversion needed
        accountName: json['accountName'] ?? "",
        recipientId: json["recipientId"] ?? "");
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'bankCode': bankCode,
      "accountName": accountName,
      'accountNumber': accountNumber,
      "recipientId": recipientId,
    };
  }
}

class BankRequestModel {
  final String accountNumber;
  final String bankCode;
  final String transactionPin;
  final String accountName;
  final String bankName;

  // Constructor with required named parameters
  BankRequestModel({
    required this.accountNumber,
    required this.bankCode,
    required this.transactionPin,
    required this.accountName,
    required this.bankName,
  });

  Map<String, dynamic> toJson() {
    return {
      'bank_name': bankName,
      'bank_code': bankCode,
      "account_name": accountName,
      'account_number': accountNumber,
      "transaction_pin": transactionPin
    };
  }
}

class AccountQueryRequestModel {
  final String accountNumber;
  final String bankCode;

  // Constructor with required named parameters
  AccountQueryRequestModel({
    required this.accountNumber,
    required this.bankCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'bank_code': bankCode,
      'account_number': accountNumber,
    };
  }
}

class AccountQueryResponseModel {
  final String accountName;
  final String accountNumber;
  final int bankId;

  AccountQueryResponseModel({
    required this.accountName,
    required this.accountNumber,
    required this.bankId,
  });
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

    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      // Parse userData from API response
      final userData = UserData.fromJson(res.data);

      // Store the user data in the provider
      ref.read(userProvider.notifier).state = userData;

      return userData;
    } else {
      // Handle the error and print the error message
      final error = res.message ?? 'Registration failed';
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

    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      saveLoginData(res.data["token"], res.data["user"]);

      final User = UserDet.fromJson(res.data['user']);

      if (User.bank_set) {
        ref.read(bankDetailsProvider.notifier).updateBankDetails(
              BankResponseModel.fromJson(res.data["user"]["bank"]),
            );
      }

      // Store the user data in the provider
      ref.read(userDetailsProvider.notifier).state = User;

      return User;
    } else {
      // Handle the error and print the error message
      final error = res.message ?? 'Registration failed';
      return error;
    }
  }

  Future<dynamic> fetchUser(WidgetRef ref) async {
    final response = await HttpUtil(baseUrl).get("/user");

    print(jsonDecode(response.body));

    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      saveUserData(res.data["user"]);

      final User = UserDet.fromJson(res.data['user']);

      // Store the user data in the provider
      ref.read(userDetailsProvider.notifier).state = User;

      return User;
    } else {
      // Handle the error and print the error message
      final error = res.message ?? 'Error fetching user failed';
      return error;
    }
  }

  // Function to confirm email OTP
  Future<ApiResponseModel> confirmEmailOtp(String otp, String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/user/verifyotp'),
      headers: {
        'Content-Type': 'application/json',
        'email': email,
        'otp': otp,
      },
    );

    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      return res;
    } else {
      // Handle the error and print the error message
      final error = res.message ?? 'Registration failed';
      return res;
    }
  }

  // Function to sign in an existing user
  Future<ApiResponseModel> recoverPassword(String email, WidgetRef ref) async {
    final response = await HttpUtil(baseUrl)
        .post("/auth/user/reset-password", {"email": email});

    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      final stat = res.message ?? 'Recovery email sent';
      return res;
    } else {
      // Handle the error and print the error message
      final error = res.message ?? 'Process failed';
      return res;
    }
  }

  Future<ApiResponseModel> changePassword(
      Map<String, dynamic> data, WidgetRef ref) async {
    final response =
        await HttpUtil(baseUrl).post("/auth/user/set-password", data);

    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      final stat = res.message ?? 'Password successfully reset';
      return res;
    } else {
      // Handle the error and print the error message
      final error = res.message ?? 'Process failed';
      return res;
    }
  }

  // Function to sign in an existing user
  Future<SetTransactionResponse> setTransactionPin(
      Map<String, dynamic> data, WidgetRef ref) async {
    try {
      final response =
          await HttpUtil(baseUrl).post("/auth/user/transaction-pin", data);

      final res = ApiResponseModel.fromJson(jsonDecode(response.body));

      if (res.success) {
        final status = res.message as String? ?? 'Pin successfully set';

        // Safely update user data
        ref.read(userDetailsProvider.notifier).update((state) {
          if (state != null) {
            return state.copyWith(pin_set: true);
          }
          return state;
        });
        final userDet = ref.read(userDetailsProvider);

        final response = SetTransactionResponse(
            message: status, success: true, bankSet: userDet!.bank_set);

        return response;
      } else {
        return SetTransactionResponse(
          message: res.message as String? ?? 'Process failed',
          success: false,
          bankSet: false,
        );
      }
    } catch (e) {
      // Handle network or other errors
      return SetTransactionResponse(
          message: 'An error occurred while setting the PIN',
          success: false,
          bankSet: false);
    }
  }

  Future<TransactionResponse> updateTransactionPin(
      Map<String, dynamic> data, WidgetRef ref) async {
    try {
      final response = await HttpUtil(baseUrl)
          .post("/auth/user/transaction-pin/update", data);

      final res = ApiResponseModel.fromJson(jsonDecode(response.body));

      if (res.success) {
        final status = res.message as String? ?? 'Pin successfully updated';

        final response = TransactionResponse(message: status, success: true);

        return response;
      } else {
        return TransactionResponse(
          message: res.message as String? ?? 'Process failed',
          success: false,
        );
      }
    } catch (e) {
      // Handle network or other errors
      return TransactionResponse(
          message: 'An error occurred while updating the PIN', success: false);
    }
  }

  Future<ApiResponseModel> setBankDetails(
      BankRequestModel data, WidgetRef ref) async {
    try {
      final response = await HttpUtil(baseUrl)
          .post("/payment/create-recipient", data.toJson());

      final res = ApiResponseModel.fromJson(jsonDecode(response.body));

      if (res.success) {
        ref.read(bankDetailsProvider.notifier).updateBankDetails(
              BankResponseModel.fromJson(res.data),
            );

        final userDets = ref.read(userDetailsProvider);

        if (userDets != null) {
          // Update the state using copyWith
          ref.read(userDetailsProvider.notifier).state =
              userDets.copyWith(bank_set: true);
        }

        final status =
            res.message as String? ?? 'Bank details successfully created';

        return res;
      } else {
        return res;
      }
    } catch (e) {
      // Handle network or other errors
      return ApiResponseModel(
          status: "error", message: e.toString(), success: false);
    }
  }

  Future<ApiResponseModel> verifyBankDetails(
      AccountQueryRequestModel data, WidgetRef ref) async {
    try {
      final response =
          await HttpUtil(baseUrl).post("/payment/verify", data.toJson());

      final res = ApiResponseModel.fromJson(jsonDecode(response.body));

      return res;
    } catch (e) {
      // Handle network or other errors
      return ApiResponseModel(
        status: "error",
        message: e.toString(),
        success: false,
      );
    }
  }
}
