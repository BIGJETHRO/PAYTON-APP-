// import 'dart:typed_data';

// import 'package:flutter/material.dart';
// import 'package:payment_app/screens/repayments/transaction_detail.dart';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';

// class TransactionReceiptPage extends StatelessWidget {
//   final String phone;
//   final String amount;
//   final String selectedNetwork;

//   TransactionReceiptPage(this.phone, this.amount, this.selectedNetwork);

//   // Create a screenshot controller
//   final ScreenshotController screenshotController = ScreenshotController();
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Screenshot(
//         controller: screenshotController,
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               // Logo
//               Image.asset(
//                 "assets/images/logo.png",
//                 height: 200,
//               ),
//               SizedBox(height: 10),
//               // Status
//               Text(
//                 'Status',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 10),
//               // Delivered
//               Container(
//                 decoration: BoxDecoration(
//                   color: Color.fromARGB(255, 38, 235, 20),
//                   borderRadius: BorderRadius.circular(5),
//                 ),
//                 padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
//                 child: Text(
//                   'SUCCESS',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               // Created Date
//               Text(
//                 'Created: 2023-23-11',
//                 style: TextStyle(
//                   color: Colors.blue,
//                   fontSize: 16,
//                 ),
//               ),
//               SizedBox(height: 20),
//               // Provider Logo
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Expanded(
//                     child: Divider(color: Colors.white),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 10.0),
//                     child: Image.network(
//                       'https://via.placeholder.com/40x40', // Replace with your image URL
//                       height: 40,
//                     ),
//                   ),
//                   Expanded(
//                     child: Divider(color: Colors.white),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 20),
//               // Details
//               DetailRow(title: 'Provider', value: '$selectedNetwork'),
//               DetailRow(title: 'Service', value: 'Airtime Purchase'),
//               DetailRow(title: 'Reference Number', value: '187579245'),
//               DetailRow(title: 'Mobile Number', value: phone),
//               DetailRow(title: 'Amount', value: '₦$amount'),
//               Spacer(),
//               // Share Button
//               ElevatedButton(
//                 onPressed: () async {
//                   // Capture the screenshot
//                   Uint8List? screenshot = await screenshotController.capture();

//                   if (screenshot != null) {
//                     // Share the screenshot
//                     final directory = (await getTemporaryDirectory()).path;
//                     final imagePath = '$directory/screenshot.png';
//                     final imageFile = File(imagePath);
//                     await imageFile.writeAsBytes(screenshot);

//                     await Share.shareFiles([imagePath],
//                         text: 'Check out my status');
//                   } else {
//                     print("comma");
//                   }
//                 },
//                 child: Text('Share'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Color.fromARGB(
//                       255, 38, 235, 20), // Set the background color
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
