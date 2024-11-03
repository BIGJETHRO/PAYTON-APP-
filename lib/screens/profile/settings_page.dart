import 'package:flutter/material.dart';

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
                    'Settings',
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
                backgroundColor: Color.fromARGB(255, 231, 152, 161),
                child: Icon(icon, color: Color(0xFF722F37)),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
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
            activeColor: Color(0xFF722F37),
          ),
        ],
      ),
    );
  }
}
