import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:payment_app/screens/utility/data_class.dart';
import 'package:payment_app/screens/utility/internet_receipt.dart';
import 'package:http/http.dart' as http;
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InternetPage extends StatefulWidget {
  const InternetPage({super.key});
  @override
  _InternetPageState createState() => _InternetPageState();
}

class _InternetPageState extends State<InternetPage> {
  String _displayText = "";
  String _displayText2 = "";
  String _reqId = "";
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _resultController = TextEditingController();
  final TextEditingController _result2Controller = TextEditingController();
  FocusNode _focusNode = FocusNode();
  bool _isButtonEnabled = false;
  bool _saveAsBeneficiary = false;
  String? _selectedProvider;
  String? _selectedAccount;
  String? _selectedPlan;
  bool _isLoading = false;

  void initState() {
    super.initState();
    _emailController.addListener(_onTextChanged);
    _loadBeneficiaries();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    print("Text changed: ${_emailController.text}");
    _fetchData(_emailController.text);
  }

  Future<void> _fetchData(String email) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
          Uri.parse('http://139.84.236.17:2020/internet/smile/verify/$email'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        Map<String, dynamic> responseMap = json.decode(response.body);
        Map<String, dynamic> firstAccount =
            responseMap['content']['AccountList']['Account'][0];

        String accountId = firstAccount['AccountId'].toString();
        if (data['code'] == '000' && data['content'] != null) {
          final customerName = data['content']['Customer_Name'];
          _resultController.text = customerName ?? 'Customer name not found';
          _result2Controller.text = accountId;
        } else {
          _resultController.text = 'Invalid response format';
          _result2Controller.text = 'Invalid response format';
        }
      } else {
        _resultController.text = 'Error fetching data';
        _result2Controller.text = 'Error fetching data';
      }
    } catch (e) {
      //_resultController.text = 'Error2: $e';
      //_result2Controller.text = 'Error1: $e';
      _resultController.text = 'loading.....';
      _result2Controller.text = 'loading......';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<DataPlan> _dataPlans = [];

  Future<void> _fetchDataPlans(String net) async {
    setState(() {
      _isLoading = true;
    });

    final response1 =
        await http.get(Uri.parse('http://139.84.236.17:2020/internet/$net'));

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
    setState(() {
      _isLoading = true;
    });
    var url =
        Uri.parse('http://139.84.236.17:2020/internet/smile/pay/$accountId');
    Map<String, String> headers = {
      'phone': 'payton phone',
      'amount': _displayText,
      'variation_code': _displayText2,
    };

    var response = await http.post(url, headers: headers);

    if (response.statusCode == 200) {
      SnackBar(
        content: Text('PERFORMING REQUEST'),
      );
      final data = json.decode(response.body);
      if (data['code'] == '000' && data['content'] != null) {
        _reqId = data['requestId'];
      }
    } else {
      SnackBar(
        content: Text('Error Perfoming this request'),
      );
    }
    setState(() {
      _isLoading = true;
    });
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

  Future<void> _saveBeneficiary() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? beneficiaries = prefs.getStringList('beneficiaries') ?? [];
    Map<String, String> beneficiary = {
      'provider': _selectedProvider!,
      'meter_number': _result2Controller.text,
      'amount': _displayText,
      'customer_name': _resultController.text,
    };
    beneficiaries.add(json.encode(beneficiary));
    await prefs.setStringList('beneficiaries', beneficiaries);
  }

  Future<List<Map<String, String>>> _loadBeneficiaries() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? beneficiaries = prefs.getStringList('beneficiaries') ?? [];
    return beneficiaries
        .map(
            (beneficiary) => Map<String, String>.from(json.decode(beneficiary)))
        .toList();
  }

  void _showBeneficiariesModal(BuildContext context) async {
    List<Map<String, String>> beneficiaries = await _loadBeneficiaries();
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 300,
          child: ListView.builder(
            itemCount: beneficiaries.length,
            itemBuilder: (context, index) {
              final beneficiary = beneficiaries[index];
              return ListTile(
                leading: Image.asset(
                  'assets/images/${beneficiary['provider']}.png',
                  height: 50,
                ),
                title: Text(beneficiary['customer_name']!),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Meter Number: ${beneficiary['meter_number']}'),
                    Text('Amount: ₦${beneficiary['amount']}'),
                  ],
                ),
                onTap: () {
                  setState(() {
                    _selectedProvider = beneficiary['provider'];
                    _result2Controller.text = beneficiary['meter_number']!;
                    _displayText = beneficiary['amount']!;
                    _resultController.text = beneficiary['customer_name']!;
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
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF722F37),
                image: DecorationImage(
                  image: AssetImage('assets/background.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    'Internet',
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
            Row(
              children: [
                _buildProviderSelection('smile', 'assets/images/smile.png'),
                SizedBox(width: 10),
                // _buildProviderSelection(
                //     'spectranet', 'assets/images/spectranet.png'),
                // SizedBox(width: 10),
              ],
            ),
            SizedBox(height: 20),
            Text(
              'Email',
              style: TextStyle(color: Colors.grey),
            ),
            TextFormField(
              controller: _emailController,
              focusNode: _focusNode,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Enter your Email',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 9),
            TextField(
              controller: _resultController,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Customer Name'),
            ),
            SizedBox(height: 9),
            SizedBox(height: 9),
            TextField(
              controller: _result2Controller,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Account Id'),
            ),
            SizedBox(height: 9),
            SizedBox(height: 20),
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
            SizedBox(height: 20),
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
            //     Switch(
            //       value: _saveAsBeneficiary,
            //       onChanged: (value) {
            //         setState(() {
            //           _saveAsBeneficiary = value;
            //         });
            //       },
            //     ),
            //     Text('Save as beneficiary'),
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
                        if (_selectedProvider != null &&
                            _selectedPlan != null) {
                          String email = _emailController.text;
                          String result = _resultController.text;
                          String result2 = _result2Controller.text;
                          var response = await _makeRechargeRequest(result2);

                          if (response.statusCode == 200) {
                            setState(() {
                              _isLoading = false;
                            });
                            if (_saveAsBeneficiary) {
                              await _saveBeneficiary();
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => InternetReceiptPage(
                                        email,
                                        _displayText,
                                        _reqId,
                                      )),
                            );
                            var data = jsonDecode(response.body);
                            if (data != "") {
                              print('okay');
                            } else {
                              _showErrorPopup(
                                  context, "sorry an error occured");
                            }
                          } else {
                            setState(() {
                              _isLoading = false;
                            });
                            _showErrorPopup(context, "sorry an error occured");
                          }
                        } else {
                          String message = '';
                          if (_emailController.text.isEmpty) {
                            message += 'Please enter an email.\n';
                          }
                          if (_resultController.text.isEmpty) {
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
            // ElevatedButton(
            //   onPressed: () => _showBeneficiariesModal(context),
            //   child: Text('Show Saved Beneficiaries'),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderSelection(String provider, String asset) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedProvider = provider;
        });
        _fetchDataPlans(provider);
      },
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                _selectedProvider == provider ? Color(0xFF722F37) : Colors.grey,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Image.asset(asset, height: 50),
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
