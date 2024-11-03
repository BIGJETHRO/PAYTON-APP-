import 'package:flutter/material.dart';
import 'package:payment_app/screens/airtime/airtime_screen.dart';
import 'package:payment_app/screens/utility/betting_page.dart';
import 'package:payment_app/screens/utility/cable_page.dart';
import 'package:payment_app/screens/utility/coming_page.dart';
import 'package:payment_app/screens/utility/data_page.dart';
import 'package:payment_app/screens/utility/internet_page.dart';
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
    ServiceItem('Airtime', FluentIcons.phone_12_regular, AirtimeScreen()),
    ServiceItem('Data', FluentIcons.wifi_1_20_regular, DataScreen()),
    ServiceItem('CableTv', FluentIcons.tv_20_regular, CableTvPage()),
    ServiceItem(
        'Electricity', FluentIcons.plug_connected_20_regular, UtilityPage()),
    ServiceItem('Internet', FluentIcons.globe_20_regular, InternetPage()),
    ServiceItem('Betting', FluentIcons.sport_soccer_20_filled, BettingPage()),
    ServiceItem(
        'Tickets', FluentIcons.ticket_diagonal_20_regular, TicketPage()),
    ServiceItem('Gift a user', FluentIcons.gift_card_20_regular, OfflinePage()),
    ServiceItem('Virtual Card', FluentIcons.card_ui_portrait_flip_16_regular,
        OfflinePage()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: AppBar(
          automaticallyImplyLeading: false,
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
                    'Services',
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
              'Services',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
                'Discover our range of services crafted to make your life easier.'),
            SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .tertiary, // Background color of the tile
                      borderRadius:
                          BorderRadius.circular(12), // Rounded corners
                      border: Border.all(
                        color: Colors.transparent, // Border color
                        width: 2, // Border width
                      ),
                    ),
                    child: ServiceTile(service: services[index]),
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
  final IconData icon;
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(service.icon, size: 30),
          SizedBox(height: 8),
          Text(service.name, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
