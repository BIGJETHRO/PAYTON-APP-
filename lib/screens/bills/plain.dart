import 'package:flutter/material.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:payment_app/constants/url_constants.dart';
import 'package:payment_app/core/util/network_util.dart';

Future<Map<String, dynamic>> fetchData(String url) async {
  final response = await HttpUtil(baseUrl).get(url);

  if (response.statusCode == 200) {
    final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonData;
  } else {
    print('Error: ${response.statusCode}');
    throw Exception('Failed to load data');
  }
}

class BillerCategory {
  final int id;
  final String name;
  final String description; // Assuming you want to include description

  const BillerCategory({
    required this.id,
    required this.name,
    required this.description,
  });

  factory BillerCategory.fromJson(Map<String, dynamic> json) {
    return BillerCategory(
      id: json['Id'] as int,
      name: json['Name'] as String,
      description: json['Description'] as String,
    );
  }
}

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  Future<void> _handleRefresh() async {
    return await Future.delayed(Duration(seconds: 3));
  }

  late Future<List<BillerCategory>> billerCategories;

  Future<List<BillerCategory>> _fetchBillerCategories() async {
    // Replace with your actual API endpoint URL
    final url = '$baseUrl/billers/categories';

    try {
      final jsonData = await fetchData(url);
      final billerCategories = (jsonData['BillerCategories'] as List<dynamic>)
          .map((category) => BillerCategory.fromJson(category))
          .toList();
      return billerCategories;
    } on Exception catch (e) {
      print('Error fetching data: $e');
      return []; // Return empty list on error
    }
  }

  @override
  void initState() {
    super.initState();
    billerCategories = _fetchBillerCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Billers'),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(),
        ),
      ),
      body: FutureBuilder<List<BillerCategory>>(
        future: billerCategories,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final categories = snapshot.data!;
            return LiquidPullToRefresh(
              onRefresh: _handleRefresh,
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('${category.name}'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          // Show loading indicator while fetching data
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
