import 'package:flutter/material.dart';

class BettingPage extends StatefulWidget {
  const BettingPage({Key? key}) : super(key: key);

  @override
  _BettingPageState createState() => _BettingPageState();
}

final _formKey = GlobalKey<FormState>();
String? _selectedProvider;
String value = "Select meter";

class _BettingPageState extends State<BettingPage> {
  List<Map<String, String>> providers = [
    {'name': 'Betking', 'image': 'assets/images/betking.png'},
    {'name': 'Bet365', 'image': 'assets/images/bet365.png'},
    {'name': 'BetNaija', 'image': 'assets/images/betnaija.png'},
    {'name': 'Sportybet', 'image': 'assets/images/sporty.png'},
  ];

  void _showProviderSelectionModal() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: providers.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey, width: 1),
                  image: DecorationImage(
                    image: AssetImage(providers[index]['image']!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              title: Text(providers[index]['name']!),
              onTap: () {
                setState(() {
                  _selectedProvider = providers[index]['name'];
                });
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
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
                    'Fund Betting',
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
            SizedBox(height: 20),
            SizedBox(height: 20),
            Text(
              'Service Provider',
              style: TextStyle(color: Colors.grey),
            ),
            // GestureDetector(
            //   onTap: () => _showProviderSelectionModal(context),
            //   child: AbsorbPointer(
            //     child: TextFormField(
            //       controller: TextEditingController(
            //         text: _selectedProvider ?? 'Select Provider',
            //       ),
            //       decoration: InputDecoration(
            //         border: OutlineInputBorder(),
            //         suffixIcon: Icon(Icons.arrow_drop_down),
            //       ),
            //     ),
            //   ),
            // ),
            GestureDetector(
              onTap: () {
                _showProviderSelectionModal();
              },
              child: InputDecorator(
                decoration: InputDecoration(
                    // labelText: 'Service Provider',
                    ),
                child: Text(_selectedProvider ?? 'Select Provider'),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Account Number',
              style: TextStyle(color: Colors.grey),
            ),
            TextFormField(
              decoration: InputDecoration(
                hintText: 'Enter your Account Number',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Save as beneficiary',
                  style: TextStyle(fontSize: 16),
                ),
                Spacer(),
                Switch(
                  value: false,
                  onChanged: (value) {},
                ),
              ],
            ),
            Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Add continue action
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF722F37),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
