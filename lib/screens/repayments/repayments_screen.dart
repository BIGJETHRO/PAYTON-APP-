import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:payment_app/constants/decorators.dart';
import 'package:payment_app/constants/url_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RepaymentsScreen extends StatefulWidget {
  const RepaymentsScreen({super.key});

  @override
  State<RepaymentsScreen> createState() => _RepaymentsScreenState();
}

bool _isLoading = false;

class _RepaymentsScreenState extends State<RepaymentsScreen> {
  Future<void> _handleRefresh() async {
    return await Future.delayed(Duration(seconds: 3));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          'Transaction History',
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
            padding: const EdgeInsets.all(8.0), // Add padding for better sizing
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: TransactionList(),
      ),
    );
  }
}

class TransactionCell extends StatelessWidget {
  final String iconUrl;
  final String title;
  final String date;
  final String time;
  final String amount;
  final String status;

  TransactionCell({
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
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
      child: Row(
        children: [
          Container(
            width:
                45.0, // Slightly larger than the SVG to create a circle background
            height: 45.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
            ),
            child: Center(
              child: ClipOval(
                child: SvgPicture.asset(
                  iconUrl,
                  width: 25.0,
                  height: 25.0,
                  fit: BoxFit.cover,
                  color: Colors.white, // Changed to white for better visibility
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4),
                Text(
                  '$date',
                  style: TextStyle(
                      color: Colors.grey,
                      fontSize: 8,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
              ),
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  status.toLowerCase(),
                  style: TextStyle(
                    fontSize: 8,
                    color: status == 'Approved' ? Colors.green : Colors.red,
                  ),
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
    String? email = prefs.getString('email');
    print(email);

    final response =
        await http.get(Uri.parse('$baseUrl/user/transactions/$email'));

    if (response.statusCode == 200) {
      print(response.body);
      List<dynamic> data = json.decode(response.body);
      print(data);
      return data.map((json) => Transaction.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load transactions');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: shadowBox,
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
            return Center(
              child: Lottie.asset(
                'assets/animation/transaction.json', // Replace with your Lottie file
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            //return Center(child: Text('No transactions found'));
            return Center(
              child: Lottie.asset(
                'assets/animation/transaction.json', // Replace with your Lottie file
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),
            );
          } else {
            return ListView.builder(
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
            );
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
