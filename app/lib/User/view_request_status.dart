import 'package:exhaust_ai/User/view_bill_page.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exhaust_ai/User/chat with worker.dart';

class ViewRequestStatusPage extends StatefulWidget {
  const ViewRequestStatusPage({super.key, required String workerId});

  @override
  State<ViewRequestStatusPage> createState() => _ViewRequestStatusPageState();
}

class _ViewRequestStatusPageState extends State<ViewRequestStatusPage> {
  List<Map<String, dynamic>> requests = [];
  bool isLoading = true;
  String errorMessage = "";

  // Exhaust AI Theme Colors
  static const Color accentOrange = Color(0xFFD2691E);
  static const Color deepBrown = Color(0xFF3E2723);

  @override
  void initState() {
    super.initState();
    getRequests();
  }

  Future<void> getRequests() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? "";
      String lid = sh.getString('lid') ?? "";

      if (urls.isEmpty || lid.isEmpty) {
        setState(() {
          isLoading = false;
          errorMessage = "Session expired. Please login again.";
        });
        return;
      }

      var response = await http.post(
        Uri.parse('$urls/myapp/view_request_status/'),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        var jsondata = json.decode(response.body);
        if (jsondata['status'] == 'ok') {
          List<Map<String, dynamic>> temp = [];
          for (var item in jsondata['data']) {
            temp.add({
              'id': item['id']?.toString() ?? '',
              'date': item['date']?.toString() ?? '',
              'LOGIN': item['LOGIN']?.toString() ?? '',
              'status': item['Status']?.toString() ?? '',
              'worker': item['worker']?.toString() ?? '',
            });
          }
          setState(() {
            requests = temp;
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = "No request records found.";
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Network error. Please check your connection.";
      });
    }
  }

  Color _getStatusColor(String status) {
    if (status.toLowerCase().contains('accept')) return Colors.greenAccent;
    if (status.toLowerCase().contains('reject')) return Colors.redAccent;
    return Colors.orangeAccent;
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
          // 2. Dark Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.85)],
              ),
            ),
          ),
          // 3. UI Content
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator(color: accentOrange))
                      : errorMessage.isNotEmpty
                      ? _buildErrorState()
                      : requests.isEmpty
                      ? _buildEmptyState()
                      : _buildRequestList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            "Request Status",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestList() {
    return RefreshIndicator(
      onRefresh: getRequests,
      color: accentOrange,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final req = requests[index];
          String status = req['status'] ?? 'pending';
          Color statusColor = _getStatusColor(status);

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(req['worker'] ?? 'Module Worker',
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(req['date'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                      _statusBadge(status, statusColor),
                    ],
                  ),
                  if (status.toLowerCase().contains('accept')) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      child: Divider(color: Colors.white10),
                    ),
                    Row(
                      children: [
                        Expanded(child: _actionBtn(Icons.chat_bubble_outline, "Chat", accentOrange, () => _handleChat(req))),
                        const SizedBox(width: 12),
                        Expanded(child: _actionBtn(Icons.receipt_long, "Bill", Colors.blueGrey, () => _handleBill())),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(status.toUpperCase(),
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleChat(Map<String, dynamic> req) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String userId = sh.getString('lid') ?? '';
    if (userId.isEmpty || req['LOGIN'] == null) {
      Fluttertoast.showToast(msg: "Session Error", backgroundColor: Colors.red);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Workerchatpage(startupId: req['LOGIN'], startupName: req['worker']),
      ),
    );
  }

  void _handleBill() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewBillPage(userId: sh.getString('lid') ?? '')),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.history_toggle_off, size: 60, color: Colors.white24),
          SizedBox(height: 16),
          Text("No active requests", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(errorMessage, style: const TextStyle(color: Colors.white54)),
          TextButton(onPressed: getRequests, child: const Text("Tap to Retry", style: TextStyle(color: accentOrange))),
        ],
      ),
    );
  }
}


