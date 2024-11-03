import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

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

    final response1 = await http
        .get(Uri.parse('http://139.84.236.17:2020/data/all/$network'));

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

  // void _showBottomModal() {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (context) {
  //       return ListView.builder(
  //         itemCount: _dataPlans.length,
  //         itemBuilder: (context, index) {
  //           final dataPlan = _dataPlans[index];
  //           coded = dataPlan.variationCode;
  //           return ListTile(
  //             title: Text(dataPlan.name),
  //             onTap: () {
  //               Navigator.pop(context,
  //                   dataPlan.variationCode); // Pass the variation code back
  //             },
  //           );
  //         },
  //       );
  //     },
  //   ).then((variationCode) {
  //     if (variationCode != null) {
  //       print(
  //           'Selected variation code: $variationCode'); // Handle the selected variation code
  //     }
  //   });
  // }

  Future<http.Response> _makeRechargeRequest(
      String phone, String amount) async {
    prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    setState(() {
      _isLoading = true;
    });
    var url = Uri.parse('http://139.84.236.17:2020/data/all/pay/$phone');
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
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: AppBar(
          automaticallyImplyLeading: true,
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
                    'Data Recharge',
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
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text('Select Network:'),
            //     DropdownButton<int>(
            //         value: _selectedNetworkIndex,
            //         items: _networkOptions.asMap().entries.map((entry) {
            //           return DropdownMenuItem<int>(
            //             value: entry.key,
            //             child: Row(
            //               children: [
            //                 Image.asset(
            //                   entry.value.imagePath,
            //                   width: 30,
            //                   height: 30,
            //                 ),
            //                 SizedBox(width: 10.0),
            //                 Text(entry.value.label),
            //               ],
            //             ),
            //           );
            //         }).toList(),
            //         onChanged: (value) {
            //           setState(() {
            //             _selectedNetworkIndex = value!;
            //           });
            //           //setState(() => _selectedNetworkIndex = value!; ),
            //           _fetchDataPlans(_selectedNetworkIndex);
            //         }),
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

  // Widget _buildProviderSelection(String provider, String asset) {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _selectedProvider = provider;
  //       });
  //       _fetchDataPlans(provider);
  //     },
  //     child: Container(
  //       padding: EdgeInsets.all(10),
  //       decoration: BoxDecoration(
  //         border: Border.all(
  //           color: _selectedProvider == provider ? Colors.orange : Colors.grey,
  //         ),
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       child: Image.asset(
  //         asset,
  //         height: 50,
  //         width: 50,
  //       ),
  //     ),
  //   );
  // }
}

class NetworkOption {
  final String imagePath;
  final String label;

  NetworkOption({required this.imagePath, required this.label});
}

// void _showPinInputDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (context) => AlertDialog(
//       title: Text('Enter PIN'),
//       content: TextField(
//         controller: _pinController,
//         obscureText: true, // Hide PIN characters
//         keyboardType: TextInputType.number,
//         decoration: InputDecoration(
//           hintText: 'Enter your PIN',
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: Text('Cancel'),
//         ),
//         TextButton(
//           onPressed: () async {
//             // Make the API call
//             var response = await _makeRechargeRequest(phone, amount);

//             // Check response status code and show popup
//             if (response.statusCode == 200) {
//               // Assuming successful response has "success" in the body
//               var data = jsonDecode(response.body);
//               if (data['status'] == 'success') {
//                 _showSuccessPopup(context);
//               } else {
//                 _showErrorPopup(context);
//               }
//             } else {
//               _showErrorPopup(context);
//             }
//           },
//           child: Text('Submit'),
//         ),
//       ],
//     ),
//   );
// }

// void _showSuccessDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       // Future.delayed(Duration(seconds: 5), () {
//       //   Navigator.of(context).pop(true);
//       // });

//       return Dialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: <Widget>[
//               Image.network(
//                 'https://via.placeholder.com/60', // Replace with your image URL
//                 height: 60,
//                 width: 60,
//               ),
//               SizedBox(height: 20),
//               Text(
//                 'Success',
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 'Airtime Recharge Successful',
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//               SizedBox(height: 10),
//               GestureDetector(
//                 onTap: () {
//                   // Add share functionality here
//                   print('Share Details');
//                 },
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       'Share Details',
//                       style: TextStyle(fontSize: 16, color: Colors.grey),
//                     ),
//                     SizedBox(width: 5),
//                     Icon(Icons.share, color: Colors.grey),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.brown, // Button color
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 32.0, vertical: 12.0),
//                   child: Text(
//                     'Continue',
//                     style: TextStyle(fontSize: 16, color: Colors.white),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }

// void _showSuccessDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         content: Screenshot(
//           controller: screenshotController,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: <Widget>[
//               Container(
//                 width: 60,
//                 height: 60,
//                 color: Colors.grey[300],
//                 child: Center(
//                   child: Text('60 x 60'),
//                 ),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 'Success',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18,
//                 ),
//               ),
//               SizedBox(height: 10),
//               Text('Airtime Recharge Successful'),
//               SizedBox(height: 10),
//               ElevatedButton.icon(
//                 onPressed: () async {
//                   final directory = await getApplicationDocumentsDirectory();
//                   final imagePath = await screenshotController.captureAndSave(
//                     directory.path,
//                     fileName: 'screenshot.png',
//                   );
//                   if (imagePath != null) {
//                     await Share.shareFiles([imagePath],
//                         text: 'Airtime Recharge Successful');
//                   }
//                 },
//                 icon: Icon(Icons.share),
//                 label: Text('Share Details'),
//               ),
//               SizedBox(height: 10),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                 },
//                 child: Text('Continue'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.brown,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }

// void _showSuccessDialog(
//     BuildContext context, String phoneNumber, String amount) {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return Dialog(
//         child: TransactionReceiptPage(
//           phone: phoneNumber,
//           amount: amount,
//         ),
//       );
//     },
//   );
// }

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