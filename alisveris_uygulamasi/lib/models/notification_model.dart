class AppNotification {
  final int id;
  final int userId;
  final String title;
  final String message;
  bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? json['Id'],
      userId: json['userId'] ?? json['UserId'],
      title: json['title'] ?? json['Title'],
      message: json['message'] ?? json['Message'],
      isRead: json['isRead'] ?? json['IsRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? json['CreatedAt']),
    );
  }
}