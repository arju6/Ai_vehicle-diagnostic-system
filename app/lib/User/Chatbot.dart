import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatApp extends StatelessWidget {
  const ChatApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: ChatScreen(),
    );
  }
}

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, String>> _messages = [];
  String baseUrl = "";
  String lid = "";
  bool isTyping = false;

  // Exhaust AI Theme Color
  static const Color accentOrange = Color(0xFFD2691E);

  @override
  void initState() {
    super.initState();
    loadBaseData();
  }

  Future<void> loadBaseData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString('url') ?? "";
    lid = prefs.getString('lid') ?? "";
    loadLocalChats();
    if (baseUrl.isNotEmpty && lid.isNotEmpty) {
      fetchChatHistory();
    }
  }

  Future<void> loadLocalChats() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedChats = prefs.getString("local_chats");
    if (savedChats != null) {
      List decoded = jsonDecode(savedChats);
      setState(() {
        _messages = decoded.map<Map<String, String>>((item) => {
          "role": item["role"].toString(),
          "message": item["message"].toString(),
        }).toList();
      });
      _scrollToBottom();
    }
  }

  Future<void> saveLocalChats() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("local_chats", jsonEncode(_messages));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> fetchChatHistory() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/myapp/chat_history/?lid=$lid'));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        List<Map<String, String>> history = [];
        for (var item in data) {
          history.add({"role": "user", "message": item['question']});
          history.add({"role": "bot", "message": item['answer']});
        }
        setState(() => _messages = history);
        saveLocalChats();
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint("History error: $e");
    }
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "message": message});
      _controller.clear();
      isTyping = true;
    });
    _scrollToBottom();
    saveLocalChats();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/myapp/chatbot_response/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': message, 'lid': lid}),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          _messages.add({"role": "bot", "message": data['response']});
          isTyping = false;
        });
      } else {
        setState(() {
          _messages.add({"role": "bot", "message": "System error. Try again."});
          isTyping = false;
        });
      }
      saveLocalChats();
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add({"role": "bot", "message": "Connection unstable."});
        isTyping = false;
      });
      _scrollToBottom();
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
          // 2. Translucent Overlay
          Container(color: Colors.black.withOpacity(0.85)),

          // 3. Chat UI
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return _buildChatBubble(msg['role'] == 'user', msg['message'] ?? '');
                    },
                  ),
                ),
                if (isTyping)
                  const Padding(
                    padding: EdgeInsets.only(left: 25, bottom: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text("AI is thinking...", style: TextStyle(color: Colors.white38, fontSize: 12, fontStyle: FontStyle.italic)),
                    ),
                  ),
                _buildInputArea(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
          const CircleAvatar(backgroundColor: accentOrange, radius: 18, child: Icon(Icons.smart_toy_outlined, color: Colors.white, size: 20)),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Exhaust AI Assistant", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              Text("Online | Support active", style: TextStyle(color: Colors.greenAccent, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(bool isUser, String message) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? accentOrange : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isUser ? 15 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 15),
          ),
          border: isUser ? null : Border.all(color: Colors.white10),
        ),
        child: Text(
          message,
          style: TextStyle(color: isUser ? Colors.white : Colors.white.withOpacity(0.9), fontSize: 15),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Ask about module maintenance...',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            backgroundColor: accentOrange,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: () => sendMessage(_controller.text),
            ),
          ),
        ],
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const ChatApp());
// }
//
// class ChatApp extends StatelessWidget {
//   const ChatApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: ChatScreen(),
//     );
//   }
// }
//
// class ChatScreen extends StatefulWidget {
//   @override
//   _ChatScreenState createState() => _ChatScreenState();
// }
//
// class _ChatScreenState extends State<ChatScreen> {
//   final TextEditingController _controller = TextEditingController();
//   List<Map<String, String>> _messages = [];
//   String baseUrl = "";
//   String lid = "";
//
//   @override
//   void initState() {
//     super.initState();
//     loadBaseData();
//   }
//
//   // Load URL and lid, then fetch history
//   Future<void> loadBaseData() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//
//     baseUrl = prefs.getString('url') ?? "";
//     lid = prefs.getString('lid') ?? "";
//
//     // Load local saved chats
//     loadLocalChats();
//
//     if (baseUrl.isNotEmpty && lid.isNotEmpty) {
//       fetchChatHistory();
//     }
//   }
//
//   // Load chats from SharedPreferences
//   Future<void> loadLocalChats() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//
//     String? savedChats = prefs.getString("local_chats");
//
//     if (savedChats != null) {
//       List decoded = jsonDecode(savedChats);
//
//       setState(() {
//         _messages = decoded.map<Map<String, String>>((item) {
//           return {
//             "role": item["role"],
//             "message": item["message"],
//           };
//         }).toList();
//       });
//     }
//   }
//
//   // Save chats to SharedPreferences
//   Future<void> saveLocalChats() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     prefs.setString("local_chats", jsonEncode(_messages));
//   }
//
//   // Fetch user-specific chat history from server
//   Future<void> fetchChatHistory() async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/myapp/chat_history/?lid=$lid'),
//       );
//
//       if (response.statusCode == 200) {
//         List data = jsonDecode(response.body);
//
//         List<Map<String, String>> history = [];
//         for (var item in data) {
//           history.add({"role": "user", "message": item['question']});
//           history.add({"role": "bot", "message": item['answer']});
//         }
//
//         setState(() {
//           _messages = history;
//         });
//
//         // Save updated chats locally
//         saveLocalChats();
//       }
//     } catch (e) {
//       print("Chat history error: $e");
//     }
//   }
//
//   // Send new message with user login ID
//   Future<void> sendMessage(String message) async {
//     if (message.trim().isEmpty) return;
//
//     setState(() {
//       _messages.add({"role": "user", "message": message});
//       _controller.clear();
//     });
//
//     // Save user message locally
//     saveLocalChats();
//
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/myapp/chatbot_response/'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'message': message,
//           'lid': lid,
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);
//
//         setState(() {
//           _messages.add({"role": "bot", "message": data['response']});
//         });
//
//         // Save bot response locally
//         saveLocalChats();
//       } else {
//         setState(() {
//           _messages.add({
//             "role": "bot",
//             "message": "Server error: ${response.statusCode}"
//           });
//         });
//
//         saveLocalChats();
//       }
//     } catch (e) {
//       setState(() {
//         _messages.add({"role": "bot", "message": "Connection error."});
//       });
//
//       saveLocalChats();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Chatbot'),
//         backgroundColor: Colors.teal,
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.all(8),
//               itemCount: _messages.length,
//               itemBuilder: (context, index) {
//                 final msg = _messages[index];
//                 final isUser = msg['role'] == 'user';
//
//                 return Align(
//                   alignment:
//                   isUser ? Alignment.centerRight : Alignment.centerLeft,
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(vertical: 5),
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: isUser ? Colors.teal[100] : Colors.grey[300],
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Text(msg['message'] ?? ''),
//                   ),
//                 );
//               },
//             ),
//           ),
//
//           // Message input
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _controller,
//                     decoration: const InputDecoration(
//                       hintText: 'Type a message...',
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.send, color: Colors.teal),
//                   onPressed: () {
//                     if (_controller.text.isNotEmpty) {
//                       sendMessage(_controller.text);
//                     }
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
//
