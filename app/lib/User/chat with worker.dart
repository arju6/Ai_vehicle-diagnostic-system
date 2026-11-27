import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Workerchatpage extends StatefulWidget {
  final String startupId;
  final String startupName;

  const Workerchatpage({
    Key? key,
    required this.startupId,
    required this.startupName,
  }) : super(key: key);

  @override
  _WorkerchatpageState createState() => _WorkerchatpageState();
}

class _WorkerchatpageState extends State<Workerchatpage> with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  List<Map<String, dynamic>> _messages = [];
  String? _userId;
  String? _baseUrl;
  String? _lid;
  bool _isInitialLoading = true;
  bool _isSending = false;

  // Signature Exhaust AI Accent Color
  static const Color accentOrange = Color(0xFFD2691E);

  @override
  void initState() {
    super.initState();
    _initializeSharedPreferences();

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (mounted) {
        await _fetchMessages(isInitial: false);
        return true;
      }
      return false;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _initializeSharedPreferences() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      setState(() {
        _userId = sh.getString('lid') ?? '';
        _baseUrl = sh.getString('url') ?? '';
        _lid = sh.getString('lid') ?? '';
      });
      if (_userId!.isEmpty || _baseUrl!.isEmpty) return;
      await _fetchMessages(isInitial: true);
    } catch (e) {
      _showError('Error initializing telemetry: $e');
    }
  }

  Future<void> _fetchMessages({required bool isInitial}) async {
    if (_userId == null || _baseUrl == null || _lid == null) return;
    if (isInitial) setState(() => _isInitialLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/myapp/Worker_viewchat/'),
        body: {'from_id': _lid, 'to_id': widget.startupId},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() => _messages = List<Map<String, dynamic>>.from(data['data']));
          _scrollToBottom();
        }
      }
    } catch (e) {
      debugPrint('Sync Error: $e');
    } finally {
      if (isInitial) setState(() => _isInitialLoading = false);
    }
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

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _userId == null || _baseUrl == null || _lid == null) return;
    setState(() => _isSending = true);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/myapp/Worker_sendchat/'),
        body: {
          'from_id': _lid,
          'to_id': widget.startupId,
          'message': _messageController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        _messageController.clear();
        await _fetchMessages(isInitial: false);
      }
    } catch (e) {
      _showError('Transmission Failed');
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  String _formatMessageDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    return DateFormat('MMM d, yyyy').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Industrial Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/worker_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 2. Translucent Cinematic Overlay
          Container(color: Colors.black.withOpacity(0.85)),

          // 3. Chat UI
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: _isInitialLoading
                      ? const Center(child: CircularProgressIndicator(color: accentOrange))
                      : _buildMessageList(),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        border: const Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const CircleAvatar(
            backgroundColor: accentOrange,
            radius: 18,
            child: Icon(Icons.business_center, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.startupName.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                const Text("SECURE CHANNEL ACTIVE", style: TextStyle(color: Colors.greenAccent, fontSize: 10, letterSpacing: 0.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _messages.isEmpty ? 1 : _messages.length,
      itemBuilder: (context, index) {
        if (_messages.isEmpty) return const Center(child: Text("NO SYSTEM LOGS", style: TextStyle(color: Colors.white24)));

        final message = _messages[index];
        final isSentByUser = message['from'].toString() == _userId;
        final messageDate = DateTime.parse(message['date']).toLocal();

        bool showDateDivider = index == 0 ||
            messageDate.day != DateTime.parse(_messages[index - 1]['date']).toLocal().day;

        return Column(
          children: [
            if (showDateDivider) _buildDateDivider(messageDate),
            _buildChatBubble(isSentByUser, message['msg'], message['time']),
          ],
        );
      },
    );
  }

  Widget _buildDateDivider(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        _formatMessageDate(date).toUpperCase(),
        style: const TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
      ),
    );
  }

  Widget _buildChatBubble(bool isUser, String msg, String time) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser ? accentOrange : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isUser ? 15 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 15),
          ),
          border: isUser ? null : Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(msg, style: const TextStyle(color: Colors.white, fontSize: 15)),
            const SizedBox(height: 5),
            Text(time, style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Transmit message...',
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
                icon: _isSending
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                onPressed: _isSending ? null : _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}