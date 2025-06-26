import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lottie/lottie.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/text_constants.dart';
import 'package:payton/core/constants/url_constants.dart';

import 'package:payton/core/util/network_util.dart';
import 'package:payton/models/authentication/items/user_details.dart';
import 'package:payton/models/paystack/items/paystack_initialize_item.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:widget_and_text_animator/widget_and_text_animator.dart';

class WalletPage extends ConsumerStatefulWidget {
  final dynamic result;

  const WalletPage(this.result, {super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  TextEditingController amountController = TextEditingController();
  UserDetails? user;

  void initialize() {
    if (amountController.text.isEmpty) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(80.0),
            child: AppBar(
              automaticallyImplyLeading: false,
              flexibleSpace: ClipRRect(
                //borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF722F37),
                    image: DecorationImage(
                      image: AssetImage('assets/background.png'),
                      // Add your background image here
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: const Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 20.0),
                      child: Text(
                        'My Wallets',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Wallet',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your central hub for managing your funds, and track your wallet history.',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(height: 20),
                _buildBalanceCard(),
                const SizedBox(height: 20),
                _buildTransactionsHeader(),
                const SizedBox(height: 10),
                _buildRecentActivity(),
              ],
            ),
          ),
        ));
  }

  Widget _buildBalanceCard() {
    return Container(
      height: 160.sp,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [
          Color.fromARGB(255, 247, 106, 94),
          Color.fromARGB(255, 226, 156, 150),
        ]),
        borderRadius: BorderRadius.circular(13.sp),
        border: Border.all(color: purpleButton, width: 1.sp),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.0.sp, vertical: 20.sp),
        child: Column(
          children: [
            ProjectText(
              fontSize: 14.sp,
              text: "Total Balance",
              fontWeight: FontWeight.w500,
              textColor: whiteText,
            ),
            SizedBox(
              height: 15.sp,
            ),
            if (widget.result != null)
              ProjectText(
                fontSize: 26.sp,
                text: "₦${widget.result.wallet}",
                fontWeight: FontWeight.w700,
                textColor: whiteText,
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
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom,
                        ),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.sp,
                            vertical: 10.sp,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            SizedBox(
              height: 15.sp,
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Wallet Transactions',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 18,
          ),
        ),
        // TextButton(
        //   onPressed: () {},
        //   child: Text(
        //     'See all',
        //     style: TextStyle(color: Colors.orange),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      child: TransactionList(),
    );
  }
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
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  '$date • $time',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: status == 'Approved' ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: const TextStyle(fontSize: 12),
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
  late SharedPreferences prefs;

  Future<List<Transaction>> fetchTransactions() async {
    prefs = await SharedPreferences.getInstance();

    final response = await HttpUtil(baseUrl).get('/user/wallet/transactions');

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
              color: basePurple,
              size: 60,
            ));
          } else if (snapshot.hasError) {
            // return Center(child: Text('Error: ${snapshot.error}'));
            return Center(
              child: Lottie.asset(
                'assets/animation/empty.json', // Replace with your Lottie file
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Lottie.asset(
                'assets/animation/empty.json', // Replace with your Lottie file
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),
            );
          } else {
            return Expanded(
                child: ListView.builder(
              padding: const EdgeInsets.all(16),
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

class ErrorIconWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WidgetAnimator(
      incomingEffect: WidgetTransitionEffects.incomingSlideInFromBottom(),
      child: Container(
        width: 100,
        height: 100,
        child: const Icon(
          Icons.error, // Using an error icon
          color: Colors.red,
          size: 50,
        ),
      ),
    );
  }
}
