import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/service_constants.dart';
import 'package:payton/core/constants/url_constants.dart';
import 'package:payton/core/constants/widgets/form_input.dart';

import 'package:payton/core/util/date_util.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/ui/screens/utility/transaction_summary_page_v2.dart';

class ServicePageV2 extends StatefulWidget {
  final ServiceFormType service;
  final String service_name;

  const ServicePageV2({required this.service, required this.service_name});

  @override
  State<ServicePageV2> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePageV2> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isFormValid = false;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String? Function(String?)?> _validators = {};
  final Map<String, FormFieldAction> _actions = {};
  final Map<String, Future<void> Function(String)?> _changes = {};

  List<CategoryProductItem> _categoryProducts = [];
  List<ServiceCategoryItem> _serviceProviders = [];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeValidators();
    _initializeActions();
    _initializeChanges();
    _initializeServiceCategories();
  }

  void _validateForm() {
    setState(() {
      _isFormValid = _formKey.currentState?.validate() ?? false;
    });
  }

  void _initializeControllers() {
    // Clear existing controllers
    _controllers.clear();

    // Add common fields
    _controllers['service_category_name'] = TextEditingController();
    _controllers['service_category_id'] = TextEditingController();
    _controllers['phone_number'] = TextEditingController();
    _controllers['amount'] = TextEditingController();

    // Add form-specific fields
    switch (widget.service) {
      case ServiceFormType.data:
        _controllers['bundle_code'] = TextEditingController();
        _controllers['validity'] = TextEditingController();
        break;

      case ServiceFormType.airtime:
        _controllers['amount'] = TextEditingController();
        break;

      case ServiceFormType.cable:
        _controllers['card_number'] = TextEditingController();
        _controllers['bundle_code'] = TextEditingController();
        _controllers["customer"] = TextEditingController();
        _controllers['validity'] = TextEditingController();
        break;

      case ServiceFormType.electricity:
        _controllers['meter_number'] = TextEditingController();
        _controllers["customer"] = TextEditingController();
        _controllers['vend_type'] = TextEditingController();
        break;

      default:
        break;
    }
  }

  void _initializeValidators() {
    _validators['phone_number'] = (value) {
      if (value == null || value.isEmpty) {
        return 'Phone number cannot be empty';
      }
      return null;
    };

    _validators['meter_number'] = (value) {
      if (value == null || value.isEmpty) {
        return 'Meter number cannot be empty';
      }
      return null;
    };

    _validators['amount'] = (value) {
      if (value == null || value.isEmpty) {
        return 'Amount cannot be empty';
      }

      if (widget.service == ServiceFormType.cable) {
        // Check if the value is a valid number
        if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(value)) {
          return 'Amount must be a valid number';
        }
      } else {
        if (!RegExp(r'^\d+$').hasMatch(value)) {
          return 'Amount must contain only numbers';
        }
      }

      // Convert to number and check for negative values
      double? amount = double.tryParse(value);
      if (amount == null) {
        return 'Please enter a valid amount';
      }

      if (amount <= 0) {
        return 'Amount must be greater than 0';
      }

      return null;
    };
  }

  void _initializeActions() {
    switch (widget.service) {
      case ServiceFormType.airtime:
        _actions['service_category_name'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceCategorySelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service_category_name']!.text = provider.name;
                _controllers['service_category_id']!.text = provider.id;
              },
            );
          },
        );

      case ServiceFormType.data:
        _actions['validity'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showCategoryProductSelectionModal(
              context: context,
              data: _categoryProducts,
              onSelect: (plan) {
                _controllers['bundle_code']!.text = plan.bundleCode;
                _controllers["validity"]!.text = plan.validity;
                _controllers['amount']!.text = '${plan.amount}';
              },
            );
          },
        );

        _actions['service_category_name'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceCategorySelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service_category_name']!.text = provider.name;
                _controllers['service_category_id']!.text = provider.id;
                await _fetchCategoryProducts(provider.id);
              },
            );
          },
        );

        break;

      case ServiceFormType.cable:
        _actions['service_category_name'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceCategorySelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service_category_name']!.text = provider.name;
                _controllers['service_category_id']!.text = provider.id;
                await _fetchCategoryProducts(provider.id);
              },
            );
          },
        );

        _actions['validity'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showCategoryProductSelectionModal(
              context: context,
              data: _categoryProducts,
              onSelect: (plan) {
                _controllers['bundle_code']!.text = plan.bundleCode;
                _controllers['validity']!.text = plan.validity;
                _controllers['amount']!.text = '${plan.amount}';
              },
            );
          },
        );
        break;

      case ServiceFormType.electricity:
        _actions['service_category_name'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceCategorySelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service_category_name']!.text = provider.name;
                _controllers['service_category_id']!.text = provider.id;
              },
            );
          },
        );
        break;

      default:
        break;
    }
  }

  void _initializeChanges() {
    switch (widget.service) {
      case ServiceFormType.data:
        break;

      case ServiceFormType.airtime:
        break;

      case ServiceFormType.cable:
        _changes['card_number'] = (value) async {
          setState(() {
            _controllers['card_number']!.text = value;
          });

          if (_controllers["card_number"]!.text.length == 10) {
            _verifyDetails("cable", _controllers["card_number"]!.text);
          }
        };
        break;
      case ServiceFormType.electricity:
        _changes['meter_number'] = (value) async {
          setState(() {
            _controllers['meter_number']!.text = value;
          });

          if (_controllers["meter_number"]!.text.length > 10) {
            _verifyDetails("electricity", _controllers["meter_number"]!.text);
          }
        };
        break;

      default:
        break;
    }
  }

  Future<void> _initializeServiceCategories() async {
    setState(() => _isLoading = true);
    try {
      print(widget.service_name);
      final response = await HttpUtil(baseUrl)
          .get('/safehaven/services/${widget.service_name}/categories');

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final List<dynamic> jsonResponse = res.data;

        setState(() {
          _serviceProviders = jsonResponse
              .map((data) => ServiceCategoryItem.fromJson(data))
              .toList();
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchCategoryProducts(String providerId) async {
    // Ensure the widget is still mounted before calling setState
    if (!mounted) return;

    setState(() => _isLoading = true);
    try {
      print(providerId);
      final response = await HttpUtil(baseUrl)
          .get('/safehaven/categories/$providerId/products');

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        // Correct the type casting to List<dynamic> as res.data is dynamic
        final List<dynamic> jsonResponse = res.data;
        setState(() {
          // Correct the map and toList() syntax
          _categoryProducts = jsonResponse
              .map((data) =>
                  CategoryProductItem.fromJson(data as Map<String, dynamic>))
              .toList();
        });
      } else {
        showErrorPopup(
            context, res.message ?? "Failed to load category products.");
      }
    } catch (e) {
      // Log the error for debugging purposes
      log("Error fetching SafeHaven category products: $e");

      showErrorPopup(context, "Failed to load plans for this provider.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyDetails(String type, String entityNumber) async {
    setState(() {
      _isLoading = true;
    });

    String categoryId = _controllers["service_category_id"]!.text;

    try {
      final response = await HttpUtil(baseUrl).post(
        '/safehaven/verify/${widget.service_name}/$categoryId',
        {
          "recipient": entityNumber,
        },
      );

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        if (type == "electricity") {
          _controllers["vend_type"]!.text = res.data["vendType"];
          _controllers["customer"]!.text =
              "${res.data["name"]} ${res.data["address"]}";
        } else {
          _controllers["customer"]!.text = res.data["name"];
        }
      } else {
        _controllers["customer"]!.text = 'Error fetching data';
      }
    } catch (e) {
      _controllers["customer"]!.text = 'Error: $e';
      //_showErrorPopup(context, 'Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSubmit() async {
    ServiceSummary serviceSummary;
    SafeHavenPaymentInfo safeHavenPaymentInfo;

    // Common fields for SafeHaven
    final String serviceCategoryId = _controllers['service_category_id']!.text;
    final String serviceCategoryName =
        _controllers['service_category_name']!.text;
    final String amount = _controllers['amount']!.text;
    final String phoneNumber =
        _controllers['phone_number']?.text ?? ''; // Optional

    switch (widget.service) {
      case ServiceFormType.data:
        serviceSummary = ServiceSummary(
          recipient: phoneNumber,
          amount: amount,
          service: serviceCategoryName,
          description: _controllers["validity"]!.text,
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        safeHavenPaymentInfo = SafeHavenPaymentInfo(
          serviceCategoryId: serviceCategoryId,
          serviceCategoryName: serviceCategoryName,
          amount: amount,
          phoneNumber: phoneNumber,
          bundleCode: _controllers["validity"]!.text,
        );
        break;
      case ServiceFormType.airtime:
        serviceSummary = ServiceSummary(
          recipient: phoneNumber,
          amount: amount,
          service: serviceCategoryName,
          description: "Airtime",
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        safeHavenPaymentInfo = SafeHavenPaymentInfo(
          serviceCategoryId: serviceCategoryId,
          serviceCategoryName: serviceCategoryName,
          amount: amount,
          phoneNumber: phoneNumber,
        );
        break;
      case ServiceFormType.cable:
        final String cardNumber = _controllers["card_number"]!.text;
        serviceSummary = ServiceSummary(
          recipient: cardNumber,
          amount: amount,
          service: serviceCategoryName,
          description: _controllers["bundle_code"]!.text,
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        safeHavenPaymentInfo = SafeHavenPaymentInfo(
          serviceCategoryId: serviceCategoryId,
          serviceCategoryName: serviceCategoryName,
          amount: amount,
          cardNumber: cardNumber,
          bundleCode: _controllers["bundle_code"]!.text,
        );
        break;

      case ServiceFormType.electricity:
        final String meterNumber = _controllers["meter_number"]!.text;
        final String vendType = _controllers["vend_type"]!.text;
        serviceSummary = ServiceSummary(
          recipient: _controllers["customer"]!.text,
          amount: amount,
          service: serviceCategoryName,
          description: "$vendType Meter Purchase for $meterNumber",
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        safeHavenPaymentInfo = SafeHavenPaymentInfo(
          serviceCategoryId: serviceCategoryId,
          serviceCategoryName: serviceCategoryName,
          amount: amount,
          meterNumber: meterNumber,
          vendType: vendType,
        );
        break;

      default:
        return showErrorPopup(
            context, "Invalid type"); // Return early for non-SafeHaven path
    }

    _navigateToSafeHavenSummary(serviceSummary, safeHavenPaymentInfo);
  }

  void _navigateToSafeHavenSummary(
      ServiceSummary summary, SafeHavenPaymentInfo info) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionSummaryPageV2(
          summary: summary,
          safeHavenInfo: info, // Pass SafeHavenPaymentInfo
          serviceType: widget.service_name,
        ),
      ),
    );
  }

  List<FormFieldConfig> _getFormFields() {
    switch (widget.service) {
      case ServiceFormType.data:
        return getSafeHavenDataFormFields(
            validators: _validators, actions: _actions, context: context);
      case ServiceFormType.airtime:
        return getSafeHavenAirtimeFormFields(
            validators: _validators, actions: _actions, context: context);
      case ServiceFormType.cable:
        return getSafeHavenCableFormFields(
          validators: _validators,
          actions: _actions,
          context: context,
          changes: _changes,
        );
      case ServiceFormType.electricity:
        return getSafeHavenElectricityFormFields(
          validators: _validators,
          actions: _actions,
          context: context,
          changes: _changes,
        );

      default:
        return getSafeHavenAirtimeFormFields(
            validators: _validators, actions: _actions, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          titleSpacing: 0,
          title: Text(
            "Buy ${widget.service.name[0].toUpperCase()}${widget.service.name.substring(1)}",
            style: GoogleFonts.instrumentSans(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          leading: GestureDetector(
            onTap: () {
              Navigator.pop(context); // Pops the current page
            },
            child: Padding(
              padding:
                  const EdgeInsets.all(8.0), // Add padding for better sizing
              child: SvgPicture.asset(
                "assets/images/out-back.svg",
                width: 24, // Adjust width as needed
                height: 24, // Adjust height as needed
                fit: BoxFit.contain,
                matchTextDirection: true,
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Form(
                          key: _formKey,
                          onChanged: _validateForm,
                          child: Column(
                            children: [
                              ..._getFormFields().map((field) => Padding(
                                    padding: EdgeInsets.only(bottom: 10),
                                    child: _buildFormField(field),
                                  )),
                            ],
                          )),
                    ),
                  ),
                  _buildBottomButton()
                ],
              )),
        ));
  }

  Widget _buildFormField(FormFieldConfig field) {
    return FormInput(
      onTap: field.onTap,
      controller: _controllers[field.controllerName] ?? TextEditingController(),
      validator: field.validator,
      label: field.label,
      hintText: field.hintText,
      readOnly: field.readOnly,
      dropDown: field.isDropdown,
      onChanged: field.onChanged,
      isNumber: field.isNumber,
    );
  }

  Widget _buildBottomButton() {
    return Container(
      child: _isLoading
          ? Center(
              child: SpinKitWaveSpinner(
                color: basePurple,
                size: 60,
              ),
            )
          : ElevatedButton(
              onPressed: _isFormValid ? _handleSubmit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isFormValid
                    ? Theme.of(context).colorScheme.surface
                    : Colors.grey,
                elevation: 0,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                'Continue',
                style: GoogleFonts.instrumentSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
              ),
            ),
    );
  }
}
