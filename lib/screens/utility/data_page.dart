import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payment_app/constants/url_constants.dart';

import 'package:payment_app/screens/utility/data_class.dart';
import 'package:payment_app/screens/utility/data_receipt.dart';
import 'package:screenshot/screenshot.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

final ScreenshotController screenshotController = ScreenshotController();

class _DataScreenState extends State<DataScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _isLoading = false;
  String _displayText = "";
  String coded = "toy and boys";
  String _reqId = "";
  String _timer1 = "";
  String? selectedProvider;
  late SharedPreferences prefs;

  int _selectedNetworkIndex = 0; // Stores the index of the selected network
  List<DataPlan> _dataPlans = [];

  Future<void> _fetchDataPlans(String? network) async {
    setState(() {
      _isLoading = true;
    });

    final response1 = await http.get(Uri.parse('$baseUrl/data/all/$network'));

    if (response1.statusCode == 200) {
      final List<dynamic> jsonResponse = json.decode(response1.body);
      setState(() {
        _dataPlans =
            jsonResponse.map((data) => DataPlan.fromJson(data)).toList();

        _isLoading = false;
      });
    } else {
      throw Exception('Failed to load data');
    }
    print(coded);
  }

  Future<http.Response> _makeRechargeRequest(
      String phone, String amount) async {
    prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    setState(() {
      _isLoading = true;
    });
    var url = Uri.parse('$baseUrl/data/all/pay/$phone');
    Map<String, String> headers = {
      'provider': '$selectedProvider',
      'amount': amount,
      'phone': phone,
      'variation_code': coded,
      'email': email!,
    };
    // Request body (replace with actual data)

    var response = await http.post(url, headers: headers);
    return response;
  }

  // Define a list of network options with image paths and labels
  final List<NetworkOption> _networkOptions = [
    NetworkOption(imagePath: 'assets/images/mtn.jpg', label: 'MTN'),
    NetworkOption(imagePath: 'assets/images/airtel.png', label: 'Airtel'),
    NetworkOption(imagePath: 'assets/images/9mobile.png', label: '9mobile'),
    NetworkOption(imagePath: 'assets/images/glo.png', label: 'Glo'),
  ];
  final _formKey = GlobalKey<FormState>();

  //String? _selectedValue;

  String? _selectedPlan;

  void _showProviderSelectionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: ListView.builder(
            itemCount: _dataPlans.length,
            itemBuilder: (context, index) {
              final dataPlan = _dataPlans[index];
              return ListTile(
                title: Text(dataPlan.name),
                onTap: () {
                  setState(() {
                    coded = dataPlan.variationCode;
                    _selectedPlan = dataPlan.name;
                    _displayText = dataPlan.variationAmount;
                    _amountController.text = '$_displayText';
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  // Assuming the rest of your code is already defined...

// Make the API call (using http package as an example)

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          'Buy Data',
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            SizedBox(height: 10.0),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedProvider = '0';
                        _fetchDataPlans(selectedProvider);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selectedProvider == '0'
                              ? Color(0xFF722F37)
                              : Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        'assets/images/mtn.jpg',
                        width: 70,
                        height: 80,
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedProvider = '1';
                        _fetchDataPlans(selectedProvider);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selectedProvider == '1'
                              ? Color(0xFF722F37)
                              : Colors.transparent,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        'assets/images/airtel.png',
                        width: 70,
                        height: 80,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedProvider = '2';
                        _fetchDataPlans(selectedProvider);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selectedProvider == '2'
                              ? Color(0xFF722F37)
                              : Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        'assets/images/9mobile.png',
                        width: 70,
                        height: 80,
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedProvider = '3';
                        _fetchDataPlans(selectedProvider);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selectedProvider == '3'
                              ? Color(0xFF722F37)
                              : Colors.transparent,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        'assets/images/glo.png',
                        width: 70,
                        height: 80,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                ],
              ),
            ),
            SizedBox(height: 10.0),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              decoration: InputDecoration(
                labelText: 'Mobile Number',
                hintText: 'Enter your phone number',
                helperText: 'Up to 11 digits',
              ),
            ),
            SizedBox(height: 10.0),
            GestureDetector(
              onTap: () => _showProviderSelectionModal(context),
              child: AbsorbPointer(
                child: TextFormField(
                  controller: TextEditingController(
                    text: _selectedPlan ?? 'Select Plan',
                  ),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.0),
            TextField(
              controller: _amountController,
              readOnly: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount',
                hintText: 'Enter amount',
              ),
            ),
            SizedBox(height: 10.0),
            Spacer(),
            Center(
                child: _isLoading
                    ? SpinKitWaveSpinner(
                        color: Color(0xFF722F37),
                        size: 60,
                      )
                    : ElevatedButton(
                        onPressed: () async {
                          // Validate phone number, amount, and network selection
                          String phone = _phoneController.text;
                          String amount = _amountController.text;
                          if (phone.length <= 11 &&
                              amount.isNotEmpty &&
                              _selectedNetworkIndex >= 0) {
                            // All fields are valid
                            String selectedNetwork =
                                _networkOptions[_selectedNetworkIndex].label;

                            // Add your desired functionality here (e.g., navigate)
                            String phone = _phoneController.text;
                            String amount = _amountController.text;
                            // Make the API call
                            var response =
                                await _makeRechargeRequest(phone, amount);

                            // Check response status code and show popup
                            if (response.statusCode == 200) {
                              setState(() {
                                _isLoading = false;
                              });
                              final data = json.decode(response.body);

                              _reqId = data['requestId'];
                              _timer1 = data['transaction_date'];

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        TransactionReceiptPage(
                                          phone,
                                          amount,
                                          selectedProvider,
                                          coded,
                                          _reqId,
                                          _timer1,
                                        )),
                              );
                              //_showSuccessDialog(context, phone, amount);
                              // Assuming successful response has "success" in the body

                              if (data != "") {
                                //_showSuccessDialog(context, phone, amount);
                                print('okay');
                              } else {
                                _showErrorPopup(context, "error occurred");
                              }
                            } else {
                              setState(() {
                                _isLoading = false;
                              });
                              _showErrorPopup(context, "error occurred");
                            }
                          } else {
                            // Display error message
                            String message = '';
                            if (phone.length > 11) {
                              message +=
                                  'Phone number is invalid: Please enter up to 11 digits.\n';
                            }
                            if (amount.isEmpty) {
                              message += 'Please enter an amount.\n';
                            }
                            if (_selectedNetworkIndex < 0) {
                              message += 'Please select a mobile network.';
                            }
                            _showErrorPopup(context, message);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF722F37),
                          minimumSize: Size(double.infinity, 50),
                        ),
                        child: Text('Continue'),
                      )),
          ],
        ),
      ),
    );
  }
}

class NetworkOption {
  final String imagePath;
  final String label;

  NetworkOption({required this.imagePath, required this.label});
}

void _showErrorPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.error(
      message: message,
    ),
  );
}

final TextEditingController _pinController =
    TextEditingController(); // For PIN input