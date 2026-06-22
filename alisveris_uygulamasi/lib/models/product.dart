class Product {
  final int id;
  final int userId;
  final String title;
  final String description;
  final double price;
  final String condition;
  final List<String> imageUrls;
  final String? userName;
  final int? rating;
  final String? reviewComment;
  final String? category;
  final bool isSold;

  Product({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.price,
    required this.condition,
    required this.imageUrls,
    this.userName,
    this.rating,
    this.reviewComment,
    this.category,
    this.isSold = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      userId: json['userId'] ?? 0,
      title: json['title'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      condition: json['condition'] ?? "Belirtilmemiş",

      imageUrls: json['imageUrl'] != null && json['imageUrl'].toString().isNotEmpty
          ? json['imageUrl'].toString().split('|')
          : [],

      userName: json['userName'] ?? (json['user'] != null
          ? "${json['user']['firstName']} ${json['user']['lastName']}"
          : "Bilinmeyen Satıcı"),

      rating: json['rating'],
      reviewComment: json['reviewComment'],
      category: json['category'] ?? json['Category'] ?? "Diğer",
      isSold: json['buyerId'] != null || json['BuyerId'] != null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'price': price,
      'condition': condition,
      'imageUrl': imageUrls.join('|'),
      'userName': userName,
      'rating': rating,
      'reviewComment': reviewComment,
      'category': category,
      'isSold': isSold,
    };
  }
}