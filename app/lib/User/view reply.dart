import 'package:exhaust_ai/User/homepage.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ViewReply extends StatelessWidget {
  const ViewReply({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'View Reply',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD2691E)),
        useMaterial3: true,
      ),
      home: const ViewReplyPage(title: 'Complaints & Replies'),
    );
  }
}

class ViewReplyPage extends StatefulWidget {
  const ViewReplyPage({super.key, required this.title});
  final String title;

  @override
  State<ViewReplyPage> createState() => _ViewReplyPageState(); // Must match below
}

// The State Class
class _ViewReplyPageState extends State<ViewReplyPage> {
  List<Map<String, dynamic>> complaints = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    getdata();
  }

  Future<void> getdata() async {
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
        Uri.parse('$urls/myapp/View_reply/'),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        var jsondata = json.decode(response.body);
        if (jsondata["status"] == "ok") {
          List<Map<String, dynamic>> tempList = [];
          var arr = jsondata["data"] as List;
          for (var item in arr) {
            tempList.add({
              'id': item['id'].toString(),
              'date': item['date'].toString(),
              'complaint': item['complaint'].toString(),
              'reply': item['reply'].toString(),
              'status': item['status'].toString(),
            });
          }
          setState(() {
            complaints = tempList;
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = jsondata["message"] ?? "No data found";
          });
        }
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Connection Error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => UserHome(title: "Exhaust AI")));
        return false;
      },
      child: Scaffold(
        body: Stack(
          children: [
            // 1. Background Image
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/worker_bg.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // 2. Translucent Overlay
            Container(color: Colors.black.withOpacity(0.75)),

            // 3. Content
            Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFFD2691E)))
                      : errorMessage.isNotEmpty
                      ? _buildErrorState()
                      : complaints.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                    onRefresh: getdata,
                    color: const Color(0xFFD2691E),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: complaints.length,
                      itemBuilder: (context, index) => _buildGlassCard(index),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => UserHome(title: 'Exhaust AI'))),
          ),
          const Text(
            "Complaints & Replies",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard(int index) {
    final item = complaints[index];
    bool isPending = item['reply'].toString().toLowerCase() == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.orangeAccent, size: 14),
                    const SizedBox(width: 8),
                    Text(item['date'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
                _statusChip(item['status']),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(Icons.chat_bubble_outline, "Complaint", Colors.orangeAccent),
                const SizedBox(height: 8),
                Text(item['complaint'], style: const TextStyle(color: Colors.white, fontSize: 15)),
                const Divider(height: 30, color: Colors.white10),
                _label(Icons.quickreply_outlined, "Official Reply", Colors.greenAccent),
                const SizedBox(height: 8),
                Text(
                  isPending ? "Our team is reviewing your report..." : item['reply'],
                  style: TextStyle(
                    color: isPending ? Colors.white38 : Colors.white,
                    fontSize: 15,
                    fontStyle: isPending ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.1)),
      ],
    );
  }

  Widget _statusChip(String status) {
    Color color = status.toLowerCase() == 'resolved' ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.5))),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 60, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text("No entries found", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 50, color: Colors.redAccent),
          const SizedBox(height: 10),
          Text(errorMessage, style: const TextStyle(color: Colors.white54)),
          TextButton(onPressed: getdata, child: const Text("Retry", style: TextStyle(color: Colors.orangeAccent))),
        ],
      ),
    );
  }
}

