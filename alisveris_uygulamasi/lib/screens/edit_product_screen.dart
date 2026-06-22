import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _priceController;

  late String _selectedCondition;
  late String _selectedCategory;
  bool _isLoading = false;

  final List<String> _conditionOptions = [
    'Sıfır / Yeni Etiketli',
    'Yeni Gibi',
    'İyi Durumda',
    'Orta / Makul',
    'Yıpranmış / Kusurlu'
  ];

  final List<String> _categories = [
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

    _titleController = TextEditingController(text: widget.product.title);
    _descController = TextEditingController(text: widget.product.description);
    _priceController = TextEditingController(text: widget.product.price.toString());

    _selectedCondition = widget.product.condition;
    if (!_conditionOptions.contains(_selectedCondition)) {
      _conditionOptions.add(_selectedCondition);
    }

    _selectedCategory = widget.product.category ?? 'Diğer';
    if (!_categories.contains(_selectedCategory)) {
      _categories.add(_selectedCategory);
    }
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      bool success = await _apiService.updateProduct(
        widget.product.id,
        _titleController.text,
        _descController.text,
        double.parse(_priceController.text),
        _selectedCondition,
        _selectedCategory,
      );

      setState(() => _isLoading = false);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İlan başarıyla güncellendi!')));
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Güncelleme başarısız oldu.'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İlanı Düzenle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue.shade300),
                    const SizedBox(width: 10),
                    const Expanded(child: Text("Not: İlan fotoğraflarını güvenlik gereği düzenleme ekranından değiştiremezsiniz.", style: TextStyle(color: Colors.blueGrey))),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'İlan Başlığı'),
                validator: (value) => value!.isEmpty ? 'Boş bırakılamaz' : null,
              ),

              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Açıklama'),
                validator: (value) => value!.isEmpty ? 'Boş bırakılamaz' : null,
              ),

              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Fiyat (₺)'),
                validator: (value) => value!.isEmpty ? 'Boş bırakılamaz' : null,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  labelText: 'Ürünün Durumu',
                  prefixIcon: Icon(Icons.info_outline, color: Colors.blueAccent),
                ),
                validator: (value) => value == null ? 'Lütfen ürünün durumunu seçin' : null,
                items: _conditionOptions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCondition = val!),
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category, color: Colors.blueAccent),
                ),
                validator: (value) => value == null ? 'Lütfen bir kategori seçin' : null,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _updateProduct,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    minimumSize: const Size(double.infinity, 50)
                ),
                child: const Text('Değişiklikleri Kaydet', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}