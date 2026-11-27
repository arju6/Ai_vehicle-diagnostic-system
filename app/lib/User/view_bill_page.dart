import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';

class ViewBillPage extends StatefulWidget {
  final String userId;

  const ViewBillPage({super.key, required this.userId});

  @override
  State<ViewBillPage> createState() => _ViewBillPageState();
}

class _ViewBillPageState extends State<ViewBillPage> {
  List<Map<String, dynamic>> bills = [];
  bool isLoading = true;
  String errorMessage = "";

  // Exhaust AI Theme Colors
  static const Color accentOrange = Color(0xFFD2691E);

  @override
  void initState() {
    super.initState();
    fetchBills();
  }

  Future<void> fetchBills() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? "";
      String userId = widget.userId.isEmpty ? (sh.getString('lid') ?? "") : widget.userId;

      if (urls.isEmpty || userId.isEmpty) {
        setState(() {
          isLoading = false;
          errorMessage = "Session error. Please login again.";
        });
        return;
      }

      var response = await http.post(Uri.parse('$urls/myapp/view_bill/'), body: {'id': userId});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData["status"] == "ok") {
          List<Map<String, dynamic>> tempList = [];
          for (var bill in jsonData["data"]) {
            tempList.add({
              "id": bill['id'].toString(),
              "amount": bill['amount'].toString(),
              "status": bill['status'].toString(),
            });
          }
          setState(() {
            bills = tempList;
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = jsonData["message"] ?? "No bills found";
            isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        errorMessage = "Connection Error";
        isLoading = false;
      });
    }
  }

  Future<void> payBill(String billId, String amount) async {
    String? paymentMethod = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.white10)),
          title: const Text("Process Payment", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: accentOrange.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    const Text("TOTAL PAYABLE", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
                    Text("₹$amount", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildPaymentOption(Icons.account_balance_wallet, "UPI Transfer", () => Navigator.of(context).pop("UPI")),
              _buildPaymentOption(Icons.credit_card, "Credit/Debit Card", () => Navigator.of(context).pop("Card")),
              _buildPaymentOption(Icons.payments, "Cash on Service", () => Navigator.of(context).pop("Cash")),
            ],
          ),
        );
      },
    );

    if (paymentMethod == null) return;

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? "";
      String userId = widget.userId.isEmpty ? (sh.getString('lid') ?? "") : widget.userId;

      var response = await http.post(
        Uri.parse('$urls/myapp/pay_bill/'),
        body: {
          'bill_id': billId,
          'user_id': userId,
          'payment_method': paymentMethod,
          'amount': amount,
        },
      );

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData["status"] == "ok") {
          Fluttertoast.showToast(msg: "Payment Successful", backgroundColor: Colors.green);
          fetchBills();
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Payment failed");
    }
  }

  Widget _buildPaymentOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: accentOrange),
      title: Text(title, style: const TextStyle(color: Colors.white70)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white24),
    );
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
          // 2. Translucent Overlay
          Container(color: Colors.black.withOpacity(0.8)),

          // 3. UI Content
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator(color: accentOrange))
                      : errorMessage.isNotEmpty
                      ? _buildErrorState()
                      : _buildBillList(),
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
          const Text(
            "Financial Invoices",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildBillList() {
    return RefreshIndicator(
      onRefresh: fetchBills,
      color: accentOrange,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bills.length,
        itemBuilder: (context, index) {
          final bill = bills[index];
          bool isPaid = bill['status'].toLowerCase() == 'paid';

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isPaid ? Colors.green.withOpacity(0.1) : accentOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.receipt_long,
                    color: isPaid ? Colors.greenAccent : accentOrange,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("BILL ID: ${bill['id']}", style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
                      const SizedBox(height: 4),
                      Text("₹${bill['amount']}", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                isPaid ? _paidBadge() : _payButton(bill),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _paidBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
      child: const Text("PAID", style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _payButton(Map<String, dynamic> bill) {
    return ElevatedButton(
      onPressed: () => payBill(bill['id'], bill['amount']),
      style: ElevatedButton.styleFrom(
        backgroundColor: accentOrange,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Text("PAY NOW", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_outlined, size: 60, color: Colors.white24),
          const SizedBox(height: 16),
          Text(errorMessage, style: const TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
//
// class ViewBillPage extends StatefulWidget {
//   final String userId; // Login ID passed from previous page
//
//   const ViewBillPage({super.key, required this.userId});
//
//   @override
//   State<ViewBillPage> createState() => _ViewBillPageState();
// }
//
// class _ViewBillPageState extends State<ViewBillPage> {
//   List<Map<String, dynamic>> bills = [];
//   bool isLoading = true;
//   String errorMessage = "";
//
//   // Brown theme colors
//   static const Color primaryBrown = Color(0xFF6D4C41);
//   static const Color lightBrown = Color(0xFF8D6E63);
//   static const Color veryLightBrown = Color(0xFFD7CCC8);
//   static const Color backgroundColor = Color(0xFFF5F5F0);
//   static const Color cardBrown = Color(0xFFEFEBE9);
//   static const Color accentBrown = Color(0xFF5D4037);
//
//   @override
//   void initState() {
//     super.initState();
//     fetchBills();
//   }
//
//   Future<void> fetchBills() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = "";
//     });
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? "";
//
//       // Get userId from widget if empty string was passed, fallback to SharedPreferences
//       String userId = widget.userId.isEmpty
//           ? (sh.getString('lid') ?? "")
//           : widget.userId;
//
//       if (urls.isEmpty) {
//         setState(() {
//           isLoading = false;
//           errorMessage = "Server URL not found";
//         });
//         return;
//       }
//
//       if (userId.isEmpty) {
//         setState(() {
//           isLoading = false;
//           errorMessage = "User ID not found. Please login again.";
//         });
//         return;
//       }
//
//       String url = '$urls/myapp/view_bill/';
//       var response = await http.post(Uri.parse(url), body: {'id': userId});
//
//       if (response.statusCode == 200) {
//         var jsonData = json.decode(response.body);
//         if (jsonData["status"] == "ok") {
//           List<Map<String, dynamic>> tempList = [];
//           for (var bill in jsonData["data"]) {
//             tempList.add({
//               "id": bill['id'].toString(),
//               "amount": bill['amount'].toString(),
//               "status": bill['status'].toString(),
//             });
//           }
//
//           setState(() {
//             bills = tempList;
//             isLoading = false;
//           });
//         } else {
//           setState(() {
//             errorMessage = jsonData["message"] ?? "Failed to fetch bills";
//             isLoading = false;
//           });
//           Fluttertoast.showToast(msg: errorMessage, backgroundColor: Colors.red);
//         }
//       } else {
//         setState(() {
//           errorMessage = "Server error: ${response.statusCode}";
//           isLoading = false;
//         });
//         Fluttertoast.showToast(msg: errorMessage, backgroundColor: Colors.red);
//       }
//     } catch (e) {
//       setState(() {
//         errorMessage = e.toString();
//         isLoading = false;
//       });
//       Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
//     }
//   }
//
//   Future<void> payBill(String billId, String amount) async {
//     // Show payment options dialog
//     String? paymentMethod = await showDialog<String>(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: const Text(
//             "Select Payment Method",
//             style: TextStyle(
//               fontWeight: FontWeight.w600,
//               color: accentBrown,
//             ),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: cardBrown,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: veryLightBrown, width: 1),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text(
//                       "Amount: ",
//                       style: TextStyle(fontSize: 16),
//                     ),
//                     Text(
//                       "₹$amount",
//                       style: const TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF558B2F),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),
//               _buildPaymentOption(
//                 icon: Icons.account_balance_wallet,
//                 title: "UPI",
//                 color: primaryBrown,
//                 onTap: () => Navigator.of(context).pop("UPI"),
//               ),
//               const SizedBox(height: 8),
//               _buildPaymentOption(
//                 icon: Icons.credit_card,
//                 title: "Card",
//                 color: lightBrown,
//                 onTap: () => Navigator.of(context).pop("Card"),
//               ),
//               const SizedBox(height: 8),
//               _buildPaymentOption(
//                 icon: Icons.account_balance,
//                 title: "Net Banking",
//                 color: accentBrown,
//                 onTap: () => Navigator.of(context).pop("NetBanking"),
//               ),
//               const SizedBox(height: 8),
//               _buildPaymentOption(
//                 icon: Icons.money,
//                 title: "Cash on Service",
//                 color: const Color(0xFF795548),
//                 onTap: () => Navigator.of(context).pop("Cash"),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(null),
//               style: TextButton.styleFrom(
//                 foregroundColor: primaryBrown,
//               ),
//               child: const Text(
//                 "Cancel",
//                 style: TextStyle(fontWeight: FontWeight.w600),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//
//     if (paymentMethod == null) return;
//
//     // Show loading
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Center(
//         child: CircularProgressIndicator(color: primaryBrown),
//       ),
//     );
//
//     // Process payment
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? "";
//
//       // Get userId from widget or SharedPreferences
//       String userId = widget.userId.isEmpty
//           ? (sh.getString('lid') ?? "")
//           : widget.userId;
//
//       String url = '$urls/myapp/pay_bill/';
//       var response = await http.post(
//         Uri.parse(url),
//         body: {
//           'bill_id': billId,
//           'user_id': userId,
//           'payment_method': paymentMethod,
//           'amount': amount,
//         },
//       );
//
//       // Close loading dialog
//       Navigator.of(context).pop();
//
//       if (response.statusCode == 200) {
//         var jsonData = json.decode(response.body);
//         if (jsonData["status"] == "ok") {
//           // Show success dialog
//           showDialog(
//             context: context,
//             builder: (context) => AlertDialog(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               title: const Row(
//                 children: [
//                   Icon(Icons.check_circle, color: Color(0xFF558B2F), size: 30),
//                   SizedBox(width: 10),
//                   Text(
//                     "Payment Successful!",
//                     style: TextStyle(
//                       fontWeight: FontWeight.w600,
//                       color: accentBrown,
//                     ),
//                   ),
//                 ],
//               ),
//               content: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF1F8E9),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Text(
//                   "Payment of ₹$amount completed via $paymentMethod",
//                   style: TextStyle(color: Colors.brown.shade800),
//                 ),
//               ),
//               actions: [
//                 ElevatedButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF558B2F),
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 24,
//                       vertical: 12,
//                     ),
//                   ),
//                   child: const Text(
//                     "OK",
//                     style: TextStyle(fontWeight: FontWeight.w600),
//                   ),
//                 ),
//               ],
//             ),
//           );
//
//           // Refresh bills list
//           fetchBills();
//         } else {
//           Fluttertoast.showToast(
//             msg: jsonData["message"] ?? "Payment failed",
//             backgroundColor: Colors.red,
//           );
//         }
//       } else {
//         Fluttertoast.showToast(
//           msg: "Server error: ${response.statusCode}",
//           backgroundColor: Colors.red,
//         );
//       }
//     } catch (e) {
//       // Close loading dialog if still open
//       Navigator.of(context).pop();
//
//       Fluttertoast.showToast(
//         msg: "Payment error: $e",
//         backgroundColor: Colors.red,
//       );
//     }
//   }
//
//   Widget _buildPaymentOption({
//     required IconData icon,
//     required String title,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(8),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         decoration: BoxDecoration(
//           color: cardBrown,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: veryLightBrown, width: 1),
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               child: Icon(icon, color: color, size: 24),
//             ),
//             const SizedBox(width: 12),
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.brown.shade800,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       appBar: AppBar(
//         elevation: 0,
//         title: const Text(
//           "My Bills",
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
//             Icon(
//               Icons.error_outline,
//               size: 64,
//               color: lightBrown.withOpacity(0.6),
//             ),
//             const SizedBox(height: 16),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 32),
//               child: Text(
//                 errorMessage,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: Colors.brown.shade700,
//                   fontSize: 16,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: fetchBills,
//               icon: const Icon(Icons.refresh),
//               label: const Text("Retry"),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryBrown,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       )
//           : bills.isEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.receipt_long_outlined,
//               size: 80,
//               color: veryLightBrown,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               "No bills found",
//               style: TextStyle(
//                 fontSize: 18,
//                 color: lightBrown,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               "Your bills will appear here",
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.brown.shade400,
//               ),
//             ),
//           ],
//         ),
//       )
//           : RefreshIndicator(
//         onRefresh: fetchBills,
//         color: primaryBrown,
//         child: ListView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: bills.length,
//           itemBuilder: (context, index) {
//             final bill = bills[index];
//             bool isPaid = bill['status'].toLowerCase() == 'paid';
//
//             return Card(
//               margin: const EdgeInsets.only(bottom: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 side: BorderSide(
//                   color: veryLightBrown.withOpacity(0.3),
//                   width: 1,
//                 ),
//               ),
//               elevation: 3,
//               color: Colors.white,
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Row(
//                   children: [
//                     // Icon Container
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: isPaid
//                             ? const Color(0xFFF1F8E9)
//                             : const Color(0xFFFFF3E0),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(
//                           color: isPaid
//                               ? const Color(0xFF558B2F).withOpacity(0.3)
//                               : const Color(0xFFEF6C00).withOpacity(0.3),
//                           width: 1,
//                         ),
//                       ),
//                       child: Icon(
//                         Icons.receipt_long,
//                         color: isPaid
//                             ? const Color(0xFF558B2F)
//                             : const Color(0xFFEF6C00),
//                         size: 28,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     // Bill Info
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Bill ID: ${bill['id']}",
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.brown.shade900,
//                             ),
//                           ),
//                           const SizedBox(height: 6),
//                           Row(
//                             children: [
//                               Icon(
//                                 Icons.currency_rupee,
//                                 size: 16,
//                                 color: lightBrown,
//                               ),
//                               Text(
//                                 bill['amount'],
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   color: primaryBrown,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     // Status or Pay Button
//                     isPaid
//                         ? Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 8,
//                       ),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFF1F8E9),
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(
//                           color: const Color(0xFF558B2F).withOpacity(0.3),
//                           width: 1.5,
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Icon(
//                             Icons.check_circle,
//                             color: Color(0xFF558B2F),
//                             size: 16,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             bill['status'],
//                             style: const TextStyle(
//                               color: Color(0xFF558B2F),
//                               fontWeight: FontWeight.bold,
//                               fontSize: 13,
//                             ),
//                           ),
//                         ],
//                       ),
//                     )
//                         : ElevatedButton(
//                       onPressed: () => payBill(bill['id'], bill['amount']),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFEF6C00),
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 20,
//                           vertical: 12,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 2,
//                       ),
//                       child: const Text(
//                         "Pay",
//                         style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ),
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