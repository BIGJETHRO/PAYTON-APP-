import 'dart:async';
import 'dart:convert';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:pay_with_paystack/pay_with_paystack.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:payton/constants/asset_path.dart';
import 'package:payton/constants/color_constants.dart';
import 'package:payton/constants/service_constants.dart';
import 'package:payton/constants/text_constants.dart';
import 'package:payton/constants/url_constants.dart';
import 'package:payton/constants/widgets/app_loading.dart';
import 'package:payton/constants/widgets/button_widget.dart';
import 'package:payton/constants/widgets/text_field_widget.dart';
import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/paystack/items/paystack_initialize_item.dart';
import 'package:payton/providers/state_notifier_provider/paystack_provider.dart';
import 'package:payton/screens/bills/bills_screen.dart';
import 'package:payton/screens/onboarding/authen_provider.dart';
import 'package:payton/screens/profile/profile_screen.dart';
import 'package:payton/screens/repayments/repayments_screen.dart';

import 'package:payton/screens/utility/service_page.dart';
import 'package:payton/state/paystack/paystack_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:uni_links/uni_links.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/decorators.dart';

final userDetailsProvider = StateProvider<UserDet?>((ref) => null);

// Add this function to load user data on app startup
Future<UserDet?> loadUserData() async {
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

  @override
  void initState() {
    super.initState();
    _loadUserDetails();

    // Listen for deep link changes
    _sub = uriLinkStream.listen((Uri? uri) {
      if (uri?.host == 'homepage1') {
        // Navigate to homepage
        Navigator.pushNamed(context, '/homepage1');
      }
    });
  }

  Future<void> _loadUserDetails() async {
    final userData = await loadUserData();
    print("I am inside data loader");
    if (userData != null) {
      print("I am not null");
      ref.read(userDetailsProvider.notifier).state = userData;
    } else {
      print("I be null o");
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  bool _isLoading = false;
  late SharedPreferences prefs;

  Future<http.Response> _updaterequest(String status, String amount) async {
    prefs = await SharedPreferences.getInstance();

    setState(() {
      _isLoading = true;
    });

    var response = await HttpUtil(baseUrl)
        .post("/user/wallet/topup", {"amount": "$amount", "status": status});
    setState(() {
      _isLoading = true;
    });
    return response;
  }

  TextEditingController amountController = TextEditingController();
  UserDet? user;
  bool _isBalanceHidden = false;

  void initialize() {
    if (amountController.text.isEmpty) {
      return;
    }
    ref.read(payStackNotifierProvider.notifier).initializePaystack(
        data: PaystackIntializeItem(amount: amountController.text.trim()),
        context: context);
  }

  Future<bool?> _showExitConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Exit App'),
        content: Text('Do you want to exit the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Yes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //  final userDetailState = ref.watch(getUserDetailsNotifierProvider);

    final paystackState = ref.watch(payStackNotifierProvider);

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        routes: {
          '/homepage': (context) => HomeScreen(),
        },
        home: HomeScreen(),
      );
    }

    final userDetails = ref.watch(userDetailsProvider);

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await _showExitConfirmationDialog(context);
        return shouldPop ?? false;
      },
      child: Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 10.sp),
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              color: Colors.white,
              child: Column(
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
                              child: GestureDetector(
                                onTap: () {
                                  if (userDetails != null) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ProfileScreen(),
                                      ),
                                    );
                                  }
                                },
                              ),
                              width: 33.sp,
                              height: 33.sp,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  fit: BoxFit.cover,
                                  image: AssetImage(ImageAssetsPath.spalshOne),
                                ),
                              ),
                            ),
                            SizedBox(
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
                    height: 30.sp,
                  ),
                  Container(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 15.0.sp, vertical: 10.sp),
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
                                        SizedBox(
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
                          GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (BuildContext context) {
                                  return SingleChildScrollView(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      padding: EdgeInsets.only(
                                        bottom: MediaQuery.of(context)
                                            .viewInsets
                                            .bottom,
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 20.sp,
                                          vertical: 20.sp,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ProjectText(
                                              fontSize: 16.sp,
                                              text: "Fund Wallet",
                                              fontWeight: FontWeight.w500,
                                            ),
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(top: 20.sp),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  ProjectText(
                                                    fontSize: 13.sp,
                                                    text: "Amount to Fund",
                                                    fontWeight: FontWeight.w300,
                                                    textColor: Colors.black
                                                        .withOpacity(0.8),
                                                  ),
                                                  SizedBox(height: 4.sp),
                                                  TextFieldBox(
                                                    hintText: "Enter amount",
                                                    height: 50.sp,
                                                    controller:
                                                        amountController,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    obscureText: false,
                                                    hintStyle: GoogleFonts
                                                        .instrumentSans(
                                                      color: grayBorder,
                                                      fontSize: 13.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: 40.sp,
                                            ),
                                            if (paystackState
                                                is PaystackLoadingState) ...[
                                              Padding(
                                                padding:
                                                    EdgeInsets.only(top: 50.sp),
                                                child: const AppLoadingButton(
                                                  text: "Processing...",
                                                ),
                                              ),
                                            ] else ...[
                                              GestureDetector(
                                                onTap: () => {
                                                  _paystackCard(
                                                    amountController.text,
                                                    userDetails!.email,
                                                  ),
                                                },
                                                child: ButtonWidget(
                                                  buttonColor: Theme.of(context)
                                                      .colorScheme
                                                      .surface,
                                                  text: "Continue",
                                                  textColor: Colors.white,
                                                  radius: 5,
                                                ),
                                              ),
                                            ],
                                            SizedBox(
                                              height: 40.sp,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: Container(
                              width: 74.sp,
                              height: 74.sp,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10.sp),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x1F000000),
                                    // #00000012 with adjusted opacity
                                    blurRadius: 39.4,
                                    offset: Offset(0, 14),
                                  ),
                                  BoxShadow(
                                    color: Color(0x0F000000),
                                    // #0000000F with adjusted opacity
                                    blurRadius: 39.4,
                                    offset: Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset("assets/images/down-in.svg"),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(10.sp),
                                    ),
                                    child: ProjectText(
                                      fontSize: 11.sp,
                                      text: "Fund",
                                      fontWeight: FontWeight.w400,
                                      textColor: purpleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 36.sp,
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
                              page: ServicePage(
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
                              page: ServicePage(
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
                              page: ServicePage(
                                service: ServiceFormType.cable,
                                service_name: "tv-subscription",
                              ),
                            ),
                            QuickActionButton(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                            RepaymentsScreen()),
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
            ),
          )),
    );
  }

  Future<void> _paystackCard(String amounter, String email) async {
    double amount1 = double.parse(amounter);
    final uniqueTransRef = PayWithPayStack().generateUuidV4();

    PayWithPayStack().now(
        context: context,
        secretKey: "sk_live_3cd3017c641164b1a5e2b5d816dc5a23da8f6a62",
        customerEmail: "${email}",
        reference: uniqueTransRef,
        callbackUrl: "https://jitssolutions.com/zain.html",
        currency: "NGN",
        amount: amount1,
        transactionCompleted: () async {
          var response = await _updaterequest("000", amounter);
          if (response.statusCode == 200) {
            _showSuccessPopup(context, "Wallet TopUp Successful");
          }
        },
        transactionNotCompleted: () async {
          var response = await _updaterequest("001", amounter);
          if (response.statusCode == 200) {
            _showErrorPopup(context, "Wallet TopUp Unsuccessful");
          }
        });
  }
}