// import 'package:exhaust_ai/User/view_bill_page.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:exhaust_ai/User/chat with worker.dart';
// class ViewRequestStatusPage extends StatefulWidget {
//   const ViewRequestStatusPage({super.key, required String workerId});
//
//   @override
//   State<ViewRequestStatusPage> createState() => _ViewRequestStatusPageState();
// }
//
// class _ViewRequestStatusPageState extends State<ViewRequestStatusPage> {
//   List<Map<String, dynamic>> requests = [];
//   bool isLoading = true;
//   String errorMessage = "";
//
//   // Brown theme colors
//   static const Color primaryBrown = Color(0xFF6D4C41);
//   static const Color lightBrown = Color(0xFF8D6E63);
//   static const Color veryLightBrown = Color(0xFFD7CCC8);
//   static const Color backgroundColor = Color(0xFFF5F5F0);
//   static const Color cardBrown = Color(0xFFEFEBE9);
//
//   @override
//   void initState() {
//     super.initState();
//     getRequests();
//   }
//
//   Future<void> getRequests() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = "";
//     });
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? "";
//       String lid = sh.getString('lid') ?? "";
//
//       if (urls.isEmpty || lid.isEmpty) {
//         setState(() {
//           isLoading = false;
//           errorMessage = "URL or Login ID not found";
//         });
//         return;
//       }
//
//       var response = await http.post(
//         Uri.parse('$urls/myapp/view_request_status/'),
//         body: {'lid': lid},
//       );
//
//       if (response.statusCode == 200) {
//         var jsondata = json.decode(response.body);
//         if (jsondata['status'] == 'ok') {
//           List<Map<String, dynamic>> temp = [];
//           for (var item in jsondata['data']) {
//             temp.add({
//               'id': item['id']?.toString() ?? '',
//               'date': item['date']?.toString() ?? '',
//               'LOGIN': item['LOGIN']?.toString() ?? '',
//               'status': item['Status']?.toString() ?? '',
//               'worker': item['worker']?.toString() ?? '',
//             });
//           }
//           setState(() {
//             requests = temp;
//             isLoading = false;
//           });
//         } else {
//           setState(() {
//             isLoading = false;
//             errorMessage = "Failed to load data";
//           });
//         }
//       } else {
//         setState(() {
//           isLoading = false;
//           errorMessage = "Server error: ${response.statusCode}";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         errorMessage = e.toString();
//       });
//       Fluttertoast.showToast(
//           msg: "Error: $e", backgroundColor: Colors.red);
//     }
//   }
//
//   // Status color function
//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'pending':
//         return const Color(0xFFEF6C00); // Deep orange
//       case 'Accepted':
//         return const Color(0xFF558B2F); // Nature green
//       case 'Rejected':
//         return const Color(0xFFC62828); // Deep red
//       default:
//         return const Color(0xFF795548); // Brown grey
//     }
//   }
//
//   // Status background color (lighter shade)
//   Color _getStatusBackgroundColor(String status) {
//     switch (status) {
//       case 'pending':
//         return const Color(0xFFFFF3E0); // Light orange
//       case 'Accepted':
//         return const Color(0xFFF1F8E9); // Light green
//       case 'Rejected':
//         return const Color(0xFFFFEBEE); // Light red
//       default:
//         return const Color(0xFFEFEBE9); // Light brown
//     }
//   }
//
//   // Status icon
//   IconData _getStatusIcon(String status) {
//     switch (status) {
//       case 'pending':
//         return Icons.access_time_rounded;
//       case 'Accepted':
//         return Icons.check_circle_rounded;
//       case 'Rejected':
//         return Icons.cancel_rounded;
//       default:
//         return Icons.help_outline_rounded;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       appBar: AppBar(
//         elevation: 0,
//         title: const Text(
//           "Request Status",
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 20,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: primaryBrown,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator(color: primaryBrown))
//           : errorMessage.isNotEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, size: 64, color: lightBrown.withOpacity(0.6)),
//             const SizedBox(height: 16),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 32),
//               child: Text(
//                 errorMessage,
//                 style: TextStyle(fontSize: 16, color: Colors.brown.shade700),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: getRequests,
//               icon: const Icon(Icons.refresh),
//               label: const Text("Retry"),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryBrown,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       )
//           : requests.isEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.inbox_outlined, size: 80, color: veryLightBrown),
//             const SizedBox(height: 16),
//             Text(
//               "No Requests Found",
//               style: TextStyle(
//                 fontSize: 18,
//                 color: lightBrown,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               "Your requests will appear here",
//               style: TextStyle(fontSize: 14, color: Colors.brown.shade400),
//             ),
//           ],
//         ),
//       )
//           : RefreshIndicator(
//         onRefresh: getRequests,
//         color: primaryBrown,
//         child: ListView.builder(
//           padding: const EdgeInsets.all(12),
//           itemCount: requests.length,
//           itemBuilder: (context, index) {
//             final req = requests[index];
//             String status = req['status'] ?? '';
//             Color statusColor = _getStatusColor(status);
//             Color statusBgColor = _getStatusBackgroundColor(status);
//             IconData statusIcon = _getStatusIcon(status);
//
//             return Card(
//               elevation: 3,
//               margin: const EdgeInsets.only(bottom: 12),
//               color: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 side: BorderSide(color: veryLightBrown.withOpacity(0.3), width: 1),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Header Row
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(10),
//                           decoration: BoxDecoration(
//                             color: cardBrown,
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(color: veryLightBrown, width: 1),
//                           ),
//                           child: Icon(
//                             Icons.person_rounded,
//                             color: primaryBrown,
//                             size: 28,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 req['worker'] ?? 'Unknown Worker',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.brown.shade900,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Row(
//                                 children: [
//                                   Icon(
//                                     Icons.calendar_today_rounded,
//                                     size: 14,
//                                     color: lightBrown,
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Text(
//                                     req['date'] ?? '',
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       color: lightBrown,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 16),
//
//                     // Status Badge
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 8,
//                       ),
//                       decoration: BoxDecoration(
//                         color: statusBgColor,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: statusColor.withOpacity(0.3), width: 1.5),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             statusIcon,
//                             size: 18,
//                             color: statusColor,
//                           ),
//                           const SizedBox(width: 6),
//                           Text(
//                             status,
//                             style: TextStyle(
//                               fontWeight: FontWeight.w600,
//                               color: statusColor,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     // Action Buttons (only if status == Accepted)
//                     if (status == 'Accepted') ...[
//                       const SizedBox(height: 16),
//                       Divider(height: 1, color: veryLightBrown),
//                       const SizedBox(height: 16),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: ElevatedButton.icon(
//                               onPressed: () async {
//                                 SharedPreferences sh = await SharedPreferences.getInstance();
//
//                                 String userId = sh.getString('lid') ?? '';
//                                 String workerId = req['LOGIN'];     // ✅ WORKER LOGIN ID
//                                 String workerName = req['worker'];  // ✅ WORKER NAME
//
//                                 if (userId.isEmpty || workerId.isEmpty) {
//                                   Fluttertoast.showToast(
//                                     msg: "Invalid chat user",
//                                     backgroundColor: Colors.red,
//                                   );
//                                   return;
//                                 }
//
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => Workerchatpage(
//                                       startupId: workerId,        // ✅ NOT EMPTY
//                                       startupName: workerName,    // ✅ NAME
//                                     ),
//                                   ),
//                                 );
//                               },
//
//                               icon: const Icon(Icons.chat_bubble_rounded, size: 18),
//                               label: const Text(
//                                 "Chat",
//                                 style: TextStyle(fontWeight: FontWeight.w600),
//                               ),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: primaryBrown,
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(vertical: 12),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 elevation: 2,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: ElevatedButton.icon(
//                               onPressed: () async {
//                                 SharedPreferences sh = await SharedPreferences.getInstance();
//                                 String userId = sh.getString('lid') ?? '';
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => ViewBillPage(userId: userId),
//                                   ),
//                                 );
//                               },
//                               icon: const Icon(Icons.receipt_long_rounded, size: 18),
//                               label: const Text(
//                                 "View Bill",
//                                 style: TextStyle(fontWeight: FontWeight.w600),
//                               ),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: lightBrown,
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(vertical: 12),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 elevation: 2,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }