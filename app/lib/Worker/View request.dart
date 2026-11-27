import 'dart:convert';
import 'dart:ui';
import 'package:exhaust_ai/Worker/bill%20entry.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:exhaust_ai/Worker/chat with user.dart';

class ViewRequestPage extends StatefulWidget {
  const ViewRequestPage({super.key});

  @override
  State<ViewRequestPage> createState() => _ViewRequestPageState();
}

class _ViewRequestPageState extends State<ViewRequestPage> {
  List<Map<String, String>> requests = [];
  bool isLoading = true;
  String baseUrl = "";

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    setState(() => isLoading = true);
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      baseUrl = sh.getString('url') ?? "";
      String lid = sh.getString('lid') ?? "";
      String url = '$baseUrl/myapp/view_user_request/';
      var response = await http.post(Uri.parse(url), body: {'lid': lid});

      var jsonData = json.decode(response.body);
      if (jsonData['status'] == 'ok') {
        List<Map<String, String>> tempList = [];
        for (var item in jsonData['data']) {
          tempList.add({
            'id': item['id'].toString(),
            'date': item['date'].toString(),
            'status': item['status'].toString(),
            'User': item['User'].toString(),
            'details': item['details']?.toString() ?? '',
            'login': item['login_id']?.toString() ?? '',
          });
        }
        setState(() {
          requests = tempList;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> updateStatus(String rid, String action) async {
    String endpoint = action == "accept" ? "accept_request" : "reject_request";
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = '${sh.getString('url')}/myapp/$endpoint/';
      var response = await http.post(Uri.parse(url), body: {'rid': rid});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(action == "accept" ? "Request Accepted ✓" : "Request Rejected"),
            backgroundColor: action == "accept" ? Colors.green : Colors.red,
          ),
        );
        fetchRequests();
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image with Blur
          Positioned.fill(
            child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.black.withOpacity(0.7)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.orangeAccent))
                      : requests.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    itemBuilder: (context, index) => _buildRequestCard(requests[index]),
                  ),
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
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Request Panel",
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.orangeAccent),
            onPressed: fetchRequests,
          )
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, String> request) {
    String status = request['status']!;
    Color statusColor = status == "pending" ? Colors.orange : (status == "Accepted" ? Colors.greenAccent : Colors.redAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(request['User']!, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    _statusBadge(status, statusColor),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.white54),
                    const SizedBox(width: 5),
                    Text(request['date']!, style: const TextStyle(color: Colors.white54)),
                  ],
                ),
                if (request['details'] != null && request['details']!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(request['details']!, style: TextStyle(color: Colors.white.withOpacity(0.8), fontStyle: FontStyle.italic)),
                ],
                const SizedBox(height: 20),
                _buildActionButtons(request),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, String> request) {
    String status = request['status']!;
    String rid = request['id']!;

    if (status == "pending") {
      return Row(
        children: [
          Expanded(
            child: _glowButton("ACCEPT", Colors.green, () => updateStatus(rid, "accept")),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _glowButton("REJECT", Colors.redAccent, () => updateStatus(rid, "reject")),
          ),
        ],
      );
    } else if (status == "Accepted") {
      return Row(
        children: [
          Expanded(
            child: _glowButton("CHAT", Colors.blue, () async {
              SharedPreferences sh = await SharedPreferences.getInstance();
              sh.setString("toid", request['login']!);
              Navigator.push(context, MaterialPageRoute(builder: (context) => ChatPage(startupId: request['login']!, startupName: request['User']!)));
            }, icon: Icons.chat_bubble_outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _glowButton("BILLING", Colors.orangeAccent, () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => BillEntryPage(rid: rid)));
            }, icon: Icons.receipt_long),
          ),
        ],
      );
    }
    return const Center(child: Text("Archived Request", style: TextStyle(color: Colors.white24)));
  }

  Widget _glowButton(String label, Color color, VoidCallback onTap, {IconData? icon}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 8)],
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text("No active requests", style: TextStyle(color: Colors.white38, fontSize: 18)),
        ],
      ),
    );
  }
}


