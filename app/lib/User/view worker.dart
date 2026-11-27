import 'package:exhaust_ai/User/send%20feedback.dart';
import 'package:exhaust_ai/User/send%20review.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'view_request_status.dart';

class ViewWorker extends StatefulWidget {
  const ViewWorker({super.key, required this.title});
  final String title;

  @override
  State<ViewWorker> createState() => _ViewWorkerState();
}

class _ViewWorkerState extends State<ViewWorker> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> phone_ = [];
  List<String> place_ = [];
  List<String> status_ = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    setState(() => isLoading = true);
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String wid = sh.getString('wid') ?? '';

      var res = await http.post(
        Uri.parse('$urls/myapp/view_nearbyworker/'),
        body: {'lid': lid, 'wid': wid},
      );

      if (res.statusCode == 200) {
        var jsondata = json.decode(res.body);
        var arr = jsondata["data"] ?? [];

        List<String> id = [];
        List<String> name = [];
        List<String> phone = [];
        List<String> place = [];
        List<String> status = [];

        for (var i in arr) {
          id.add(i['id'].toString());
          name.add(i['name'].toString());
          phone.add(i['phone'].toString());
          place.add(i['place'].toString());
          status.add((i['status'] ?? "none").toString());
        }

        setState(() {
          id_ = id;
          name_ = name;
          phone_ = phone;
          place_ = place;
          status_ = status;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      Fluttertoast.showToast(msg: "Error fetching workers");
    }
  }

  Future<void> sendRequest(String workerId, int index) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';

      var res = await http.post(
        Uri.parse('$urls/myapp/send_request/'),
        body: {'lid': lid, 'wid': workerId},
      );

      if (res.statusCode == 200) {
        var jsondata = json.decode(res.body);
        if (jsondata['status'] == 'ok') {
          setState(() => status_[index] = jsondata['req_status'] ?? 'pending');
          Fluttertoast.showToast(msg: "Request Sent Successfully");
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error sending request");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          // 2. Dark Overlay
          Container(color: Colors.black.withOpacity(0.8)),

          // 3. Content
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFFD2691E)))
                      : id_.isEmpty
                      ? const Center(child: Text("No workers found", style: TextStyle(color: Colors.white54)))
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: id_.length,
                    itemBuilder: (context, index) => _buildWorkerCard(index),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            widget.title,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerCard(int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFD2691E),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name_[index], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(place_[index], style: const TextStyle(color: Colors.orangeAccent, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(Icons.phone, color: Colors.white54, size: 16),
                const SizedBox(width: 8),
                Text(phone_[index], style: const TextStyle(color: Colors.white70)),
              ],
            ),
            const Divider(height: 30, color: Colors.white10),

            // ✅ Modern Button Layout
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _actionButton(
                  icon: Icons.send_rounded,
                  label: "Request",
                  color: const Color(0xFFD2691E),
                  onTap: () => sendRequest(id_[index], index),
                ),
                _actionButton(
                  icon: Icons.rate_review,
                  label: "Feedback",
                  color: Colors.white.withOpacity(0.15),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => MySendReviewPage(workerId: id_[index])));
                  },
                ),
                _actionButton(
                  icon: Icons.visibility,
                  label: "Status",
                  color: Colors.blueGrey,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewRequestStatusPage(workerId: '')));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}



// import 'package:exhaust_ai/User/send%20feedback.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'view_request_status.dart';
// // import 'send_review.dart';   // ✅ feedback page import
//
// class ViewWorker extends StatefulWidget {
//   const ViewWorker({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewWorker> createState() => _ViewWorkerState();
// }
//
// class _ViewWorkerState extends State<ViewWorker> {
//   List<String> id_ = [];
//   List<String> name_ = [];
//   List<String> phone_ = [];
//   List<String> place_ = [];
//   List<String> status_ = [];
//
//   @override
//   void initState() {
//     super.initState();
//     getData();
//   }
//
//   Future<void> getData() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//       String wid = sh.getString('wid') ?? '';
//
//       var res = await http.post(
//         Uri.parse('$urls/myapp/view_nearbyworker/'),
//         body: {'lid': lid, 'wid': wid},
//       );
//
//       if (res.statusCode != 200) return;
//
//       var jsondata = json.decode(res.body);
//       if (!jsondata.containsKey("data")) return;
//
//       var arr = jsondata["data"];
//
//       List<String> id = [];
//       List<String> name = [];
//       List<String> phone = [];
//       List<String> place = [];
//       List<String> status = [];
//
//       for (var i in arr) {
//         id.add(i['id'].toString());
//         name.add(i['name'].toString());
//         phone.add(i['phone'].toString());
//         place.add(i['place'].toString());
//         status.add((i['status'] ?? "none").toString());
//       }
//
//       setState(() {
//         id_ = id;
//         name_ = name;
//         phone_ = phone;
//         place_ = place;
//         status_ = status;
//       });
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error fetching workers");
//     }
//   }
//
//   Future<void> sendRequest(String workerId, int index) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//
//       var res = await http.post(
//         Uri.parse('$urls/myapp/send_request/'),
//         body: {
//           'lid': lid,
//           'wid': workerId,
//         },
//       );
//
//       if (res.statusCode != 200) {
//         Fluttertoast.showToast(msg: "Server Error");
//         return;
//       }
//
//       var jsondata = json.decode(res.body);
//
//       if (jsondata['status'] == 'ok') {
//         String reqStatus = jsondata['req_status'] ?? 'pending';
//
//         setState(() {
//           status_[index] = reqStatus;
//         });
//
//         Fluttertoast.showToast(msg: "Status: $reqStatus");
//       } else {
//         Fluttertoast.showToast(msg: "Failed");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error sending request");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.teal,
//         title: Text(widget.title),
//       ),
//       body: ListView.builder(
//         itemCount: id_.length,
//         itemBuilder: (context, index) {
//           return Card(
//             margin: const EdgeInsets.all(10),
//             color: const Color(0xFFE6F2F5),
//             elevation: 4,
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     name_[index],
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   Text("Phone: ${phone_[index]}"),
//                   Text("Place: ${place_[index]}"),
//                   const SizedBox(height: 10),
//
//                   // ✅ Buttons
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       ElevatedButton.icon(
//                         onPressed: () {
//                           sendRequest(id_[index], index);
//                         },
//                         icon: const Icon(Icons.send, size: 18),
//                         label: const Text("Send Request"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.teal,
//                           foregroundColor: Colors.white,
//                         ),
//                       ),
//
//                       ElevatedButton.icon(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => MySendReviewPage(
//                                 workerId: id_[index],
//                               ),
//                             ),
//                           );
//                         },
//                         icon: const Icon(Icons.rate_review),
//                         label: const Text("Feedback"),
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) =>
//                               const ViewRequestStatusPage(workerId: ''),
//                             ),
//                           );
//                         },
//                         icon: const Icon(Icons.visibility, size: 18),
//                         label: const Text("View Status"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue,
//                           foregroundColor: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
