import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/api_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _apiService = ApiService();
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    List<AppNotification> fetchedNotifications = await _apiService.getUserNotifications();

    if (mounted) {
      setState(() {
        _notifications = fetchedNotifications;
        _isLoading = false;
      });
    }

    for (var notification in fetchedNotifications) {
      if (!notification.isRead) {
        await _apiService.markNotificationAsRead(notification.id);

        setState(() {
          notification.isRead = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bildirimler", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text("Henüz hiç bildiriminiz yok.", style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            elevation: notification.isRead ? 0 : 2,
            color: notification.isRead ? Colors.white : Colors.blue.shade50,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: notification.isRead ? Colors.grey.shade300 : Colors.blueAccent,
                child: Icon(
                  Icons.notifications,
                  color: notification.isRead ? Colors.grey : Colors.white,
                ),
              ),
              title: Text(notification.title, style: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold)),
              subtitle: Text(notification.message),
            ),
          );
        },
      ),
    );
  }
}