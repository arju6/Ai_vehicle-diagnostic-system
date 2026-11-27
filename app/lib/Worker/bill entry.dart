import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BillEntryPage extends StatefulWidget {
  final String rid;

  const BillEntryPage({super.key, required this.rid});

  @override
  State<BillEntryPage> createState() => _BillEntryPageState();
}

class _BillEntryPageState extends State<BillEntryPage> {
  TextEditingController amountController = TextEditingController();
  String baseUrl = "";
  List<Map<String, dynamic>> bills = [];
  bool isLoadingBills = false;

  @override
  void initState() {
    super.initState();
    loadBaseUrl();
  }

  Future<void> loadBaseUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      baseUrl = prefs.getString("url") ?? "";
    });
    fetchBills();
  }

  Future<void> fetchBills() async {
    setState(() => isLoadingBills = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String lid = prefs.getString("lid") ?? "";

      var response = await http.post(
        Uri.parse("$baseUrl/myapp/view_bill_worker/"),
        body: {"id": lid, "rid": widget.rid},
      );

      if (response.statusCode == 200) {
        var result = jsonDecode(response.body);
        if (result["status"] == "ok") {
          List<Map<String, dynamic>> tempList = [];
          for (var bill in result["data"]) {
            tempList.add({
              "id": bill['id'].toString(),
              "amount": bill['amount'].toString(),
              "status": bill['status'].toString(),
            });
          }
          setState(() => bills = tempList);
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      setState(() => isLoadingBills = false);
    }
  }

  Future<void> addBill() async {
    String amount = amountController.text.trim();
    if (amount.isEmpty) {
      Fluttertoast.showToast(msg: "Enter amount", gravity: ToastGravity.CENTER);
      return;
    }

    try {
      var response = await http.post(
        Uri.parse("$baseUrl/myapp/bill_entry/"),
        body: {"rid": widget.rid, "amount": amount},
      );

      var result = jsonDecode(response.body);
      if (result["status"] == "ok") {
        Fluttertoast.showToast(msg: "Bill Entry Recorded", backgroundColor: Colors.green);
        amountController.clear();
        fetchBills();
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Connection Error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Worker Image
          Positioned.fill(
            child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover),
          ),
          // Dark Glass Overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(color: Colors.black.withOpacity(0.7)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildInputCard(),
                  const SizedBox(height: 40),
                  _buildListHeader(),
                  const SizedBox(height: 15),
                  _buildBillsList(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        ),
        const Text(
          "Billing Terminal",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("GENERATE NEW BILL",
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 20),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 24),
                decoration: InputDecoration(
                  hintText: "0.00",
                  hintStyle: const TextStyle(color: Colors.white24),
                  prefixIcon: const Icon(Icons.currency_rupee, color: Colors.orangeAccent),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.3),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.orangeAccent, width: 1),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: addBill,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF125262),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 10,
                    shadowColor: const Color(0xFF125262).withOpacity(0.5),
                  ),
                  child: const Text("SUBMIT RECORD",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("TRANSACTION LOGS",
            style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        if (isLoadingBills)
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orangeAccent))
        else
          IconButton(onPressed: fetchBills, icon: const Icon(Icons.sync, color: Colors.white38, size: 20)),
      ],
    );
  }

  Widget _buildBillsList() {
    if (bills.isEmpty && !isLoadingBills) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: const Column(
          children: [
            Icon(Icons.receipt_long, color: Colors.white10, size: 50),
            SizedBox(height: 10),
            Text("No Logs Found", style: TextStyle(color: Colors.white24)),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        final bill = bills[index];
        bool isPaid = bill['status'].toString().toLowerCase() == 'paid';
        Color statusColor = isPaid ? Colors.greenAccent : Colors.orangeAccent;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            title: Text("LOG ID: #${bill['id']}",
                style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
            subtitle: Text("₹ ${bill['amount']}",
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withOpacity(0.4)),
              ),
              child: Text(
                bill['status'].toUpperCase(),
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}




// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class BillEntryPage extends StatefulWidget {
//   final String rid; // request ID
//
//   const BillEntryPage({super.key, required this.rid});
//
//   @override
//   State<BillEntryPage> createState() => _BillEntryPageState();
// }
//
// class _BillEntryPageState extends State<BillEntryPage> {
//   TextEditingController amountController = TextEditingController();
//   String baseUrl = "";
//   List<Map<String, dynamic>> bills = [];
//   bool isLoadingBills = false;
//
//   @override
//   void initState() {
//     super.initState();
//     loadBaseUrl();
//     fetchBills();
//   }
//
//   Future<void> loadBaseUrl() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     setState(() {
//       baseUrl = prefs.getString("url") ?? "";
//     });
//   }
//
//   // ✅ Fetch Bills for particular request
//   Future<void> fetchBills() async {
//     setState(() {
//       isLoadingBills = true;
//     });
//
//     try {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String url = prefs.getString("url") ?? "";
//       String lid = prefs.getString("lid") ?? "";
//
//       var response = await http.post(
//         Uri.parse("$url/myapp/view_bill_worker/"),
//         body: {
//           "id": lid,               // ✅ worker id
//           "rid": widget.rid,       // ✅ request id
//         },
//       );
//
//       if (response.statusCode == 200) {
//         var result = jsonDecode(response.body);
//
//         if (result["status"] == "ok") {
//           List<Map<String, dynamic>> tempList = [];
//
//           for (var bill in result["data"]) {
//             tempList.add({
//               "id": bill['id'].toString(),
//               "amount": bill['amount'].toString(),
//               "status": bill['status'].toString(),
//             });
//           }
//
//           setState(() {
//             bills = tempList;
//             isLoadingBills = false;
//           });
//         } else {
//           setState(() {
//             isLoadingBills = false;
//           });
//         }
//       } else {
//         setState(() {
//           isLoadingBills = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         isLoadingBills = false;
//       });
//       print("Error fetching bills: $e");
//     }
//   }
//
//   // ✅ Add Bill
//   Future<void> addBill() async {
//     String amount = amountController.text.trim();
//
//     if (amount.isEmpty) {
//       Fluttertoast.showToast(msg: "Enter amount");
//       return;
//     }
//
//     try {
//       var response = await http.post(
//         Uri.parse("$baseUrl/myapp/bill_entry/"),
//         body: {
//           "rid": widget.rid,
//           "amount": amount,
//         },
//       );
//
//       if (response.statusCode == 200) {
//         var result = jsonDecode(response.body);
//
//         if (result["status"] == "ok") {
//           Fluttertoast.showToast(
//             msg: "Bill Added Successfully",
//             backgroundColor: Colors.green,
//           );
//           amountController.clear();
//           fetchBills(); // ✅ refresh list
//         } else {
//           Fluttertoast.showToast(
//             msg: result["message"] ?? "Failed to add bill",
//             backgroundColor: Colors.red,
//           );
//         }
//       } else {
//         Fluttertoast.showToast(msg: "Server Error");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Connection Error");
//       print("Error adding bill: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Bill Management"),
//         backgroundColor: Colors.teal,
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(18),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 "Add New Bill",
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               TextField(
//                 controller: amountController,
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   hintText: "Enter Amount",
//                   prefixIcon: const Icon(Icons.currency_rupee),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 15),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: addBill,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.teal,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: const Text(
//                     "Submit Bill",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 30),
//
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     "My Bills",
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: fetchBills,
//                     icon: const Icon(Icons.refresh),
//                   )
//                 ],
//               ),
//
//               const SizedBox(height: 10),
//
//               isLoadingBills
//                   ? const Center(child: CircularProgressIndicator())
//                   : bills.isEmpty
//                   ? Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[200],
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Center(
//                   child: Text("No bills found"),
//                 ),
//               )
//                   : ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: bills.length,
//                 itemBuilder: (context, index) {
//                   final bill = bills[index];
//                   bool isPaid =
//                       bill['status'].toLowerCase() == 'paid';
//
//                   return Card(
//                     margin: const EdgeInsets.only(bottom: 12),
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: ListTile(
//                       leading: CircleAvatar(
//                         backgroundColor: isPaid
//                             ? Colors.green.withOpacity(0.2)
//                             : Colors.orange.withOpacity(0.2),
//                         child: Icon(
//                           Icons.receipt_long,
//                           color: isPaid
//                               ? Colors.green
//                               : Colors.orange,
//                         ),
//                       ),
//                       title: Text(
//                         "Bill ID: ${bill['id']}",
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold),
//                       ),
//                       subtitle: Text(
//                         "Amount: ₹${bill['amount']}",
//                       ),
//                       trailing: Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: isPaid
//                               ? Colors.green.withOpacity(0.2)
//                               : Colors.orange.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           bill['status'],
//                           style: TextStyle(
//                               color: isPaid
//                                   ? Colors.green
//                                   : Colors.orange,
//                               fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//




