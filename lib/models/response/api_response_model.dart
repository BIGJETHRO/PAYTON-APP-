class ApiResponseModel {
  final String status;
  String message;
  dynamic data;  // Keep as dynamic? to accept any type
  bool success;

  ApiResponseModel({
    required this.status,
    required this.message,
    this.data,
    required this.success,
  });

  factory ApiResponseModel.fromJson(Map<String, dynamic> json) {
    return ApiResponseModel(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: json['data'],  // Just pass the data as is, no conversion needed
      success: json['success'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      if (data != null) 'data': data,
      'success': success,
    };
  }
}