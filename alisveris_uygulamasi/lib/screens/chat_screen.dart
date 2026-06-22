import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import 'dart:convert';

class ChatScreen extends StatefulWidget {
  final int receiverId;
  final String receiverName;
  final int? productId;
  final String? receiverProfilePic;

  const ChatScreen({super.key, required this.receiverId, required this.receiverName, this.productId, required this.receiverProfilePic});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Message> _messages = [];
  int _currentUserId = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserAndMessages();

    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchMessages();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUserAndMessages() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _currentUserId = prefs.getInt('userId') ?? 0;
    await _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    if (_currentUserId == 0) return;

    List<Message> newMessages = await _apiService.getConversation(_currentUserId, widget.receiverId);

    if (mounted && newMessages.length != _messages.length) {
      setState(() {
        _messages = newMessages;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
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
    if (_currentUserId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hata: Mesaj göndermek için giriş yapmalısınız!'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_messageController.text.trim().isEmpty) return;

    String content = _messageController.text.trim();
    _messageController.clear();

    bool isSuccess = await _apiService.sendMessage(
        _currentUserId,
        widget.receiverId,
        content,
        productId: widget.productId
    );

    if (isSuccess) {
      await _fetchMessages();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mesaj gönderilemedi. Sunucu hatası.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              backgroundImage: (widget.receiverProfilePic != null && widget.receiverProfilePic!.isNotEmpty)
                  ? MemoryImage(base64Decode(widget.receiverProfilePic!))
                  : null,
              // Eğer fotoğraf boşsa varsayılan ikon göster
              child: (widget.receiverProfilePic == null || widget.receiverProfilePic!.isEmpty)
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
                widget.receiverName,
                style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
            ),
          ],
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(15),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                  final msg = _messages[index];
                  bool isMe = msg.senderId == _currentUserId;

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: GestureDetector(
                      onLongPress: () {
                        if (isMe) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Mesajı Sil"),
                              content: const Text("Bu mesajı kalıcı olarak silmek istediğinize emin misiniz?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
                                TextButton(
                                  onPressed: () async {
                                    Navigator.pop(context);
                                    bool success = await _apiService.deleteMessage(msg.id);
                                    if (success) {
                                      await _fetchMessages();
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mesaj silindi.'), backgroundColor: Colors.green));
                                    }
                                  },
                                  child: const Text("Sil", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blueAccent : Colors.grey.shade300,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(15),
                            topRight: const Radius.circular(15),
                            bottomLeft: isMe ? const Radius.circular(15) : const Radius.circular(0),
                            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(15),
                          ),
                        ),
                        child: Text(
                          msg.content,
                          style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 16),
                        ),
                      ),
                    ),
                  );
              }
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: "Bir mesaj yazın...",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.grey.shade200,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.blueAccent,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}