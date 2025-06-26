import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:payton/constants/color_constants.dart';
import 'package:payton/constants/decorators.dart';
import 'package:payton/constants/service_constants.dart'; // For ServiceFormType
import 'package:dotted_line/dotted_line.dart';
import 'package:payton/constants/url_constants.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/response/api_response_model.dart';
import 'package:payton/providers/local_storage.dart';
import 'package:payton/screens/home/home_screen.dart';
import 'package:payton/providers/authen_provider.dart';
import 'package:payton/screens/onboarding/signin.dart';
import 'package:payton/screens/utility/receipt_page.dart';
import 'package:payton/screens/utility/receipt_page_v2.dart';
import 'package:payton/screens/utility/transaction_pin_drawer.dart';

// New or updated models for SafeHaven purchase data
// This defines the structure needed for the /safehaven/purchase/{type} endpoint
class SafeHavenPaymentInfo {
  final String serviceCategoryId;
  final String amount;
  final String? phoneNumber; // For airtime, data
  final String? bundleCode; // For data, cable
  final String? cardNumber; // For cable
  final String? meterNumber; // For utility
  final String? vendType; // For utility (PREPAID/POSTPAID)
  final String serviceCategoryName;

  SafeHavenPaymentInfo({
    required this.serviceCategoryId,
    required this.amount,
    required this.serviceCategoryName,
    this.phoneNumber,
    this.bundleCode,
    this.cardNumber,
    this.meterNumber,
    this.vendType,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'service_category_id': serviceCategoryId,
      'amount': amount,
      "service_category_name": serviceCategoryName,
    };
    if (phoneNumber != null && phoneNumber!.isNotEmpty) {
      data['phone_number'] = phoneNumber;
    }
    if (bundleCode != null && bundleCode!.isNotEmpty) {
      data['bundle_code'] = bundleCode;
    }
    if (cardNumber != null && cardNumber!.isNotEmpty) {
      data['card_number'] = cardNumber;
    }
    if (meterNumber != null && meterNumber!.isNotEmpty) {
      data['meter_number'] = meterNumber;
    }
    if (vendType != null && vendType!.isNotEmpty) {
      data['vend_type'] = vendType;
    }
    // IMPORTANT: transaction_pin will be added dynamically when the user enters it
    return data;
  }
}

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

class TransactionSummaryPageV2 extends ConsumerStatefulWidget {
  final ServiceSummary summary;

  final SafeHavenPaymentInfo safeHavenInfo; // For SafeHaven services
  final String?
      serviceType; // e.g., "AIRTIME", "DATA", "CABLE", "UTILITY", "transfer"
  // serviceId is no longer needed for SafeHaven purchase as it's part of the base URL
  // final String? serviceId;

  const TransactionSummaryPageV2({
    required this.summary,
    required this.safeHavenInfo, // Optional
    required this.serviceType,
    // this.serviceId, // Removed
  }); // Ensure one of them is present

  @override
  ConsumerState<TransactionSummaryPageV2> createState() =>
      _TransactionSummaryPageV2State();
}

