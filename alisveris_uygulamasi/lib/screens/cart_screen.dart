import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/cart_service.dart';
import 'cart_checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cart = CartService();

  void _tryCheckout() {
    if (_cart.items.isEmpty) return;

    if (_cart.hasMultipleSellers()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(children: [Icon(Icons.warning, color: Colors.red), SizedBox(width: 10), Text("Uyarı")]),
          content: const Text("Sepetinizde farklı satıcılara ait ilanlar bulunuyor. Lütfen tek seferde yalnızca bir satıcının ürünlerini satın alacak şekilde sepetinizi düzenleyin."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tamam, Düzenleyeceğim")),
          ],
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartCheckoutScreen(
            cartItems: _cart.items,
            totalPrice: _cart.totalPrice
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepetim', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _cart.items.isEmpty
          ? const Center(child: Text("Sepetiniz şu an boş.", style: TextStyle(fontSize: 18, color: Colors.grey)))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _cart.items.length,
              itemBuilder: (context, index) {
                var product = _cart.items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    leading: product.imageUrls.isNotEmpty
                        ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          base64Decode(product.imageUrls[0]),
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                        ))
                        : const CircleAvatar(backgroundColor: Colors.grey, child: Icon(Icons.image, color: Colors.white)),
                    title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold)),

                    subtitle: Text(
                        "Satıcı: ${product.userName ?? 'Bilinmeyen Satıcı'}",
                        style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13)
                    ),

                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        setState(() {
                          _cart.removeFromCart(product.id);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("${product.title} sepetten çıkarıldı."), duration: const Duration(seconds: 1)),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10, offset: const Offset(0, -5))],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Toplam Tutar", style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Text("${_cart.totalPrice.toStringAsFixed(2)} ₺", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: _tryCheckout,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    child: const Text("Satın Al", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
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