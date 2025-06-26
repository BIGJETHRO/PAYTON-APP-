import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/decorators.dart';

import 'package:payton/models/authentication/items/user_details.dart';
import 'package:payton/providers/authen_provider.dart';
import 'package:payton/providers/bank_provider.dart';
import 'package:payton/ui/screens/home/home_screen.dart';
import 'package:payton/ui/screens/onboarding/bank_details.dart';
import 'package:payton/ui/screens/onboarding/landing.dart';
import 'package:payton/ui/screens/profile/about_page.dart';
import 'package:payton/ui/screens/profile/legal_page.dart';
import 'package:payton/ui/screens/profile/profile_menu_widget.dart';
import 'package:payton/ui/screens/profile/settings_page.dart';
import 'package:payton/ui/screens/profile/support_page.dart';
import 'package:payton/ui/screens/profile/transaction_pin_page.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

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
    final userDetailState = ref.watch(userDetailsProvider);

    var isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: Text(
          "Profile",
          style: GoogleFonts.instrumentSans(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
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
                "${userDetailState?.fullname ?? ""}",
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 44,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: faintPurpleColorTwo,
                    ),
                    child: Text(
                      "${userDetailState?.user_tag ?? " "}",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: basePurple),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Clipboard.setData(new ClipboardData(
                              text: "${userDetailState?.user_tag ?? " "}"))
                          .then((_) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Copied to your clipboard !')));
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      // Ensure the padding is zero to avoid extra padding around the button
                      elevation: 0,
                      // No elevation so it looks like a flat button
                      backgroundColor: Colors
                          .transparent, // Transparent background to use the Container's styling
                    ),
                    child: Container(
                      height: 44,
                      width: 41,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color:
                            faintPurpleColorTwo, // Add your desired background color here
                      ),
                      child: SvgPicture.asset(
                        "assets/images/copy.svg",
                        width: 30,
                        height: 30,
                      ),
                    ),
                  )
                ],
              ),

              /// -- BUTTON
              const SizedBox(
                width: 200,
              ),
              const SizedBox(height: 30),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                                builder: (context) => const SettingPage()),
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
                                builder: (context) => const LegalPage()),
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
                                builder: (context) =>
                                    UserPage(userDetailState!)),
                          );
                        }),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                                builder: (context) => const HelpSupportPage()),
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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        title: Column(
          children: [
            const Icon(Icons.exit_to_app, size: 50, color: Colors.red),
            const SizedBox(height: 10),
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
            child: Text('Close', style: GoogleFonts.instrumentSans()),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(
              'Sign me Out',
              style: GoogleFonts.instrumentSans(),
            ),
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
  await prefs.remove('token'); // Delete the email from shared preferences

  // Navigate back to the login page
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (context) => const LoginOrRegister()),
  );
}

class UserPage extends ConsumerStatefulWidget {
  final UserDet result;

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
    Future.delayed(const Duration(seconds: 5), _initializeTextController);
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
    final bankDetailState = ref.watch(bankDetailsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "User Management",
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
      body: ListView(
        children: [
          ListTile(
            leading: Icon(
              LineAwesomeIcons.file_alt_solid,
              color: basePurple,
            ),
            title: const Text('Transaction Pin'),
            subtitle: const Text('Change Your Transaction Pin'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TransactionPinPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(
              LineAwesomeIcons.building,
              color: basePurple,
            ),
            title: const Text('Update Withdrawal Details'),
            subtitle: Text(
                "${bankDetailState?.accountName ?? " "} - ${bankDetailState?.bankName ?? ""}"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BankDetails(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
