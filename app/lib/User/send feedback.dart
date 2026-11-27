import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserSendFeedbackPage extends StatefulWidget {
  const UserSendFeedbackPage({super.key});

  @override
  State<UserSendFeedbackPage> createState() => _UserSendFeedbackPageState();
}

class _UserSendFeedbackPageState extends State<UserSendFeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController feedbackController = TextEditingController();
  bool isLoading = false;

  // Industrial Palette: Deep Blacks, Earthy Browns, and Caution Amber
  static const Color deepBrown = Color(0xFF4E342E);
  static const Color darkRust = Color(0xFF3E2723);
  static const Color cautionAmber = Color(0xFFFFB300);
  static const Color carbonBlack = Color(0xFF0A0A0A);

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_send_app_feedback/'),
        body: {
          'lid': lid,
          'complaint': feedbackController.text,
        },
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (res['status'] == 'ok') {
          _showSuccessTerminal();
        } else {
          _showToast(res['message'] ?? 'TRANSMISSION FAILED', Colors.red);
        }
      }
    } catch (e) {
      _showToast('COMMUNICATION ERROR', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSuccessTerminal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AlertDialog(
          backgroundColor: carbonBlack.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: cautionAmber, width: 1.5),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_box_outlined, color: cautionAmber, size: 50),
              const SizedBox(height: 20),
              const Text('ENTRY REGISTERED',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const SizedBox(height: 10),
              const Text('System feedback has been appended to the secure logs.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: deepBrown),
                  child: const Text('DISCONNECT', style: TextStyle(color: Colors.white)),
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
      backgroundColor: carbonBlack,
      body: Stack(
        children: [
          // Background Worker Image (Updated path)
          Positioned.fill(
            child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover),
          ),
          // Dark Gradient and Blur overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    darkRust.withOpacity(0.8),
                    carbonBlack.withOpacity(0.95),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderTile(),
                          const SizedBox(height: 30),
                          _buildInputLabel("LOG ENTRY DESCRIPTION"),
                          _buildGlassInput(),
                          const SizedBox(height: 20),
                          _buildSafetyFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildSubmitAction(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_left, color: cautionAmber, size: 30),
            onPressed: () => Navigator.pop(context),
          ),
          const Text("USER TERMINAL",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
        ],
      ),
    );
  }

  Widget _buildHeaderTile() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        border: Border(left: BorderSide(color: cautionAmber, width: 4)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("SYSTEM FEEDBACK PROTOCOL",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 5),
          Text("Submit interface analytics and user-experience bugs.",
              style: TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(label,
        style: const TextStyle(color: cautionAmber, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5));
  }

  Widget _buildGlassInput() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: darkRust),
      ),
      child: TextFormField(
        controller: feedbackController,
        maxLines: 8,
        style: const TextStyle(color: Colors.white),
        cursorColor: cautionAmber,
        decoration: const InputDecoration(
          hintText: "Waiting for manual input...",
          hintStyle: TextStyle(color: Colors.white12),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(20),
        ),
        validator: (v) => (v == null || v.length < 5) ? "LOG TOO SHORT" : null,
      ),
    );
  }

  Widget _buildSafetyFooter() {
    return Row(
      children: [
        const Icon(Icons.security, color: Colors.white24, size: 16),
        const SizedBox(width: 8),
        Text("ENCRYPTED SESSION ID: ${DateTime.now().millisecond}X",
            style: const TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildSubmitAction() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 40),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: isLoading ? null : _submitFeedback,
          style: ElevatedButton.styleFrom(
            backgroundColor: deepBrown,
            shape: const BeveledRectangleBorder(), // Sharp industrial corners
            side: const BorderSide(color: cautionAmber, width: 0.5),
          ),
          child: isLoading
              ? const CircularProgressIndicator(color: cautionAmber)
              : const Text("TRANSMIT TO CORE",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ),
      ),
    );
  }
}



// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class UserSendFeedbackPage extends StatefulWidget {
//   const UserSendFeedbackPage({super.key});
//
//   @override
//   State<UserSendFeedbackPage> createState() => _UserSendFeedbackPageState();
// }
//
// class _UserSendFeedbackPageState extends State<UserSendFeedbackPage>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController feedbackController = TextEditingController();
//   bool isLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//
//   // Modern color scheme
//   static const Color primaryColor = Color(0xFF6366F1);
//   static const Color secondaryColor = Color(0xFF8B5CF6);
//   static const Color accentColor = Color(0xFFF59E0B);
//   static const Color backgroundColor = Color(0xFFF8FAFC);
//   static const Color cardColor = Color(0xFFFFFFFF);
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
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
//     _animationController.dispose();
//     feedbackController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _submitFeedback() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => isLoading = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String baseUrl = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/myapp/user_send_app_feedback/'),
//         body: {
//           'lid': lid,
//           'complaint': feedbackController.text,
//         },
//
//       );
//
//       if (response.statusCode == 200) {
//         final res = jsonDecode(response.body);
//
//         if (res['status'] == 'ok') {
//           _showSuccessDialog();
//         } else {
//           _showCustomToast(
//             res['message'] ?? 'Failed to submit feedback',
//             isError: true,
//           );
//         }
//       } else {
//         _showCustomToast('Server error. Please try again.', isError: true);
//       }
//     } catch (e) {
//       _showCustomToast('Connection error: $e', isError: true);
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//   void _showSuccessDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         backgroundColor: Colors.white,
//         contentPadding: EdgeInsets.all(32),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [primaryColor, secondaryColor],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.check_rounded,
//                 color: Colors.white,
//                 size: 48,
//               ),
//             ),
//             SizedBox(height: 24),
//             Text(
//               'Feedback Submitted!',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: 12),
//             Text(
//               'Thank you for your valuable feedback. We appreciate your input!',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[600],
//                 height: 1.6,
//               ),
//             ),
//             SizedBox(height: 28),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context); // Close dialog
//                   Navigator.pop(context); // Go back
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: primaryColor,
//                   foregroundColor: Colors.white,
//                   padding: EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 child: Text(
//                   'Done',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showCustomToast(String message, {bool isError = false}) {
//     Fluttertoast.showToast(
//       msg: message,
//       backgroundColor: isError ? Colors.red[600] : primaryColor,
//       textColor: Colors.white,
//       toastLength: Toast.LENGTH_LONG,
//       gravity: ToastGravity.BOTTOM,
//       fontSize: 14,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Color(0xFF1E293B),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'Send Feedback',
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnimation,
//         child: SingleChildScrollView(
//           physics: BouncingScrollPhysics(),
//           child: Padding(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildHeaderCard(),
//                 SizedBox(height: 24),
//                 _buildFeedbackCard(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeaderCard() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [primaryColor, secondaryColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: primaryColor.withOpacity(0.3),
//             blurRadius: 20,
//             offset: Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.feedback_outlined,
//               size: 40,
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(height: 16),
//           Text(
//             'We Value Your Opinion',
//             style: TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Help us improve by sharing your thoughts',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.white.withOpacity(0.9),
//               height: 1.4,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFeedbackCard() {
//     return Container(
//       padding: EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: cardColor,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 20,
//             offset: Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: primaryColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.edit_note_rounded,
//                     color: primaryColor,
//                     size: 24,
//                   ),
//                 ),
//                 SizedBox(width: 12),
//                 Text(
//                   'Your Feedback',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF1E293B),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 16),
//             TextFormField(
//               controller: feedbackController,
//               maxLines: 8,
//               maxLength: 500,
//               style: TextStyle(
//                 fontSize: 15,
//                 height: 1.6,
//                 color: Color(0xFF334155),
//               ),
//               decoration: InputDecoration(
//                 hintText:
//                 'Tell us about your experience, suggestions, or any issues you encountered...',
//                 hintStyle: TextStyle(
//                   color: Colors.grey[400],
//                   height: 1.4,
//                 ),
//                 filled: true,
//                 fillColor: Color(0xFFF1F5F9),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide.none,
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(
//                     color: Color(0xFFE2E8F0),
//                     width: 1,
//                   ),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(
//                     color: primaryColor,
//                     width: 2,
//                   ),
//                 ),
//                 errorBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(
//                     color: Colors.red[400]!,
//                     width: 1,
//                   ),
//                 ),
//                 focusedErrorBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(
//                     color: Colors.red[400]!,
//                     width: 2,
//                   ),
//                 ),
//                 contentPadding: EdgeInsets.all(18),
//                 counterStyle: TextStyle(
//                   color: Colors.grey[600],
//                   fontSize: 12,
//                 ),
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return 'Please enter your feedback';
//                 }
//                 if (value.trim().length < 10) {
//                   return 'Feedback must be at least 10 characters';
//                 }
//                 return null;
//               },
//             ),
//             SizedBox(height: 16),
//             Container(
//               padding: EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 color: accentColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: accentColor.withOpacity(0.3),
//                   width: 1,
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.lightbulb_outline_rounded,
//                     color: accentColor,
//                     size: 20,
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       'Your feedback helps us build a better experience for everyone',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Color(0xFF78350F),
//                         height: 1.4,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 24),
//             _buildSubmitButton(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 56,
//       child: ElevatedButton(
//         onPressed: isLoading ? null : _submitFeedback,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: primaryColor,
//           foregroundColor: Colors.white,
//           disabledBackgroundColor: Colors.grey[300],
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           elevation: 0,
//           shadowColor: primaryColor.withOpacity(0.4),
//         ),
//         child: isLoading
//             ? SizedBox(
//           height: 24,
//           width: 24,
//           child: CircularProgressIndicator(
//             color: Colors.white,
//             strokeWidth: 2.5,
//           ),
//         )
//             : Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.send_rounded, size: 20),
//             SizedBox(width: 10),
//             Text(
//               'Submit Feedback',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 letterSpacing: 0.5,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }