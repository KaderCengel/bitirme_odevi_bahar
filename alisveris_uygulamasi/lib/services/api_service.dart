import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';
import '../models/notification_model.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5182/api';

  Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Products'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        List<Product> products = body.map((dynamic item) => Product.fromJson(item)).toList();
        return products;
      } else {
        throw "Veriler çekilemedi. Hata Kodu: ${response.statusCode}";
      }
    } catch (e) {
      throw "Bağlantı hatası: $e";
    }
  }

  Future<bool> createProduct(String title, String description, double price, List<String> imageUrls, String condition, String category) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 1;

      String combinedImages = imageUrls.join('|');

      final response = await http.post(
        Uri.parse('$baseUrl/Products'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "id": 0,
          "title": title,
          "description": description,
          "price": price,
          "status": 1,
          "createdAt": DateTime.now().toIso8601String(),
          "userId": currentUserId,
          "imageUrl": combinedImages,
          "condition": condition,
          "category": category
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Auth/login'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<bool> register(String firstName, String lastName, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Auth/register'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "firstName": firstName,
          "lastName": lastName,
          "email": email,
          "passwordHash": password,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<Product>> getMyProducts() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      List<Product> allProducts = await getProducts();

      return allProducts.where((product) => product.userId == currentUserId).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getSellerProfile(int sellerId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Users/$sellerId/profile'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<bool> buyProduct(int productId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.post(
        Uri.parse('$baseUrl/Products/$productId/buy'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode(currentUserId),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> buyBulkProducts(List<int> productIds) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.post(
        Uri.parse('$baseUrl/Products/buy-bulk'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "buyerId": currentUserId,
          "productIds": productIds
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<Message>> getConversation(int user1Id, int user2Id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Messages/conversation?user1Id=$user1Id&user2Id=$user2Id'));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Message.fromJson(json)).toList();
      }
    } catch (e) {
      return [];
    }
    return [];
  }

  Future<bool> sendMessage(int senderId, int receiverId, String content, {int? productId}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Messages'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "senderId": senderId,
          "receiverId": receiverId,
          "productId": productId,
          "content": content
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>> getMyChats() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('userId');

    if (userId == null || userId == 0) return [];

    final response = await http.get(Uri.parse('$baseUrl/messages/mychats/$userId'))
        .timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw Exception("Sunucuya bağlanırken zaman aşımına uğradı. Backend kapalı olabilir."),
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data;
    } else {
      throw Exception('Sohbetler yüklenemedi');
    }
  }

  Future<bool> deleteMessage(int messageId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/Messages/$messageId'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteConversation(int otherUserId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.delete(
          Uri.parse('$baseUrl/Messages/conversation?user1Id=$currentUserId&user2Id=$otherUserId')
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getMyProfileInfo() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.get(Uri.parse('$baseUrl/Users/$currentUserId/profile'));

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      }
    } catch (e) {
      print("Profil bilgisi çekme hatası: $e");
    }
    return null;
  }

  Future<bool> uploadProfilePicture(String base64Image) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.post(
        Uri.parse('$baseUrl/Users/$currentUserId/upload-profile-picture'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "base64Image": base64Image
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Fotoğraf yükleme hatası: $e");
      return false;
    }
  }

  Future<List<Product>> getMyPurchases() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.get(Uri.parse('$baseUrl/Products/purchases/$currentUserId'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      }
    } catch (e) {
      print("Aldıklarım çekilemedi: $e");
    }
    return [];
  }

  Future<List<Product>> getMySales() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.get(Uri.parse('$baseUrl/Products/sales/$currentUserId'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      }
    } catch (e) {
      print("Sattıklarım çekilemedi: $e");
    }
    return [];
  }

  Future<bool> deleteProduct(int productId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/Products/$productId'));
      return response.statusCode == 200;
    } catch (e) {
      print("Silme hatası: $e");
      return false;
    }
  }

  Future<bool> updateProduct(int productId, String title, String description, double price, String condition, String category) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/Products/$productId'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "id": productId,
          "title": title,
          "description": description,
          "price": price,
          "condition": condition,
          "category": category,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Güncelleme hatası: $e");
      return false;
    }
  }

  Future<bool?> toggleFavorite(int productId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      if (currentUserId == 0) {
        print("HATA: Kullanıcı girişi yapılmamış, favoriye eklenemez!");
        return null;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/Favorites/toggle'),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "userId": currentUserId,
          "productId": productId
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data['isFavorite'] ?? data['IsFavorite'];
      } else {
        print("Backend Hatası: Kod ${response.statusCode} - Detay: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Favori işlem hatası (Flutter): $e");
      return null;
    }
  }

  Future<List<Product>> getMyFavorites() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('userId') ?? 0;

      final response = await http.get(Uri.parse('$baseUrl/Favorites/$currentUserId'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      }
    } catch (e) {
      print("Favorileri çekerken hata: $e");
    }
    return [];
  }

  Future<List<AppNotification>> getUserNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int currentUserId = prefs.getInt('userId') ?? 0;

    if (currentUserId == 0) return [];

    try {
      final response = await http.get(Uri.parse('$baseUrl/Notifications/$currentUserId'));

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => AppNotification.fromJson(json)).toList();
      }
    } catch (e) {
      print("Bildirimleri çekerken hata: $e");
    }
    return [];
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    try {
      await http.put(Uri.parse('$baseUrl/Notifications/markAsRead/$notificationId'));
    } catch (e) {
      print("Bildirim okundu işaretlenirken hata: $e");
    }
  }

  Future<List<Product>> getPersonalizedFeed(int? userId) async {
    if (userId == null || userId == 0) {
      return await getProducts();
    }

    final response = await http.get(Uri.parse('$baseUrl/recommendations/$userId'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      return await getProducts();
    }
  }

  Future<int> getUnreadMessageCount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('userId');
    if (userId == null || userId == 0) return 0;

    try {
      final response = await http.get(Uri.parse('$baseUrl/messages/unread-count/$userId'));

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        return data['unreadCount'] ?? 0;
      }
    } catch (e) {
      print("Okunmamış mesaj sayısı hatası: $e");
    }
    return 0;
  }

  Future<void> markMessagesAsRead(int otherUserId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? myId = prefs.getInt('userId');
    if (myId == null || myId == 0) return;

    try {
      await http.post(Uri.parse('$baseUrl/messages/mark-as-read/$otherUserId/$myId'));
    } catch (e) {
      print("Okundu işaretleme hatası: $e");
    }
  }
}