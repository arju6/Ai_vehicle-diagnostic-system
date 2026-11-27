import 'dart:async';
import 'package:exhaust_ai/Login.dart';
import 'package:exhaust_ai/User/Chatbot.dart';
import 'package:exhaust_ai/User/View%20Profile.dart';
import 'package:exhaust_ai/User/send%20complaint.dart';
import 'package:exhaust_ai/User/view%20reply.dart';
import 'package:exhaust_ai/User/view%20worker.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:exhaust_ai/User/send feedback.dart';
import 'package:exhaust_ai/User/prediction.dart';

class HomeNew extends StatelessWidget {
  const HomeNew({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exhaust AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const UserHome(title: 'Exhaust AI'),
    );
  }
}

class UserHome extends StatefulWidget {
  const UserHome({super.key, required this.title});
  final String title;

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> with SingleTickerProviderStateMixin {
  String uname_ = "";
  String email_ = "";
  Timer? _locationTimer;
  bool _isLocationActive = false;
  String _lastLocationUpdate = "Never";

  static const Color accentOrange = Color(0xFFD2691E);

  @override
  void initState() {
    super.initState();
    fetchUserData();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  // --- Core Logic ---

  void _startLocationUpdates() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      setState(() => _isLocationActive = false);
      return;
    }
    setState(() => _isLocationActive = true);
    _locationTimer = Timer.periodic(const Duration(seconds: 30), (timer) => _updateLocation());
    _updateLocation();
  }

  Future<void> _updateLocation() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString("url");
    String? lid = prefs.getString("lid");
    if (url == null || lid == null) return;

    try {
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      await http.post(Uri.parse("$url/myapp/fetch_current_location/"), body: {
        'lid': lid,
        'latitude': pos.latitude.toString(),
        'longitude': pos.longitude.toString(),
      });
      setState(() => _lastLocationUpdate = "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}");
    } catch (e) {
      setState(() => _isLocationActive = false);
    }
  }

  Future<void> fetchUserData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    setState(() {
      uname_ = sh.getString('uname') ?? "Operator";
      email_ = sh.getString('uemail') ?? "";
    });
  }

  Future<void> _handleLogout() async {
    _locationTimer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => MyLoginpage(title: 'Login')), (route) => false);
  }

  // --- UI Components ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Full-screen Industrial Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/worker_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 2. Translucent Cinematic Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.9)],
              ),
            ),
          ),
          // 3. Main Dashboard UI
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMonitorPanel(),
                        const SizedBox(height: 30),
                        const Text("SYSTEM MODULES",
                            style: TextStyle(color: Colors.white38, letterSpacing: 2, fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 15),
                        _buildFeatureGrid(),
                        const SizedBox(height: 30),
                      ],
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: accentOrange,
            child: Icon(Icons.engineering, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("STATION STATUS: ONLINE", style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                Text(uname_, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.power_settings_new, color: Colors.redAccent),
          )
        ],
      ),
    );
  }

  Widget _buildMonitorPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.radar, color: _isLocationActive ? Colors.greenAccent : Colors.white24, size: 30),
              if (_isLocationActive)
                const SizedBox(width: 45, height: 45, child: CircularProgressIndicator(strokeWidth: 1, color: Colors.greenAccent)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("GPS TELEMETRY", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
                Text(_isLocationActive ? "Last Update: $_lastLocationUpdate" : "OFFLINE",
                    style: const TextStyle(color: Colors.white30, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.1,
      children: [
        _buildModuleCard("PROFILE", Icons.account_circle, () => Navigator.push(context, MaterialPageRoute(builder: (context) => user_viewprofile()))),
        _buildModuleCard("WORKERS", Icons.groups_3, () => Navigator.push(context, MaterialPageRoute(builder: (context) => ViewWorker(title: '')))),
        _buildModuleCard("REPORT", Icons.report_gmailerrorred, () => Navigator.push(context, MaterialPageRoute(builder: (context) => MySendComplaintPage(title: "")))),
        // _buildModuleCard("LOGS", Icons.forum, () => Navigator.push(context, MaterialPageRoute(builder: (context) => ViewReplyPage(title: "")))),
        _buildModuleCard("AI CORE", Icons.smart_toy, () => Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen()))),
        _buildModuleCard("FEEDBACK", Icons.rate_review, () => Navigator.push(context, MaterialPageRoute(builder: (context) => UserSendFeedbackPage()))),
        _buildModuleCard("PREDICTOR", Icons.analytics, () => Navigator.push(context, MaterialPageRoute(builder: (context) => AudioPredictionPage()))),
      ],
    );
  }

  Widget _buildModuleCard(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: accentOrange, size: 32),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}
