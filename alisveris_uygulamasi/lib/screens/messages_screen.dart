import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  final VoidCallback? onRefreshBadge;
  const MessagesScreen({super.key, this.onRefreshBadge});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final ApiService _apiService = ApiService();
  int _currentUserId = 0;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getInt('userId') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesajlarım', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _currentUserId == 0
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: Colors.grey),
            SizedBox(height: 15),
            Text("Mesajlarınızı görmek için giriş yapmalısınız.", style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      )
          : FutureBuilder<List<dynamic>>(
        future: _apiService.getMyChats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey),
                  SizedBox(height: 15),
                  Text("Henüz hiç mesajınız yok.", style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            );
          }

          List<dynamic> chats = snapshot.data!;

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              var sohbet = chats[index];
              int otherUserId = 0;
              if (sohbet['sohbetEdilenKullaniciId'] != null) {
                otherUserId = sohbet['sohbetEdilenKullaniciId'];
              } else if (sohbet['SohbetEdilenKullaniciId'] != null) {
                otherUserId = sohbet['SohbetEdilenKullaniciId'];
              }
              String otherUserName = 'Bilinmeyen Kullanıcı';
              if (sohbet['adSoyad'] != null && sohbet['adSoyad'].toString().trim().isNotEmpty) {
                otherUserName = sohbet['adSoyad'].toString().trim();
              } else if (sohbet['AdSoyad'] != null && sohbet['AdSoyad'].toString().trim().isNotEmpty) {
                otherUserName = sohbet['AdSoyad'].toString().trim();
              }
              if (otherUserName == 'Bilinmeyen Kullanıcı' || otherUserName.isEmpty) {
                otherUserName = "Kullanıcı $otherUserId";
              }
              String sonMesaj = '';
              if (sohbet['sonMesaj'] != null) {
                sonMesaj = sohbet['sonMesaj'].toString();
              } else if (sohbet['SonMesaj'] != null) {
                sonMesaj = sohbet['SonMesaj'].toString();
              }
              String? profilFotografi;
              if (sohbet['profilFotografi'] != null && sohbet['profilFotografi'].toString().isNotEmpty) {
                profilFotografi = sohbet['profilFotografi'].toString();
              } else if (sohbet['ProfilFotografi'] != null && sohbet['ProfilFotografi'].toString().isNotEmpty) {
                profilFotografi = sohbet['ProfilFotografi'].toString();
              }
              bool yeniMesajVarMi = false;
              if (sohbet['yeniMesajVarMi'] != null) {
                yeniMesajVarMi = sohbet['yeniMesajVarMi'];
              } else if (sohbet['YeniMesajVarMi'] != null) {
                yeniMesajVarMi = sohbet['YeniMesajVarMi'];
              }

              return Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: (profilFotografi != null && profilFotografi.isNotEmpty)
                          ? MemoryImage(base64Decode(profilFotografi))
                          : null,
                      child: (profilFotografi == null || profilFotografi.isEmpty)
                          ? const Icon(Icons.person, color: Colors.white, size: 30)
                          : null,
                    ),
                    title: Text(
                        otherUserName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: yeniMesajVarMi ? Colors.black : Colors.black87,
                        )
                    ),

                    subtitle: Text(
                      sonMesaj,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: yeniMesajVarMi ? Colors.black : Colors.black54,
                        fontWeight: yeniMesajVarMi ? FontWeight.bold : FontWeight.normal,
                        fontSize: yeniMesajVarMi ? 14.5 : 14.0,
                      ),
                    ),

                    trailing: yeniMesajVarMi
                        ? const Icon(Icons.circle, color: Colors.blueAccent, size: 12)
                        : const Icon(Icons.chevron_right),
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Row(children: [Icon(Icons.delete_sweep, color: Colors.red), SizedBox(width: 10), Text("Sohbeti Sil")]),
                          content: const Text("Bu kişiyle olan tüm mesaj geçmişinizi kalıcı olarak silmek istediğinize emin misiniz?"),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                bool success = await _apiService.deleteConversation(otherUserId);
                                if (success) {
                                  setState(() {});
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sohbet tamamen silindi.'), backgroundColor: Colors.green));
                                  }
                                }
                              },
                              child: const Text("Tümünü Sil", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    },
                    onTap: () async {
                      _apiService.markMessagesAsRead(otherUserId);

                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            receiverId: otherUserId,
                            receiverName: otherUserName,
                            receiverProfilePic: profilFotografi,
                          ),
                        ),
                      );

                      if (context.mounted) {
                        setState((){});

                        if (widget.onRefreshBadge != null) {
                          widget.onRefreshBadge!();
                        }
                      }
                    },
                  ),
                  const Divider(height: 0),
                ],
              );
            },
          );
        },
      ),
    );
  }
}