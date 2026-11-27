import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'login.dart';

void main() {
  runApp(forgot());
}

class forgot extends StatelessWidget {
  const forgot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: forgotpage(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepOrangeAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
          ),
        ),
      ),
    );
  }
}

class forgotpage extends StatefulWidget {
  const forgotpage({super.key});

  @override
  State<forgotpage> createState() => _forgotpageState();
}

class _forgotpageState extends State<forgotpage> {
  TextEditingController emailcontroller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password?'),
        backgroundColor: Colors.deepOrangeAccent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Icon(Icons.lock_reset, size: 80, color: Colors.deepOrangeAccent),
              const SizedBox(height: 20),
              TextFormField(
                controller: emailcontroller,
                decoration: const InputDecoration(
                  labelText: 'Enter Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  String email = emailcontroller.text.trim();
                  SharedPreferences sh = await SharedPreferences.getInstance();

                  String? url = sh.getString('url');
                  if (url == null) {
                    Fluttertoast.showToast(msg: 'Base URL not set');
                    return;
                  }

                  final urls = Uri.parse(url+"/myapp/forgotpasswordflutter/");

                  try {
                    final response = await http.post(urls, body: {'email': email});
                    if (response.statusCode == 200) {
                      var data = jsonDecode(response.body);
                      if (data['status'] == 'ok') {
                        Fluttertoast.showToast(msg: 'OTP sent to your email');
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => OtpPage(email: email)),
                        );
                      } else {
                        Fluttertoast.showToast(msg: data['message']);
                      }
                    } else {
                      Fluttertoast.showToast(msg: 'Network error');
                    }
                  } catch (e) {
                    Fluttertoast.showToast(msg: e.toString());
                  }
                },
                icon: const Icon(Icons.verified_user),
                label: const Text('Verify Email'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class OtpPage extends StatefulWidget {
  final String email;
  const OtpPage({super.key, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  TextEditingController otpController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter OTP'), backgroundColor: Colors.deepOrangeAccent),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.sms, size: 80, color: Colors.deepOrangeAccent),
              const SizedBox(height: 20),
              TextFormField(
                controller: otpController,
                decoration: const InputDecoration(
                  labelText: "Enter OTP",
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  SharedPreferences sh = await SharedPreferences.getInstance();
                  String? url = sh.getString('url');
                  if (url == null) return;

                  final urls = Uri.parse(url+'/myapp/verifyOtpflutterPost/');
                  final response = await http.post(urls, body: {
                    'entered_otp': otpController.text.trim(),
                    'email': widget.email,
                  });

                  if (response.statusCode == 200) {
                    var data = jsonDecode(response.body);
                    if (data['status'] == 'ok') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => NewPasswordPage(email: widget.email)),
                      );
                    } else {
                      Fluttertoast.showToast(msg: 'Invalid OTP');
                    }
                  } else {
                    Fluttertoast.showToast(msg: 'Network Error');
                  }
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text("Verify OTP"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class NewPasswordPage extends StatefulWidget {
  final String email;
  const NewPasswordPage({super.key, required this.email});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  TextEditingController passController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password'), backgroundColor: Colors.deepOrangeAccent),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.deepOrangeAccent),
              const SizedBox(height: 20),
              TextFormField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "New Password",
                  prefixIcon: Icon(Icons.password),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Confirm Password",
                  prefixIcon: Icon(Icons.password_outlined),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  SharedPreferences sh = await SharedPreferences.getInstance();
                  String? url = sh.getString('url');
                  if (url == null) return;

                  final urls = Uri.parse(url+'/myapp/changePasswordflutter/');
                  final response = await http.post(urls, body: {
                    'newPassword': passController.text.trim(),
                    'confirmPassword': confirmController.text.trim(),
                    'email': widget.email,
                  });

                  if (response.statusCode == 200) {
                    var data = jsonDecode(response.body);
                    if (data['status'] == 'ok') {
                      Fluttertoast.showToast(msg: 'Password changed successfully');
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => MyLoginpage(title: '',)),
                      );
                    } else {
                      Fluttertoast.showToast(msg: data['message']);
                    }
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text("Change Password"),
              )
            ],
          ),
        ),
      ),
    );
  }
}