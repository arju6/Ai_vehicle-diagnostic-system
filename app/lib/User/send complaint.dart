import 'dart:convert';
import 'dart:ui';
import 'package:exhaust_ai/User/view%20reply.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MySendComplaint extends StatelessWidget {
  const MySendComplaint({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Incident Reporting',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF125262)),
        useMaterial3: true,
      ),
      home: const MySendComplaintPage(title: 'INCIDENT REPORT'),
    );
  }
}

class MySendComplaintPage extends StatefulWidget {
  const MySendComplaintPage({super.key, required this.title});
  final String title;

  @override
  State<MySendComplaintPage> createState() => _MySendComplaintPageState();
}

class _MySendComplaintPageState extends State<MySendComplaintPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _complaintController = TextEditingController();
  bool _isLoading = false;
  String _selectedCategory = 'Service Issue';

  final List<String> _complaintCategories = [
    'Service Issue',
    'Quality Problem',
    'Billing Issue',
    'Technical Problem',
    'Staff Behavior',
    'Other',
  ];

  Future<void> _submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? "";
      String lid = sh.getString('lid') ?? "";

      final response = await http.post(
        Uri.parse('$url/myapp/user_sendcomplaint/'),
        body: {
          'lid': lid,
          'complaint': _complaintController.text,
          'category': _selectedCategory,
        },
      );

      if (response.statusCode == 200 && jsonDecode(response.body)['status'] == 'ok') {
        _showSuccessTerminal();
      } else {
        _showToast('Submission Failed', Colors.red);
      }
    } catch (e) {
      _showToast('Network Error', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessTerminal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.8),
          // Fix: Use BorderSide inside the shape property
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.greenAccent, width: 1),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user, color: Colors.greenAccent, size: 60),
              const SizedBox(height: 20),
              const Text(
                  'REPORT LOGGED',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900, // Using w900 for 'black' weight
                      letterSpacing: 2
                  )
              ),
              const SizedBox(height: 10),
              const Text(
                  'Your incident report has been encrypted and sent to HQ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 12)
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => ViewReplyPage(title: 'Replies'))
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF125262)),
                  child: const Text('VIEW LOGS', style: TextStyle(color: Colors.orangeAccent)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showToast(String msg, Color bg) {
    Fluttertoast.showToast(msg: msg, backgroundColor: bg, textColor: Colors.white);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover)),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.black.withOpacity(0.8)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildCustomAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 30),
                          _buildSectionHeader("REPORT CATEGORY"),
                          _buildGlassDropdown(),
                          const SizedBox(height: 25),
                          _buildSectionHeader("INCIDENT DESCRIPTION"),
                          _buildGlassInput(),
                          const SizedBox(height: 40),
                          _buildSubmitButton(),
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

  Widget _buildCustomAppBar() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2)),
          IconButton(
            icon: const Icon(Icons.manage_search, color: Colors.orangeAccent),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ViewReplyPage(title: 'Replies'))),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(title, style: const TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
    );
  }

  Widget _buildGlassDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          dropdownColor: Colors.grey[900],
          style: const TextStyle(color: Colors.white),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.orangeAccent),
          items: _complaintCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _selectedCategory = v!),
        ),
      ),
    );
  }

  Widget _buildGlassInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: TextFormField(
        controller: _complaintController,
        maxLines: 6,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Detail system faults or service errors here...",
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        validator: (v) => (v == null || v.length < 10) ? "Details too short" : null,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitComplaint,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF125262),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.orangeAccent)
            : const Text("SUBMIT TO HQ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }
}




