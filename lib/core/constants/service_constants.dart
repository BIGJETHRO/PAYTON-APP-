// Define a list of network options with image paths and labels
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:payton/constants/decorators.dart';
import 'package:payton/screens/utility/service_page.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

enum ServiceFormType {
  data,
  airtime,
  cable,
  electricity,
  betting,
  internet,
  transfer
}

class NetworkOption {
  final String imagePath;
  final String label;
  final String? index;
  final String? name;

  NetworkOption(
      {required this.imagePath, required this.label, this.index, this.name});
}

class ServiceSummary {
  final String recipient;
  final String amount;
  final String service;
  final String description;
  final String date;

  ServiceSummary({
    required this.recipient,
    required this.amount,
    required this.service,
    required this.description,
    required this.date,
  });
}

class FormFieldAction {
  final Future<void> Function(BuildContext context, List<dynamic> data)? onTap;
  final Future<void> Function(String)? onChanged;

  FormFieldAction({this.onTap, this.onChanged});
}

class PaymentInfo {
  String? recipient;
  final String amount;
  final String phone;
  String? variation_code;
  String? subscription_type;
  String? quantity;

  PaymentInfo({
    this.recipient,
    required this.amount,
    required this.phone,
    this.variation_code,
    this.subscription_type,
    this.quantity,
  });

  toJson() {
    Map<String, dynamic> json = {
      'amount': amount,
      'phone': phone,
    };

    if (recipient != null) {
      json['recipient'] = recipient;
    }

    if (variation_code != null) {
      json['variation_code'] = variation_code;
    }

    if (subscription_type != null) {
      json['subscription_type'] = subscription_type;
    }

    if (quantity != null) {
      json['quantity'] = quantity;
    }

    return json;
  }
}

class RechargeResponse {
  final int amount;
  final String? token;
  final String status;
  final String phone;
  final String email;
  final String productName;
  final String transactionId;
  final String transactionDate;
  final String? mainToken;
  final String? mainTokenUnits;
  final double? mainTokenAmount;

  RechargeResponse({
    required this.amount,
    this.token,
    required this.status,
    required this.phone,
    required this.email,
    required this.productName,
    required this.transactionId,
    required this.transactionDate,
    this.mainToken,
    this.mainTokenUnits,
    this.mainTokenAmount,
  });

  // Factory constructor to create RechargeResponse from JSON
  factory RechargeResponse.fromJson(Map<String, dynamic> json) {
    return RechargeResponse(
      amount: int.tryParse(json['amount'].toString()) ?? 0,
      token: json['token'] ?? '',
      // Ensure token is not null
      status: json['status'] ?? '',
      // Ensure status is not null
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      productName: json['product_name'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      transactionDate: json['transaction_date'] ?? '',
      mainToken: json['main_token'],
      mainTokenUnits: json['main_token_units'],
      mainTokenAmount: json['main_token_amount'] != null
          ? (json['main_token_amount'] as num).toDouble()
          : null,
    );
  }

  // Method to convert RechargeResponse to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'amount': amount,
      'token': token,
      'status': status,
      'phone': phone,
      'email': email,
      'product_name': productName,
      'transaction_id': transactionId,
      'transaction_date': transactionDate,
    };

    // Include optional fields only if they are not null
    if (mainToken != null) {
      data['main_token'] = mainToken;
    }
    if (mainTokenUnits != null) {
      data['main_token_units'] = mainTokenUnits;
    }
    if (mainTokenAmount != null) {
      data['main_token_amount'] = mainTokenAmount;
    }

    return data;
  }
}

class ServiceCategoryItem {
  final String label;
  final String name;
  final String image;
  final String id;

  ServiceCategoryItem(
      {required this.name,
      required this.label,
      required this.image,
      required this.id});

  factory ServiceCategoryItem.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryItem(
      id: json['_id'],
      name: json["name"],
      label: json['name'],
      image: json['logoUrl'],
    );
  }
}

class CategoryProductItem {
  final String validity;
  final String bundleCode;
  final String amount;
  final bool isAmountFixed;

  CategoryProductItem(
      {required this.validity,
      required this.amount,
      required this.bundleCode,
      required this.isAmountFixed});

