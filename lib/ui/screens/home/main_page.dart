import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/nav_constants.dart';
import 'package:payton/core/constants/service_constants.dart';
import 'package:payton/ui/screens/home/home_screen.dart';
import 'package:payton/ui/screens/profile/profile_screen.dart';
import 'package:payton/ui/screens/transactions/transactions_screen.dart';
import 'package:payton/ui/screens/utility/service_page.dart';

import '../bills/bills_screen.dart';

class MainPage extends ConsumerStatefulWidget {
  final int pageIndex;

  const MainPage({
    this.pageIndex = 0,
    Key? key,
  }) : super(key: key);

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  dynamic result;

  static const BillsScreen _billsScreen = BillsScreen();
  static const TransactionsScreen _repaymentsScreen = TransactionsScreen();

  late List<Widget> pages;
  int currentIndex = 0;

  void onTap(int index) {
    if (index == 1) {
      _showBottomDrawer();
    } else {
      setState(() {
        currentIndex = index;
      });
    }
  }

  void _showBottomDrawer() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return SizedBox(
          height: 150, // Appropriate height for the bottom drawer
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      nextScreen(context, const BillsScreen());
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: faintPurpleColorTwo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _buildButtonContent(
                      'assets/images/bills.svg',
                      "Pay Bills",
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtonContent(String assetPath, String label) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width:
              30.0, // Slightly larger than the SVG to create a circle background
          height: 50.0,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
          ),
          child: Center(
            child: ClipOval(
                child: SvgPicture.asset(
              assetPath,
              width: 20.0,
              height: 20.0,
              fit: BoxFit.cover,
              color: Colors.white, // Changed to white for better visibility
            )),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.instrumentSans(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    currentIndex = widget.pageIndex;

    pages = [
      const HomeScreen(),
      const BillsScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: const [
              BoxShadow(
                color: const Color(0x12000000), // #00000012 in ARGB format
                offset: const Offset(0, 14),
                blurRadius: 39.4,
                spreadRadius: 0,
              ),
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
          color: isSelected && index != 1 ? basePurple : Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: SvgPicture.asset(
          iconPath,
          width: 40,
          height: 40,
          color: isSelected && index != 1 ? Colors.white : nonActiveIconColor,
        ),
      ),
    );
  }
}
