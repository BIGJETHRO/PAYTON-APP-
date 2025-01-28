import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/constants/service_constants.dart';
import 'package:payton/constants/url_constants.dart';
import 'package:payton/constants/widgets/form_input.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/screens/home/main_page.dart';
import 'package:payton/screens/onboarding/authen_provider.dart';
import 'package:payton/screens/onboarding/signin.dart';
import 'package:payton/screens/utility/service_item.dart';

import '../utility/transaction_pin_drawer.dart';

class BankListItem {
  final String label;
  final String name;

  BankListItem({required this.name, required this.label});

  factory BankListItem.fromJson(Map<String, dynamic> json) {
    return BankListItem(
      name: json['code'],
      label: json['name'],
    );
  }
}

class BankDetails extends ConsumerStatefulWidget {
  const BankDetails({super.key});

  @override
  ConsumerState<BankDetails> createState() => _BankDetailsState();
}

class _BankDetailsState extends ConsumerState<BankDetails> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _bankNameController = TextEditingController();
  TextEditingController _bankCodeController = TextEditingController();
  TextEditingController _accountNumberController = TextEditingController();
  TextEditingController _accountNameController = TextEditingController();
  List<dynamic> _bankProviders = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchBankList();
  }

  Future<void> _fetchBankList() async {
    setState(() => _isLoading = true);
    try {
      final response = await HttpUtil(baseUrl).get('/payment/banks');

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        setState(() {
          print(res.data);
          _bankProviders =
              res.data.map((data) => BankListItem.fromJson(data)).toList();

          _isLoading = false;
        });
        showSuccessPopup(context, res.message);
      } else {
        showErrorPopup(context, res.message);
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(
        () => _isLoading = false,
      );
    }
  }

  Future<void> _showPinModal() async {
    showModalBottomSheet(
        context: context,

        builder: (BuildContext context) {
          return TransactionPinModal(
            onPinSubmitted: (pin) {
              Navigator.pop(context);
              createBankDetails(pin);
            },
            onClose: () => Navigator.pop(context),
          );
        });
  }

  Future<void> verifyBankDetails() async {
    setState(
      () => _isLoading = true,
    );
    try {
      final data = AccountQueryRequestModel(
        accountNumber: _accountNumberController.text,
        bankCode: _bankCodeController.text,
      );
      final res = await AuthProvider().verifyBankDetails(data, ref);

      if (res.success) {
        _accountNameController.text = res.data["account_name"];
      } else {
        showErrorPopup(context, res.message);
      }
    } catch (e) {
    } finally {
      setState(
        () => _isLoading = false,
      );
    }
  }

  Future<void> createBankDetails(String pin) async {
    setState(
      () => _isLoading = true,
    );
    try {
      print(_accountNumberController.text);
      print(_bankCodeController.text);
      print(pin);
      print(_accountNameController.text);
      print(_bankNameController.text);
      final data = BankRequestModel(
        accountNumber: _accountNumberController.text,
        bankCode: _bankCodeController.text,
        transactionPin: pin,
        accountName: _accountNameController.text,
        bankName: _bankNameController.text,
      );
      final res = await AuthProvider().setBankDetails(data, ref);

      if (res.success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainPage(),
          ),
        );
      } else {
        showErrorPopup(context, res.message);
      }
    } catch (e) {
      print(e);
    } finally {
      setState(
        () => _isLoading = false,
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
          leading: GestureDetector(
            onTap: () {
              Navigator.pop(context); // Pops the current page
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0), // Add padding for better sizing
              child: SvgPicture.asset(
                "assets/images/out-back.svg",
                width: 24, // Adjust width as needed
                height: 24, // Adjust height as needed
                fit: BoxFit.contain,
                matchTextDirection: true,
              ),
            ),
          ),
          title: Text(
            "Set Bank Details",
            style: GoogleFonts.instrumentSans(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.black,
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
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(bottom: 10),
                                child: FormInput(
                                  onTap: () async {
                                    ModalHelper.showBankSelectionModal(
                                      context: context,
                                      data: _bankProviders,
                                      onSelect: (provider) {
                                        _bankNameController.text =
                                            provider.label;
                                        _bankCodeController.text =
                                            provider.name;
                                      },
                                    );
                                  },
                                  controller: _bankNameController,
                                  label: "Bank Name",
                                  hintText: "Select Bank",
                                  dropDown: true,
                                  readOnly: true,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: 10),
                                child: FormInput(
                                    controller: _accountNumberController,
                                    label: "Account Number",
                                    hintText: "Enter Account Number",
                                    onChanged: (value) async {
                                      setState(() {
                                        _accountNumberController.text = value;
                                      });

                                      if (_accountNumberController
                                              .text.length ==
                                          10) {
                                        verifyBankDetails();
                                      }
                                    }),
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: 10),
                                child: FormInput(
                                  controller: _accountNameController,
                                  label: "Account Name",
                                  hintText: "Enter Account Number",
                                  readOnly: true,
                                ),
                              ),
                            ],
                          )),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: _isLoading
                        ? CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _showPinModal,
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor:
                                  Theme.of(context).colorScheme.surface,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            child: Text(
                              "Set Bank Details",
                              style: GoogleFonts.instrumentSans(
                                  fontWeight: FontWeight.w600, fontSize: 24),
                            ),
                          ),
                  ),
                ],
              )),
        ));
  }
}
