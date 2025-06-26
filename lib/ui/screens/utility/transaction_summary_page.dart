import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';

import 'package:dotted_line/dotted_line.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/decorators.dart';
import 'package:payton/core/constants/service_constants.dart';
import 'package:payton/core/constants/url_constants.dart';

import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/providers/local_storage.dart';

import 'package:payton/providers/authen_provider.dart';
import 'package:payton/ui/screens/home/home_screen.dart';
import 'package:payton/ui/screens/onboarding/signin.dart';
import 'package:payton/ui/screens/utility/receipt_page.dart';
import 'package:payton/ui/screens/utility/transaction_pin_drawer.dart';



Future<UserDet?> fetchUpdatedUserDetails() async {
  try {
    final response = await HttpUtil(baseUrl).get("/user");
    final res = ApiResponseModel.fromJson(jsonDecode(response.body));

    if (res.success) {
      saveUserData(res.data["user"]);
      return UserDet.fromJson(res.data["user"]);
    }
    return null;
  } catch (e) {
    print('Error fetching updated user details: $e');
    return null;
  }
}

class TransactionSummaryPage extends ConsumerStatefulWidget {
  final ServiceSummary summary;
  final PaymentInfo info;
  final String? serviceType;
  final String? serviceId;

  const TransactionSummaryPage({
    required this.summary,
    required this.info,
    required this.serviceId,
    required this.serviceType,
  });

  @override
  ConsumerState<TransactionSummaryPage> createState() =>
      _TransactionSummaryPageState();
}

class _TransactionSummaryPageState
    extends ConsumerState<TransactionSummaryPage> {
  bool _isLoading = false;
  bool _isProcessingPin = false; // For pin entry processing
  bool _isProcessingTransaction = false;

  bool _validTransaction = false;
  String amount = "0";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Widget _buildLoadingOverlay() {
    if (!_isProcessingTransaction) return const SizedBox.shrink();

    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              'Processing Transaction...',
              style: GoogleFonts.instrumentSans(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadUserData() async {
    final user = await getUserDetails();

    if (user != null) {
      // Safely parse widget.summary.amount
      final int? transactionAmount = int.tryParse(widget.summary.amount);

      if (transactionAmount != null && user.wallet != null) {
        setState(() {
          _validTransaction = transactionAmount < int.tryParse(user.wallet)!;
        });
      } else {
        print("Invalid transaction amount or user balance is null.");
      }
    }
  }

  Future<void> _showPinModal() async {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return TransactionPinModal(
            amount: double.parse(widget.summary.amount),
            onPinSubmitted: (pin) {
              Navigator.pop(context);
              _makeRechargeRequest(pin);
            },
            onClose: () => Navigator.pop(context),
          );
        });
  }

  Future<void> _makeRechargeRequest(String pin) async {
    setState(() {
      _isProcessingTransaction = true;
    });

    try {
      Response response;
      if (widget.serviceType == "transfer") {
        response = await HttpUtil(baseUrl).post(
          '/transfer',
          {
            'amount': widget.summary.amount,
            'to': widget.info.recipient,
            'transaction_pin': pin,
          },
        );
      } else {
        print('Request data: ${widget.info.toJson()}');
        final Map<String, dynamic> requestData = {
          ...widget.info.toJson(),
          'transaction_pin': pin,
        };

        response = await HttpUtil(baseUrl).post(
          '/services/${widget.serviceType}/purchase/${widget.serviceId}',
          requestData,
        );
      }

      print(json.decode(response.body));

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      // Check if the statusCode indicates success
      if (res.success) {
        // Parse response body into RechargeResponse model
        final responseData = res.data;
        print('Response JSON: $responseData');

        final updatedUser = await fetchUpdatedUserDetails();
        if (updatedUser != null) {
          // Update the user provider
          ref.read(userDetailsProvider.notifier).state = updatedUser;
        }

        final rechargeResponse = RechargeResponse.fromJson(responseData);
        setState(() {
          _isProcessingTransaction = false;
        });
        // Pass the response to the next phase
        showSuccessPopup(context, "Transaction Successful");
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => RecieptPage(
              summary: widget.summary,
              transaction: rechargeResponse,
            ),
          ),
          (Route<dynamic> route) => false,
        );
      } else {
        // Log the full response when transaction fails
        print('Transaction failed with status code: ${response.statusCode}');
        print('Response body: ${response.body}');

        showErrorPopup(context, res.message);
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _isProcessingTransaction = false;
      });

      // Log the error to understand what went wrong
      print('Error during payment request: $e');

      showErrorPopup(context, "An error occurred: $e");
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userDetails = ref.watch(userDetailsProvider);
    print(userDetails);
    return WillPopScope(
      onWillPop: () async => !_isProcessingTransaction,
      child: Stack(
        children: [
          Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                titleSpacing: 0,
                title: Text(
                  "Confirm Payment",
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
                    padding: const EdgeInsets.all(
                        8.0), // Add padding for better sizing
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
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Container(
                      decoration: shadowBox,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Column(
                        children: [
                          DetailPill("Recipient", widget.summary.recipient),
                          DetailPill("Service", widget.summary.service),
                          DetailPill("Description", widget.summary.description),
                          DetailPill("Date/Time", widget.summary.date),
                          DetailPill("Amount", "NGN${widget.summary.amount}"),
                          const SizedBox(
                            height: 30,
                          ),
                          const DottedLine(
                            dashLength: 4.0,
                            dashGapLength: 2.0,
                            lineThickness: 1.0,
                            dashColor: Colors.grey,
                          ),
                          const SizedBox(
                            height: 30,
                          ),
                          AmountPill(
                              "Wallet balance", "NGN${userDetails!.wallet}"),
                          const SizedBox(
                            height: 30,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: _isLoading
                                ? const CircularProgressIndicator()
                                : ElevatedButton(
                                    onPressed: () => _showPinModal(),
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor:
                                          Theme.of(context).colorScheme.surface,
                                      foregroundColor: Colors.white,
                                      minimumSize:
                                          const Size(double.infinity, 48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                    child: Text(
                                      'Continue',
                                      style: GoogleFonts.instrumentSans(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 24,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      )),
                ),
              )),
          _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Container DetailPill(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          // Wrap the Text widget with a Flexible widget for multi-line support
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
              ),
              softWrap: true, // Allows the text to wrap
              overflow:
                  TextOverflow.visible, // Ensures the text doesn't overflow
            ),
          ),
        ],
      ),
    );
  }

  Container AmountPill(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        color: faintPurpleColorTwo,
        borderRadius: BorderRadius.circular(5),
      ),
      margin: const EdgeInsets.symmetric(vertical: 15),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          )
        ],
      ),
    );
  }
}
