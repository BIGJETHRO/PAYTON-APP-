import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';

class UtilityReceipt extends StatelessWidget {
  final String paytype;
  final String amount;
  final String account_name;
  final String reqId;
  final String token;
  final String timer1;
  final String? selectedProvider;

  UtilityReceipt(this.paytype, this.amount, this.account_name, this.reqId,
      this.token, this.timer1, this.selectedProvider);

  final ScreenshotController screenshotController = ScreenshotController();

  void _takeScreenshot() async {
    final image = await screenshotController.capture();
    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/receipts.png').create();
      await imagePath.writeAsBytes(image);

      await Share.shareXFiles([XFile(imagePath.path)]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Receipt'),
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: _takeScreenshot,
          ),
        ],
      ),
      body: Screenshot(
        controller: screenshotController,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset('assets/images/logo.png', width: 50, height: 50),
                  SizedBox(width: 10),
                  Center(
                    child: Text(
                      'Transaction Details',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _buildReceiptDetail('Transaction Date:', '$timer1'),
              _buildReceiptDetail('Transaction Amount:', '₦$amount'),
              _buildReceiptDetail('Transaction Type:', 'Bills Payment'),
              _buildReceiptDetail('Charges:', '₦0.00'),
              _buildReceiptDetail('Reference Number:', '$reqId'),
              _buildReceiptDetail(
                  'Transaction Remark:', 'Bills Payton $selectedProvider'),
              _buildReceiptDetail('Biller:', '$selectedProvider'),
              _buildReceiptDetail('Biller Package:', '$paytype'),
              _buildReceiptDetail('Code:', '$token'),
              _buildReceiptDetail('Account Name:', '$account_name'),
              _buildReceiptDetail('Account Name:', '$account_name'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptDetail(String title, String value) {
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
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }
}
