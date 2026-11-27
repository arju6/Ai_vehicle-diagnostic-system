import 'dart:async';
import 'package:exhaust_ai/Login.dart';
import 'package:exhaust_ai/Worker/View%20request.dart';
import 'package:exhaust_ai/Worker/changepassword.dart';
import 'package:exhaust_ai/Worker/worker%20View%20Profile.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const HomeNew());
}

class HomeNew extends StatelessWidget {
  const HomeNew({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exhaust AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9800),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const WorkerHome(title: 'Exhaust AI'),
    );
  }
}

class WorkerHome extends StatefulWidget {
  const WorkerHome({super.key, required this.title});

  final String title;

  @override
  State<WorkerHome> createState() => _WorkerHomeState();
}

class _WorkerHomeState extends State<WorkerHome> with SingleTickerProviderStateMixin {
  String uname_ = "";
  String email_ = "";
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;
  Timer? _locationTimer;
  bool _isLocationActive = false;
  String _lastLocationUpdate = "Never";

  @override
  void initState() {
    super.initState();
    fetchUserData();
    _startLocationUpdates();

    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _locationTimer?.cancel();
    super.dispose();
  }

  void _startLocationUpdates() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => _isLocationActive = false);
      return;
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _isLocationActive = false);
      return;
    }

    setState(() => _isLocationActive = true);

    _locationTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateLocation();
    });

    _updateLocation();
  }

  Future<void> _updateLocation() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString("url");
    String? lid = prefs.getString("lid");

    if (url == null || lid == null) return;

    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final response = await http.post(
        Uri.parse(url + "/myapp/fetch_current_location_worker/"),
        body: {
          'lid': lid,
          'latitude': pos.latitude.toString(),
          'longitude': pos.longitude.toString(),
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _lastLocationUpdate = _formatTime(DateTime.now());
        });
      }
    } catch (e) {
      print("Location Update Error: $e");
      setState(() => _isLocationActive = false);
    }
  }

  String _formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  Future<void> fetchUserData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    setState(() {
      uname_ = sh.getString('uname') ?? "Worker";
      email_ = sh.getString('uemail') ?? "worker@example.com";
    });
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.black.withOpacity(0.9),
        title: Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFFF9800)),
            SizedBox(width: 12),
            Text('Logout', style: TextStyle(color: Color(0xFFFFB74D))),
          ],
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Color(0xFFFFCC80)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('Logout', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      _locationTimer?.cancel();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MyLoginpage(title: 'Login')),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/worker_bg.jpg'), // Use the uploaded worker image
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Dark overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.black.withOpacity(0.8),
                  Color(0xFFFF9800).withOpacity(0.3),
                ],
              ),
            ),
          ),
          // Animated particles
          ...List.generate(12, (index) => _buildParticle(index)),
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        SizedBox(height: 20),
                        _buildStatusCard(),
                        SizedBox(height: 30),
                        _buildQuickActions(),
                        SizedBox(height: 30),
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
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.4),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFF9800).withOpacity(0.6),
                        blurRadius: 20,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(Icons.engineering_rounded, color: Colors.white, size: 32),
                ),
              );
            },
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WORKER PORTAL',
                  style: TextStyle(
                    color: Color(0xFFFFCC80).withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  uname_,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Color(0xFFFF9800).withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: Icon(Icons.logout_rounded, color: Color(0xFFFFB74D), size: 20),
            ),
            onPressed: _handleLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color(0xFFFF9800).withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFF9800).withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isLocationActive
                        ? [Color(0xFF4CAF50), Color(0xFF66BB6A)]
                        : [Color(0xFFFF9800), Color(0xFFFFB74D)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (_isLocationActive ? Color(0xFF4CAF50) : Color(0xFFFF9800))
                          .withOpacity(0.5),
                      blurRadius: 15,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  _isLocationActive ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOCATION TRACKING',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFB74D),
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _isLocationActive ? 'Active • $_lastLocationUpdate' : 'Inactive',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFFFCC80).withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _isLocationActive ? Color(0xFF4CAF50) : Color(0xFFFF9800),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (_isLocationActive ? Color(0xFF4CAF50) : Color(0xFFFF9800))
                                .withOpacity(0.8),
                            blurRadius: 12,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Color(0xFFFF9800).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Color(0xFFFF9800).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_rounded, size: 16, color: Color(0xFFFFB74D)),
                SizedBox(width: 8),
                Text(
                  'Updates every 30 seconds',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFFFCC80),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            'QUICK ACCESS',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFB74D),
              letterSpacing: 2,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.15,
          children: [
            _buildActionCard(
              icon: Icons.person_rounded,
              title: 'Profile',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ViewProfilePage()),
              ),
            ),
            _buildActionCard(
              icon: Icons.assignment_rounded,
              title: 'Requests',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ViewRequestPage()),
              ),
            ),
            _buildActionCard(
              icon: Icons.lock_rounded,
              title: 'Password',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyChangePasswordPage(title: "Change password"),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Color(0xFFFF9800).withOpacity(0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFF9800).withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFF9800).withOpacity(0.5),
                      blurRadius: 15,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              SizedBox(height: 14),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFB74D),
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticle(int index) {
    final random = (index * 43) % 100;
    final left = (random * 3.6) % 100;
    final size = 1.5 + (random % 3);

    return Positioned(
      left: left * 4,
      top: (random * 8) % 100 * 8,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Opacity(
            opacity: (_fadeAnimation.value * 0.2),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFF9800),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFFF9800).withOpacity(0.4),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


// import 'dart:async';
// import 'package:exhaust_ai/Login.dart';
// import 'package:exhaust_ai/User/Chatbot.dart';
// import 'package:exhaust_ai/User/View%20Profile.dart';
// import 'package:exhaust_ai/User/send%20complaint.dart';
// // import 'package:exhaust_ai/User/send%20feedback.dart';
// import 'package:exhaust_ai/User/view%20reply.dart';
// import 'package:exhaust_ai/User/view%20worker.dart';
// import 'package:exhaust_ai/Worker/View%20request.dart';
// import 'package:exhaust_ai/Worker/changepassword.dart';
// import 'package:exhaust_ai/Worker/worker%20View%20Profile.dart';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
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
//       home: const WorkerHome(title: 'Exhaust AI'),
//     );
//   }
// }
//
// class WorkerHome extends StatefulWidget {
//   const WorkerHome({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<WorkerHome> createState() => _WorkerHomeState();
// }
//
// class _WorkerHomeState extends State<WorkerHome> with SingleTickerProviderStateMixin {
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
//         Uri.parse(url + "/myapp/fetch_current_location_worker/"),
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
//                   colors: [Color(0xFF125262), Color(0xFF1a6d7f)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ViewProfilePage()),
//                 ),
//               ),
//               _buildFeatureCard(
//                 icon: Icons.people_outline,
//                 title: 'Request',
//                 subtitle: 'Find requests',
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ViewRequestPage()),
//                 ),
//               ),
//
//               _buildFeatureCard(
//                 icon: Icons.mail_outline,
//                 title: 'Password',
//                 subtitle: 'Change password',
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
//                 ),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => MyChangePasswordPage(title: "Change password"),
//                   ),
//                 ),
//               ),
//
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