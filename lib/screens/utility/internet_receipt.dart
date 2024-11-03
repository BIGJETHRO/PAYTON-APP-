import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';

class InternetReceiptPage extends StatelessWidget {
  final String email;
  final String amount;
  final String requestId;

  InternetReceiptPage(this.email, this.amount, this.requestId);
  ScreenshotController screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Transaction Receipt'),
      // ),
      body: Screenshot(
        controller: screenshotController,
        child: SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(60.0),
            child: Column(
              //crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/logo.png',
                        width: 50, height: 50),
                    SizedBox(width: 10),
                    Center(
                      child: Text(
                        'Transaction Details',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Text(
                  '₦$amount',
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.green),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'SUCCESS',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'Jul 24, 2024, 08:01',
                  style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.primary),
                  textAlign: TextAlign.center,
                ),
                Divider(height: 40, thickness: 1),
                _buildDetailRow('Transaction Type', 'Internet Payment'),
                _buildDetailRow('Network', "Smile"),
                _buildDetailRow('Receivers Details', ' $email'),
                _buildDetailRow('Transaction Reference', '$requestId'),
                _buildDetailRow('SessionID', '100004240724073434343'),
                SizedBox(
                  height: 40,
                ),
                Center(
                  child: Text('Support\ninfo@payton.jitssolutions.com',
                      textAlign: TextAlign.center),
                ),
                Divider(
                  height: 40,
                  thickness: 2,
                ),
                // Text(
                //   'Enjoy a reliable & stable network service and pay a ton of bills on payton.',
                //   style: TextStyle(
                //       fontSize: 12,
                //       color: Theme.of(context).colorScheme.primary),
                // ),
                SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _shareReceipt,
                    child: Text('Share Receipt'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String details) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 15.0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 3,
              child:
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(flex: 3, child: Text(details)),
        ],
      ),
    );
  }

  void _shareReceipt() async {
    final image = await screenshotController.capture();
    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/receipt.png').create();
      await imagePath.writeAsBytes(image);

      await Share.shareXFiles([XFile(imagePath.path)]);
    }
  }
}
