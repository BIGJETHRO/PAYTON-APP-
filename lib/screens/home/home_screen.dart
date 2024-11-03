import 'dart:async';
import 'dart:convert';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:pay_with_paystack/pay_with_paystack.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:payment_app/constants/asset_path.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/text_constants.dart';
import 'package:payment_app/constants/widgets/app_loading.dart';
import 'package:payment_app/constants/widgets/button_widget.dart';
import 'package:payment_app/constants/widgets/text_field_widget.dart';
import 'package:payment_app/models/paystack/items/paystack_initialize_item.dart';
import 'package:payment_app/providers/state_notifier_provider/paystack_provider.dart';
import 'package:payment_app/screens/airtime/airtime_screen.dart';
import 'package:payment_app/screens/bills/bills_screen.dart';
import 'package:payment_app/screens/onboarding/authen_provider.dart';
import 'package:payment_app/screens/profile/profile_screen.dart';
import 'package:payment_app/screens/utility/cable_page.dart';
import 'package:payment_app/screens/utility/data_page.dart';
import 'package:payment_app/state/paystack/paystack_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:uni_links/uni_links.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final dynamic result;

  const HomeScreen(this.result, {super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();

    // Listen for deep link changes
    _sub = uriLinkStream.listen((Uri? uri) {
      if (uri?.host == 'homepage1') {
        // Navigate to homepage
        Navigator.pushNamed(context, '/homepage1');
      }
    });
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
    String? email = prefs.getString('email');

    setState(() {
      _isLoading = true;
    });
    var url = Uri.parse('http://139.84.236.17:2020/user/wallet/topup/$status');
    Map<String, String> headers = {
      'amount': amount,
      'email': email!,
    };
    // Request body (replace with actual data)

    var response = await http.post(url, headers: headers);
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

    // if (paystackState is PaystackSuccessState) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     AppSnackbar errorToast = AppSnackbar(context);
    //     errorToast.showToast(text: "Transaction Initialized");
    //     ref.read(loginNotifierProvider.notifier).resetState();
    //     nextScreen(context, RepaymentsScreen());
    //   });
    // } else if (paystackState is PaystackFailureState) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     ref.read(loginNotifierProvider.notifier).resetState();
    //     AppSnackbar errorToast = AppSnackbar(context, isError: true);
    //     errorToast.showToast(
    //       text: paystackState.failure.message,
    //     );
    //   });
    // }

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        routes: {
          '/homepage': (context) => HomeScreen(null),
        },
        home: HomeScreen(null),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await _showExitConfirmationDialog(context);
        return shouldPop ?? false;
      },
      child: Scaffold(
          body: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 10.sp),
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 40.sp, left: 30.sp, right: 30.sp),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // if (widget.result !=
                        //     null) // Check if result is not null
                        //   ProjectText(
                        //     text:
                        //         "Result: ${widget.result}", // Display the result
                        //     fontSize: 15.sp,
                        //     textColor: purpleButton,
                        //     fontWeight: FontWeight.w700,
                        //   ),
                        if (widget.result != null)
                          ProjectText(
                            text: "Welcome, ${widget.result.fullname}.",
                            fontSize: 15.sp,
                            textColor: purpleButton,
                            fontWeight: FontWeight.w700,
                          ),
                        Text("Pay a ton of bills!💸"),
                      ],
                    ),
                    Container(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      ProfileScreen(widget.result)));
                        },
                      ),
                      width: 43.sp,
                      height: 43.sp,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: purpleButton, width: 2.sp),
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image: AssetImage(ImageAssetsPath.spalshOne),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 30.sp,
              ),
              Container(
                height: 160.sp,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Color.fromARGB(255, 247, 106, 94),
                    Color.fromARGB(255, 226, 156, 150),
                  ]),
                  borderRadius: BorderRadius.circular(13.sp),
                  border: Border.all(color: purpleButton, width: 1.sp),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 15.0.sp, vertical: 20.sp),
                  child: Column(
                    children: [
                      ProjectText(
                        fontSize: 14.sp,
                        text: "Total Balance",
                        fontWeight: FontWeight.w500,
                        textColor: whiteText,
                      ),
                      SizedBox(
                        height: 10.sp,
                      ),
                      if (widget.result != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ProjectText(
                              fontSize: 23.sp,
                              text: _isBalanceHidden
                                  ? "₦****"
                                  : "₦${widget.result.wallet}",
                              fontWeight: FontWeight.w800,
                              textColor: whiteText,
                            ),
                            //SizedBox(width: 8.sp),
                            IconButton(
                              icon: Icon(
                                _isBalanceHidden
                                    ? FluentIcons.eye_12_regular
                                    : FluentIcons.eye_off_16_regular,
                                color: whiteText,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isBalanceHidden = !_isBalanceHidden;
                                });
                              },
                            ),
                          ],
                        ),
                      SizedBox(
                        height: 15.sp,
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
                                    color:
                                        Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(context)
                                        .viewInsets
                                        .bottom,
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.sp,
                                      vertical: 10.sp,
                                    ),
                                    child: Column(
                                      children: [
                                        ProjectText(
                                          fontSize: 21.sp,
                                          text: "Fund Wallet",
                                          fontWeight: FontWeight.w700,
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(top: 20.sp),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ProjectText(
                                                fontSize: 13.sp,
                                                text: "Amount to Fund",
                                                fontWeight: FontWeight.w700,
                                                textColor: Theme.of(context)
                                                    .colorScheme
                                                    .surface,
                                              ),
                                              SizedBox(height: 4.sp),
                                              TextFieldBox(
                                                hintText: "Enter amount",
                                                height: 50.sp,
                                                controller: amountController,
                                                keyboardType:
                                                    TextInputType.number,
                                                obscureText: false,
                                                hintStyle: TextStyle(
                                                    color: grayBorder,
                                                    fontSize: 13.sp),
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
                                                  amountController.text),
                                            },
                                            child: ButtonWidget(
                                              buttonColor: purpleButton,
                                              text: "Continue",
                                              textColor: whiteText,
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
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.sp),
                            border: Border.all(color: whiteText, width: 1.sp),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.sp, vertical: 10.sp),
                            child: ProjectText(
                              fontSize: 12.sp,
                              text: "Fund Wallet",
                              fontWeight: FontWeight.w400,
                              textColor: whiteText,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 15.sp,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [],
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 20.sp,
              ),
              Padding(
                padding: const EdgeInsets.all(9.0),
                child: ProjectText(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  text: "Instant actions",
                  textColor: Theme.of(context).colorScheme.primary,
                ),
              ),

              //this is for the quick actions
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    QuickActionButton(
                      icon: FluentIcons.phone_12_regular,
                      label: 'Airtime',
                      page: AirtimeScreen(),
                    ),
                    QuickActionButton(
                      icon: FluentIcons.wifi_1_20_regular,
                      label: 'Data',
                      page: DataScreen(),
                    ),
                    QuickActionButton(
                      icon: FluentIcons.tv_20_regular,
                      label: 'CableTV',
                      page: CableTvPage(),
                    ),
                    QuickActionButton(
                      icon: FluentIcons.more_circle_16_regular,
                      label: 'More',
                      page: BillsScreen(),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 10.sp,
              ),
              Padding(
                padding: const EdgeInsets.all(9.0),
                child: ProjectText(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  text: "Recent Transactions",
                  textColor: Theme.of(context).colorScheme.primary,
                ),
              ),
              SizedBox(
                height: 2.sp,
              ),
              _buildRecentActivity()
            ],
          ),
        ),
      )),
    );
  }

  Future<void> _paystackCard(String amounter) async {
    double amount1 = double.parse(amounter);
    final uniqueTransRef = PayWithPayStack().generateUuidV4();

    PayWithPayStack().now(
        context: context,
        secretKey: "sk_live_3cd3017c641164b1a5e2b5d816dc5a23da8f6a62",
        customerEmail: "${widget.result.email}",
        reference: uniqueTransRef,
        callbackUrl: "https://jitssolutions.com/zain.html",
        currency: "NGN",
        amount: amount1,
        transactionCompleted: () async {
          print("Transaction Successful");
          var response = await _updaterequest("000", amounter);
          if (response.statusCode == 200) {
            _showSuccessPopup(context, "Wallet TopUp Successful");
          }
        },
        transactionNotCompleted: () async {
          print("Transaction Not Successful!");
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
  final IconData icon;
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
        children: [
          Container(
            width: 70,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Icon(
                icon,
                color: Color(0xFF722F37),
                size: 30,
              ),
            ),
          ),
          SizedBox(height: 7),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 13,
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
    );
  }
}

class TransactionList extends StatelessWidget {
  late final dynamic result;

  late SharedPreferences prefs;

  Future<List<Transaction>> fetchTransactions() async {
    prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');

    final response = await http
        .get(Uri.parse('http://139.84.236.17:2020/user/transactions/$email'));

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
                'assets/animation/transaction.json', // Replace with your Lottie file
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
                'assets/animation/transaction.json', // Replace with your Lottie file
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
                    if (index == 0 ||
                        snapshot.data![index].date !=
                            snapshot.data![index - 1].date)
                      Text(
                        snapshot.data![index].date,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.secondary,
                            fontSize: 16),
                      ),
                    TransactionItem(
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
