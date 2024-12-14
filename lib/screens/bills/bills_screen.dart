import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/decorators.dart';
import 'package:payment_app/constants/service_constants.dart';
import 'package:payment_app/screens/airtime/airtime_screen.dart';
import 'package:payment_app/screens/utility/betting_page.dart';
import 'package:payment_app/screens/utility/cable_page.dart';
import 'package:payment_app/screens/utility/coming_page.dart';
import 'package:payment_app/screens/utility/data_page.dart';
import 'package:payment_app/screens/utility/internet_page.dart';
import 'package:payment_app/screens/utility/service_page.dart';
import 'package:payment_app/screens/utility/ticket_page.dart';
import 'package:payment_app/screens/utility/utility_page.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});
  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final List<ServiceItem> services = [
    ServiceItem(
      'Airtime',
      Container(
        width: 40.0,
        height: 40.0,
        child: FittedBox(
          fit: BoxFit.contain,
          child: SvgPicture.asset(
            'assets/images/airtime.svg',
            color: Colors.white,
          ),
        ),
      ),
      ServicePage(
        service: ServiceFormType.airtime,
      ),
    ),
    ServiceItem(
      'Data',
      SvgPicture.asset(
        'assets/images/antenna.svg', // Replace with the path to your SVG file
        width: 40.0, // Set the desired width
        height: 40.0, // Set the desired height
        color: Colors.white,
        fit: BoxFit.contain,
      ),
      ServicePage(
        service: ServiceFormType.data,
      ),
    ),
    ServiceItem(
      'Cable',
      SvgPicture.asset(
        'assets/images/cable.svg', // Replace with the path to your SVG file
        width: 40.0, // Set the desired width
        height: 40.0, // Set the desired height
        color: Colors.white,
        fit: BoxFit.contain,
      ),
      ServicePage(
        service: ServiceFormType.cable,
      ),
    ),
    ServiceItem(
      'Electricity',
      SvgPicture.asset(
        'assets/images/Light.svg', // Replace with the path to your SVG file
        width: 40.0, // Set the desired width
        height: 40.0, // Set the desired height
        color: Colors.white,
        fit: BoxFit.contain,
      ),
      ServicePage(
        service: ServiceFormType.electricity,
      ),
    ),
    ServiceItem(
      'Internet',
      Icon(
        FluentIcons.globe_20_regular,
        size: 40,
        color: Colors.white,
      ),
      ServicePage(
        service: ServiceFormType.internet,
      ),
    ),
    ServiceItem(
      'Betting',
      Icon(
        FluentIcons.sport_soccer_20_filled,
        size: 40,
        color: Colors.white,
      ),
      ServicePage(
        service: ServiceFormType.betting,
      ),
    ),
    ServiceItem(
      'Tickets',
      Icon(
        FluentIcons.ticket_diagonal_20_regular,
        size: 40,
        color: Colors.white,
      ),
      OfflinePage(),
    ),
    ServiceItem(
      'Send User',
      Icon(
        FluentIcons.gift_card_20_regular,
        size: 40,
        color: Colors.white,
      ),
      OfflinePage(),
    ),
    ServiceItem(
      'Virtual Card',
      Icon(
        FluentIcons.card_ui_portrait_flip_16_regular,
        size: 40,
        color: Colors.white,
      ),
      OfflinePage(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          'Services',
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: shadowBox,
              padding: EdgeInsets.all(16),
              width: double.infinity,
              child: GridView.builder(
                shrinkWrap: true, // Makes GridView fit its content
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      ServiceTile(
                        service: services[index],
                      ),
                      SizedBox(
                        height: 8,
                      ),
                      Text(
                        services[index].name,
                        style: TextStyle(
                            color: Colors.black.withOpacity(0.9), fontSize: 11),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceItem {
  final String name;
  final Widget icon;
  final Widget page;

  ServiceItem(this.name, this.icon, this.page);
}

class ServiceTile extends StatelessWidget {
  final ServiceItem service;

  const ServiceTile({required this.service});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => service.page,
          ),
        );
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: basePurple, // Background color of the tile
          borderRadius: BorderRadius.circular(20), // Rounded corners
        ),
        child: Center(
          child: service.icon,
        ),
      ),
    );
  }
}
