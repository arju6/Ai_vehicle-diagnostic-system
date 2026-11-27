import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MySendReviewPage extends StatefulWidget {
  final String workerId;

  const MySendReviewPage({
    super.key,
    required this.workerId,
  });

  @override
  State<MySendReviewPage> createState() => _MySendReviewPageState();
}

class _MySendReviewPageState extends State<MySendReviewPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController feedbackController = TextEditingController();
  int _selectedRating = 0;
  bool isLoading = false;

  Future<void> _sendFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRating == 0) {
      Fluttertoast.showToast(msg: 'Please select a rating');
      return;
    }

    setState(() => isLoading = true);

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/send_review/'),
        body: {
          'userid': lid,
          'workerid': widget.workerId,
          'review': feedbackController.text,
          'rating': _selectedRating.toString(),
        },
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);

        if (res['status'] == 'ok') {
          Fluttertoast.showToast(msg: 'Review submitted successfully');
          Navigator.pop(context);
        } else {
          Fluttertoast.showToast(msg: res['message'] ?? 'Failed to submit review');
        }
      } else {
        Fluttertoast.showToast(msg: 'Server error');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Theme Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/worker_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 2. Gradient Overlay for depth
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
          // 3. UI Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Worker Feedback",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Text(
                      "Rate your experience with the module worker",
                      style: TextStyle(color: Colors.white60, fontSize: 16),
                    ),
                    const SizedBox(height: 40),

                    // ⭐ Glassmorphic Rating Card
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Overall Rating",
                            style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (index) {
                              return IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedRating = index + 1;
                                  });
                                },
                                icon: Icon(
                                  index < _selectedRating ? Icons.star : Icons.star_border,
                                  color: index < _selectedRating ? Colors.amber : Colors.white24,
                                  size: 40,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ✍️ Dark Theme Feedback Box
                    TextFormField(
                      controller: feedbackController,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Share the details of the service...",
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: Color(0xFFD2691E)),
                        ),
                      ),
                      validator: (value) => (value == null || value.isEmpty) ? "Please enter your review" : null,
                    ),

                    const SizedBox(height: 30),

                    // ✅ Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _sendFeedback,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD2691E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                          "SUBMIT REVIEW",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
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
// class MySendReviewPage extends StatefulWidget {
//   final String workerId;
//
//   const MySendReviewPage({
//     super.key,
//     required this.workerId,
//   });
//
//   @override
//   State<MySendReviewPage> createState() => _MySendReviewPageState();
// }
//
// class _MySendReviewPageState extends State<MySendReviewPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController feedbackController = TextEditingController();
//   int _selectedRating = 0;
//   bool isLoading = false;
//
//   Future<void> _sendFeedback() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     if (_selectedRating == 0) {
//       Fluttertoast.showToast(msg: 'Please select a rating');
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String baseUrl = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/myapp/send_review/'),
//         body: {
//           'userid': lid,
//           'workerid': widget.workerId,
//           'review': feedbackController.text,
//           'rating': _selectedRating.toString(),
//         },
//       );
//
//       if (response.statusCode == 200) {
//         final res = jsonDecode(response.body);
//
//         if (res['status'] == 'ok') {
//           Fluttertoast.showToast(msg: 'Review submitted successfully');
//           Navigator.pop(context);
//         } else {
//           Fluttertoast.showToast(msg: res['message'] ?? 'Failed to submit review');
//         }
//       } else {
//         Fluttertoast.showToast(msg: 'Server error');
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: 'Error: $e');
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Send Review'),
//         backgroundColor: Colors.teal,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               const Text(
//                 "Rate the Worker",
//                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//               ),
//
//               const SizedBox(height: 20),
//
//               // ⭐ Star Rating
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(5, (index) {
//                   return IconButton(
//                     onPressed: () {
//                       setState(() {
//                         _selectedRating = index + 1;
//                       });
//                     },
//                     icon: Icon(
//                       index < _selectedRating
//                           ? Icons.star
//                           : Icons.star_border,
//                       color: Colors.amber,
//                       size: 32,
//                     ),
//                   );
//                 }),
//               ),
//
//               const SizedBox(height: 20),
//
//               // ✍️ Feedback box
//               TextFormField(
//                 controller: feedbackController,
//                 maxLines: 5,
//                 decoration: const InputDecoration(
//                   labelText: "Write your review",
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return "Please enter your review";
//                   }
//                   return null;
//                 },
//               ),
//
//               const SizedBox(height: 25),
//
//               // ✅ Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: isLoading ? null : _sendFeedback,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.teal,
//                   ),
//                   child: isLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : const Text(
//                     "Submit Review",
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
