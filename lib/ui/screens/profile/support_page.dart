import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({Key? key}) : super(key: key);
  final String instagramUrl =
      'https://www.instagram.com/paytonjit.ng?igsh=NzBoZ2IweGxrbnEx';
  final String facebookUrl =
      'https://www.facebook.com/profile.php?id=61559105370833&mibextid=LQQJ4d';
  final String twitterUrl = 'https://x.com/paytonjit?s=21';
  final String whatsappUrl = 'https://wa.me/message/FDPFIAR4KVSKM1';

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "Help & Support",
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
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Center(
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/chat_icon.png', // Replace with your chat icon asset
                      height: 200,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'How can we help you?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "At Payton, we are dedicated to ensuring you have the best experience possible. If you have any questions, concerns, or issues, please don’t hesitate to reach out—we're here to assist you.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSocialMediaTile(
                          'assets/images/instagram.svg', // Replace with your Instagram icon asset
                          'Instagram',
                          instagramUrl,
                          '@payton',
                        ),
                        _buildSocialMediaTile(
                          'assets/images/facebook.svg', // Replace with your Facebook icon asset
                          'Facebook',
                          facebookUrl,
                          '@payton',
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSocialMediaTile(
                          'assets/images/whatsapp.svg', // Replace with your Facebook icon asset
                          'Whatsapp',
                          whatsappUrl,
                          '@payton',
                        ),
                        _buildSocialMediaTile(
                          'assets/images/x.svg', // Replace with your Twitter icon asset
                          'Twitter',
                          twitterUrl,
                          '@payton',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialMediaTile(
      String iconPath, String title, String url, String subtitle) {
    return GestureDetector(
      onTap: () => _launchURL(url),
      child: Container(
        margin: EdgeInsets.all(15.0),
        padding: EdgeInsets.all(40.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              iconPath,
              height: 45,
            ),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
