import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/service_constants.dart';
import 'package:payton/core/constants/text_constants.dart';
import 'package:payton/core/constants/url_constants.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/providers/authen_provider.dart';
import 'package:payton/ui/screens/onboarding/signin.dart';

import '../screens/home/safe_haven_checkout_page.dart';

class FundingBottomDrawer extends ConsumerStatefulWidget {
  final Function() onClose;
  final String email;
  final UserDet userData;

  const FundingBottomDrawer({
    Key? key,
    required this.onClose,
    required this.email,
    required this.userData,
  }) : super(key: key);

  @override
  ConsumerState<FundingBottomDrawer> createState() =>
      _FundingBottomDrawerState();
}

class _FundingBottomDrawerState extends ConsumerState<FundingBottomDrawer> {
  final TextEditingController _amountController = TextEditingController();

  Future<String?> generateTransactionId(double amount) async {
    try {
      final response = await HttpUtil(baseUrl).post('/funding', {
        "amount": amount,
      });

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final Map<String, dynamic> jsonResponse = res.data;
        return jsonResponse["external_reference"] as String;
      } else {
        showErrorPopup(context, "Failed to generate transaction ID");
        return null;
      }
    } catch (e) {
      showErrorPopup(context, "Error generating transaction id");
      return null;
    }
  }

  void handlePayment() async {
    final amount = double.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid amount')),
      );
      return;
    }

    // Show loading indicator while generating transaction ID
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final String? transId = await generateTransactionId(amount);

      Navigator.of(context).pop();

      if (transId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to generate transaction ID')),
        );
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SafeHavenCheckout(
            amount: amount,
            email: widget.email,
            transactionId: transId,
            userData: widget.userData,
            onClose: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Payment Closed')),
              );
              widget.onClose();
            },
            metaData: {
              "serviceType": "wallet_funding",
              "requestId": transId,
              "email": widget.email,
            },
            onSuccess: (response) async {
              await ref.read(authProvider.notifier).fetchUser(ref);
              showSuccessPopup(context, "Payment Successful");
              widget.onClose();
            },
          ),
        ),
      );
    } catch (e) {
      // Hide loading indicator
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          // Drawer handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Close button
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.cancel, size: 30),
              onPressed: widget.onClose,
              color: grayBorder,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProjectText(
                  text: 'How much would you like to fund your account with?',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 24),

                // Amount Input
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    labelText: 'Enter Amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixText: '₦',
                  ),
                ),
                const SizedBox(height: 24),

                // Payment Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: handlePayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'FUND WITH TRANSFER',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