// import 'dart:async';
// import 'package:exhaust_ai/Login.dart';
// import 'package:exhaust_ai/User/Chatbot.dart';
// import 'package:exhaust_ai/User/View%20Profile.dart';
// import 'package:exhaust_ai/User/send%20complaint.dart';
// import 'package:exhaust_ai/User/view%20reply.dart';
// import 'package:exhaust_ai/User/view%20worker.dart';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:exhaust_ai/User/send feedback.dart';
// import 'package:exhaust_ai/User/prediction.dart';
//
// void main() {
//   runApp(const HomeNew());
// }
//
// class HomeNew extends StatelessWidget {
//   const HomeNew({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Exhaust AI',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: const Color(0xFF125262),
//           brightness: Brightness.light,
//         ),
//         useMaterial3: true,
//         fontFamily: 'Roboto',
//       ),
//       home: const UserHome(title: 'Exhaust AI'),
//     );
//   }
// }
//
// class UserHome extends StatefulWidget {
//   const UserHome({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<UserHome> createState() => _UserHomeState();
// }
//
// class _UserHomeState extends State<UserHome> with SingleTickerProviderStateMixin {
//   String uname_ = "";
//   String email_ = "";
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   Timer? _locationTimer;
//   bool _isLocationActive = false;
//   String _lastLocationUpdate = "Never";
//
//   @override
//   void initState() {
//     super.initState();
//     fetchUserData();
//     _startLocationUpdates();
//
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//
//     _fadeAnimation = CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     );
//
//     _animationController.forward();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _locationTimer?.cancel();
//     super.dispose();
//   }
//
//   void _startLocationUpdates() async {
//     LocationPermission permission = await Geolocator.requestPermission();
//     if (permission == LocationPermission.denied ||
//         permission == LocationPermission.deniedForever) {
//       setState(() => _isLocationActive = false);
//       return;
//     }
//
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       setState(() => _isLocationActive = false);
//       return;
//     }
//
//     setState(() => _isLocationActive = true);
//
//     _locationTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
//       _updateLocation();
//     });
//
//     // Initial update
//     _updateLocation();
//   }
//
//   Future<void> _updateLocation() async {
//     final prefs = await SharedPreferences.getInstance();
//     String? url = prefs.getString("url");
//     String? lid = prefs.getString("lid");
//
//     if (url == null || lid == null) return;
//
//     try {
//       Position pos = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );
//
//       final response = await http.post(
//         Uri.parse(url + "/myapp/fetch_current_location/"),
//         body: {
//           'lid': lid,
//           'latitude': pos.latitude.toString(),
//           'longitude': pos.longitude.toString(),
//         },
//       );
//
//       if (response.statusCode == 200) {
//         setState(() {
//           _lastLocationUpdate = _formatTime(DateTime.now());
//         });
//       }
//     } catch (e) {
//       print("Location Update Error: $e");
//       setState(() => _isLocationActive = false);
//     }
//   }
//
//   String _formatTime(DateTime time) {
//     return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
//   }
//
//   Future<void> fetchUserData() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     setState(() {
//       uname_ = sh.getString('uname') ?? "User";
//       email_ = sh.getString('uemail') ?? "user@example.com";
//     });
//   }
//
//   Future<void> _handleLogout() async {
//     final shouldLogout = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Row(
//           children: [
//             Icon(Icons.logout, color: Color(0xE8621212)),
//             SizedBox(width: 12),
//             Text('Logout'),
//           ],
//         ),
//         content: Text('Are you sure you want to logout?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Color(0xE8621212),
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: Text('Logout'),
//           ),
//         ],
//       ),
//     );
//
//     if (shouldLogout == true) {
//       _locationTimer?.cancel();
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.clear();
//
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (context) => MyLoginpage(title: 'Login')),
//             (route) => false,
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       body: FadeTransition(
//         opacity: _fadeAnimation,
//         child: CustomScrollView(
//           physics: const BouncingScrollPhysics(),
//           slivers: [
//             _buildModernAppBar(),
//             SliverToBoxAdapter(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildStatusCard(),
//                   const SizedBox(height: 20),
//                   _buildMainFeatures(),
//                   const SizedBox(height: 100),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildModernAppBar() {
//     return SliverAppBar(
//       expandedHeight: 180,
//       floating: false,
//       pinned: true,
//       backgroundColor: const Color(0xE8621212),
//       elevation: 0,
//       flexibleSpace: FlexibleSpaceBar(
//         background: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [
//                 const Color(0xE8621212),
//                 const Color(0xe8621212),
//               ],
//             ),
//           ),
//           child: SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                         child: Icon(Icons.person, color: Colors.white, size: 28),
//                       ),
//                       SizedBox(width: 16),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Welcome back,',
//                               style: TextStyle(
//                                 color: Colors.white.withOpacity(0.8),
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w400,
//                               ),
//                             ),
//                             SizedBox(height: 4),
//                             Text(
//                               uname_,
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       IconButton(
//                         icon: Container(
//                           padding: EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Icon(Icons.logout, color: Colors.white, size: 20),
//                         ),
//                         onPressed: _handleLogout,
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusCard() {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.white,
//             Colors.grey[50]!,
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: _isLocationActive
//                       ? Colors.green.withOpacity(0.1)
//                       : Colors.orange.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   _isLocationActive ? Icons.gps_fixed : Icons.gps_off,
//                   color: _isLocationActive ? Colors.green : Colors.orange,
//                   size: 24,
//                 ),
//               ),
//               SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Location Tracking',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey[800],
//                       ),
//                     ),
//                     SizedBox(height: 4),
//                     Text(
//                       _isLocationActive
//                           ? 'Active • Last update: $_lastLocationUpdate'
//                           : 'Inactive',
//                       style: TextStyle(
//                         fontSize: 13,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Container(
//                 width: 12,
//                 height: 12,
//                 decoration: BoxDecoration(
//                   color: _isLocationActive ? Colors.green : Colors.orange,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: (_isLocationActive ? Colors.green : Colors.orange)
//                           .withOpacity(0.5),
//                       blurRadius: 8,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 16),
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: BoxDecoration(
//               color: Color(0xFF125262).withOpacity(0.05),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.info_outline, size: 16, color: Color(0xFF125262)),
//                 SizedBox(width: 8),
//                 Text(
//                   'Your location is updated every 30 seconds',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Color(0xFF125262),
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMainFeatures() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(left: 4, bottom: 16),
//             child: Text(
//               'Quick Actions',
//               style: TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF125262),
//               ),
//             ),
//           ),
//           GridView.count(
//             crossAxisCount: 2,
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             crossAxisSpacing: 14,
//             mainAxisSpacing: 14,
//             childAspectRatio: 1.0,
//             children: [
//               _buildFeatureCard(
//                 icon: Icons.person_outline,
//                 title: 'My Profile',
//                 subtitle: 'View & edit',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => user_viewprofile()),
//                 ),
//               ),
//               _buildFeatureCard(
//                 icon: Icons.people_outline,
//                 title: 'Workers',
//                 subtitle: 'Find workers',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ViewWorker(title: '')),
//                 ),
//               ),
//               _buildFeatureCard(
//                 icon: Icons.report_problem_outlined,
//                 title: 'Complaint',
//                 subtitle: 'Report issue',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => MySendComplaintPage(title: "Complaint"),
//                   ),
//                 ),
//               ),
//               _buildFeatureCard(
//                 icon: Icons.mail_outline,
//                 title: 'Replies',
//                 subtitle: 'View responses',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ViewReplyPage(title: "reply"),
//                   ),
//                 ),
//               ),
//               _buildFeatureCard(
//                 icon: Icons.smart_toy_outlined,
//                 title: 'AI Assistant',
//                 subtitle: 'Chat with bot',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ChatScreen()),
//                 ),
//               ),_buildFeatureCard(
//                 icon: Icons.feedback,
//                 title: 'Feedback',
//                 subtitle: 'Feedback of App',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => UserSendFeedbackPage()),
//                 ),
//               ),
// _buildFeatureCard(
//                 icon: Icons.batch_prediction,
//                 title: 'Predictor',
//                 subtitle: 'prediction',
//                 gradient: LinearGradient(
//                   colors: [Color(0xE8621212), Color(0xFF3949AB)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) =>AudioPredictionPage()),
//                 ),
//               ),
//
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFeatureCard({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Gradient gradient,
//     required VoidCallback onTap,
//   }) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: gradient,
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.15),
//                 blurRadius: 15,
//                 offset: const Offset(0, 5),
//               ),
//             ],
//           ),
//           child: Stack(
//             children: [
//               // Decorative circle
//               Positioned(
//                 right: -20,
//                 top: -20,
//                 child: Container(
//                   width: 100,
//                   height: 100,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: Colors.white.withOpacity(0.1),
//                   ),
//                 ),
//               ),
//               // Content
//               Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(icon, color: Colors.white, size: 28),
//                     ),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           title,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           subtitle,
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.white.withOpacity(0.8),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }