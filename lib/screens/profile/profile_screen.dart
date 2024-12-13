import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/decorators.dart';
import 'package:payment_app/models/authentication/items/user_details.dart';
import 'package:payment_app/providers/state_notifier_provider/auth_provider.dart';
import 'package:payment_app/screens/onboarding/landing.dart';
import 'package:payment_app/screens/profile/about_page.dart';
import 'package:payment_app/screens/profile/legal_page.dart';
import 'package:payment_app/screens/profile/profile_menu_widget.dart';
import 'package:payment_app/screens/profile/settings_page.dart';
import 'package:payment_app/screens/profile/support_page.dart';
import 'package:payment_app/theme/theme_provider.dart';
import 'package:payment_app/state/authentication/auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final dynamic result;

  const ProfileScreen(this.result, {super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  TextEditingController amountController = TextEditingController();
  UserDetails? user;

  // ProfileScreen({Key? key, required this.email, required this.fullname})
  //     : super(key: key);
  @override
  Widget build(BuildContext context) {
    final userDetailState = ref.watch(getUserDetailsNotifierProvider);

    if (userDetailState is GetUserDetailsSuccessState) {
      user = userDetailState.success;
    }

    var isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: Text("Profile",
            style: GoogleFonts.instrumentSans(
                fontSize: 20, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// -- IMAGE
              Stack(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: const Image(
                            image: AssetImage("assets/images/handsome.png"))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "${widget.result.fullname}",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 44,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: faintPurpleColorTwo,
                    ),
                    child: Text(
                      "tag#678",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: basePurple),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Container(
                    height: 44,
                    width: 41,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: faintPurpleColorTwo,
                    ),
                    child: SvgPicture.asset(
                      "assets/images/copy.svg",
                      width: 30,
                      height: 30,
                    ),
                  )
                ],
              ),

              /// -- BUTTON
              SizedBox(
                width: 200,
              ),
              const SizedBox(height: 30),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: shadowBox,
                child: Column(
                  children: [
                    ProfileMenuWidget(
                        title: "Settings",
                        icon: LineAwesomeIcons.cog_solid,
                        info: "Change how your app works",
                        endIcon: false,
                        onPress: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SettingPage()),
                          );
                        }),
                    ProfileMenuWidget(
                        title: "Legal",
                        icon: LineAwesomeIcons.file_alt_solid,
                        info: "Legal information about payton",
                        endIcon: false,
                        onPress: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => LegalPage()),
                          );
                        }),
                    ProfileMenuWidget(
                        title: "User Management",
                        info: "Manager your account and update details",
                        endIcon: false,
                        icon: LineAwesomeIcons.user_check_solid,
                        onPress: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => UserPage(widget.result)),
                          );
                        }),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: shadowBox,
                child: Column(
                  children: [
                    ProfileMenuWidget(
                        title: "About Payton",
                        icon: LineAwesomeIcons.info_solid,
                        endIcon: false,
                        info: "Learn about Payton",
                        onPress: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AboutPage()),
                          );
                        }),
                    ProfileMenuWidget(
                        title: "Help & Support",
                        icon: LineAwesomeIcons.phone_volume_solid,
                        endIcon: false,
                        info: "Contact us for help",
                        onPress: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => HelpSupportPage()),
                          );
                        }),
                    ProfileMenuWidget(
                      title: "Logout",
                      icon: LineAwesomeIcons.sign_out_alt_solid,
                      textColor: Colors.red,
                      endIcon: false,
                      info: "Log out of your account",
                      onPress: () {
                        _showLogoutDialog(context);
                      },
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
}

void _showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        title: Column(
          children: [
            Icon(Icons.exit_to_app, size: 50, color: Colors.red),
            SizedBox(height: 10),
            Text(
              'Are you sure you want to sign out?',
              textAlign: TextAlign.start,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
        content: Text(
          'Please confirm if you want to sign out of your account. This action will log you out and you will need to sign in again to access your account.',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Theme.of(context).colorScheme.primary),
        ),
        actions: [
          TextButton(
            child: Text('Close'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text('Sign me Out'),
            onPressed: () {
              logout(context);
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}

Future<void> logout(BuildContext context) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.remove('email'); // Delete the email from shared preferences

  // Navigate back to the login page
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (context) => LoginOrRegister()),
  );
}

class UserPage extends ConsumerStatefulWidget {
  final dynamic result;

  const UserPage(this.result, {super.key});

  @override
  ConsumerState<UserPage> createState() => _UserPageState();
}

class _UserPageState extends ConsumerState<UserPage> {
  TextEditingController amountController = TextEditingController();
  UserDetails? user;

  final _nameController = TextEditingController();
  var _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    //_initializeTextController();
    Future.delayed(Duration(seconds: 5), _initializeTextController);
  }

  void _initializeTextController() {
    // Get the value from wherever you need, here we are just using a fixed value
    setState(() {
      _nameController.text = "${widget.result.fullname}";
      _emailController.text = "${widget.result.email}";
      _phoneController.text = "${widget.result.phone}";
      // Set the initial value to the TextEditingController
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userDetailState = ref.watch(getUserDetailsNotifierProvider);

    if (userDetailState is GetUserDetailsSuccessState) {
      user = userDetailState.success;
    }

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
                    'User Managment',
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
            Text(
              "Name",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _nameController,
              readOnly: true,
              // style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.tertiary,
                prefixIcon: Icon(Icons.person, color: Colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 16),
            Text(
              "Phone",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              readOnly: true,
              // style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.tertiary,
                prefixIcon: Icon(Icons.phone, color: Colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 16),
            Text(
              "Email",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _emailController,
              readOnly: true,
              // style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.tertiary,
                prefixIcon: Icon(Icons.email, color: Colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            Spacer(),
            // Center(
            //   child: ElevatedButton(
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Color(0xFF722F37),
            //       padding: EdgeInsets.symmetric(horizontal: 60, vertical: 16),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(30.0),
            //       ),
            //     ),
            //     onPressed: () {
            //       // profileProvider.updateProfile(
            //       //   _nameController.text,
            //       //   _phoneController.text,
            //       //   _emailController.text,
            //       // );
            //       // ScaffoldMessenger.of(context).showSnackBar(
            //       //   SnackBar(content: Text('Profile Updated')),
            //       // );
            //     },
            //     child: Text(
            //       'Update',
            //       style: TextStyle(
            //         color: Colors.white,
            //         fontSize: 16,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