// import 'package:exhaust_ai/User/homepage.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const ViewReply());
// }
//
// class ViewReply extends StatelessWidget {
//   const ViewReply({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'View Reply',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF125262)),
//         useMaterial3: true,
//       ),
//       home: const ViewReplyPage(title: 'Complaints & Replies'),
//     );
//   }
// }
//
// class ViewReplyPage extends StatefulWidget {
//   const ViewReplyPage({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<ViewReplyPage> createState() => _ViewReplyPageState();
// }
//
// class _ViewReplyPageState extends State<ViewReplyPage> {
//   List<Map<String, dynamic>> complaints = [];
//   bool isLoading = true;
//   String errorMessage = "";
//
//   @override
//   void initState() {
//     super.initState();
//     getdata();
//   }
//
//   Future<void> getdata() async {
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
//       print("=== DEBUG INFO ===");
//       print("URL: $urls");
//       print("LID: $lid");
//
//       if (urls.isEmpty || lid.isEmpty) {
//         setState(() {
//           isLoading = false;
//           errorMessage = "URL or Login ID not found in preferences";
//         });
//         Fluttertoast.showToast(
//           msg: "Configuration error. Please login again.",
//           backgroundColor: Colors.red,
//           textColor: Colors.white,
//         );
//         return;
//       }
//
//       String url = '$urls/myapp/View_reply/';
//       print("Full URL: $url");
//
//       var response = await http.post(
//         Uri.parse(url),
//         body: {'lid': lid},
//       );
//
//       print("Response Status: ${response.statusCode}");
//       print("Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         var jsondata = json.decode(response.body);
//         print("Decoded JSON: $jsondata");
//
//         if (jsondata["status"] == "ok") {
//           List<Map<String, dynamic>> tempList = [];
//           var arr = jsondata["data"] as List;
//
//           print("Data array length: ${arr.length}");
//
//           for (int i = 0; i < arr.length; i++) {
//             tempList.add({
//               'id': arr[i]['id'].toString(),
//               'date': arr[i]['date'].toString(),
//               'complaint': arr[i]['complaint'].toString(),
//               'reply': arr[i]['reply'].toString(),
//               'status': arr[i]['status'].toString(),
//             });
//           }
//
//           setState(() {
//             complaints = tempList;
//             isLoading = false;
//           });
//
//           print("Data loaded successfully. Count: ${complaints.length}");
//         } else {
//           setState(() {
//             isLoading = false;
//             errorMessage = jsondata["message"] ?? "Failed to load data";
//           });
//           Fluttertoast.showToast(
//             msg: errorMessage,
//             backgroundColor: Colors.red,
//             textColor: Colors.white,
//           );
//         }
//       } else {
//         setState(() {
//           isLoading = false;
//           errorMessage = "Server error: ${response.statusCode}";
//         });
//         Fluttertoast.showToast(
//           msg: "Server error: ${response.statusCode}",
//           backgroundColor: Colors.red,
//           textColor: Colors.white,
//         );
//       }
//     } catch (e) {
//       print("ERROR: ${e.toString()}");
//       setState(() {
//         isLoading = false;
//         errorMessage = e.toString();
//       });
//       Fluttertoast.showToast(
//         msg: "Error: ${e.toString()}",
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'resolved':
//         return Colors.green;
//       case 'pending':
//         return Colors.orange;
//       case 'processing':
//         return Colors.blue;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   IconData _getStatusIcon(String status) {
//     switch (status.toLowerCase()) {
//       case 'resolved':
//         return Icons.check_circle;
//       case 'pending':
//         return Icons.pending;
//       case 'processing':
//         return Icons.sync;
//       default:
//         return Icons.info;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => UserHome(title: "Exhaust AI")),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[50],
//         appBar: AppBar(
//           elevation: 0,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (context) => UserHome(title: 'Exhaust AI')),
//               );
//             },
//           ),
//           backgroundColor: Color(0xFF125262),
//           title: Text(
//             widget.title,
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//         ),
//         body: isLoading
//             ? Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(
//                 color: Color(0xFF125262),
//               ),
//               SizedBox(height: 16),
//               Text(
//                 'Loading complaints...',
//                 style: TextStyle(color: Colors.grey[600]),
//               ),
//             ],
//           ),
//         )
//             : errorMessage.isNotEmpty
//             ? _buildErrorState()
//             : complaints.isEmpty
//             ? _buildEmptyState()
//             : RefreshIndicator(
//           color: Color(0xFF125262),
//           onRefresh: getdata,
//           child: ListView.builder(
//             physics: AlwaysScrollableScrollPhysics(),
//             padding: EdgeInsets.all(16),
//             itemCount: complaints.length,
//             itemBuilder: (BuildContext context, int index) {
//               return _buildComplaintCard(index);
//             },
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildErrorState() {
//     return Center(
//       child: Padding(
//         padding: EdgeInsets.all(24),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline,
//               size: 80,
//               color: Colors.red[300],
//             ),
//             SizedBox(height: 16),
//             Text(
//               'Error Loading Data',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.grey[800],
//               ),
//             ),
//             SizedBox(height: 8),
//             Text(
//               errorMessage,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[600],
//               ),
//             ),
//             SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: getdata,
//               icon: Icon(Icons.refresh),
//               label: Text('Retry'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFF125262),
//                 foregroundColor: Colors.white,
//                 padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.inbox_outlined,
//             size: 80,
//             color: Colors.grey[400],
//           ),
//           SizedBox(height: 16),
//           Text(
//             'No Complaints Yet',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[600],
//             ),
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Your complaints will appear here',
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.grey[500],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildComplaintCard(int index) {
//     final complaint = complaints[index];
//     Color statusColor = _getStatusColor(complaint['status']);
//     IconData statusIcon = _getStatusIcon(complaint['status']);
//
//     return Container(
//       margin: EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header with date and status
//           Container(
//             padding: EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Color(0xFF125262).withOpacity(0.05),
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(16),
//                 topRight: Radius.circular(16),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Icon(Icons.calendar_today, color: Color(0xFF125262), size: 16),
//                     SizedBox(width: 8),
//                     Text(
//                       complaint['date'],
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: Color(0xFF125262),
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: statusColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(statusIcon, color: statusColor, size: 16),
//                       SizedBox(width: 6),
//                       Text(
//                         complaint['status'],
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: statusColor,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           // Complaint Section
//           Padding(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Icon(Icons.report_problem, color: Colors.red, size: 20),
//                     ),
//                     SizedBox(width: 12),
//                     Text(
//                       "Complaint",
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                         color: Colors.grey[800],
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 12),
//                 Container(
//                   width: double.infinity,
//                   padding: EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[50],
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: Colors.grey[200]!),
//                   ),
//                   child: Text(
//                     complaint['complaint'],
//                     style: TextStyle(
//                       fontSize: 15,
//                       height: 1.5,
//                       color: Colors.grey[700],
//                     ),
//                   ),
//                 ),
//
//                 // Reply Section
//                 if (complaint['reply'] != 'pending') ...[
//                   SizedBox(height: 16),
//                   Row(
//                     children: [
//                       Container(
//                         padding: EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.green.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Icon(Icons.reply, color: Colors.green, size: 20),
//                       ),
//                       SizedBox(width: 12),
//                       Text(
//                         "Reply",
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.grey[800],
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 12),
//                   Container(
//                     width: double.infinity,
//                     padding: EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.green.withOpacity(0.05),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.green.withOpacity(0.2)),
//                     ),
//                     child: Text(
//                       complaint['reply'],
//                       style: TextStyle(
//                         fontSize: 15,
//                         height: 1.5,
//                         color: Colors.grey[700],
//                       ),
//                     ),
//                   ),
//                 ] else ...[
//                   SizedBox(height: 16),
//                   Container(
//                     padding: EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.orange.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(Icons.hourglass_empty, color: Colors.orange, size: 18),
//                         SizedBox(width: 8),
//                         Text(
//                           'Waiting for reply...',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontStyle: FontStyle.italic,
//                             color: Colors.orange[700],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }