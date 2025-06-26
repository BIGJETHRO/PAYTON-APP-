import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/color_constants.dart';

class SettingPage extends StatefulWidget {
  @override
  const SettingPage({Key? key}) : super(key: key);
  _SettingPageState createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool pushNotification = true;
  bool emailNotification = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "Settings",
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
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            NotificationSettingItem(
              title: 'Push Notification',
              description: 'Enable or disable your push notification',
              icon: Icons.notifications,
              isActive: pushNotification,
              onChanged: (bool value) {
                setState(() {
                  pushNotification = value;
                });
                // Handle push notification toggle
              },
            ),
            NotificationSettingItem(
              title: 'Email Notification',
              description: 'Enable or disable your email notification',
              icon: Icons.email,
              isActive: emailNotification,
              onChanged: (bool value) {
                setState(() {
                  emailNotification = value;
                });
                // Handle email notification toggle
              },
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationSettingItem extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isActive;
  final ValueChanged<bool> onChanged;

  NotificationSettingItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: faintPurpleColorTwo,
                child: Icon(
                  icon,
                  color: basePurple,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Switch(
            value: isActive,
            onChanged: onChanged,
            activeColor: basePurple,
          ),
        ],
      ),
    );
  }
}
