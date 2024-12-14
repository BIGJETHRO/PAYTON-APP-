import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/decorators.dart';
import 'package:payment_app/constants/service_constants.dart';
import 'package:dotted_line/dotted_line.dart';

class TransactionSummaryPage extends StatelessWidget {
  final ServiceSummary summary;

  const TransactionSummaryPage({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              padding:
                  const EdgeInsets.all(8.0), // Add padding for better sizing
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
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
                decoration: shadowBox,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  children: [
                    DetailPill("Recipient", summary.recipient),
                    DetailPill("Service", summary.service),
                    DetailPill("Description", summary.description),
                    DetailPill("Date/Time", summary.date),
                    DetailPill("Amount", summary.amount),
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
                    AmountPill("Wallet balance", "NGN3,000"),
                    SizedBox(
                      height: 30,
                    ),
                    ElevatedButton(
                      onPressed: () => print(""),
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
                        'Continue',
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

  Container AmountPill(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        color: faintPurpleColorTwo,
        borderRadius: BorderRadius.circular(5),
      ),
      margin: EdgeInsets.symmetric(vertical: 15),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          )
        ],
      ),
    );
  }
}
