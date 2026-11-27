import 'dart:ui';
import 'package:exhaust_ai/Worker/worker%20homepage.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class MyChangePassword extends StatelessWidget {
  const MyChangePassword({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Security Terminal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF125262)),
        useMaterial3: true,
      ),
      home: const MyChangePasswordPage(title: 'Security Settings'),
    );
  }
}

class MyChangePasswordPage extends StatefulWidget {
  const MyChangePasswordPage({super.key, required this.title});
  final String title;

  @override
  State<MyChangePasswordPage> createState() => _MyChangePasswordPageState();
}

class _MyChangePasswordPageState extends State<MyChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController oldpasswordController = TextEditingController();
  final TextEditingController newpasswordController = TextEditingController();
  final TextEditingController confirmpasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? "";
      String lid = sh.getString('lid') ?? "";

      final response = await http.post(
        Uri.parse('$url/mediapp/user_changepassword/'),
        body: {
          'oldpassword': oldpasswordController.text,
          'newpassword': newpasswordController.text,
          'cp': confirmpasswordController.text,
          'lid': lid,
        },
      );

      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'];
        if (status == 'ok') {
          Fluttertoast.showToast(msg: 'Credentials Updated', backgroundColor: Colors.green);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WorkerHome(title: "")));
        } else {
          Fluttertoast.showToast(msg: 'Verification Failed: Old password incorrect', backgroundColor: Colors.red);
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'System Error: $e', backgroundColor: Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover),
          ),
          // Dark Blur Layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.black.withOpacity(0.75)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildNav(context),
                    const SizedBox(height: 40),
                    _buildHeader(),
                    const SizedBox(height: 30),
                    _buildGlassField(oldpasswordController, "Current Access Code", Icons.lock_outline),
                    _buildGlassField(newpasswordController, "New Access Code", Icons.lock_reset_rounded),
                    _buildGlassField(confirmpasswordController, "Confirm Access Code", Icons.verified_user_outlined, isConfirm: true),
                    const SizedBox(height: 40),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNav(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WorkerHome(title: ""))),
      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "SECURITY\nTERMINAL",
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            letterSpacing: 2,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 3,
          width: 60,
          color: Colors.orangeAccent,
        ),
        const SizedBox(height: 10),
        const Text(
          "Update your encrypted access credentials below.",
          style: TextStyle(color: Colors.white54, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildGlassField(TextEditingController controller, String label, IconData icon, {bool isConfirm = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            color: Colors.white.withOpacity(0.05),
            child: TextFormField(
              controller: controller,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Colors.white38),
                prefixIcon: Icon(icon, color: Colors.orangeAccent, size: 20),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required Field';
                if (isConfirm && v != newpasswordController.text) return 'Codes do not match';
                return null;
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _changePassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF125262),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.orangeAccent)
            : const Text(
          "UPDATE CREDENTIALS",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
    );
  }
}


// import 'package:exhaust_ai/Worker/worker%20homepage.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
//
// var _formKey = GlobalKey<FormState>();
// var isLoading = false;
//
// void main() {
//   runApp(const MyChangePassword());
// }
//
// class MyChangePassword extends StatelessWidget {
//   const MyChangePassword({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Change Password',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Color.fromARGB(255, 82, 94, 97)),
//         useMaterial3: true,
//       ),
//       home: const MyChangePasswordPage(title: 'Change Password'),
//     );
//   }
// }
//
// class MyChangePasswordPage extends StatefulWidget {
//   const MyChangePasswordPage({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<MyChangePasswordPage> createState() => _MyChangePasswordPageState();
// }
//
// class _MyChangePasswordPageState extends State<MyChangePasswordPage> {
//
//   TextEditingController oldpasswordController = TextEditingController();
//   TextEditingController newpasswordController = TextEditingController();
//   TextEditingController confirmpasswordController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.push(context, MaterialPageRoute(builder: (context) => WorkerHome(title: "",),));
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Theme.of(context).colorScheme.primary,
//           title: Text(widget.title),
//         ),
//         body: SingleChildScrollView(
//           padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: <Widget>[
//                 Text(
//                   "Change Your Password",
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.teal.shade800,
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextFormField(
//                     controller: oldpasswordController,
//                     obscureText: true,
//                     decoration: InputDecoration(
//                       labelText: "Old Password",
//                       labelStyle: TextStyle(color: Colors.teal.shade700),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8.0),
//                       ),
//                       filled: true,
//                       fillColor: Colors.teal.shade50,
//                     ),
//                     validator: (v) {
//                       if (v!.isEmpty) {
//                         return 'Please enter your old password';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextFormField(
//                     controller: newpasswordController,
//                     obscureText: true,
//                     decoration: InputDecoration(
//                       labelText: "New Password",
//                       labelStyle: TextStyle(color: Colors.teal.shade700),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8.0),
//                       ),
//                       filled: true,
//                       fillColor: Colors.teal.shade50,
//                     ),
//                     validator: (v) {
//                       if (v!.isEmpty) {
//                         return 'Please enter a new password';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextFormField(
//                     controller: confirmpasswordController,
//                     obscureText: true,
//                     decoration: InputDecoration(
//                       labelText: "Confirm Password",
//                       labelStyle: TextStyle(color: Colors.teal.shade700),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8.0),
//                       ),
//                       filled: true,
//                       fillColor: Colors.teal.shade50,
//                     ),
//                     validator: (value) {
//                       if (value!.isEmpty) {
//                         return 'Please confirm your password';
//                       } else if (value != newpasswordController.text) {
//                         return 'Passwords do not match';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Center(
//                   child: ElevatedButton(
//                     onPressed: () async {
//                       if (_formKey.currentState!.validate()) {
//                         String oldp = oldpasswordController.text;
//                         String newp = newpasswordController.text;
//                         String cp = confirmpasswordController.text;
//
//                         SharedPreferences sh = await SharedPreferences.getInstance();
//                         String url = sh.getString('url').toString();
//                         String lid = sh.getString('lid').toString();
//
//                         final urls = Uri.parse('$url/mediapp/user_changepassword/');
//                         try {
//                           final response = await http.post(urls, body: {
//                             'oldpassword': oldp,
//                             'newpassword': newp,
//                             'cp': cp,
//                             'lid': lid,
//                           });
//                           if (response.statusCode == 200) {
//                             String status = jsonDecode(response.body)['status'];
//                             if (status == 'ok') {
//                               Fluttertoast.showToast(
//                                 msg: 'Password Changed Successfully',
//                                 backgroundColor: Colors.green,
//                                 textColor: Colors.white,
//                               );
//                               // Navigator.push(
//                               //   context,
//                               //   MaterialPageRoute(builder: (context) => MyLogin()),
//                               // );
//                             } else {
//                               Fluttertoast.showToast(
//                                 msg: 'Incorrect Old Password',
//                                 backgroundColor: Colors.red,
//                                 textColor: Colors.white,
//                               );
//                             }
//                           } else {
//                             Fluttertoast.showToast(
//                               msg: 'Network Error',
//                               backgroundColor: Colors.red,
//                               textColor: Colors.white,
//                             );
//                           }
//                         } catch (e) {
//                           Fluttertoast.showToast(
//                             msg: e.toString(),
//                             backgroundColor: Colors.red,
//                             textColor: Colors.white,
//                           );
//                         }
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.teal,
//                       padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8.0),
//                       ),
//                     ),
//                     child: Text(
//                       "Change Password",
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