  factory CategoryProductItem.fromJson(Map<String, dynamic> json) {
    return CategoryProductItem(
        validity: json['validity'],
        bundleCode: json['bundleCode'],
        amount: json['amount'],
        isAmountFixed: json["isAmountFixed"]);
  }
}

final List<NetworkOption> networkOptions = [
  NetworkOption(imagePath: 'assets/images/mtn.jpg', label: 'MTN', index: "0"),
  NetworkOption(
      imagePath: 'assets/images/airtel.png', label: 'Airtel', index: "1"),
  NetworkOption(
      imagePath: 'assets/images/9mobile.png', label: '9mobile', index: "2"),
  NetworkOption(imagePath: 'assets/images/glo.png', label: 'Glo', index: "3"),
];

final List<NetworkOption> cableOptions = [
  NetworkOption(imagePath: 'assets/images/dstv.png', label: 'dstv', index: "0"),
  NetworkOption(imagePath: 'assets/images/gotv.png', label: 'gotv', index: "1"),
  NetworkOption(
      imagePath: 'assets/images/startimes.png', label: 'star', index: "2"),
];

final List<NetworkOption> meterOptions = [
  NetworkOption(
    imagePath: 'assets/images/ikeja.png',
    label: 'Ikeja Electric',
    index: "0",
    name: "1",
  ),
  NetworkOption(
    imagePath: 'assets/images/eko.png',
    label: 'Eko Electricity',
    index: "1",
    name: "2",
  ),
  NetworkOption(
    imagePath: 'assets/images/kano.jpg',
    label: 'Kano Electricity',
    index: "2",
    name: "3",
  ),
  NetworkOption(
    imagePath: 'assets/images/phcn.png',
    label: 'Port Harcourt Electricity',
    index: "3",
    name: "4",
  ),
  NetworkOption(
    imagePath: 'assets/images/jos.png',
    label: 'Jos Electricity',
    index: "4",
    name: "5",
  ),
  NetworkOption(
    imagePath: 'assets/images/ibadan.png',
    label: 'Ibadan Electricity',
    index: "5",
    name: "6",
  ),
  NetworkOption(
    imagePath: 'assets/images/kaduna.png',
    label: 'Kaduna Electricity',
    index: "6",
    name: "7",
  ),
  NetworkOption(
    imagePath: 'assets/images/abuja.png',
    label: 'Abuja Electricity',
    index: "7",
    name: "8",
  ),
  NetworkOption(
    imagePath: 'assets/images/enugu.png',
    label: 'Enugu Electricity',
    index: "8",
    name: "9",
  ),
  NetworkOption(
    imagePath: 'assets/images/bedc.png',
    label: 'Benin Electricity',
    index: "9",
    name: "10",
  ),
  NetworkOption(
    imagePath: 'assets/images/enugu.png',
    label: 'ABA Electric',
    index: "10",
    name: "11",
  ),
  NetworkOption(
    imagePath: 'assets/images/yola.png',
    label: 'Yola Electricity',
    index: "11",
    name: "12",
  ),
];

final List<NetworkOption> bettingOptions = [
  NetworkOption(
      imagePath: "assets/images/betking.png", label: "Betking", index: "0"),
  NetworkOption(
      imagePath: "assets/images/bet365.png", label: "Bet365", index: "1"),
  NetworkOption(
      imagePath: "assets/images/betnaija.png", label: "BetNaija", index: "2"),
  NetworkOption(
      imagePath: "assets/images/sporty.png", label: "Sportybet", index: "3"),
];

final List<NetworkOption> internetOptions = [
  NetworkOption(
      imagePath: "assets/images/smile.png",
      label: "Smile",
      index: "0",
      name: "smile"),
];

class FormFieldConfig {
  final String label;
  final String hintText;
  final bool isDropdown;
  final bool readOnly;
  final String? Function(String?)? validator;
  final Future<void> Function()? onTap;
  final Future<void> Function(String)? onChanged;
  final String controllerName;
  final bool isNumber;

  FormFieldConfig({
    required this.label,
    required this.hintText,
    required this.controllerName,
    this.isDropdown = false,
    this.readOnly = false,
    this.validator,
    this.onTap,
    this.onChanged,
    this.isNumber = false,
  });
}

