import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'dart:convert';

class SellerProfileScreen extends StatefulWidget {
  final int sellerId;

  const SellerProfileScreen({super.key, required this.sellerId});

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Satıcı Profili', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _apiService.getSellerProfile(widget.sellerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Satıcı bilgileri yüklenemedi."));
          }

          var profile = snapshot.data!;
          List activeProducts = profile['activeProducts'] ?? [];
          List soldProducts = profile['soldProducts'] ?? [];

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.blue.shade50,
                  child: Column(
                    children: [
                      const CircleAvatar(radius: 40, backgroundColor: Colors.blueAccent, child: Icon(Icons.person, size: 40, color: Colors.white)),
                      const SizedBox(height: 10),
                      Text(profile['fullName'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 28),
                          const SizedBox(width: 5),
                          Text("${profile['averageRating']}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 5),
                          Text("(${profile['reviewCount']} Değerlendirme)", style: const TextStyle(color: Colors.grey, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),

                const TabBar(
                  labelColor: Colors.blueAccent,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.blueAccent,
                  tabs: [
                    Tab(icon: Icon(Icons.storefront), text: "Aktif İlanlar"),
                    Tab(icon: Icon(Icons.rate_review), text: "Değerlendirmeler"),
                  ],
                ),

                Expanded(
                  child: TabBarView(
                    children: [
                      activeProducts.isEmpty
                          ? const Center(child: Text("Şu an aktif ilanı yok."))
                          : ListView.builder(
                        itemCount: activeProducts.length,
                        itemBuilder: (context, index) {
                          var product = activeProducts[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            child: ListTile(
                              leading: (product['imageUrl'] ?? product['ImageUrl']) != null && (product['imageUrl'] ?? product['ImageUrl']).toString().isNotEmpty
                                  ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(
                                  base64Decode((product['imageUrl'] ?? product['ImageUrl']).toString().split('|')[0]),
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              )
                                  : Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.image, color: Colors.grey),
                              ),

                              title: Text(
                                  product['title'] ?? product['Title'] ?? "İsimsiz İlan",
                                  style: const TextStyle(fontWeight: FontWeight.bold)
                              ),

                              subtitle: Text(product['condition'] ?? product['Condition'] ?? "Belirtilmemiş"),

                              trailing: Text(
                                  "${product['price'] ?? product['Price']} ₺",
                                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)
                              ),
                            ),
                          );
                        },
                      ),

                      soldProducts.isEmpty
                          ? const Center(child: Text("Henüz değerlendirme almamış."))
                          : ListView.builder(
                        itemCount: soldProducts.length,
                        itemBuilder: (context, index) {
                          var review = soldProducts[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            color: Colors.amber.shade50,
                            child: ListTile(
                              title: Row(
                                children: [
                                  ...List.generate(5, (starIndex) {
                                    return Icon(
                                      starIndex < review['rating'] ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                      size: 18,
                                    );
                                  }),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(review['reviewComment'] != null ? '"${review['reviewComment']}"' : "Yorum yapılmamış.", style: const TextStyle(fontStyle: FontStyle.italic)),
                              ),
                              trailing: const Icon(Icons.check_circle, color: Colors.green),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}