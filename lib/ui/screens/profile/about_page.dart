import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/color_constants.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "About Payton",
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
        color: basePurple,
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
