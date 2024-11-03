import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';

class CableReceiptPage extends StatelessWidget {
  final String cable;
  final String amount;
  final String requestId;
  final String plan;
  final String timer1;

  CableReceiptPage(
      this.cable, this.amount, this.requestId, this.plan, this.timer1);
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
                  timer1,
                  style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.primary),
                  textAlign: TextAlign.center,
                ),
                Divider(height: 40, thickness: 1),
                _buildDetailRow('Transaction Type', 'Cable Subscription'),
                _buildDetailRow('SmartCard Number', "$cable"),
                _buildDetailRow('Subscription Type', ' $plan'),
                _buildDetailRow('Trans. Ref.', '$requestId'),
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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              softWrap: true,
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.grey,
              ),
              textAlign: TextAlign.start,
            ),
            SizedBox(width: 40),
            // Text(
            //   details,
            //   style: TextStyle(
            //     fontSize: 13,
            //     color: Colors.grey,
            //   ),
            //   textAlign: TextAlign.start,
            //   softWrap: true,
            // ),
            Expanded(
              child: Text(
                details,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              ),
            ),
          ],
        ),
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
