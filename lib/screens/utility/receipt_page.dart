import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/decorators.dart';
import 'package:payment_app/constants/service_constants.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:payment_app/screens/home/home_screen.dart';
import 'package:payment_app/screens/home/main_page.dart';

class RecieptPage extends StatelessWidget {
  final RechargeResponse transaction;
  final ServiceSummary summary;

  const RecieptPage({required this.summary, required this.transaction});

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
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
                decoration: shadowBox,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  children: [
                    DetailPill("Recipient", summary.recipient),
                    DetailPill("Service", summary.service),
                    DetailPill("Description", summary.description),
                    DetailPill("Date/Time", transaction.transactionDate),
                    DetailPill("Amount", summary.amount),
                    DetailPill("Transaction Id", transaction.transactionId),
                    // Conditionally render these widgets if mainToken is not null
                    if (transaction.mainToken != null) ...[
                      DetailPill("Token", transaction.mainToken!),
                      DetailPill("Units", transaction.mainTokenUnits!),
                    ],
                    SizedBox(
                      height: 30,
                    ),
                    DottedLine(
                      dashLength: 4.0,
                      dashGapLength: 2.0,
                      lineThickness: 1.0,
                      dashColor: Colors.grey,
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    SizedBox(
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
                    SizedBox(
                      height: 10,
                    ),
                    ElevatedButton(
                      onPressed: () => {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MainPage(),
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
      margin: EdgeInsets.symmetric(vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
            ),
          )
        ],
      ),
    );
  }
}
