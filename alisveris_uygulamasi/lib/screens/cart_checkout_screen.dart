import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';

class CartCheckoutScreen extends StatefulWidget {
  final List<Product> cartItems;
  final double totalPrice;

  const CartCheckoutScreen({super.key, required this.cartItems, required this.totalPrice});

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      List<int> productIds = widget.cartItems.map((p) => p.id).toList();

      bool isSuccess = await _apiService.buyBulkProducts(productIds);

      setState(() => _isLoading = false);

      if (isSuccess && mounted) {
        CartService().items.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Siparişiniz alındı! Ürünler başarıyla satın alındı.'), backgroundColor: Colors.green),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ödeme başarısız oldu veya ürünlerden biri çoktan satıldı!'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepeti Onayla ve Öde', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Sepet Özeti", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Card(
                color: Colors.blue.shade50,
                child: ListTile(
                  title: Text("${widget.cartItems.length} Adet Ürün", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Kargo Ücreti: Ücretsiz"),
                  trailing: Text("${widget.totalPrice} ₺", style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),

              Container(
                height: 200, width: double.infinity, padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)]),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.credit_card, color: Colors.white, size: 40),
                    Text("**** **** **** ****", style: TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 2)),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                          labelText: 'SKT (AA/YY)',
                          border: OutlineInputBorder()
                      ),
                      validator: (value) => value!.isEmpty ? 'Boş' : null,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        border: OutlineInputBorder(),
                        counterText: "",
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      obscureText: true,
                      validator: (value) => value!.length != 3 ? '3 hane' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: _processPayment,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 55)),
                child: Text('GÜVENLİ ÖDE (${widget.totalPrice} ₺)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}