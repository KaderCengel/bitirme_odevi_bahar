import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/product.dart';
import 'product_detail_screen.dart';

class TransactionListScreen extends StatelessWidget {
  final String title;
  final Future<List<Product>> fetchFunction;

  const TransactionListScreen({super.key, required this.title, required this.fetchFunction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, style: TextStyle(color:Colors.white)), backgroundColor: Colors.blueAccent),
      body: FutureBuilder<List<Product>>(
        future: fetchFunction,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Burada henüz bir işlem yok.", style: TextStyle(color: Colors.grey.shade600, fontSize: 16)));
          }

          List<Product> products = snapshot.data!;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              Product product = products[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: product.imageUrls.isNotEmpty
                      ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(base64Decode(product.imageUrls[0]), width: 50, height: 50, fit: BoxFit.cover))
                      : const Icon(Icons.image, size: 50, color: Colors.grey),
                  title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(title == "Aldıklarım" ? "Satıcı: ${product.userName}" : "Durum: Satıldı"),
                  trailing: Text("${product.price} ₺", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15)),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}