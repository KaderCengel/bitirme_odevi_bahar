import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import 'seller_profile_screen.dart';
import '../services/cart_service.dart';
import '../services/api_service.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'chat_screen.dart';
import 'login_screen.dart';
import 'package:http/http.dart' as http;

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentImageIndex = 0;
  int? _currentUserId;

  bool _isFavorite = false;
  bool _isFavLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _checkIfFavorite();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getInt('userId');
    });

    if (_currentUserId != null && _currentUserId != 0 && _currentUserId != widget.product.userId) {
      try {
        final viewUrl = 'https://localhost:5182/api/productviews/add?userId=$_currentUserId&productId=${widget.product.id}';
        http.post(Uri.parse(viewUrl));
      } catch (e) {
        debugPrint("View kaydedilemedi: $e");
      }
    }
  }

  Future<void> _checkIfFavorite() async {
    List<Product> myFavs = await ApiService().getMyFavorites();
    if (mounted) {
      setState(() {
        _isFavorite = myFavs.any((p) => p.id == widget.product.id);
        _isFavLoading = false;
      });
    }
  }

  Future<void> _toggleFavoriteStatus() async {
    bool? newFavStatus = await ApiService().toggleFavorite(widget.product.id);

    if (newFavStatus != null) {
      setState(() {
        _isFavorite = newFavStatus;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isFavorite ? "Favorilere eklendi!" : "Favorilerden çıkarıldı."),
              duration: const Duration(seconds: 1),
              backgroundColor: _isFavorite ? Colors.green : Colors.redAccent,
            )
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("İşlem başarısız! Lütfen hesabınıza tekrar giriş yapın."),
              backgroundColor: Colors.grey,
            )
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isMyProduct = _currentUserId == widget.product.userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), // <--- Yazı beyaz ve kalın yapıldı
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          if (!isMyProduct)
            _isFavLoading
                ? const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
            )
                : IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.redAccent : Colors.white,
                size: 28,
              ),
              onPressed: _toggleFavoriteStatus,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageGallery(),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${widget.product.price} ₺", style: const TextStyle(fontSize: 28, color: Colors.green, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.product.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Chip(
                      label: Text(widget.product.condition, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      backgroundColor: Colors.blueAccent
                  ),
                  const Divider(height: 30, thickness: 1),
                  const Text("Açıklama", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.product.description, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                  const Divider(height: 30, thickness: 1),

                  _buildSellerCard(isMyProduct),

                  if (widget.product.rating != null) _buildReviewSection(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.product.isSold
          ? _buildSoldProductNotification()
          : isMyProduct
          ? _buildMyProductNotification()
          : _buildActionButtons(),
    );
  }


  Widget _buildImageGallery() {
    if (widget.product.imageUrls.isEmpty) {
      return Container(
        height: 300, width: double.infinity, color: Colors.grey[200],
        child: const Icon(Icons.image_not_supported, size: 100, color: Colors.grey),
      );
    }
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: 300, width: double.infinity,
          child: PageView.builder(
            itemCount: widget.product.imageUrls.length,
            onPageChanged: (index) => setState(() => _currentImageIndex = index),
            itemBuilder: (context, index) => Image.memory(base64Decode(widget.product.imageUrls[index]), fit: BoxFit.cover),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: widget.product.imageUrls.asMap().entries.map((entry) {
            return Container(
              width: 8.0, height: 8.0,
              margin: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(_currentImageIndex == entry.key ? 0.9 : 0.4),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSellerCard(bool isMyProduct) {
    return Container(
      decoration: BoxDecoration(
        color: isMyProduct ? Colors.orange.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isMyProduct ? Colors.orange.shade200 : Colors.blue.shade100),
      ),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
                backgroundColor: isMyProduct ? Colors.orange : Colors.blueAccent,
                child: Icon(isMyProduct ? Icons.star : Icons.person, color: Colors.white)
            ),
            title: Text(
                isMyProduct ? "Sizin İlanınız" : (widget.product.userName ?? "Bilinmeyen Satıcı"),
                style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            subtitle: Text(isMyProduct ? "Bu ilanı siz yayınladınız" : "Satıcı profilini gör"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              if (!isMyProduct) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => SellerProfileScreen(sellerId: widget.product.userId)));
              }
            },
          ),
          if (!isMyProduct) ...[
            const Divider(height: 0),
            TextButton.icon(
              onPressed: () {
                if (_currentUserId == null || _currentUserId == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mesaj göndermek için giriş yapmalısınız.'), backgroundColor: Colors.orange));
                } else {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(
                    receiverId: widget.product.userId,
                    receiverName: widget.product.userName ?? "Satıcı",
                    productId: widget.product.id,
                    receiverProfilePic: "",
                  )));
                }
              },
              icon: const Icon(Icons.chat, color: Colors.blueAccent),
              label: const Text("Satıcıya Mesaj Gönder", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12), minimumSize: const Size(double.infinity, 0)),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildReviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 30, thickness: 1),
        const Text("Alıcı Değerlendirmesi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.amber.shade200)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: List.generate(5, (index) => Icon(index < widget.product.rating! ? Icons.star : Icons.star_border, color: Colors.amber, size: 20))),
              const SizedBox(height: 8),
              Text(widget.product.reviewComment ?? "Yorum bırakılmadı.", style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMyProductNotification() {
    return SafeArea(
      child: Container(
        height: 60,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(10)),
        child: const Center(
          child: Text("Kendi ilanınızı satın alamaz veya sepete ekleyemezsiniz.",
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
      ),
    );
  }
  Widget _buildSoldProductNotification() {
    return SafeArea(
      child: Container(
        height: 60,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
        child: const Center(
          child: Text("Bu ilan satılmıştır ve artık işleme kapalıdır.",
              style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10, offset: const Offset(0, -5))]),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  if (_currentUserId == null || _currentUserId == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sepete eklemek için giriş yapmalısınız.'), backgroundColor: Colors.orange));
                  } else {
                    CartService().addToCart(widget.product);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün sepete eklendi!')));
                  }
                },
                icon: const Icon(Icons.add_shopping_cart, color: Colors.blueAccent),
                label: const Text("Sepete Ekle", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), side: const BorderSide(color: Colors.blueAccent, width: 2)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_currentUserId == null || _currentUserId == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Satın almak için giriş yapmalısınız.'), backgroundColor: Colors.orange));
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => CheckoutScreen(product: widget.product)));
                  }
                },
                icon: const Icon(Icons.flash_on, color: Colors.white),
                label: const Text('Satın Al', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}