final List<NetworkOption> paymentOptions = [
  NetworkOption(
    imagePath: 'assets/images/dstv.png',
    label: 'change',
    index: "0",
    name: "change",
  ),
  NetworkOption(
    imagePath: 'assets/images/gotv.png',
    label: 'renew',
    index: "1",
    name: "renew",
  ),
];

final List<NetworkOption> billPaymentOptions = [
  NetworkOption(
    imagePath: 'assets/images/dstv.png',
    label: 'Prepaid',
    index: "0",
    name: "Prepaid",
  ),
  NetworkOption(
    imagePath: 'assets/images/gotv.png',
    label: 'Postpaid',
    index: "1",
    name: "Postpaid",
  ),
];

List<FormFieldConfig> getDataFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Network",
      hintText: "Select Network",
      onTap: actions["service"]?.onTap != null
          ? () => actions["service"]!.onTap!(context, [])
          : null,
      controllerName: "service",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Plan",
      hintText: "Select Plan",
      isDropdown: true,
      readOnly: true,
      controllerName: "plan",
      onTap: actions["plan"]?.onTap != null
          ? () => actions["plan"]!.onTap!(context, [])
          : null,
    ),
    FormFieldConfig(
      label: "Phone Number",
      hintText: "Enter Phone Number",
      validator: validators["phone"],
      controllerName: "phone",
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      readOnly: true,
    ),
  ];
}

List<FormFieldConfig> getSafeHavenDataFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Network",
      hintText: "Select Network",
      onTap: actions["service_category_name"]?.onTap != null
          ? () => actions["service_category_name"]!.onTap!(context, [])
          : null,
      controllerName: "service_category_name",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Plan",
      hintText: "Select Plan",
      isDropdown: true,
      readOnly: true,
      controllerName: "bundle_code",
      onTap: actions["bundle_code"]?.onTap != null
          ? () => actions["bundle_code"]!.onTap!(context, [])
          : null,
    ),
    FormFieldConfig(
      label: "Phone Number",
      hintText: "Enter Phone Number",
      validator: validators["phone_number"],
      controllerName: "phone_number",
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      readOnly: true,
    ),
  ];
}

