import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:payment_app/screens/utility/cable_receipt.dart';
import 'package:payment_app/screens/utility/data_class.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class CableTvPage extends StatefulWidget {
  const CableTvPage({Key? key}) : super(key: key);
  @override
  _CableTvPageState createState() => _CableTvPageState();
}

class _CableTvPageState extends State<CableTvPage> {
  final TextEditingController _cableController = TextEditingController();
  final TextEditingController _resultController = TextEditingController();
  bool _isButtonEnabled = false;
  bool _saveAsBeneficiary = false;
  bool _scheduleCableTvBill = false;
  String? _selectedProvider;
  String selectedProvider = '';

  String? _selectedAccount;
  String _selectedPlan = "";

  String _displayText = "";
  String _displayText2 = "";
  int _displayText3 = 0;

  String _paymentType = '';

  String _reqId = "";
  String _timer1 = "";
  late SharedPreferences prefs;

  bool _isLoading = false;
  @override
  void initState() {
    super.initState();
    _cableController.addListener(_onCableNumberChanged);
    //_loadBeneficiaries();
  }

  void _onCableNumberChanged() {
    setState(() {
      _isButtonEnabled = _cableController.text.length == 10;
    });

    if (_cableController.text.length == 10) {
      _fetchData(selectedProvider);
    }
  }

