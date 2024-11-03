
// class ProfileProvider extends ChangeNotifier {
//   String _name = 'ovoke omonemu';
//   String _phone = '09011669518';
//   String _email = 'joshuaomonemu@gmail.com';

//   String get name => _name;
//   String get phone => _phone;
//   String get email => _email;

//   void updateProfile(String name, String phone, String email) {
//     _name = name;
//     _phone = phone;
//     _email = email;
//     notifyListeners();
//   }
// }
// class UserPage extends StatelessWidget {
//   final String email;
//   final String fullname;

//   UserPage({Key? key, required this.email, required this.fullname})
//       : super(key: key);
//   final _nameController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _emailController = TextEditingController();

//   @override
//   void initState() {
//     _initializeTextController();
//   }

//   void _initializeTextController() {
//     // Get the value from wherever you need, here we are just using a fixed value

//     _nameController.text = fullname;
//     _emailController.text =
//         email; // Set the initial value to the TextEditingController
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: PreferredSize(
//         preferredSize: Size.fromHeight(80.0),
//         child: AppBar(
//           flexibleSpace: ClipRRect(
//             //borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Color(0xFF722F37),
//                 image: DecorationImage(
//                   image: AssetImage(
//                       'assets/background.png'), // Add your background image here
//                   fit: BoxFit.cover,
//                 ),
//               ),
//               child: Align(
//                 alignment: Alignment.bottomCenter,
//                 child: Padding(
//                   padding: const EdgeInsets.only(bottom: 20.0),
//                   child: Text(
//                     'User Managment',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Name",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 16,
//               ),
//             ),
//             SizedBox(height: 8),
//             TextField(
//               controller: _nameController,
//               readOnly: true,
//               style: TextStyle(color: Colors.white),
//               decoration: InputDecoration(
//                 filled: true,
//                 fillColor: Theme.of(context).colorScheme.tertiary,
//                 prefixIcon: Icon(Icons.person, color: Colors.white),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//             SizedBox(height: 16),
//             Text(
//               "Phone",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 16,
//               ),
//             ),
//             SizedBox(height: 8),
//             TextField(
//               controller: _phoneController,
//               readOnly: true,
//               style: TextStyle(color: Colors.white),
//               decoration: InputDecoration(
//                 filled: true,
//                 fillColor: Theme.of(context).colorScheme.tertiary,
//                 prefixIcon: Icon(Icons.phone, color: Colors.white),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//             SizedBox(height: 16),
//             Text(
//               "Email",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 16,
//               ),
//             ),
//             SizedBox(height: 8),
//             TextField(
//               controller: _emailController,
//               readOnly: true,
//               style: TextStyle(color: Colors.white),
//               decoration: InputDecoration(
//                 filled: true,
//                 fillColor: Theme.of(context).colorScheme.tertiary,
//                 prefixIcon: Icon(Icons.email, color: Colors.white),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//             Spacer(),
//             // Center(
//             //   child: ElevatedButton(
//             //     style: ElevatedButton.styleFrom(
//             //       backgroundColor: Color(0xFF722F37),
//             //       padding: EdgeInsets.symmetric(horizontal: 60, vertical: 16),
//             //       shape: RoundedRectangleBorder(
//             //         borderRadius: BorderRadius.circular(30.0),
//             //       ),
//             //     ),
//             //     onPressed: () {
//             //       // profileProvider.updateProfile(
//             //       //   _nameController.text,
//             //       //   _phoneController.text,
//             //       //   _emailController.text,
//             //       // );
//             //       // ScaffoldMessenger.of(context).showSnackBar(
//             //       //   SnackBar(content: Text('Profile Updated')),
//             //       // );
//             //     },
//             //     child: Text(
//             //       'Update',
//             //       style: TextStyle(
//             //         color: Colors.white,
//             //         fontSize: 16,
//             //       ),
//             //     ),
//             //   ),
//             // ),
//           ],
//         ),
//       ),
//     );
//   }
// }