List<FormFieldConfig> getAirtimeFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Network",
      hintText: "Select Network",
      onTap: actions["service"]?.onTap != null
          ? () => actions["service"]!.onTap!(context, [])
          : null,
      controllerName: "service",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Phone Number",
      hintText: "Enter Phone Number",
      validator: validators["phone"],
      controllerName: "phone",
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      validator: validators["amount"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getSafeHavenAirtimeFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Network",
      hintText: "Select Network",
      onTap: actions["service_category_name"]?.onTap != null
          ? () => actions["service_category_name"]!.onTap!(context, [])
          : null,
      controllerName: "service_category_name",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Phone Number",
      hintText: "Enter Phone Number",
      validator: validators["phone_number"],
      controllerName: "phone_number",
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      validator: validators["amount"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getCableFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Network",
      hintText: "Select Network",
      onTap: actions["service"]?.onTap != null
          ? () => actions["service"]!.onTap!(context, [])
          : null,
      controllerName: "service",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Plan",
      hintText: "Select Plan",
      isDropdown: true,
      readOnly: true,
      controllerName: "plan",
      onTap: actions["plan"]?.onTap != null
          ? () => actions["plan"]!.onTap!(context, [])
          : null,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      validator: validators["amount"],
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Decoder Number",
      hintText: "Enter your decoder number",
      validator: validators["decoder"],
      controllerName: "decoder",
      onChanged: changes["decoder"],
    ),
    FormFieldConfig(
      label: "Customer",
      hintText: "Customer Name",
      validator: validators["customer"],
      controllerName: "customer",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Payment Type",
      hintText: "Select Payment Type",
      validator: validators["paymentType"],
      controllerName: "paymentType",
      isDropdown: true,
      readOnly: true,
      onTap: actions["paymentType"]?.onTap != null
          ? () => actions["paymentType"]!.onTap!(context, [])
          : null,
    ),
    FormFieldConfig(
      label: "Phone",
      hintText: "Enter Phone Number",
      controllerName: "phone",
      validator: validators["phone"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getSafeHavenCableFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Network",
      hintText: "Select Network",
      onTap: actions["service_category_name"]?.onTap != null
          ? () => actions["service_category_name"]!.onTap!(context, [])
          : null,
      controllerName: "service_category_name",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Plan",
      hintText: "Select Plan",
      isDropdown: true,
      readOnly: true,
      controllerName: "bundle_code",
      onTap: actions["bundle_code"]?.onTap != null
          ? () => actions["bundle_code"]!.onTap!(context, [])
          : null,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      validator: validators["amount"],
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Decoder Number",
      hintText: "Enter your decoder number",
      validator: validators["card_number"],
      controllerName: "card_number",
      onChanged: changes["card_number"],
    ),
    FormFieldConfig(
      label: "Customer",
      hintText: "Customer Name",
      validator: validators["customer"],
      controllerName: "customer",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Phone",
      hintText: "Enter Phone Number",
      controllerName: "phone_number",
      validator: validators["phone_number"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getElectricityFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Electricity Provider",
      hintText: "Select Biller",
      onTap: actions["service"]?.onTap != null
          ? () => actions["service"]!.onTap!(context, [])
          : null,
      controllerName: "service",
      isDropdown: true,
      readOnly: true,
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Payment Type",
      hintText: "Select Payment Type",
      validator: validators["paymentType"],
      controllerName: "paymentType",
      isDropdown: true,
      readOnly: true,
      onTap: actions["paymentType"]?.onTap != null
          ? () => actions["paymentType"]!.onTap!(context, [])
          : null,
    ),
    FormFieldConfig(
      label: "Meter Number",
      hintText: "Enter your meter number",
      validator: validators["meter"],
      controllerName: "meter",
      onChanged: changes["meter"],
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Customer",
      hintText: "Customer Name",
      validator: validators["customer"],
      controllerName: "customer",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      validator: validators["amount"],
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Phone",
      hintText: "Enter Phone Number",
      controllerName: "phone",
      validator: validators["phone"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getSafeHavenElectricityFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Electricity Provider",
      hintText: "Select Biller",
      onTap: actions["service_category_name"]?.onTap != null
          ? () => actions["service_category_name"]!.onTap!(context, [])
          : null,
      controllerName: "service_category_name",
      isDropdown: true,
      readOnly: true,
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Vend Type",
      hintText: "Vend Type",
      validator: validators["vend_type"],
      controllerName: "vend_type",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Meter Number",
      hintText: "Enter your meter number",
      validator: validators["meter_number"],
      controllerName: "meter_number",
      onChanged: changes["meter_number"],
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Customer",
      hintText: "Customer Name",
      validator: validators["customer"],
      controllerName: "customer",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Plan Amount",
      controllerName: "amount",
      validator: validators["amount"],
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Phone",
      hintText: "Enter Phone Number",
      controllerName: "phone_number",
      validator: validators["phone_number"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getBettingFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Betting Platform",
      hintText: "Select Betting Platform",
      onTap: actions["service"]?.onTap != null
          ? () => actions["service"]!.onTap!(context, [])
          : null,
      controllerName: "service",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Account Number",
      hintText: "Enter your account number",
      validator: validators["account"],
      controllerName: "account",
      onChanged: changes["account"],
      isNumber: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Funding Amount",
      controllerName: "amount",
      validator: validators["amount"],
      isNumber: true,
    ),
  ];
}

List<FormFieldConfig> getInternetFormFields(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
      label: "Internet Provider",
      hintText: "Select Internet Provider",
      onTap: actions["service"]?.onTap != null
          ? () => actions["service"]!.onTap!(context, [])
          : null,
      controllerName: "service",
      isDropdown: true,
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Account ID",
      hintText: "Internet Account ID",
      controllerName: "account",
      validator: validators["account"],
    ),
    FormFieldConfig(
      label: "Customer Name",
      hintText: "Enter your customer name",
      validator: validators["customer"],
      controllerName: "customer",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Email",
      hintText: "Enter your email",
      validator: validators["email"],
      controllerName: "email",
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Funding Amount",
      controllerName: "amount",
      validator: validators["amount"],
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Plan",
      hintText: "Select Plan",
      isDropdown: true,
      readOnly: true,
      controllerName: "plan",
      onTap: actions["plan"]?.onTap != null
          ? () => actions["plan"]!.onTap!(context, [])
          : null,
    ),
  ];
}

List<FormFieldConfig> getTransferFormDetails(
    {required BuildContext context,
    required Map<String, String? Function(String?)?> validators,
    required Map<String, Future<void> Function(String)?> changes,
    required Map<String, FormFieldAction> actions}) {
  return [
    FormFieldConfig(
        label: "User Tag",
        hintText: "Enter user tag",
        validator: validators["tag"],
        controllerName: "tag",
        onChanged: changes["tag"]),
    FormFieldConfig(
      label: "Customer Name",
      hintText: "Enter your customer name",
      validator: validators["customer"],
      controllerName: "customer",
      readOnly: true,
    ),
    FormFieldConfig(
      label: "Amount",
      hintText: "Transfer Amount",
      controllerName: "amount",
      validator: validators["amount"],
      isNumber: true,
    ),
  ];
}

// Modal helper class
class ModalHelper {
  static void showProviderSelectionModal({
    required BuildContext context,
    required List<dynamic> data,
    required Function(dynamic) onSelect,
  }) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 400,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];
              return ListTile(
                title: Text(item.name),
                onTap: () {
                  onSelect(item);
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  static void showCategoryProductSelectionModal({
    required BuildContext context,
    required List<CategoryProductItem> data,
    required Function(CategoryProductItem) onSelect,
  }) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 400,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];
              return ListTile(
                title: Text(item.bundleCode),
                onTap: () {
                  onSelect(item);
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  static void showServiceSelectionModal({
    required BuildContext context,
    required List<dynamic> data,
    required Function(dynamic) onSelect,
  }) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final option = data[index];
              return GestureDetector(
                onTap: () {
                  onSelect(option);
                  Navigator.pop(context);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: shadowBox,
                  child: Row(
                    children: [
                      Container(
                        width: 50.0,
                        height: 50.0,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: ClipOval(
                            child: Image.network(
                              option.image,
                              width: 35.0,
                              height: 35.0,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          option.label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  static void showServiceCategorySelectionModal({
    required BuildContext context,
    required List<ServiceCategoryItem> data,
    required Function(ServiceCategoryItem) onSelect,
  }) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final option = data[index];
              return GestureDetector(
                onTap: () {
                  onSelect(option);
                  Navigator.pop(context);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: shadowBox,
                  child: Row(
                    children: [
                      Container(
                        width: 50.0,
                        height: 50.0,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: ClipOval(
                            child: Image.network(
                              option.image,
                              width: 35.0,
                              height: 35.0,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          option.label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  static void showBankSelectionModal({
    required BuildContext context,
    required List<dynamic> data,
    required Function(dynamic) onSelect,
  }) {
    TextEditingController searchController = TextEditingController();
    ValueNotifier<List<dynamic>> filteredData = ValueNotifier(data);

    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.7,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          labelText: 'Search',
                          hintText: 'Search banks...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                        ),
                        onChanged: (value) {
                          filteredData.value = data
                              .where((option) =>
                                  RegExp(value, caseSensitive: false)
                                      .hasMatch(option.label))
                              .toList();
                        },
                      ),
                      const SizedBox(height: 10),
                      Flexible(
                        child: ValueListenableBuilder<List<dynamic>>(
                          valueListenable: filteredData,
                          builder: (context, filteredOptions, _) {
                            if (filteredOptions.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No banks found.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            }
                            return ListView.builder(
                              shrinkWrap: true,
                              itemCount: filteredOptions.length,
                              itemBuilder: (context, index) {
                                final option = filteredOptions[index];
                                return GestureDetector(
                                  onTap: () {
                                    onSelect(option);
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    margin: const EdgeInsets.only(bottom: 20),
                                    decoration: shadowBox,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            option.label,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

void showErrorPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.error(
      message: message,
    ),
  );
}
