import 'dart:async';
import 'dart:convert';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/decorators.dart';
import 'package:payton/core/constants/service_constants.dart'
    show ServiceFormType;
import 'package:payton/core/constants/text_constants.dart';

import 'package:payton/providers/authen_provider.dart';
import 'package:payton/ui/components/funding_modal.dart';

import 'package:payton/ui/components/quick_action_button.dart';
import 'package:payton/ui/components/transaction_components.dart';
import 'package:payton/ui/screens/profile/profile_screen.dart';
import 'package:payton/ui/screens/transactions/transactions_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../bills/bills_screen.dart';
import '../utility/sevice_page_v2.dart';

final userDetailsProvider = StateProvider<UserDet?>((ref) => null);

// Add this function to load user data on app startup
Future<UserDet?> loadUserData(bool) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user');
    if (userData != null) {
      return UserDet.fromJson(jsonDecode(userData));
    }
    return null;
  } catch (e) {
    print('Error loading user data: $e');
    return null;
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  StreamSubscription? _sub;
  bool _isLoading = false;
  bool _isProcessing = false;
  late SharedPreferences prefs;

  TextEditingController amountController = TextEditingController();
  UserDet? user;
  bool _isBalanceHidden = false;

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    // TODO: implement didUpdateWidget
    super.didUpdateWidget(oldWidget);
  }

  @override
  void initState() {
    super.initState();
    _loadUserDetails();

  }

  Future<void> _loadUserDetails() async {
    final userData = await loadUserData(true);

    if (userData != null) {
      ref.read(userDetailsProvider.notifier).state = userData;
      user = userData;
    }
  }

  Future<void> _refreshBalance() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await ref.read(authProvider.notifier).fetchUser(ref);
      await _loadUserDetails(); // Reload user details after refresh
    } catch (e) {
      print(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void initialize() {
    if (amountController.text.isEmpty) {
      return;
    }
  }

  Future<bool?> _showExitConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App'),
        content: const Text('Do you want to exit the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        routes: {
          '/homepage': (context) => const HomeScreen(),
        },
        home: const HomeScreen(),
      );
    }

    final userDetails = ref.watch(userDetailsProvider);

    void showFundingDrawer(BuildContext context, UserDet user) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: FundingBottomDrawer(
            email: user.email,
            userData: userDetails!,
            onClose: () => Navigator.pop(context),
          ),
        ),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await _showExitConfirmationDialog(context);
        return shouldPop ?? false;
      },
      child: Scaffold(
          backgroundColor: Colors.white,
          body: RefreshIndicator(
            onRefresh: _refreshBalance,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 10.sp, vertical: 10.sp),
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                color: Colors.white,
                child: Stack(children: [
                  if (_isProcessing)
                    Center(
                      child: SpinKitWaveSpinner(
                        color: basePurple,
                        size: 100.0,
                      ),
                    ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: 40.sp,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 33.sp,
                                  height: 33.sp,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      fit: BoxFit.cover,
                                      image: AssetImage(
                                          "assets/images/handsome.png"),
                                    ),
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      if (userDetails != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const ProfileScreen(),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (userDetails != null)
                                      ProjectText(
                                        text:
                                            "Hi, ${userDetails.fullname.split(" ")[0]}",
                                        fontSize: 15.sp,
                                        textColor: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    Text(
                                      "Welcome Back",
                                      style: TextStyle(
                                          fontSize: 14.sp,
                                          fontStyle: FontStyle.normal,
                                          color: Colors.black.withOpacity(0.5)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Icon(
                              Icons.notifications_none_outlined,
                              size: 40,
                              color: Colors.black.withOpacity(0.5),
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 34.sp,
                      ),
                      Container(
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15.0.sp, vertical: 2.sp),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ProjectText(
                                    fontSize: 11.sp,
                                    text: "Wallet Balance",
                                    fontWeight: FontWeight.w400,
                                    textColor: Colors.black.withOpacity(0.5),
                                  ),
                                  SizedBox(
                                    height: 10.sp,
                                  ),
                                  if (userDetails != null)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              "NGN",
                                              textAlign: TextAlign.end,
                                              style: GoogleFonts.instrumentSans(
                                                  fontSize: 18.sp,
                                                  letterSpacing: 0.3,
                                                  fontStyle: FontStyle.normal,
                                                  color: Colors.black
                                                      .withOpacity(0.5)),
                                            ),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            ProjectText(
                                              fontSize: 26.sp,
                                              text: _isBalanceHidden
                                                  ? "****"
                                                  : "${userDetails.wallet}",
                                              fontWeight: FontWeight.w800,
                                              textColor: faintPurpleColor,
                                            ),
                                            //SizedBox(width: 8.sp),
                                            IconButton(
                                              icon: Icon(
                                                _isBalanceHidden
                                                    ? FluentIcons.eye_12_regular
                                                    : FluentIcons
                                                        .eye_off_16_regular,
                                                color: purpleColor,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _isBalanceHidden =
                                                      !_isBalanceHidden;
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 24.sp,
                      ),

                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => showFundingDrawer(context, user!),
                            child: Container(
                              height: 50.sp,
                              width: 250,
                              // Takes full width of the parent
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10.sp),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1F000000),
                                    blurRadius: 39.4,
                                    offset: Offset(0, 14),
                                  ),
                                  BoxShadow(
                                    color: Color(0x0F000000),
                                    blurRadius: 39.4,
                                    offset: Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset("assets/images/down-in.svg"),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(10.sp),
                                    ),
                                    child: ProjectText(
                                      fontSize: 14.sp,
                                      text: "Fund",
                                      fontWeight: FontWeight.w500,
                                      textColor: purpleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 10.sp),
                        ],
                      ),

                      SizedBox(
                        height: 24.sp,
                      ),
                      //this is for the quick actions
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: shadowBox,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProjectText(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              text: "Services",
                              textColor: Colors.black.withOpacity(0.5),
                            ),
                            SizedBox(
                              height: 12.sp,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                QuickActionButton(
                                  icon: SvgPicture.asset(
                                    'assets/images/airtime.svg',
                                    // Replace with the path to your SVG file
                                    width: 35.0, // Set the desired width
                                    height: 35.0, // Set the desired height
                                    color: Colors.white,
                                  ),
                                  label: 'Airtime',
                                  page: const ServicePageV2(
                                    service: ServiceFormType.airtime,
                                    service_name: "airtime",
                                  ),
                                ),
                                QuickActionButton(
                                  icon: SvgPicture.asset(
                                    'assets/images/antenna.svg',
                                    // Replace with the path to your SVG file
                                    width: 35.0, // Set the desired width
                                    height: 35.0, // Set the desired height
                                    color: Colors.white,
                                  ),
                                  label: 'Data',
                                  page: const ServicePageV2(
                                    service: ServiceFormType.data,
                                    service_name: "data",
                                  ),
                                ),
                                QuickActionButton(
                                  icon: SvgPicture.asset(
                                    'assets/images/cable.svg',
                                    // Replace with the path to your SVG file
                                    width: 35.0, // Set the desired width
                                    height: 35.0, // Set the desired height
                                    color: Colors.white,
                                  ),
                                  label: 'Cable',
                                  page: const ServicePageV2(
                                    service: ServiceFormType.cable,
                                    service_name: "cable-tv",
                                  ),
                                ),
                                const QuickActionButton(
                                  icon: Icon(FluentIcons.add_12_regular,
                                      color: Colors.white, size: 35),
                                  label: 'More',
                                  page: BillsScreen(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(
                        height: 36.sp,
                      ),

                      //This is for transactions
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  ProjectText(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w400,
                                    text: "Recent Transactions",
                                    textColor: Colors.black.withOpacity(0.5),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                const TransactionsScreen()),
                                      );
                                    },
                                    child: ProjectText(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                      text: "view more",
                                      textColor: basePurple,
                                    ),
                                  )
                                ],
                              ),
                              SizedBox(
                                height: 2.sp,
                              ),
                              _buildRecentActivity(),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ]),
              ),
            ),
          )),
    );
  }
}

Widget _buildRecentActivity() {
  return Container(
    child: TransactionList(),
  );
}

void _showErrorPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.error(
      message: message,
    ),
  );
}

void _showSuccessPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.success(
      message: message,
    ),
  );
}