// import 'dart:convert';
// import 'package:exhaust_ai/Worker/bill%20entry.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:exhaust_ai/Worker/chat with user.dart';
//
// class ViewRequestPage extends StatefulWidget {
//   const ViewRequestPage({super.key});
//
//   @override
//   State<ViewRequestPage> createState() => _ViewRequestPageState();
// }
//
// class _ViewRequestPageState extends State<ViewRequestPage> {
//   List<Map<String, String>> requests = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchRequests();
//   }
//
//   Future<void> fetchRequests() async {
//     setState(() => isLoading = true);
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String lid = sh.getString('lid') ?? "";
//       String url = '${sh.getString('url')}/myapp/view_user_request/';
//       var response = await http.post(Uri.parse(url), body: {'lid': lid});
//
//       var jsonData = json.decode(response.body);
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, String>> tempList = [];
//
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'].toString(),
//             'date': item['date'].toString(),
//             'status': item['status'].toString(),
//             'User': item['User'].toString(),
//             'details': item['details']?.toString() ?? '',
//             'login': item['login_id']?.toString() ?? '',
//           });
//         }
//
//         setState(() {
//           requests = tempList;
//           isLoading = false;
//         });
//       } else {
//         setState(() => isLoading = false);
//       }
//     } catch (e) {
//       setState(() => isLoading = false);
//       print("Error fetching: $e");
//     }
//   }
//
//   Future<void> updateStatus(String rid) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = '${sh.getString('url')}/myapp/accept_request/';
//       var response = await http.post(Uri.parse(url), body: {'rid': rid});
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Request Accepted ✓"),
//             backgroundColor: Colors.green,
//           ),
//         );
//         fetchRequests();
//       }
//     } catch (e) {
//       print("Error: $e");
//     }
//   }
//
//   Future<void> rejectStatus(String rid) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = '${sh.getString('url')}/myapp/reject_request/';
//       var response = await http.post(Uri.parse(url), body: {'rid': rid});
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Request Rejected"),
//             backgroundColor: Colors.red,
//           ),
//         );
//         fetchRequests();
//       }
//     } catch (e) {
//       print("Error: $e");
//     }
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status) {
//       case "pending":
//         return Colors.orange;
//       case "Accepted":
//         return Colors.green;
//       case "Rejected":
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   IconData _getStatusIcon(String status) {
//     switch (status) {
//       case "pending":
//         return Icons.schedule;
//       case "Accepted":
//         return Icons.check_circle;
//       case "Rejected":
//         return Icons.cancel;
//       default:
//         return Icons.info;
//     }
//   }
//
//   void _showDetailsDialog(String rid) {
//     var request =
//     requests.firstWhere((element) => element['id'] == rid);
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Request Details"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("User: ${request['User']}"),
//             Text("Date: ${request['date']}"),
//             Text("Status: ${request['status']}"),
//             if (request['details']!.isNotEmpty)
//               Text("Details: ${request['details']}"),
//           ],
//         ),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("Close"))
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActionButtons(String status, String rid, String loginId, String userName) {
//     if (status == "pending") {
//       return Column(
//         children: [
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton.icon(
//               onPressed: () => _showDetailsDialog(rid),
//               icon: const Icon(Icons.visibility),
//               label: const Text("View Details"),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () => updateStatus(rid),
//                   icon: const Icon(Icons.check),
//                   label: const Text("Accept"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () => rejectStatus(rid),
//                   icon: const Icon(Icons.close),
//                   label: const Text("Reject"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                   ),
//                 ),
//               ),
//             ],
//           )
//         ],
//       );
//     } else if (status == "Accepted") {
//       return Row(
//         children: [
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: () async {
//                 SharedPreferences sh = await SharedPreferences.getInstance();
//                 sh.setString("toid", loginId);
//
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) =>  ChatPage(startupId: loginId, startupName:userName ),
//                   ),
//                 );
//               },
//               icon: const Icon(Icons.chat),
//               label: const Text("Chat"),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) =>
//                         BillEntryPage(rid: rid), // ✅ correct id
//                   ),
//                 );
//               },
//               icon: const Icon(Icons.receipt),
//               label: const Text("Bill Entry"),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.orange,
//               ),
//             ),
//           ),
//         ],
//       );
//     } else {
//       return const Center(
//         child: Text(
//           "Request Rejected",
//           style: TextStyle(color: Colors.grey),
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Request Management"),
//         backgroundColor: Colors.indigo,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: fetchRequests,
//           )
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : ListView.builder(
//         itemCount: requests.length,
//         itemBuilder: (context, index) {
//           String status = requests[index]['status']!;
//           String rid = requests[index]['id']!;
//           String loginId = requests[index]['login']!;
//           String userName = requests[index]['User']!;
//
//           return Card(
//             margin: const EdgeInsets.all(12),
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("User: ${requests[index]['User']}",
//                       style: const TextStyle(fontWeight: FontWeight.bold)),
//                   Text("Date: ${requests[index]['date']}"),
//                   Text("Status: $status"),
//                   const SizedBox(height: 10),
//                   _buildActionButtons(status, rid, loginId ,userName),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
