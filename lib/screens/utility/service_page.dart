import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/constants/color_constants.dart';

import 'package:payton/constants/service_constants.dart';
import 'package:payton/constants/url_constants.dart';

import 'package:payton/constants/widgets/form_input.dart';
import 'package:payton/core/util/date_util.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/screens/utility/data_class.dart';
import 'package:payton/screens/utility/service_item.dart';
import 'package:payton/screens/utility/transaction_summary_page.dart';

class FormFieldAction {
  final Future<void> Function(BuildContext context, List<dynamic> data)? onTap;
  final Future<void> Function(String)? onChanged;

  FormFieldAction({this.onTap, this.onChanged});
}

class ServicePage extends StatefulWidget {
  final ServiceFormType service;
  final String service_name;

  const ServicePage({required this.service, required this.service_name});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isFormValid = false;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String? Function(String?)?> _validators = {};
  final Map<String, FormFieldAction> _actions = {};
  final Map<String, Future<void> Function(String)?> _changes = {};
  List<dynamic> _dataPlans = [];
  List<dynamic> _internetPlans = [];
  List<dynamic> _serviceProviders = [];
  List<dynamic> subscriptionPlans = [];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeValidators();
    _initializeActions();
    _initializeChanges();
    _initializeServices();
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
    _controllers['service'] = TextEditingController();
    _controllers['serviceId'] = TextEditingController();
    _controllers['phone'] = TextEditingController();

