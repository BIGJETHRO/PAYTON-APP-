import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/core/api_calls/api_call.dart';
import 'package:payment_app/screens/bills/bills_screen.dart';
import 'package:payment_app/screens/home/home_screen.dart';
import 'package:payment_app/screens/onboarding/pin_code_page.dart';
import 'package:payment_app/screens/profile/profile_screen.dart';
import 'package:payment_app/screens/repayments/repayments_screen.dart';
import 'package:payment_app/screens/utility/utility_page.dart';
import 'package:payment_app/screens/wallet/wallet_page.dart';

class MainPage extends ConsumerStatefulWidget {
  final int pageIndex;
  final dynamic result;

  const MainPage(
    this.result, {
    this.pageIndex = 0,
    Key? key,
  }) : super(key: key);

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  dynamic result;
  static const BillsScreen _billsScreen = BillsScreen();
  static const RepaymentsScreen _repaymentsScreen = RepaymentsScreen();

  List<Widget> pages = [];
  int currentIndex = 0;

  void onTap(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    currentIndex = widget.pageIndex;

    pages = [
      HomeScreen(widget.result),
      const BillsScreen(),
      ProfileScreen(widget.result)

      // const UtilityPage(),
      // const PinPage(),
    ];

    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        onTap(widget.pageIndex);
        if (AllApiCalls.isAPiCalled == 0) {
          AllApiCalls.makeAllApiCalls(ref, context);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: pages[currentIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Color(
                    0x12000000), // #00000012 in ARGB format (alpha = 0x12)
                offset: Offset(0, 14), // x = 0, y = 14
                blurRadius: 39.4, // Matches the "blur radius" in CSS
                spreadRadius: 0, // Matches the "spread radius" in CSS
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem('assets/images/home.svg', 0),
              _buildNavItem('assets/images/plus 2.svg', 1),
              _buildNavItem('assets/images/set 2.svg', 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(String iconPath, int index) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        width: 60,
        height: 60,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? basePurple : Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: SvgPicture.asset(
          iconPath,
          width: 40,
          height: 40,
          color: isSelected ? Colors.white : nonActiveIconColor,
        ),
      ),
    );
  }
}
