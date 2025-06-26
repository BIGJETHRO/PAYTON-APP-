import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AmountModal extends StatelessWidget {
  final TextEditingController amountController;
  final Function(String amount) onContinue;


  const AmountModal({
    Key? key,
    required this.amountController,
    required this.onContinue,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 20.sp,
            vertical: 20.sp,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Withdraw From Wallet",
                style: GoogleFonts.instrumentSans(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 20.sp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Withdrawal Amount",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w300,
                        color: Colors.black.withOpacity(0.8),
                      ),
                    ),
                    SizedBox(height: 4.sp),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),  // Allow decimal numbers
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly, // Allow only digits (numbers)
                      ],
                      decoration: InputDecoration(
                        hintText: "Enter amount",
                        hintStyle: GoogleFonts.instrumentSans(
                          color: Colors.grey,
                          fontSize: 13.sp,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 40.sp,
              ),
              GestureDetector(
                onTap: () => onContinue(amountController.text),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 15.sp),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8.sp),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Continue",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 40.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
