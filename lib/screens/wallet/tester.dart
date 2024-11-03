import 'package:flutter/material.dart';

class PinEntryScreen extends StatefulWidget {
  const PinEntryScreen({super.key});

  @override
  _PinEntryScreenState createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  List<String> currentPin = ["", "", "", ""];
  TextEditingController pinController = TextEditingController();

  void handleClick(String value) {
    setState(() {
      for (int i = 0; i < currentPin.length; i++) {
        if (currentPin[i] == "") {
          currentPin[i] = value;
          break;
        }
      }
    });
  }

  void clearPin() {
    setState(() {
      currentPin = ["", "", "", ""];
    });
  }

  void confirmPin() {
    String enteredPin = currentPin.join();
    // Add your function here to handle the entered PIN
    print('Entered PIN is: $enteredPin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 40,
              backgroundImage: AssetImage('assets/your_image.png'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Hello, ovoke',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
            const SizedBox(height: 10),
            const Text(
              'Please sign in to continue',
              style: TextStyle(color: Colors.grey, fontSize: 18),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                return Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      currentPin[index],
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 40),
            buildNumberPad(),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: confirmPin,
              child: const Text('Confirm PIN'),
            ),
            TextButton(
              onPressed: clearPin,
              child: const Text('Not you? Switch Account',
                  style: TextStyle(color: Colors.orange)),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildNumberPad() {
    return Column(
      children: <Widget>[
        for (int i = 1; i <= 3; i++)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              for (int j = 0; j < 3; j++)
                numberButton(((i - 1) * 3 + j + 1).toString())
            ],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            numberButton(''),
            numberButton('0'),
            IconButton(
              onPressed: () {
                setState(() {
                  for (int i = currentPin.length - 1; i >= 0; i--) {
                    if (currentPin[i] != "") {
                      currentPin[i] = "";
                      break;
                    }
                  }
                });
              },
              icon: const Icon(Icons.backspace, color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }

  Widget numberButton(String number) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        onPressed: number.isEmpty ? null : () => handleClick(number),
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(), backgroundColor: Colors.grey[800],
          padding: const EdgeInsets.all(20), // Background color
        ),
        child: Text(
          number,
          style: const TextStyle(fontSize: 24, color: Colors.white),
        ),
      ),
    );
  }
}
