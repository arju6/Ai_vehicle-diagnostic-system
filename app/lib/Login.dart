import 'dart:convert';
import 'package:exhaust_ai/User/homepage.dart';
import 'package:exhaust_ai/Worker/worker homepage.dart';
import 'package:exhaust_ai/forgot_password.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exhaust_ai/Worker/Worker signup.dart';
import 'package:exhaust_ai/User/user signup.dart';

class MyLoginpage extends StatefulWidget {
  const MyLoginpage({super.key, required this.title});
  final String title;

  @override
  State<MyLoginpage> createState() => _MyLoginpageState();
}

class _MyLoginpageState extends State<MyLoginpage> {
  TextEditingController unamecontroller = TextEditingController();
  TextEditingController passcontroller = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  // Signature Exhaust AI Orange
  static const Color accentOrange = Color(0xFFD2691E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Core Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/exhaust_ai_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 2. Heavy Industrial Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.9),
                ],
              ),
            ),
          ),
          // 3. Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    // System Header
                    // const Text(
                    //   "EXHAUST AI",
                    //   style: TextStyle(
                    //     color: Colors.white,
                    //     fontSize: 32,
                    //     fontWeight: FontWeight.w900,
                    //     letterSpacing: 4,
                    //   ),
                    // ),
                    // const Text(
                    //   "PROJECT INTERFACE v2.0",
                    //   style: TextStyle(
                    //     color: accentOrange,
                    //     fontSize: 10,
                    //     letterSpacing: 2,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    const SizedBox(height: 60),

                    // Login Terminal Panel
                    _buildTerminalPanel(),

                    const SizedBox(height: 40),

                    // Footer Registration Actions
                    _buildRegistrationFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalPanel() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05), // Glass effect
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("SYSTEM ACCESS REQUIRED",
              style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),

          // Username Input
          _buildTerminalField(
            controller: unamecontroller,
            label: "IDENTIFIER",
            icon: Icons.account_circle_outlined,
          ),
          const SizedBox(height: 20),

          // Password Input
          _buildTerminalField(
            controller: passcontroller,
            label: "AUTH KEY",
            icon: Icons.vpn_key_outlined,
            isPassword: _obscurePassword,
            suffix: IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white24, size: 18),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => forgotpage())),
              child: const Text("Recovery Key?", style: TextStyle(color: accentOrange, fontSize: 12)),
            ),
          ),

          const SizedBox(height: 10),

          // Action Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _send_data,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("INITIALIZE CONNECTION", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: accentOrange, fontSize: 9, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.white38, size: 20),
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
            focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: accentOrange)),
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationFooter() {
    return Column(
      children: [
        const Text("NEW PERSONNEL REGISTRATION",
            style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1.5)),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _buildOutlineButton("WORKER", () => Navigator.push(context, MaterialPageRoute(builder: (c) => workersignup(title: ''))))),
            const SizedBox(width: 15),
            Expanded(child: _buildOutlineButton("USER", () => Navigator.push(context, MaterialPageRoute(builder: (c) => usersignup(title: ''))))),
          ],
        ),
      ],
    );
  }

  Widget _buildOutlineButton(String label, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.white24),
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  // --- Login Logic from your original code ---
  void _send_data() async {
    String uname = unamecontroller.text;
    String password = passcontroller.text;
    if (uname.isEmpty || password.isEmpty) {
      Fluttertoast.showToast(msg: 'Please fill all fields');
      return;
    }

    setState(() => _isLoading = true);
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();

    try {
      final response = await http.post(Uri.parse('$url/myapp/and_login/'), body: {
        'username': uname,
        'password': password,
      });

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          sh.setString("lid", data['lid'].toString());
          sh.setString('name', data['name'].toString());
          sh.setString('email', data['email'].toString());
          sh.setString('photo', url + data['photo'].toString());

          if (data['type'] == "User") {
            Navigator.push(context, MaterialPageRoute(builder: (c) => const UserHome(title: '')));
          } else if (data['type'] == "Worker") {
            Navigator.push(context, MaterialPageRoute(builder: (c) => const WorkerHome(title: '')));
          }
        } else {
          Fluttertoast.showToast(msg: 'Invalid credentials');
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: "Connection Error");
    }
  }
}