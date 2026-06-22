import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../services/api_service.dart';
import 'add_product_screen.dart';
import 'product_detail_screen.dart';
import '../services/cart_service.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import 'package:alisveris_uygulamasi/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  String _selectedCategory = 'Tümü';
  int _unreadNotificationCount = 0;
  int? _currentUserId;

  final List<String> _categories = [
    'Tümü',
    'Elektronik & Cep Telefonu',
    'Bilgisayar & Tablet',
    'Giyim & Ayakkabı',
    'Takı, Saat & Aksesuar',
    'Ev, Mobilya & Dekorasyon',
    'Kitap, Film & Müzik',
    'Hobi & Oyuncak',
    'Spor & Outdoor',
    'Oto Yedek Parça & Aksesuar',
    'Anne & Bebek',
    'Kozmetik & Kişisel Bakım',
    'Diğer'
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUnreadNotifications();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getInt('userId');
    });
  }

  Future<void> _loadUnreadNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('userId');

    if (userId != null && userId != 0) {
      var notifications = await _apiService.getUserNotifications();
      if (mounted) {
        setState(() {
          _unreadNotificationCount = notifications.where((n) => !n.isRead).length;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keşfet', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _unreadNotificationCount > 0,
              label: Text(_unreadNotificationCount.toString(), style: const TextStyle(color: Colors.white)),
              child: const Icon(Icons.notifications, color: Colors.white),
            ),
            onPressed: () async {
              if (_currentUserId == null || _currentUserId == 0) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bildirimleri görmek için giriş yapmalısınız.'), backgroundColor: Colors.orange)
                  );
                }
              } else {
                if (context.mounted) {
                  await Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                  _loadUnreadNotifications();
                }
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => setState(() {}),
              child: FutureBuilder<List<Product>>(
                future: _apiService.getPersonalizedFeed(_currentUserId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return _buildErrorWidget(snapshot.error.toString());
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("Henüz hiç ilan yok."));
                  }

                  List<Product> displayedProducts = _selectedCategory == 'Tümü'
                      ? snapshot.data!
                      : snapshot.data!.where((p) => p.category == _selectedCategory).toList();

                  if (displayedProducts.isEmpty) {
                    return _buildNoResultWidget();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: displayedProducts.length,
                    itemBuilder: (context, index) {
                      Product product = displayedProducts[index];
                      return _buildProductCard(product);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (_currentUserId == null || _currentUserId == 0) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('İlan verebilmek için giriş yapmalısınız.'), backgroundColor: Colors.orange)
              );
              Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            }
          } else {
            if (context.mounted) {
              final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductScreen()));
              if (result == true) setState(() {});
            }
          }
        },
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("İlan Ver", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 60,
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          bool isSelected = _categories[index] == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(_categories[index]),
              selected: isSelected,
              selectedColor: Colors.blueAccent,
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
              onSelected: (selected) => setState(() => _selectedCategory = _categories[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: product.imageUrls.isNotEmpty
              ? Image.memory(base64Decode(product.imageUrls[0]), width: 70, height: 70, fit: BoxFit.cover)
              : Container(width: 70, height: 70, color: Colors.grey.shade200, child: const Icon(Icons.image)),
        ),
        title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            "Satıcı: ${product.userName}\nDurum: ${product.condition}",
            style: const TextStyle(fontSize: 13),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("${product.price} ₺", style: const TextStyle(color: Colors.green, fontSize: 17, fontWeight: FontWeight.bold)),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)));
          setState(() {});
        },
      ),
    );
  }

  Widget _buildNoResultWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text("$_selectedCategory kategorisinde ilan bulunamadı.", style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 60, color: Colors.redAccent),
            const SizedBox(height: 10),
            Text("Veriler yüklenemedi: $error", textAlign: TextAlign.center),
            ElevatedButton(onPressed: () => setState(() {}), child: const Text("Tekrar Dene")),
          ],
        ),
      ),
    );
  }
}


