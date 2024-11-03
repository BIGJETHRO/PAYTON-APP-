import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: AppBar(
          flexibleSpace: ClipRRect(
            //borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF722F37),
                image: DecorationImage(
                  image: AssetImage(
                      'assets/background.png'), // Add your background image here
                  fit: BoxFit.cover,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    'About Payton',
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('What is Payton?'),
            _buildSectionContent(
                'Payton is your one-stop solution for all your bill payment needs. From recharging your airtime and data to settling electricity bills and booking tickets, Payton offers a seamless and convenient platform to manage your finances efficiently.'),
            SizedBox(height: 20),
            _buildSectionTitle('Our Mission'),
            _buildSectionContent(
                'Our mission is to simplify your life by providing a hassle-free bill payment experience. We strive to make your daily transactions smooth and secure, saving you time and effort.'),
            SizedBox(height: 20),
            _buildSectionTitle('Services Offered'),
            _buildSectionContent(
                'Payton offers a wide range of services to cater to your diverse needs. You can easily recharge your mobile phone, purchase data bundles, pay electricity bills, book flight and bus tickets, and more. We are constantly expanding our services to meet your evolving requirements.'),
            SizedBox(height: 20),
            _buildSectionTitle('Powered by Jethro Isiayei Technologies'),
            _buildSectionContent(
                'Payton is proudly powered by Jethro Isiayei Technologies, a leading provider of innovative technology solutions. Our partnership ensures that you benefit from cutting-edge technology and robust security measures.'),
            SizedBox(height: 20),
            _buildSectionTitle('Join the Payton Community'),
            _buildSectionContent(
                'Experience the convenience of Payton today! Download the app and join our growing community of satisfied users. We are committed to providing exceptional customer service and continuously improving our platform based on your feedback.'),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF722F37),
      ),
    );
  }

  Widget _buildSectionContent(String content) {
    return Text(
      content,
      style: TextStyle(
        fontSize: 16,
      ),
    );
  }
}