Widget _buildRecentActivity() {
  return Container(
    child: TransactionList(),
  );
}

class QuickActionButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final Widget page;

  const QuickActionButton({
    required this.icon,
    required this.label,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(child: icon),
          ),
          SizedBox(height: 7),
          Text(
            label,
            style: TextStyle(
              color: Colors.black.withOpacity(0.9),
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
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

class TransactionItem extends StatelessWidget {
  final String iconUrl;
  final String title;
  final String date;
  final String time;
  final String amount;
  final String status;

  TransactionItem({
    required this.iconUrl,
    required this.title,
    required this.date,
    required this.time,
    required this.amount,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        height: 40,
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                iconUrl,
                width: 50.0,
                height: 50.0,
                fit: BoxFit.cover,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '$date • $time',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: status == 'Approved' ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TransactionList extends StatelessWidget {
  late final dynamic result;

  late SharedPreferences prefs;

  Future<List<Transaction>> fetchTransactions() async {
    prefs = await SharedPreferences.getInstance();

    final response = await HttpUtil(baseUrl).get("/user/transactions");

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => Transaction.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load transactions');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: FutureBuilder<List<Transaction>>(
        future: fetchTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: SpinKitWaveSpinner(
              color: Color(0xFF722F37),
              size: 60,
            ));
          } else if (snapshot.hasError) {
            // return Center(child: Text('Error: ${snapshot.error}'));
            return Center(
              child: Lottie.asset(
                'assets/animation/transaction.json',
                // Replace with your Lottie file
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No transactions found'));
          } else if (snapshot.data == null) {
            // If the API returns null, show the animation
            return Center(
              child: Lottie.asset(
                'assets/animation/transaction.json',
                // Replace with your Lottie file
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),
            );
          } else {
            return Expanded(
                child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final transaction = snapshot.data![index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TransactionCell(
                      iconUrl: transaction.icon_url,
                      title: transaction.title,
                      date: transaction.date,
                      time: transaction.time,
                      amount: transaction.amount,
                      status: transaction.status,
                    ),
                  ],
                );
              },
            ));
          }
        },
      ),
    );
  }
}

class Transaction {
  final String icon_url;
  final String title;
  final String date;
  final String time;
  final String amount;
  final String status;

  Transaction({
    required this.icon_url,
    required this.title,
    required this.date,
    required this.time,
    required this.amount,
    required this.status,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      icon_url: json['icon_url'],
      title: json['title'],
      date: json['date'],
      time: json['time'],
      amount: json['amount'],
      status: json['status'],
    );
  }
}
