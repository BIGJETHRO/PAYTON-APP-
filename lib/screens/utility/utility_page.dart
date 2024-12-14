import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:payment_app/constants/url_constants.dart';
import 'package:payment_app/screens/utility/utility_receipt.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class UtilityPage extends StatefulWidget {
  const UtilityPage({Key? key}) : super(key: key);

  @override
  _UtilityPageState createState() => _UtilityPageState();
}

class _UtilityPageState extends State<UtilityPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _meterController = TextEditingController();
  final TextEditingController _resultController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isButtonEnabled = false;
  String _meterNumber = '';

  String _provider = '';
  String value = "Select meter";

  bool _saveBeneficiary = false;

  ///Values for receipt
  String _reqId = "";
  String _timer1 = "";
  String token = "";
  String _paymentType = '';
  String account_name = "";
  String? _selectedProvider;
  late SharedPreferences prefs;

  ///Values for receipt
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _meterController.addListener(_onCableNumberChanged);
    //_loadBeneficiaries();
  }

  List<Map<String, dynamic>> providers = [
    {'id': '1', 'name': 'Ikeja Electric', 'image': 'assets/images/ikeja.png'},
    {'id': '2', 'name': 'Eko Electricity', 'image': 'assets/images/eko.png'},
    {'id': '3', 'name': 'Kano Electricity', 'image': 'assets/images/kano.png'},
    {
      'id': '4',
      'name': 'Port Harcourt Electricity',
      'image': 'assets/images/phcn.png'
    },
    {'id': '5', 'name': 'Jos Electricity', 'image': 'assets/images/jos.png'},
    {
      'id': '6',
      'name': 'Ibadan Electricity',
      'image': 'assets/images/ibadan.png'
    },
    {
      'id': '7',
      'name': 'Kaduna Electricity',
      'image': 'assets/images/kaduna.png'
    },
    {
      'id': '8',
      'name': 'Abuja Electricity',
      'image': 'assets/images/abuja.png'
    },
    {
      'id': '9',
      'name': 'Enugu Electricity',
      'image': 'assets/images/enugu.png'
    },
    {'id': '10', 'name': 'Benin Electric', 'image': 'assets/images/bedc.png'},
    {'id': '11', 'name': 'ABA Electric', 'image': 'aba-electric'},
    {'id': '12', 'name': 'Yola Electric', 'image': 'assets/images/yola.png'},
  ];

  void _onCableNumberChanged() {
    setState(() {
      _isButtonEnabled = _meterController.text.length > 10;
    });

    if (_meterController.text.length > 10) {
      _fetchData(_provider);
    }
  }

  Future<void> _fetchData(String? provider) async {
    setState(() {
      _isLoading = true;
    });
    String meter_no = _meterController.text;
    String type = _paymentType;
    Map<String, String> headers = {
      'type': type,
      'provider': _provider,
    };

    try {
      final response = await http.post(
          Uri.parse('$baseUrl/util/elect/verify/$meter_no'),
          headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == '000' && data['content'] != null) {
          final customerName = data['content']['Customer_Name'];
          _resultController.text = customerName ?? 'Customer name not found';
        } else {
          _resultController.text = 'Invalid response format';
        }
      } else {
        _resultController.text = 'Error fetching data';
      }
    } catch (e) {
      _resultController.text = 'Error: $e';
      //_showErrorPopup(context, 'Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<http.Response> _makeRechargeRequest(String accountId) async {
    prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    setState(() {
      _isLoading = true;
    });
    var url = Uri.parse('$baseUrl/util/elect/pay/$accountId');
    Map<String, String> headers = {
      'amount': _amountController.text,
      'phone': '09133133461',
      'variation_code': _paymentType,
      'provider': _provider,
      'email': email!,
    };
    // Request body (replace with actual data)

    var response = await http.post(url, headers: headers);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['code'] == '000' && data['content'] != null) {
        _reqId = data['requestId'];
        token = data['token'];
        _timer1 = data['transaction_date'];
      }
    } else {
      _showErrorPopup(context, "An Error Occured");
    }
    return response;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: AppBar(
          flexibleSpace: ClipRRect(
            //borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF722F37),
                // image: DecorationImage(
                //   image: AssetImage(
                //       'assets/background.png'), // Add your background image here
                //   fit: BoxFit.cover,
                // ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    'Recharge Meter',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8.0),
            Text(
              'Service Provider',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 8.0),
            GestureDetector(
              onTap: () {
                _showProviderModal();
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  filled: true,
                ),
                child: Text(_selectedProvider ?? 'Select Provider'),
              ),
            ),
            SizedBox(height: 16.0),
            SizedBox(height: 20),
            Text('Payment Type'),
            Row(
              children: [
                Radio<String>(
                  value: 'prepaid',
                  groupValue: _paymentType,
                  onChanged: (value) {
                    setState(() {
                      _paymentType = value!;
                    });
                  },
                ),
                Text('Pre Paid'),
                Radio<String>(
                  value: 'postpaid',
                  groupValue: _paymentType,
                  onChanged: (value) {
                    setState(() {
                      _paymentType = value!;
                    });
                  },
                ),
                Text('Post Paid'),
              ],
            ),
            Text(
              'Meter Number',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 8.0),
            TextField(
              controller: _meterController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                hintText: 'Enter meter number',
              ),
            ),
            SizedBox(height: 15),
            TextField(
              controller: _resultController,
              readOnly: true,
              decoration: InputDecoration(
                  icon: Icon(Icons.person), label: Text('Customer Name')),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                hintText: 'Enter amount',
              ),
            ),
            SizedBox(height: 10),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text(
            //       'Save as beneficiary',
            //       style: TextStyle(fontSize: 16.0),
            //     ),
            //     Switch(
            //       value: false,
            //       onChanged: (value) {},
            //     ),
            //   ],
            // ),
            Spacer(),
            Center(
              child: _isLoading
                  ? SpinKitWaveSpinner(
                      color: Color(0xFF722F37),
                      size: 60,
                    )
                  : ElevatedButton(
                      onPressed: () async {
                        String amount = _amountController.text;
                        int amounter = int.parse(amount);
                        if (amounter < 1000) {
                          _showErrorPopup(context, "minimum amount is ₦1000");
                        } else {
                          if (_meterController.text.isNotEmpty &&
                              _resultController.text.isNotEmpty &&
                              _paymentType.isNotEmpty &&
                              _amountController.text.isNotEmpty) {
                            // Add your desired functionality here (e.g., navigate)
                            String meter = _meterController.text;
                            String result = _resultController.text;
                            // String result2 = _result2Controller.text;
                            // Make the API call
                            var response = await _makeRechargeRequest(meter);

                            //Check response status code and show popup
                            if (response.statusCode == 200) {
                              setState(() {
                                _isLoading = false;
                              });
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => UtilityReceipt(
                                        _paymentType,
                                        _amountController.text,
                                        _meterController.text,
                                        _reqId,
                                        token,
                                        _timer1,
                                        _selectedProvider)),
                              );
                              //_showSuccessDialog(context, phone, amount);
                              //Assuming successful response has "success" in the body
                              var data = jsonDecode(response.body);

                              if (data != "") {
                                //_showSuccessDialog(context, phone, amount);
                                print('okay');
                              } else {
                                _showErrorPopup(context, "error occured");
                              }
                            } else {
                              setState(() {
                                _isLoading = false;
                              });
                              _showErrorPopup(context, "error occured");
                            }
                          } else {
                            // Display error message
                            String message = '';
                            if (_meterController.text.isEmpty) {
                              message +=
                                  'Please enter a valid meter number. \n';
                            }
                            if (_resultController.text.isEmpty) {
                              message +=
                                  'No user defined for this transaction.';
                            }
                            if (_amountController.text.isEmpty) {
                              message +=
                                  'No amount defined for this transaction.';
                            }
                            if (_paymentType.isEmpty) {
                              message +=
                                  'No payment type for this transaction.';
                            }
                            _showErrorPopup(context, message);
                          }
                        }
                        ;
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF722F37),
                        minimumSize: Size(double.infinity, 50),
                      ),
                      child: Text('Continue'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProviderModal() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: providers.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey, width: 1),
                  image: DecorationImage(
                    image: AssetImage(providers[index]['image']!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              title: Text(providers[index]['name']!),
              onTap: () {
                setState(() {
                  _selectedProvider = providers[index]['name'];

                  _provider = providers[index]['id'];
                });
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
  }
}

void _showErrorPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.error(
      message: message,
    ),
  );
}
