import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:dotted_line/dotted_line.dart';
import 'package:payton/core/constants/decorators.dart';
import 'package:payton/core/constants/service_constants.dart';
import 'package:payton/ui/screens/home/main_page.dart';


class ReceiptTransaction {
  final String icon_url;
  final String title;
  final String date;
  final String time;
  final String amount;
  final String status;
  final int id; // The internal DB ID of the transaction
  final String? service; // e.g., "airtime", "data"
 // final String transactionId; // Maps to 'token' in the JSON (e.g., "202506261752FebstB8oarB3")
  final String? userId; // Maps to 'user' in the JSON (e.g., "5")
  final String? recipient; // Maps to 'recipient' in the JSON
  final String? token; // Maps to 'purchase_token' in the JSON (e.g., for electricity token)

  ReceiptTransaction({
    required this.icon_url,
    required this.title,
    required this.date,
    required this.time,
    required this.amount,
    required this.status,
    required this.id,
   // required this.transactionId, // Make this required as it's the main identifier
    this.service,
    this.userId,
    this.recipient,
    this.token,
  });

  factory ReceiptTransaction.fromJson(Map<String, dynamic> json) {
    return ReceiptTransaction(
      icon_url: json['icon_url'] as String,
      id: json["id"] as int,
      title: json['title'] as String,
      date: json['date'] as String,
      time: json['time'] as String,
      amount: json['amount'] as String, // Amount can be String or int/double, keeping as String for consistency with form inputs
      status: json['status'] as String,
      service: json["service"] as String?,
     // transactionId: json["token"] as String, // Maps 'token' from JSON to transactionId
      userId: json["user"]?.toString(), // 'user' might be int in JSON, convert to String
      recipient: json["recipient"] as String?,
      token: json["purchase_token"] as String?, // Maps 'purchase_token' from JSON
    );
  }
}


class RecieptPageV2 extends StatelessWidget {
  final ReceiptTransaction transaction;
  final ServiceSummary summary;

  const RecieptPageV2({required this.summary, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(left: 20.0),
            child: Text(
              "Receipt Page",
              style: GoogleFonts.instrumentSans(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.black,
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
                    DetailPill("Recipient", summary.recipient),
                    DetailPill("Service", summary.service),
                    DetailPill("Description", summary.description),
                    DetailPill(
                        "Date/Time", "${transaction.date} ${transaction.time}"),
                    DetailPill("Amount", "NGN ${summary.amount}"),
                    DetailPill("Transaction Id", transaction.id.toString()),
                    // Conditionally render these widgets if mainToken is not null
                    if (transaction.token != null) ...[
                      DetailPill("Token", transaction.token!),
                    ],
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
                    const SizedBox(
                      height: 30,
                    ),
                    ElevatedButton(
                      onPressed: () => print(""),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(
                              width: 0.5,
                              color: Theme.of(context).colorScheme.surface),
                        ),
                      ),
                      child: Text(
                        'Get Receipt',
                        style: GoogleFonts.instrumentSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 24,
                            color: Theme.of(context).colorScheme.surface),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    ElevatedButton(
                      onPressed: () => {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MainPage(),
                          ),
                          (Route<dynamic> route) => false,
                        )
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: Text(
                        'Go Home',
                        style: GoogleFonts.instrumentSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ],
                )),
          ),
        ));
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
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
            ),
          )
        ],
      ),
    );
  }
}