    // Add form-specific fields
    switch (widget.service) {
      case ServiceFormType.data:
        _controllers['plan'] = TextEditingController();
        _controllers['amount'] = TextEditingController();
        _controllers['variation'] = TextEditingController();

        break;
      case ServiceFormType.airtime:
        _controllers['amount'] = TextEditingController();
        break;
      case ServiceFormType.cable:
        _controllers['paymentType'] = TextEditingController();
        _controllers['decoder'] = TextEditingController();
        _controllers['plan'] = TextEditingController();
        _controllers['amount'] = TextEditingController();
        _controllers["customer"] = TextEditingController();
        _controllers["variation"] = TextEditingController();

        break;
      case ServiceFormType.electricity:
        _controllers['meter'] = TextEditingController();
        _controllers['amount'] = TextEditingController();
        _controllers["customer"] = TextEditingController();
        _controllers['paymentType'] = TextEditingController();
        _controllers['variation'] = TextEditingController();
        break;
      case ServiceFormType.betting:
        _controllers["account"] = TextEditingController();
        _controllers['amount'] = TextEditingController();

        break;
      case ServiceFormType.internet:
        _controllers['email'] = TextEditingController();
        _controllers['account'] = TextEditingController();
        _controllers['plan'] = TextEditingController();
        _controllers['amount'] = TextEditingController();
        _controllers["customer"] = TextEditingController();
        _controllers['variation'] = TextEditingController();
        break;
      case ServiceFormType.transfer:
        _controllers['amount'] = TextEditingController();
        _controllers["tag"] = TextEditingController();
        _controllers["customer"] = TextEditingController();
        _controllers["customerId"] = TextEditingController();
        break;
    }
  }

  void _initializeValidators() {
    _validators['phone'] = (value) {
      if (value == null || value.isEmpty) {
        return 'Phone number cannot be empty';
      }
      return null;
    };

    _validators['meter'] = (value) {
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

    _validators['account'] = (value) {
      if (value == null || value.isEmpty) {
        return 'Account cannot be empty';
      }
      return null;
    };
  }

  void _initializeActions() {
    switch (widget.service) {
      case ServiceFormType.data:
        _actions['service'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceSelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service']!.text = provider.name;
                _controllers['serviceId']!.text = provider.name;
                await _fetchDataPlans(provider.name);
              },
            );
          },
        );

        _actions['plan'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showProviderSelectionModal(
              context: context,
              data: _dataPlans,
              onSelect: (plan) {
                _controllers['variation']!.text = plan.variationCode;
                _controllers['plan']!.text = plan.name;
                _controllers['amount']!.text = '${plan.variationAmount}';
              },
            );
          },
        );
        break;

      case ServiceFormType.internet:
        _actions['service'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceSelectionModal(
              context: context,
              data: internetOptions,
              onSelect: (provider) async {
                _controllers['service']!.text = provider.name;
                _controllers['serviceId']!.text = provider.name;
                _fetchInternetPlans(provider.name);
              },
            );
          },
        );

        _actions['plan'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showProviderSelectionModal(
              context: context,
              data: _internetPlans,
              onSelect: (plan) {
                _controllers['variation']!.text = plan.variationCode;
                _controllers['plan']!.text = plan.name;
                _controllers['amount']!.text = '${plan.variationAmount}';
              },
            );
          },
        );

        break;

      case ServiceFormType.airtime:
        _actions['service'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceSelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service']!.text = provider.name;
                _controllers['serviceId']!.text = provider.name;
              },
            );
          },
        );
        break;

      case ServiceFormType.cable:
        _actions['plan'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showProviderSelectionModal(
              context: context,
              data: _dataPlans,
              onSelect: (plan) {
                _controllers['variation']!.text = plan.variationCode;
                _controllers['plan']!.text = plan.name;
                _controllers['amount']!.text = '${plan.variationAmount}';
              },
            );
          },
        );

        _actions['paymentType'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showProviderSelectionModal(
              context: context,
              data: paymentOptions,
              onSelect: (plan) {
                _controllers['paymentType']!.text = plan.name;
              },
            );
          },
        );

        _actions['service'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceSelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service']!.text = provider.name;
                _controllers['serviceId']!.text = provider.name;
                _fetchCablePlans(provider.name);
              },
            );
          },
        );
        break;

      case ServiceFormType.electricity:
        _actions['service'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceSelectionModal(
              context: context,
              data: _serviceProviders,
              onSelect: (provider) async {
                _controllers['service']!.text = provider.label;
                _controllers["variation"]!.text = provider.name;
                _controllers['serviceId']!.text = provider.name;
              },
            );
          },
        );

        _actions['paymentType'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showProviderSelectionModal(
              context: context,
              data: billPaymentOptions,
              onSelect: (plan) {
                _controllers['paymentType']!.text = plan.name;
              },
            );
          },
        );
        break;

      case ServiceFormType.betting:
        _actions['service'] = FormFieldAction(
          onTap: (context, data) async {
            ModalHelper.showServiceSelectionModal(
              context: context,
              data: bettingOptions,
              onSelect: (provider) async {
                _controllers['service']!.text = provider.label;
                _controllers['serviceId']!.text = provider.name;
              },
            );
          },
        );
        break;

      case ServiceFormType.transfer:
        break;
    }
  }

  void _initializeChanges() {
    switch (widget.service) {
      case ServiceFormType.data:
        break;

      case ServiceFormType.internet:
        break;

      case ServiceFormType.airtime:
        break;

      case ServiceFormType.cable:
        _changes['decoder'] = (value) async {
          setState(() {
            _controllers['decoder']!.text = value;
          });

          if (_controllers["decoder"]!.text.length == 10) {
            _fetchDecoderInfo();
          }
        };
        break;
      case ServiceFormType.electricity:
        _changes['meter'] = (value) async {
          setState(() {
            _controllers['meter']!.text = value;
          });

          if (_controllers["meter"]!.text.length > 10) {
            _fetchMeterDetails(_controllers["variation"]!.text);
          }
        };
        break;

      case ServiceFormType.betting:
        _changes['account'] = (value) async {
          setState(() {
            _controllers['account']!.text = value;
          });

          if (_controllers["account"]!.text.length == 10) {}
        };
        break;

      case ServiceFormType.transfer:
        _changes['tag'] = (value) async {
          setState(() {
            _controllers['tag']!.text = value;
          });

          if (_controllers["tag"]!.text.length > 7) {
            _fetchCustomerDetails(_controllers["tag"]!.text);
          }
        };

        break;
    }
  }

  Future<void> _initializeServices() async {
    switch (widget.service) {
      case ServiceFormType.data:
        setState(() => _isLoading = true);
        try {
          final response =
              await HttpUtil(baseUrl).get('/services/${widget.service_name}');

          final res = ApiResponseModel.fromJson(json.decode(response.body));

          if (res.success) {
            final List<dynamic> jsonResponse = res.data;
            setState(() {
              _serviceProviders = jsonResponse
                  .map((data) => ProviderServiceItem.fromJson(data))
                  .toList();
            });
          }
        } catch (e) {
          // Handle error
        } finally {
          setState(() => _isLoading = false);
        }
        break;

      case ServiceFormType.internet:
        setState(() => _isLoading = true);
        try {
          final response =
              await HttpUtil(baseUrl).get('/services/${widget.service_name}');
          final res = ApiResponseModel.fromJson(json.decode(response.body));

          if (res.success) {
            final List<dynamic> jsonResponse = res.data;
            setState(() {
              _serviceProviders = jsonResponse
                  .map((data) => ProviderServiceItem.fromJson(data))
                  .toList();
            });
          }
        } catch (e) {
          // Handle error
        } finally {
          setState(() => _isLoading = false);
        }
        break;
      case ServiceFormType.cable:
        setState(() => _isLoading = true);
        try {
          final response =
              await HttpUtil(baseUrl).get('/services/${widget.service_name}');

          final res = ApiResponseModel.fromJson(json.decode(response.body));

          if (res.success) {
            final List<dynamic> jsonResponse = res.data;
            setState(() {
              _serviceProviders = jsonResponse
                  .map((data) => ProviderServiceItem.fromJson(data))
                  .toList();
            });
          } else {
            print("wrong status code:  ${response.body}");
          }
        } catch (e) {
          print("This is an error");
          // Handle error
        } finally {
          setState(() => _isLoading = false);
        }
        break;

      case ServiceFormType.electricity:
        setState(() => _isLoading = true);
        try {
          final response =
              await HttpUtil(baseUrl).get('/services/${widget.service_name}');

          final res = ApiResponseModel.fromJson(json.decode(response.body));

          if (res.success) {
            final List<dynamic> jsonResponse = res.data;
            setState(() {
              _serviceProviders = jsonResponse
                  .map((data) => ProviderServiceItem.fromJson(data))
                  .toList();
            });
          }
        } catch (e) {
          // Handle error
        } finally {
          setState(() => _isLoading = false);
        }
        break;

      case ServiceFormType.airtime:
        setState(() => _isLoading = true);
        try {
          final response =
              await HttpUtil(baseUrl).get('/services/${widget.service_name}');

          final res = ApiResponseModel.fromJson(json.decode(response.body));

          print(json.decode(response.body));

          if (res.success) {
            final List<dynamic> jsonResponse = res.data;
            setState(() {
              _serviceProviders = jsonResponse
                  .map((data) => ProviderServiceItem.fromJson(data))
                  .toList();
            });
          }
        } catch (e) {
          // Handle error
        } finally {
          setState(() => _isLoading = false);
        }

        break;

      case ServiceFormType.betting:
        break;

      case ServiceFormType.transfer:
        break;
    }
  }

  Future<void> _fetchDataPlans(String providerId) async {
    setState(() => _isLoading = true);
    try {
      final response = await HttpUtil(baseUrl)
          .get('/services/${widget.service_name}/variations/$providerId');

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final Map<String, dynamic> jsonResponse = res.data;
        setState(() {
          _dataPlans = jsonResponse["varations"]
              .map((data) => DataPlan.fromJson(data))
              .toList();

          _isLoading = false;
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchCablePlans(String provider) async {
    setState(() {
      _isLoading = true;
    });

    final response1 = await HttpUtil(baseUrl)
        .get('/services/${widget.service_name}/variations/$provider');

    final res = ApiResponseModel.fromJson(json.decode(response1.body));

    if (res.success) {
      final Map<String, dynamic> jsonResponse = res.data;
      setState(() {
        _dataPlans = jsonResponse["varations"]
            .map((data) => DataPlan.fromJson(data))
            .toList();

        _isLoading = false;
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<void> _fetchDecoderInfo() async {
    setState(() {
      _isLoading = true;
    });
    final provider = _controllers["service"]!.text;
    String cable_no = _controllers["decoder"]!.text;

    try {
      final response = await HttpUtil(baseUrl)
          .post("/services/${widget.service_name}/verify/$provider", {
        "recipient": cable_no,
      });
      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final customerName = res.data['Customer_Name'];
        _controllers["customer"]!.text =
            customerName ?? 'Customer name not found';
        _controllers["amount"]!.text = res.data['Renewal_Amount'].toString();
      } else {
        _controllers["customer"]!.text = 'Error fetching data';
      }
    } catch (e) {
      _controllers["customer"]!.text = 'Error Loading User Data';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchMeterDetails(String providerId) async {
    setState(() {
      _isLoading = true;
    });
    String meter_no = _controllers["meter"]!.text;
    String type = _controllers["paymentType"]!.text;

    try {
      final response = await HttpUtil(baseUrl).post(
        '/services/${widget.service_name}/verify/$providerId',
        {
          "recipient": meter_no,
          "meter_type": type,
        },
      );

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final customerName = res.data['Customer_Name'];
        _controllers["customer"]!.text =
            customerName ?? 'Customer name not found';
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

  Future<void> _fetchCustomerDetails(String providerId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await HttpUtil(baseUrl).get('/verify-user/$providerId');
      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final data = res.data;

        _controllers["customerId"]!.text = data["ID"].toString();
        _controllers["customer"]!.text = data["FName"];
      } else {
        _controllers["customer"]!.text = 'Error fetching data';
      }
    } catch (e) {
      print(e);
      _controllers["customer"]!.text = 'Error: $e';
      //_showErrorPopup(context, 'Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchInternetPlans(String providerName) async {
    setState(() {
      _isLoading = true;
    });

    final response = await HttpUtil(baseUrl)
        .get("/services/${widget.service_name}/variations/$providerName");
    final res = ApiResponseModel.fromJson(json.decode(response.body));

    if (res.data) {
      final List<dynamic> jsonResponse = res.data;
      setState(() {
        _internetPlans =
            jsonResponse.map((data) => DataPlan.fromJson(data)).toList();

        _isLoading = false;
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<void> _handleSubmit() async {
    ServiceSummary serviceSummary = ServiceSummary(
        amount: "", recipient: "", service: "", description: "", date: "");
    PaymentInfo paymentInfo = PaymentInfo(
        amount: "",
        recipient: "",
        phone: "",
        variation_code: "",
        subscription_type: "");
    switch (widget.service) {
      case ServiceFormType.data:
        serviceSummary = ServiceSummary(
          recipient: _controllers["phone"]!.text.toString(),
          amount: _controllers["amount"]!.text.toString(),
          service: _controllers["service"]!.text.toString(),
          description: _controllers["plan"]!.text.toString(),
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        paymentInfo = PaymentInfo(
          amount: _controllers["amount"]!.text.toString(),
          phone: _controllers["phone"]!.text.toString(),
          variation_code: _controllers["variation"]!.text,
          recipient: _controllers["phone"]!.text.toString(),
        );
        break;
      case ServiceFormType.airtime:
        serviceSummary = ServiceSummary(
          recipient: _controllers["phone"]!.text.toString(),
          amount: _controllers["amount"]!.text.toString(),
          service: _controllers["service"]!.text,
          description: widget.service.name,
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        paymentInfo = PaymentInfo(
          amount: _controllers["amount"]!.text.toString(),
          phone: _controllers["phone"]!.text.toString(),
          recipient: _controllers["phone"]!.text.toString(),
        );

        break;
      case ServiceFormType.cable:
        serviceSummary = serviceSummary = ServiceSummary(
          recipient: _controllers["decoder"]!.text.toString(),
          amount: _controllers["amount"]!.text.toString(),
          service: _controllers["service"]!.text.toString(),
          description: _controllers["plan"]!.text,
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        if (_controllers["paymentType"]!.text == "renew") {
          paymentInfo = PaymentInfo(
            amount: _controllers["amount"]!.text.toString(),
            phone: _controllers["phone"]!.text.toString(),
            recipient: _controllers["decoder"]!.text,
            subscription_type: _controllers["paymentType"]!.text,
          );
        } else {
          paymentInfo = PaymentInfo(
            amount: _controllers["amount"]!.text.toString(),
            phone: _controllers["phone"]!.text.toString(),
            variation_code: _controllers["variation"]!.text,
            recipient: _controllers["decoder"]!.text.toString(),
            quantity: _controllers["quantity"]?.text ?? "1",
            subscription_type: _controllers["paymentType"]!.text,
          );
        }

        break;
      case ServiceFormType.electricity:
        serviceSummary = serviceSummary = ServiceSummary(
          recipient: _controllers["customer"]!.text,
          amount: _controllers["amount"]!.text.toString(),
          service: _controllers["service"]!.text,
          description: "Meter Purchase for ${_controllers["meter"]!.text}",
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        paymentInfo = PaymentInfo(
          amount: _controllers["amount"]!.text.toString(),
          phone: _controllers["phone"]!.text.toString(),
          variation_code: _controllers["paymentType"]!.text.toLowerCase(),
          recipient: _controllers["meter"]!.text.toString(),
        );
        break;
      case ServiceFormType.betting:
        serviceSummary = serviceSummary = ServiceSummary(
          recipient:
              "${_controllers["service"]!.text} : ${_controllers["account"]!.text}",
          amount: _controllers["amount"]!.text.toString(),
          service: _controllers["service"]!.text,
          description:
              "${_controllers["service"]!.text} : ${_controllers["account"]!.text}",
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        paymentInfo = PaymentInfo(
          amount: _controllers["amount"]!.text.toString(),
          phone: _controllers["phone"]!.text.toString(),
          variation_code: _controllers["variation"]!.text,
          recipient: _controllers["phone"]!.text.toString(),
        );
        break;

      case ServiceFormType.internet:
        serviceSummary = serviceSummary = ServiceSummary(
          recipient:
              "${_controllers["service"]!.text} : ${_controllers["account"]!.text}",
          amount: _controllers["amount"]!.text.toString(),
          service: _controllers["service"]!.text,
          description:
              "${_controllers["service"]!.text} : ${_controllers["account"]!.text.toString()}",
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        paymentInfo = PaymentInfo(
          amount: _controllers["amount"]!.text.toString(),
          phone: _controllers["phone"]!.text.toString(),
          variation_code: _controllers["variation"]!.text,
          recipient: _controllers["phone"]!.text.toString(),
        );
        break;

      case ServiceFormType.transfer:
        serviceSummary = ServiceSummary(
          recipient: _controllers["customer"]!.text,
          amount: _controllers["amount"]!.text.toString(),
          description: "Transfer To ${_controllers["tag"]!.text}",
          service: widget.service.name,
          date: DateTimeUtils.getCurrentFormattedDateTime(),
        );
        paymentInfo = PaymentInfo(
          amount: _controllers["amount"]!.text,
          phone: _controllers["phone"]!.text,
          recipient: _controllers["customerId"]!.text,
        );
        break;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionSummaryPage(
          summary: serviceSummary,
          info: paymentInfo,
          serviceId: _controllers["serviceId"]!.text,
          serviceType: widget.service_name,
        ),
      ),
    );
  }

  List<FormFieldConfig> _getFormFields() {
    switch (widget.service) {
      case ServiceFormType.data:
        return getDataFormFields(
            validators: _validators, actions: _actions, context: context);
      case ServiceFormType.airtime:
        return getAirtimeFormFields(
            validators: _validators, actions: _actions, context: context);
      case ServiceFormType.cable:
        return getCableFormFields(
          validators: _validators,
          actions: _actions,
          context: context,
          changes: _changes,
        );
      case ServiceFormType.electricity:
        return getElectricityFormFields(
          validators: _validators,
          actions: _actions,
          context: context,
          changes: _changes,
        );
      case ServiceFormType.betting:
        return getBettingFormFields(
          validators: _validators,
          actions: _actions,
          context: context,
          changes: _changes,
        );
      case ServiceFormType.internet:
        return getInternetFormFields(
          validators: _validators,
          actions: _actions,
          context: context,
          changes: _changes,
        );

      case ServiceFormType.transfer:
        return getTransferFormDetails(
          context: context,
          validators: _validators,
          changes: _changes,
          actions: _actions,
        );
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
