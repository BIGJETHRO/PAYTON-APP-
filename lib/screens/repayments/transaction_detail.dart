import 'package:flutter/material.dart';

class Transaction_details extends StatefulWidget {
  const Transaction_details({super.key});

  @override
  State<Transaction_details> createState() => _RepaymentsScreenState();
}

class _RepaymentsScreenState extends State<Transaction_details> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                "assets/images/logo.png",
                height: 200,
              ),
              SizedBox(height: 10),
              // Status
              Text(
                'Status',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              // Delivered
              Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(5),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: Text(
                  'Delivered',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 10),
              // Created Date
              Text(
                'Created: 2023-23-11',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 20),
              // Provider Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Divider(color: Colors.white),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    // child: Image.network(
                    //   'https://via.placeholder.com/40x40', // Replace with your image URL
                    //   height: 40,
                    // ),
                  ),
                  Expanded(
                    child: Divider(color: Colors.white),
                  ),
                ],
              ),
              SizedBox(height: 20),
              // Details
              DetailRow(title: 'Provider', value: 'GOtv'),
              DetailRow(title: 'Customer Name', value: 'Okechukwu Emeka'),
              DetailRow(title: 'Package', value: 'GOtv Max'),
              DetailRow(
                  title: 'Reference Number', value: '18776422518063579245'),
              DetailRow(title: 'Decoder Number', value: '8063579245'),
              DetailRow(title: 'Mobile Number', value: '07038473798'),
              DetailRow(title: 'Amount', value: '₦4850'),
              DetailRow(title: 'Transaction Fee', value: '₦0.00'),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  final String title;
  final String value;

  DetailRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
