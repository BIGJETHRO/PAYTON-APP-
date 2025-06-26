import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:payton/providers/authen_provider.dart';
import 'package:payton/ui/screens/home/main_page.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';
import 'dart:math';

class SafeHavenCheckout extends StatefulWidget {
  final double amount;
  final String email;
  final Function() onClose;
  final Function(dynamic response) onSuccess;
  final UserDet? userData;
  final Map<String, dynamic>? metaData;
  final String? transactionId;

  const SafeHavenCheckout({
    Key? key,
    required this.amount,
    required this.email,
    required this.onClose,
    required this.onSuccess,
    this.userData,
    this.metaData,
    this.transactionId,
  }) : super(key: key);

  @override
  State<SafeHavenCheckout> createState() => _SafeHavenCheckoutState();
}

class _SafeHavenCheckoutState extends State<SafeHavenCheckout> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    final transactionId = widget.transactionId ??
        'TRX${Random().nextInt(100000000).toString().padLeft(8, '0')}';

    // Setup controller with JS channels
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          final messageContent = message.message;
          if (messageContent == 'checkout_closed') {
            // Use WidgetsBinding to ensure we're in the right context for navigation
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.onClose();
              // Use context for navigation to ensure we have the correct context
              if (mounted && context != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MainPage()),
                );
              }
            });
          } else if (messageContent.startsWith('{')) {
            // This is likely a JSON response
            try {
              final response = jsonDecode(messageContent);
              // Use WidgetsBinding to ensure we're in the right context for navigation
              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.onSuccess(response);
                // Use context for navigation to ensure we have the correct context
                if (mounted && context != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MainPage()),
                  );
                }
              });
            } catch (e) {
              print("Error parsing JSON: $e");
            }
          }
        },
      )
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (String url) {
          setState(() {
            _isLoading = false;
          });
          _initializePayment(transactionId);
        },
      ))
      ..loadHtmlString('''
        <!DOCTYPE html>
        <html>
          <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <script src="https://checkout.safehavenmfb.com/assets/checkout.min.js"></script>
            <script>
              // Simple function to communicate with Flutter
              function sendToFlutter(message) {
                if (window.FlutterChannel && window.FlutterChannel.postMessage) {
                  window.FlutterChannel.postMessage(message);
                }
              }
              
              function initializePayment(config) {
                try {
                  const checkoutConfig = JSON.parse(config);
                  checkoutConfig.onClose = function() {
                    console.log("Checkout Closed");
                    sendToFlutter('checkout_closed');
                  };
                  
                  checkoutConfig.callback = function(response) {
                    console.log("Payment Success:", response);
                    sendToFlutter(JSON.stringify(response));
                  };
                  
                  window.SafeHavenCheckout(checkoutConfig);
                } catch (error) {
                  console.error("Error initializing payment:", error);
                  sendToFlutter('checkout_closed'); // Close on error too
                }
              }
            </script>
          </head>
          <body>
            <div id="payment-container"></div>
          </body>
        </html>
      ''');
  }

  void _initializePayment(String transactionId) {
    final paymentConfig = {
      'environment': dotenv.env["SAFEHAVEN_ENVIRONMENT"],
      'clientId': dotenv.env["SAFEHAVEN_CLIENT_ID"],
      'referenceCode': transactionId,
      'customer': {
        'firstName': widget.userData!.fullname ?? 'Reepay',
        'lastName': widget.userData!.fullname ?? 'Technologies',
        'emailAddress': widget.email,
        'phoneNumber': widget.userData!.phone ?? '08162168044',
      },
      'currency': 'NGN',
      'amount': widget.amount,
      'webhookUrl': dotenv.env["SAFEHAVEN_WEBHOOK_URL"]!,
      'settlementAccount': {
        'bankCode': dotenv.env["SAFEHAVEN_BANK_CODE"]!,
        'accountNumber': dotenv.env["SAFEHAVEN_ACCOUNT"]!,
      },
      'metadata': widget.metaData ?? {}
    };

    // Use a single JS channel and pass the config as a string to avoid JS errors
    _controller.runJavaScript(
        'initializePayment(${jsonEncode(jsonEncode(paymentConfig))});');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
            // Add a close button to manually navigate back if needed
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () {
                  widget.onClose();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MainPage()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
