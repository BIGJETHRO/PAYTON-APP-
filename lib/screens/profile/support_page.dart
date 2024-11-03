import 'package:flutter/material.dart';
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
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: AppBar(
          flexibleSpace: ClipRRect(
            //borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            child: Container(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 114, 47, 55),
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
                    'Help & Support',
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
                          'assets/images/instagram.jpg', // Replace with your Instagram icon asset
                          'Instagram',
                          instagramUrl,
                          '@payton',
                        ),
                        _buildSocialMediaTile(
                          'assets/images/facebook.png', // Replace with your Facebook icon asset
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
                          'assets/images/whatsapp.jpg', // Replace with your Facebook icon asset
                          'Whatsapp',
                          whatsappUrl,
                          '@payton',
                        ),
                        _buildSocialMediaTile(
                          'assets/images/twitter.jpg', // Replace with your Twitter icon asset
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
          color: Color.fromARGB(255, 175, 184, 187),
        ),
        child: Column(
          children: [
            Image.asset(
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
