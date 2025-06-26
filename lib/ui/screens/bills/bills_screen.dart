import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/decorators.dart';
import 'package:payton/core/constants/service_constants.dart';
import 'package:payton/ui/screens/utility/coming_page.dart';
import 'package:payton/ui/screens/utility/service_page.dart';
import 'package:payton/ui/screens/utility/sevice_page_v2.dart';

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
      const ServicePageV2(
        service: ServiceFormType.airtime,
        service_name: "airtime",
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
      const ServicePageV2(
        service: ServiceFormType.data,
        service_name: "data",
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
      const ServicePageV2(
        service: ServiceFormType.cable,
        service_name: "cable-tv",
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
      const ServicePageV2(
        service: ServiceFormType.electricity,
        service_name: "utility",
      ),
    ),
    ServiceItem(
      'Betting',
      const Icon(
        FluentIcons.sport_soccer_20_filled,
        size: 40,
        color: Colors.white,
      ),
      const OfflinePage(),
    ),
    ServiceItem(
      'Send User',
      const Icon(
        FluentIcons.send_person_16_regular,
        size: 40,
        color: Colors.white,
      ),
      const OfflinePage(),
    ),
    ServiceItem(
      'Tickets',
      const Icon(
        FluentIcons.ticket_diagonal_20_regular,
        size: 40,
        color: Colors.white,
      ),
      const OfflinePage(),
    ),
    ServiceItem(
      'Virtual Card',
      const Icon(
        FluentIcons.card_ui_portrait_flip_16_regular,
        size: 40,
        color: Colors.white,
      ),
      const OfflinePage(),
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
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              child: GridView.builder(
                shrinkWrap: true,
                // Makes GridView fit its content
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                      const SizedBox(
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
