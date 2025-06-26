import 'package:flutter/material.dart';
import 'service_details_page.dart'; // Import the service details page

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});
  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final List<ServiceItem> services = [
    ServiceItem('Airtime', Icons.phone),
    ServiceItem('Data', Icons.wifi),
    ServiceItem('CableTv', Icons.tv),
    ServiceItem('Electricity', Icons.electrical_services),
    ServiceItem('Internet', Icons.public),
    ServiceItem('Virtual Card', Icons.credit_card),
    ServiceItem('Betting', Icons.sports_soccer),
    ServiceItem('Giftcard', Icons.card_giftcard),
    ServiceItem('Gift User', Icons.group),
    ServiceItem('Tickets', Icons.confirmation_num),
    ServiceItem('Book Flight', Icons.flight),
    ServiceItem('ESims', Icons.sim_card),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Services',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
                'Explore our range of services designed to simplify your life.'),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  return ServiceTile(service: services[index]);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: '',
          ),
        ],
      ),
    );
  }
}

class ServiceItem {
  final String name;
  final IconData icon;

  ServiceItem(this.name, this.icon);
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
            builder: (context) => ServiceDetailsPage(serviceName: service.name),
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(service.icon, size: 40),
          const SizedBox(height: 8),
          Text(service.name, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
