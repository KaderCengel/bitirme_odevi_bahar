class Message {
  final int id;
  final int senderId;
  final int receiverId;
  final int? productId;
  final String content;
  final DateTime sentAt;
  final Map<String, dynamic>? sender;
  final Map<String, dynamic>? receiver;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.productId,
    required this.content,
    required this.sentAt,
    this.sender,
    this.receiver,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? 0,
      senderId: json['senderId'] ?? 0,
      receiverId: json['receiverId'] ?? 0,
      productId: json['productId'],
      content: json['content'] ?? '',
      sentAt: DateTime.parse(json['sentAt'] ?? DateTime.now().toIso8601String()),
      sender: json['sender'],
      receiver: json['receiver'],
    );
  }
}