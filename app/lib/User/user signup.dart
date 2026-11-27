import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DREAM GARDEN',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF11998e)),
        useMaterial3: true,
      ),
      home: const usersignup(title: 'DREAM GARDEN'),
    );
  }
}

class usersignup extends StatefulWidget {
  const usersignup({super.key, required this.title});
  final String title;

  @override
  State<usersignup> createState() => _usersignupState();
}

class _usersignupState extends State<usersignup> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final placeController = TextEditingController();
  final pincodeController = TextEditingController();
  final districtController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Extend the body behind the system status bar
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. BACKGROUND IMAGE
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/worker_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              color: Colors.black.withOpacity(0.5), // Slightly darker for better contrast
            ),
          ),

          // 2. UI CONTENT
          SafeArea(
            child: Column(
              children: [
                // Header remains white for readability
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'User Registration',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Join ExhaustAI today',
                            style: TextStyle(fontSize: 14, color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Form Container
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      // HIGHER TRANSPARENCY for the main container
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfilePhotoPicker(),
                          const SizedBox(height: 30),

                          _buildSectionTitle('Personal Information'),
                          const SizedBox(height: 15),
                          _buildTextField(nameController, 'Full Name', Icons.person_outline),
                          const SizedBox(height: 15),
                          _buildTextField(emailController, 'Email', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 15),
                          _buildTextField(phoneController, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone),

                          const SizedBox(height: 30),
                          _buildSectionTitle('Address Information'),
                          const SizedBox(height: 15),
                          _buildTextField(placeController, 'Place', Icons.location_on_outlined),
                          const SizedBox(height: 15),
                          _buildTextField(districtController, 'District', Icons.map_outlined),
                          const SizedBox(height: 15),
                          _buildTextField(pincodeController, 'Pincode', Icons.pin_drop_outlined, keyboardType: TextInputType.number),

                          const SizedBox(height: 30),
                          _buildSectionTitle('Account Credentials'),
                          const SizedBox(height: 15),
                          _buildTextField(usernameController, 'Username', Icons.account_circle_outlined),
                          const SizedBox(height: 15),
                          _buildTextField(passwordController, 'Password', Icons.lock_outline, isPassword: true),

                          const SizedBox(height: 40),
                          _buildSubmitButton(),
                          const SizedBox(height: 20),
                          _buildLoginLink(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- UI COMPONENTS WITH TRANSPARENCY ---

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white, // Changed to white for better visibility on dark BG
          letterSpacing: 1.1
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white), // Input text color
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
        prefixIcon: Icon(icon, color: Colors.white70),

        // TRANSPARENCY LOGIC HERE
        filled: true,
        fillColor: Colors.white.withOpacity(0.1), // Glass effect background

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF38ef7d), width: 2),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildProfilePhotoPicker() {
    return Center(
      child: Column(
        children: [
          const Text(
            'Profile Photo',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 15),
          Stack(
            children: [
              GestureDetector(
                onTap: () => _showImagePickerModal(context),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                    image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
                  ),
                  child: _image == null ? const Icon(Icons.person, size: 50, color: Colors.white70) : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFF11998e), shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF11998e), Color(0xFF38ef7d)]),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF11998e).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ]
      ),
      child: InkWell(
        onTap: _isLoading ? null : _send_data,
        child: Center(
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text.rich(TextSpan(
            text: 'Already have an account? ',
            style: TextStyle(color: Colors.white70),
            children: [TextSpan(text: 'Sign In', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF38ef7d)))]
        )),
      ),
    );
  }

  // --- LOGIC METHODS REMAIN THE SAME ---

  void _showImagePickerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text('Camera', style: TextStyle(color: Colors.white)),
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); }
            ),
            ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text('Gallery', style: TextStyle(color: Colors.white)),
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); }
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) setState(() => _image = File(pickedFile.path));
  }

  void _send_data() async {
    if (nameController.text.isEmpty || _image == null) {
      Fluttertoast.showToast(msg: 'Please fill details and select photo');
      return;
    }
    setState(() => _isLoading = true);
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? "";
      final api = Uri.parse('$url/myapp/user_signup/');

      var request = http.MultipartRequest('POST', api);
      request.fields.addAll({
        'name': nameController.text,
        'email': emailController.text,
        'phone': phoneController.text,
        'pincode': pincodeController.text,
        'district': districtController.text,
        'place': placeController.text,
        'username': usernameController.text,
        'password': passwordController.text,
      });
      request.files.add(await http.MultipartFile.fromPath('photo', _image!.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var resBody = await response.stream.bytesToString();
        var data = jsonDecode(resBody);
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(msg: 'Registration Successful!');
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}


// import 'dart:convert';
// import 'dart:io';
//
// import 'package:exhaust_ai/Login.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
//
// import 'package:permission_handler/permission_handler.dart';
// import 'package:http/http.dart' as http;
// import 'package:fluttertoast/fluttertoast.dart';
//
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: const usersignup(title: 'DREAM GARDEN'),
//     );
//   }
// }
//
// class usersignup extends StatefulWidget {
//   const usersignup({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<usersignup> createState() => _usersignupState();
// }
//
// class _usersignupState extends State<usersignup> {
//   File? _image;
//   final ImagePicker _picker = ImagePicker();
//   bool _isLoading = false;
//
//   TextEditingController nameController = TextEditingController();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController phoneController = TextEditingController();
//   TextEditingController placeController = TextEditingController();
//   TextEditingController pincodeController = TextEditingController();
//   TextEditingController districtController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   TextEditingController usernameController = TextEditingController();
//   // TextEditingController laticontroller = TextEditingController();
//   // TextEditingController longicontroller = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Color(0xFF11998e),
//               Color(0xFF38ef7d),
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               // Header
//               Padding(
//                 padding: EdgeInsets.all(20),
//                 child: Row(
//                   children: [
//                     IconButton(
//                       icon: Icon(Icons.arrow_back, color: Colors.white),
//                       onPressed: () => Navigator.pop(context),
//                     ),
//                     SizedBox(width: 10),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'User Registration',
//                           style: TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                         Text(
//                           'Join ExhaustAI today',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.white70,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//
//               // Form Container
//               Expanded(
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(30),
//                       topRight: Radius.circular(30),
//                     ),
//                   ),
//                   child: SingleChildScrollView(
//                     padding: EdgeInsets.all(24),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Profile Photo Section
//                         Center(
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Profile Photo',
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.grey.shade800,
//                                 ),
//                               ),
//                               SizedBox(height: 15),
//                               Stack(
//                                 children: [
//                                   GestureDetector(
//                                     onTap: () => _showImagePickerModal(context),
//                                     child: Container(
//                                       width: 120,
//                                       height: 120,
//                                       decoration: BoxDecoration(
//                                         color: Colors.grey.shade100,
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                           color: Color(0xFF11998e),
//                                           width: 3,
//                                         ),
//                                         image: _image != null
//                                             ? DecorationImage(
//                                           image: FileImage(_image!),
//                                           fit: BoxFit.cover,
//                                         )
//                                             : null,
//                                       ),
//                                       child: _image == null
//                                           ? Icon(
//                                         Icons.person,
//                                         size: 50,
//                                         color: Colors.grey.shade400,
//                                       )
//                                           : null,
//                                     ),
//                                   ),
//                                   Positioned(
//                                     bottom: 0,
//                                     right: 0,
//                                     child: GestureDetector(
//                                       onTap: () => _showImagePickerModal(context),
//                                       child: Container(
//                                         padding: EdgeInsets.all(8),
//                                         decoration: BoxDecoration(
//                                           color: Color(0xFF11998e),
//                                           shape: BoxShape.circle,
//                                           boxShadow: [
//                                             BoxShadow(
//                                               color: Colors.black.withOpacity(0.2),
//                                               blurRadius: 5,
//                                               offset: Offset(0, 2),
//                                             ),
//                                           ],
//                                         ),
//                                         child: Icon(
//                                           Icons.camera_alt,
//                                           color: Colors.white,
//                                           size: 20,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 30),
//
//                         // Personal Information
//                         _buildSectionTitle('Personal Information'),
//                         SizedBox(height: 15),
//                         _buildTextField(nameController, 'Full Name', Icons.person_outline),
//                         SizedBox(height: 15),
//                         _buildTextField(emailController, 'Email', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
//                         SizedBox(height: 15),
//                         _buildTextField(phoneController, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
//                         SizedBox(height: 30),
//
//                         // Address Information
//                         _buildSectionTitle('Address Information'),
//                         SizedBox(height: 15),
//                         _buildTextField(placeController, 'Place', Icons.location_on_outlined),
//                         SizedBox(height: 15),
//                         _buildTextField(districtController, 'District', Icons.map_outlined),
//                         SizedBox(height: 15),
//                         _buildTextField(pincodeController, 'Pincode', Icons.pin_drop_outlined, keyboardType: TextInputType.number),
//                         SizedBox(height: 30),
//
//                         // Location Coordinates
//                         // _buildSectionTitle('Location Coordinates'),
//                         // SizedBox(height: 15),
//                         // Row(
//                         //   children: [
//                         //     Expanded(
//                         //       child: _buildTextField(
//                         //         laticontroller,
//                         //         'Latitude',
//                         //         Icons.explore,
//                         //         keyboardType: TextInputType.numberWithOptions(decimal: true),
//                         //       ),
//                         //     ),
//                         //     SizedBox(width: 15),
//                         //     Expanded(
//                         //       child: _buildTextField(
//                         //         longicontroller,
//                         //         'Longitude',
//                         //         Icons.explore_outlined,
//                         //         keyboardType: TextInputType.numberWithOptions(decimal: true),
//                         //       ),
//                         //     ),
//                         //   ],
//                         // ),
//                         SizedBox(height: 30),
//
//                         // Account Credentials
//                         _buildSectionTitle('Account Credentials'),
//                         SizedBox(height: 15),
//                         _buildTextField(usernameController, 'Username', Icons.account_circle_outlined),
//                         SizedBox(height: 15),
//                         _buildTextField(passwordController, 'Password', Icons.lock_outline, isPassword: true),
//                         SizedBox(height: 40),
//
//                         // Submit Button
//                         Container(
//                           width: double.infinity,
//                           height: 55,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
//                             ),
//                             borderRadius: BorderRadius.circular(15),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Color(0xFF11998e).withOpacity(0.5),
//                                 blurRadius: 20,
//                                 offset: Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: Material(
//                             color: Colors.transparent,
//                             child: InkWell(
//                               borderRadius: BorderRadius.circular(15),
//                               onTap: _isLoading ? null : () {
//                                 _send_data();
//                               },
//                               child: Center(
//                                 child: _isLoading
//                                     ? SizedBox(
//                                   width: 24,
//                                   height: 24,
//                                   child: CircularProgressIndicator(
//                                     color: Colors.white,
//                                     strokeWidth: 2.5,
//                                   ),
//                                 )
//                                     : Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Text(
//                                       'Create Account',
//                                       style: TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     SizedBox(width: 10),
//                                     Icon(Icons.arrow_forward, color: Colors.white),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//
//                         // Login Link
//                         Center(
//                           child: TextButton(
//                             onPressed: () {
//                               Navigator.pop(context);
//                             },
//                             child: RichText(
//                               text: TextSpan(
//                                 text: 'Already have an account? ',
//                                 style: TextStyle(
//                                   color: Colors.grey.shade600,
//                                   fontSize: 14,
//                                 ),
//                                 children: [
//                                   TextSpan(
//                                     text: 'Sign In',
//                                     style: TextStyle(
//                                       color: Color(0xFF11998e),
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: TextStyle(
//         fontSize: 18,
//         fontWeight: FontWeight.bold,
//         color: Color(0xFF11998e),
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//       TextEditingController controller,
//       String label,
//       IconData icon, {
//         bool isPassword = false,
//         TextInputType keyboardType = TextInputType.text,
//       }) {
//     return TextField(
//       controller: controller,
//       obscureText: isPassword,
//       keyboardType: keyboardType,
//       style: TextStyle(fontSize: 16),
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon, color: Color(0xFF11998e)),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Color(0xFF11998e), width: 2),
//         ),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//       ),
//     );
//   }
//
//   void _showImagePickerModal(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (BuildContext context) {
//         return Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.only(
//               topLeft: Radius.circular(20),
//               topRight: Radius.circular(20),
//             ),
//           ),
//           padding: EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 5,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade300,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               SizedBox(height: 20),
//               Text(
//                 'Select Profile Photo',
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 20),
//               ListTile(
//                 leading: Container(
//                   padding: EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Color(0xFF11998e).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(Icons.camera_alt, color: Color(0xFF11998e)),
//                 ),
//                 title: Text('Camera'),
//                 subtitle: Text('Take a new photo'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   _pickImage(ImageSource.camera);
//                 },
//               ),
//               ListTile(
//                 leading: Container(
//                   padding: EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Color(0xFF11998e).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(Icons.photo_library, color: Color(0xFF11998e)),
//                 ),
//                 title: Text('Gallery'),
//                 subtitle: Text('Choose from your photos'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   _pickImage(ImageSource.gallery);
//                 },
//               ),
//               SizedBox(height: 10),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   void _send_data() async {
//     String name = nameController.text;
//     String email = emailController.text;
//     String place = placeController.text;
//     String district = districtController.text;
//     String pincode = pincodeController.text;
//     String phone = phoneController.text;
//     String username = usernameController.text;
//     String password = passwordController.text;
//     // String latitude = laticontroller.text;
//     // String longitude = longicontroller.text;
//
//     if (name.isEmpty || email.isEmpty || username.isEmpty || password.isEmpty) {
//       Fluttertoast.showToast(msg: 'Please fill all required fields');
//       return;
//     }
//
//     if (_image == null) {
//       Fluttertoast.showToast(msg: 'Please upload a profile photo');
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//
//     final api = Uri.parse('$url/myapp/user_signup/');
//
//     try {
//       final request = await http.MultipartRequest('POST', api);
//
//       request.fields['name'] = name;
//       request.fields['email'] = email;
//       request.fields['phone'] = phone;
//       request.fields['pincode'] = pincode;
//       request.fields['district'] = district;
//       request.fields['place'] = place;
//       request.fields['username'] = username;
//       request.fields['password'] = password;
//       // request.fields['latitude'] = latitude;
//       // request.fields['longitude'] = longitude;
//
//       request.files.add(await http.MultipartFile.fromPath(
//         'photo',
//         _image!.path,
//       ));
//
//       var response = await request.send();
//
//       setState(() {
//         _isLoading = false;
//       });
//
//       if (response.statusCode == 200) {
//         var responseData = await response.stream.bytesToString();
//         var data = jsonDecode(responseData);
//         if (data['status'] == 'ok') {
//           Fluttertoast.showToast(msg: 'Registration Successful!');
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => MyLoginpage(title: 'Login')),
//           );
//         } if(data['status'] == 'not') {
//           Fluttertoast.showToast(msg: 'Email Already exist try another email ID');
//         }
//       } else {
//         Fluttertoast.showToast(msg: 'Server Error');
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       Fluttertoast.showToast(msg: 'Error: $e');
//     }
//   }
//
//   Future<void> _pickImage(ImageSource source) async {
//     final pickedFile = await _picker.pickImage(source: source);
//
//     if (pickedFile != null) {
//       setState(() {
//         _image = File(pickedFile.path);
//       });
//     }
//   }
// }