// import 'dart:convert';
// import 'package:exhaust_ai/User/homepage.dart';
// import 'package:exhaust_ai/User/view%20reply.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const MySendComplaint());
// }
//
// class MySendComplaint extends StatelessWidget {
//   const MySendComplaint({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Send Complaint',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: Color(0xFF125262),
//           brightness: Brightness.light,
//         ),
//         useMaterial3: true,
//       ),
//       home: const MySendComplaintPage(title: 'Send Complaint'),
//     );
//   }
// }
//
// class MySendComplaintPage extends StatefulWidget {
//   const MySendComplaintPage({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<MySendComplaintPage> createState() => _MySendComplaintPageState();
// }
//
// class _MySendComplaintPageState extends State<MySendComplaintPage>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _complaintController = TextEditingController();
//   bool _isLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//
//   final List<String> _complaintCategories = [
//     'Service Issue',
//     'Quality Problem',
//     'Billing Issue',
//     'Technical Problem',
//     'Staff Behavior',
//     'Other',
//   ];
//
//   String _selectedCategory = 'Service Issue';
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//     _fadeAnimation = CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     );
//     _animationController.forward();
//   }
//
//   @override
//   void dispose() {
//     _complaintController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _submitComplaint() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isLoading = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url').toString();
//       String lid = sh.getString('lid').toString();
//
//       final response = await http.post(
//         Uri.parse('$url/myapp/user_sendcomplaint/'),
//         body: {
//           'lid': lid,
//           'complaint': _complaintController.text,
//           'category': _selectedCategory,
//         },
//       );
//
//       if (response.statusCode == 200) {
//         String status = jsonDecode(response.body)['status'];
//         if (status == 'ok') {
//           _showSuccessDialog();
//         } else {
//           _showErrorToast('Failed to send complaint');
//         }
//       } else {
//         _showErrorToast('Network Error');
//       }
//     } catch (e) {
//       _showErrorToast('Error: ${e.toString()}');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   void _showSuccessDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.green.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.check_circle,
//                 color: Colors.green,
//                 size: 60,
//               ),
//             ),
//             SizedBox(height: 20),
//             Text(
//               'Success!',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF125262),
//               ),
//             ),
//             SizedBox(height: 12),
//             Text(
//               'Your complaint has been submitted successfully. We will review it and get back to you soon.',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[600],
//               ),
//             ),
//             SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context); // Close dialog
//                   Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ViewReplyPage(title: 'Replies'),
//                     ),
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Color(0xFF125262),
//                   foregroundColor: Colors.white,
//                   padding: EdgeInsets.symmetric(vertical: 14),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: Text('View Replies'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showErrorToast(String message) {
//     Fluttertoast.showToast(
//       msg: message,
//       backgroundColor: Colors.red,
//       textColor: Colors.white,
//       toastLength: Toast.LENGTH_LONG,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pop(context);
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[50],
//         appBar: AppBar(
//           elevation: 0,
//           backgroundColor: Color(0xFF125262),
//           foregroundColor: Colors.white,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back),
//             onPressed: () => Navigator.pop(context),
//           ),
//           title: Text(
//             widget.title,
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 20,
//             ),
//           ),
//           actions: [
//             IconButton(
//               icon: Icon(Icons.history),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ViewReplyPage(title: 'Replies'),
//                   ),
//                 );
//               },
//               tooltip: 'View Replies',
//             ),
//           ],
//         ),
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: SingleChildScrollView(
//             physics: BouncingScrollPhysics(),
//             child: Column(
//               children: [
//                 _buildHeader(),
//                 SizedBox(height: 20),
//                 _buildComplaintForm(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Color(0xFF125262),
//             Color(0xFF1a6d7f),
//           ],
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               Icons.report_problem_outlined,
//               color: Colors.white,
//               size: 32,
//             ),
//           ),
//           SizedBox(height: 16),
//           Text(
//             'Report an Issue',
//             style: TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Help us improve by sharing your concerns. We take every complaint seriously.',
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.white.withOpacity(0.9),
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildComplaintForm() {
//     return Container(
//       margin: EdgeInsets.all(16),
//       padding: EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Complaint Category',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF125262),
//               ),
//             ),
//             SizedBox(height: 12),
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.grey[100],
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.grey[300]!),
//               ),
//               child: DropdownButtonFormField<String>(
//                 value: _selectedCategory,
//                 decoration: InputDecoration(
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                   prefixIcon: Icon(Icons.category_outlined, color: Color(0xFF125262)),
//                 ),
//                 items: _complaintCategories.map((category) {
//                   return DropdownMenuItem(
//                     value: category,
//                     child: Text(category),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() => _selectedCategory = value!);
//                 },
//               ),
//             ),
//             SizedBox(height: 24),
//             Text(
//               'Describe Your Complaint',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF125262),
//               ),
//             ),
//             SizedBox(height: 12),
//             TextFormField(
//               controller: _complaintController,
//               maxLines: 8,
//               maxLength: 500,
//               decoration: InputDecoration(
//                 hintText: 'Please provide detailed information about your complaint...',
//                 hintStyle: TextStyle(color: Colors.grey[400]),
//                 filled: true,
//                 fillColor: Colors.grey[100],
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide(color: Colors.grey[300]!),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide(color: Color(0xFF125262), width: 2),
//                 ),
//                 counterStyle: TextStyle(color: Colors.grey[600]),
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return 'Please enter your complaint';
//                 }
//                 if (value.trim().length < 10) {
//                   return 'Complaint must be at least 10 characters long';
//                 }
//                 return null;
//               },
//             ),
//             SizedBox(height: 24),
//             Container(
//               padding: EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.blue.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.blue.withOpacity(0.3)),
//               ),
//               child: Row(
//                 children: [
//                   Icon(Icons.info_outline, color: Colors.blue, size: 20),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       'You can track the status of your complaint in the Replies section',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.blue[900],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 28),
//             SizedBox(
//               width: double.infinity,
//               height: 54,
//               child: ElevatedButton(
//                 onPressed: _isLoading ? null : _submitComplaint,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Color(0xFF125262),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 2,
//                 ),
//                 child: _isLoading
//                     ? SizedBox(
//                   height: 24,
//                   width: 24,
//                   child: CircularProgressIndicator(
//                     color: Colors.white,
//                     strokeWidth: 2.5,
//                   ),
//                 )
//                     : Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.send, size: 20),
//                     SizedBox(width: 8),
//                     Text(
//                       'Submit Complaint',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(height: 16),
//             Center(
//               child: TextButton(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ViewReplyPage(title: 'Replies'),
//                     ),
//                   );
//                 },
//                 style: TextButton.styleFrom(
//                   foregroundColor: Color(0xFF125262),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.history, size: 18),
//                     SizedBox(width: 8),
//                     Text('View Previous Complaints'),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }