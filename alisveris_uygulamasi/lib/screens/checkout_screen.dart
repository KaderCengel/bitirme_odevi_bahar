import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  final Product product;

  const CheckoutScreen({super.key, required this.product});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      bool isSuccess = await _apiService.buyProduct(widget.product.id);

      setState(() => _isLoading = false);

      if (isSuccess && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ödeme Başarılı! Ürün satın alındı.'), backgroundColor: Colors.green),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ödeme başarısız oldu veya ürün zaten satılmış!'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Güvenli Ödeme'),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Sipariş Özeti", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Card(
                color: Colors.blue.shade50,
                child: ListTile(
                  title: Text(widget.product.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Kargo Ücreti: Ücretsiz"),
                  trailing: Text("${widget.product.price} ₺", style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),

              Container(
                height: 200,
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(Icons.credit_card, color: Colors.white, size: 40),
                        Text("Sanal Bank", style: TextStyle(color: Colors.white, fontSize: 18, fontStyle: FontStyle.italic)),
                      ],
                    ),
                    Text("**** **** **** ****", style: TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 2)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("İSİM SOYİSİM", style: TextStyle(color: Colors.white70)),
                        Text("AY/YIL", style: TextStyle(color: Colors.white70)),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 30),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Kart Üzerindeki İsim', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                validator: (value) => value!.isEmpty ? 'Bu alan zorunludur' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Kart Numarası', border: OutlineInputBorder(), prefixIcon: Icon(Icons.credit_card)),
                keyboardType: TextInputType.number,
                maxLength: 16,
                validator: (value) => value!.length != 16 ? '16 haneli numarayı girin' : null,
              ),
              const SizedBox(height: 15),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(labelText: 'SKT (AA/YY)', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'Boş olamaz' : null,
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('GÜVENLİ ÖDE (${widget.product.price} ₺)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}