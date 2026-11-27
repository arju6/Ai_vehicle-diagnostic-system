import 'package:exhaust_ai/Login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF8B4513)),
        useMaterial3: true,
      ),
      home: const Myip(title: 'ExhaustAI'),
    );
  }
}

class Myip extends StatefulWidget {
  const Myip({super.key, required this.title});

  final String title;

  @override
  State<Myip> createState() => _MyipState();
}

class _MyipState extends State<Myip> {
  TextEditingController ipController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF6B3410), // Dark Brown
                Color(0xFF8B4513), // Saddle Brown
                Color(0xFFA0522D), // Sienna
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFFF8DC), // Cornsilk
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF3E2723).withOpacity(0.5),
                              blurRadius: 35,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.cloud_outlined,
                          size: 68,
                          color: Color(0xFF8B4513),
                        ),
                      ),
                      SizedBox(height: 45),

                      Text(
                        'ExhaustAI',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFF8DC),
                          letterSpacing: 2.5,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              offset: Offset(2, 2),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Configure Server Connection',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFFFAEBD7),
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 55),

                      Container(
                        padding: EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF8DC).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Color(0xFFFFF8DC).withOpacity(0.4),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 25,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Server IP Address',
                              style: TextStyle(
                                color: Color(0xFFFFF8DC),
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 18),

                            Container(
                              decoration: BoxDecoration(
                                color: Color(0xFFFFF8DC).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Color(0xFFFFF8DC).withOpacity(0.5),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: ipController,
                                style: TextStyle(
                                  color: Color(0xFFFFF8DC),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: '192.168.1.1',
                                  hintStyle: TextStyle(
                                    color: Color(0xFFFAEBD7).withOpacity(0.4),
                                    letterSpacing: 1.5,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.dns_outlined,
                                    color: Color(0xFFFFF8DC),
                                    size: 26,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 20,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 36),

                            Container(
                              width: double.infinity,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF8B4513),
                                    Color(0xFFA0522D),
                                    Color(0xFFCD853F),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFF8B4513).withOpacity(0.5),
                                    blurRadius: 25,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () async {
                                    String ipv = ipController.text;
                                    final pref = await SharedPreferences.getInstance();
                                    pref.setString("ip", ipv.toString());
                                    pref.setString("url", "http://" + ipv.toString() + ":8000");
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => MyLoginpage(title: 'Login')),
                                    );
                                  },
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Connect',
                                          style: TextStyle(
                                            color: Color(0xFFFFF8DC),
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Color(0xFFFFF8DC),
                                          size: 26,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 45),

                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF8DC).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Color(0xFFFFF8DC).withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Color(0xFFFFF8DC),
                              size: 18,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Port 8000 will be used automatically',
                              style: TextStyle(
                                color: Color(0xFFFFF8DC),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}