class _TransactionSummaryPageV2State
    extends ConsumerState<TransactionSummaryPageV2> {
  // bool _isLoading = false; // This is not used as _isProcessingTransaction handles overall loading
  bool _isProcessingPin =
      false; // For pin entry processing - not directly used by this page's loading overlay
  bool _isProcessingTransaction = false;

  bool _validTransaction = false; // Use bool for validity, not String
  // String amount = "0"; // This is already in widget.summary.amount

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Prevents popping the page while a transaction is being processed
  @override
  Widget build(BuildContext context) {
    final userDetails = ref.watch(userDetailsProvider);
    // Ensure userDetails is not null before accessing its properties
    if (userDetails == null) {
      // Handle the case where userDetails is null (e.g., navigate to sign-in)
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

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
                  padding: const EdgeInsets.all(8.0),
                  child: SvgPicture.asset(
                    "assets/images/out-back.svg",
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                    matchTextDirection: true,
                  ),
                ),
              ),
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                      const SizedBox(height: 30),
                      const DottedLine(
                        dashLength: 4.0,
                        dashGapLength: 2.0,
                        lineThickness: 1.0,
                        dashColor: Colors.grey,
                      ),
                      const SizedBox(height: 30),
                      AmountPill("Wallet balance",
                          "NGN${userDetails.wallet ?? '0.00'}"),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            _isProcessingTransaction // Use _isProcessingTransaction for the button's loading state
                                ? const CircularProgressIndicator()
                                : ElevatedButton(
                                    onPressed: _validTransaction
                                        ? _showPinModal
                                        : null,
                                    // Disable if insufficient funds
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor: _validTransaction
                                          ? Theme.of(context)
                                              .colorScheme
                                              .surface
                                          : Colors.grey,
                                      // Grey out if not valid
                                      foregroundColor: Colors.white,
                                      minimumSize:
                                          const Size(double.infinity, 48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                    child: Text(
                                      _validTransaction
                                          ? 'Continue'
                                          : 'Insufficient Balance',
                                      style: GoogleFonts.instrumentSans(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 24,
                                      ),
                                    ),
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _buildLoadingOverlay(),
        ],
      ),
    );
  }

  // Widget to display processing overlay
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

  // Load user data and check balance
  Future<void> _loadUserData() async {
    final user = await getUserDetails();

    if (user != null && user.wallet != null) {
      final double transactionAmount =
          double.tryParse(widget.summary.amount) ?? 0.0;
      final double userWalletBalance = double.tryParse(user.wallet!) ?? 0.0;

      setState(() {
        _validTransaction = transactionAmount <= userWalletBalance;
      });
    } else {
      setState(() {
        _validTransaction = false; // Cannot proceed if no user data or wallet
      });
      print("User data or wallet is null. Cannot validate transaction.");
    }
  }

  // Show transaction PIN modal
  Future<void> _showPinModal() async {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        // Allow modal to take full height if content overflows
        builder: (BuildContext context) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context)
                    .viewInsets
                    .bottom), // Adjust for keyboard
            child: TransactionPinModal(
              amount: double.parse(widget.summary.amount),
              onPinSubmitted: (pin) {
                Navigator.pop(context); // Close the modal
                _makePurchaseRequest(pin); // Proceed with purchase
              },
              onClose: () => Navigator.pop(context),
            ),
          );
        });
  }

  // Make the actual purchase request
  Future<void> _makePurchaseRequest(String pin) async {
    setState(() {
      _isProcessingTransaction = true;
    });

    try {
      Response response;
      Map<String, dynamic> requestData;

      // SafeHaven purchase logic
      requestData = {
        ...(widget.safeHavenInfo.toJson()), // Get base SafeHaven info
        'transaction_pin': pin,
      };
      response = await HttpUtil(baseUrl).post(
        '/safehaven/purchase/${widget.serviceType!.toLowerCase()}',
        // Ensure serviceType is lowercase
        requestData,
      );

      final res = ApiResponseModel.fromJson(json.decode(response.body));

      if (res.success) {
        final responseData = res.data;
        print('Purchase Success Response JSON: $responseData');

        final updatedUser = await fetchUpdatedUserDetails();
        if (updatedUser != null) {
          ref.read(userDetailsProvider.notifier).state = updatedUser;
        }

        final rechargeResponse = ReceiptTransaction.fromJson(responseData);
        setState(() {
          _isProcessingTransaction = false;
        });

        showSuccessPopup(context, "Transaction Successful");
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => RecieptPageV2(
              summary: widget.summary,
              transaction: rechargeResponse,
            ),
          ),
          (Route<dynamic> route) => false,
        );
      } else {
        // Transaction failed
        log('Transaction failed with status code: ${response.statusCode}, body: ${response.body}');
        showErrorPopup(
            context, res.message ?? "Transaction failed. Please try again.");
        // Navigator.pop(context); // Pop any current dialog/modal if present
      }
    } catch (e) {
      log('Error during payment request: $e'); // Log the actual error object
      showErrorPopup(context, "An unexpected error occurred during payment.");
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingTransaction = false;
        });
      }
    }
  }

  // Helper to determine if a service type is SafeHaven-specific
  bool isSafeHavenService(String serviceType) {
    // These should match the serviceType values used in your Go backend
    // for SafeHaven's /vas/pay/{type} endpoint
    final safeHavenTypes = ['airtime', 'data', 'cable', 'utility'];
    return safeHavenTypes.contains(serviceType.toLowerCase());
  }

  // Helper functions for UI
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
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
              textAlign: TextAlign.right, // Align text to the right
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

  void showErrorPopup(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void showSuccessPopup(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }
}