  Future<void> _fetchData(String provider) async {
    setState(() {
      _isLoading = true;
    });
    String cable_no = _cableController.text;
    print("this is the main deal $cable_no $provider");

    try {
      final response = await http.post(Uri.parse(
          'http://139.84.236.17:2020/cable/$provider/verify/$cable_no'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == '000' && data['content'] != null) {
          final customerName = data['content']['Customer_Name'];
          _resultController.text = customerName ?? 'Customer name not found';
          _displayText3 = data['content']['Renewal_Amount'];
          _displayText = _displayText3.toString();
        } else {
          _resultController.text = 'Invalid response format';
        }
      } else {
        _resultController.text = 'Error fetching data';
      }
    } catch (e) {
      _resultController.text = 'Error Loading User Data';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<DataPlan> _dataPlans = [];

  Future<void> _fetchDataPlans(String provider) async {
    setState(() {
      _isLoading = true;
    });

    final response1 =
        await http.get(Uri.parse('http://139.84.236.17:2020/cable/$provider'));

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
  }

  Future<http.Response> _makeRechargeRequest(String accountId) async {
    prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    setState(() {
      _isLoading = true;
    });
    var url = Uri.parse(
        'http://139.84.236.17:2020/cable/$selectedProvider/pay/$accountId');
    Map<String, String> headers = {
      'amount': _displayText,
      'phone': '09133133461',
      'variation_code': _displayText2,
      'subscription_type': _paymentType,
      'quantity': '1',
      'email': email!
    };
    // Request body (replace with actual data)

    var response = await http.post(url, headers: headers);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['code'] == '000' && data['content'] != null) {
        _reqId = data['requestId'];
        _timer1 = data['transaction_date'];
      }
    } else {
      SnackBar(
        content: Text('Error Perfoming this request'),
      );
    }
    return response;
  }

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
                    _selectedPlan = dataPlan.name;
                    _displayText = dataPlan.variationAmount;
                    _displayText2 = dataPlan.variationCode;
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
                image: DecorationImage(
                  image: AssetImage(
                      'assets/background.png'), // Add your background image here
                  fit: BoxFit.cover,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    'Cable Tv',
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
            SizedBox(height: 20),
            Text(
              'Service Provider',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedProvider = 'dstv';
                      _fetchDataPlans(selectedProvider);
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedProvider == 'dstv'
                            ? Color(0xFF722F37)
                            : Color.fromARGB(248, 219, 219, 219),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      'assets/images/dstv.png',
                      width: 85,
                      height: 80,
                    ),
                  ),
                ),
                SizedBox(width: 20),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedProvider = 'gotv';
                      _fetchDataPlans(selectedProvider);
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedProvider == 'gotv'
                            ? Color(0xFF722F37)
                            : Color.fromARGB(248, 219, 219, 219),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      'assets/images/gotv.png',
                      width: 85,
                      height: 80,
                    ),
                  ),
                ),
                SizedBox(width: 20),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedProvider = 'star';
                      _fetchDataPlans(selectedProvider);
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedProvider == 'star'
                            ? Color(0xFF722F37)
                            : Color.fromARGB(248, 219, 219, 219),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      'assets/images/startimes.png',
                      width: 85,
                      height: 80,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text(
              'Decoder Number',
              style: TextStyle(color: Colors.grey),
            ),
            TextFormField(
              controller: _cableController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              decoration: InputDecoration(
                hintText: 'Enter your Decoder Number',
                border: OutlineInputBorder(),
              ),
            ),

            Text('Payment Type'),
            Row(
              children: [
                Radio<String>(
                  value: 'change',
                  groupValue: _paymentType,
                  onChanged: (value) {
                    setState(() {
                      _paymentType = value!;
                    });
                  },
                ),
                Text('Change'),
                Radio<String>(
                  value: 'renew',
                  groupValue: _paymentType,
                  onChanged: (value) {
                    setState(() {
                      _paymentType = value!;
                    });
                  },
                ),
                Text('Renewal'),
              ],
            ),

            Text(
              'Service Plans',
              style: TextStyle(color: Colors.grey),
            ),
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
            SizedBox(height: 15),
            TextField(
              controller: _resultController,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Customer Name'),
            ),
            SizedBox(height: 10),
            Text(
              'Amount',
              style: TextStyle(color: Colors.grey),
            ),
            Text(
              '₦$_displayText',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            // Row(
            //   children: [
            //     Text(
            //       'Save as beneficiary',
            //       style: TextStyle(fontSize: 16),
            //     ),
            //     Spacer(),
            //     Switch(
            //       value: _saveAsBeneficiary,
            //       onChanged: (value) {
            //         setState(() {
            //           _saveAsBeneficiary = value;
            //         });
            //       },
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
                        String cable = _cableController.text;
                        String result = _resultController.text;
                        if (cable.length <= 10 &&
                            _displayText != 0 &&
                            result.isNotEmpty) {
                          // Add your desired functionality here (e.g., navigate)

                          // Make the API call
                          var response = await _makeRechargeRequest(cable);

                          // Check response status code and show popup
                          if (response.statusCode == 200) {
                            setState(() {
                              _isLoading = false;
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => CableReceiptPage(
                                        cable,
                                        _displayText,
                                        _reqId,
                                        _selectedPlan,
                                        _timer1,
                                      )),
                            );
                            //_showSuccessDialog(context, phone, amount);
                            // Assuming successful response has "success" in the body
                            var data = jsonDecode(response.body);
                            print(response.statusCode);
                            if (data != "") {
                              //_showSuccessDialog(context, phone, amount);
                              print('okay');
                            } else {
                              _showErrorPopup(
                                  context, "error occured while recharging");
                            }
                          } else {
                            setState(() {
                              _isLoading = false;
                            });
                            _showErrorPopup(context, "error occured");
                          }
                        } else {
                          // Display error message
                          String cable = _cableController.text;

                          String message = '';
                          if (cable.length > 10) {
                            message +=
                                'Smartcard number is invalid: Please enter a valid smartcard number.\n';
                          }
                          if (_resultController == "") {
                            message += 'No user defined for this transaction.';
                          }
                          _showErrorPopup(context, message);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF722F37),
                        minimumSize: Size(double.infinity, 50),
                      ),
                      child: Text('Continue'),
                    ),
            ),
            // if (_isLoading)
            //   Container(
            //     color: Colors.black.withOpacity(0.5),
            //     child: Center(
            //       child: CircularProgressIndicator(),
            //     ),
            //   ),
          ],
        ),
      ),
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
