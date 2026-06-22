import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  final List<String> _base64Images = [];

  String? _selectedCondition;
  final List<String> _conditionOptions = [
    'Sıfır / Yeni Etiketli',
    'Yeni Gibi',
    'İyi Durumda',
    'Orta / Makul',
    'Yıpranmış / Kusurlu'
  ];

  String? _selectedCategory;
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

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();

    if (source == ImageSource.gallery) {
      final List<XFile> images = await picker.pickMultiImage(
        imageQuality: 30,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (images.isNotEmpty) {
        for (var image in images) {
          final bytes = await image.readAsBytes();
          setState(() {
            _base64Images.add(base64Encode(bytes));
          });
        }
      }
    } else {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 30,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _base64Images.add(base64Encode(bytes));
        });
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blueAccent),
                title: const Text('Galeriden Çoklu Seç'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.green),
                title: const Text('Kameradan Çek'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      bool isSuccess = await _apiService.createProduct(
        _titleController.text,
        _descController.text,
        double.parse(_priceController.text),
        _base64Images,
        _selectedCondition!,
        _selectedCategory!,
      );

      setState(() => _isLoading = false);

      if (isSuccess && mounted) {
        Navigator.pop(context, true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bir hata oluştu!')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni İlan Ver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _base64Images.isEmpty
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Icon(Icons.add_a_photo, size: 50), Text("Fotoğraf Ekle")],
                  )
                      : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _base64Images.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Image.memory(base64Decode(_base64Images[index]), width: 140, height: 150, fit: BoxFit.cover),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red, size: 30),
                              onPressed: () {
                                setState(() => _base64Images.removeAt(index));
                              },
                            )
                          ],
                        ),
                      );
                    },
                  ),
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
                decoration: const InputDecoration(labelText: 'Fiyat (₺)'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Boş bırakılamaz' : null,
              ),
              const SizedBox(height: 10),

              // ÜRÜN DURUMU AÇILIR MENÜSÜ
              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  labelText: 'Ürünün Durumu',
                  prefixIcon: Icon(Icons.info_outline, color: Colors.blueAccent),
                ),
                hint: const Text('Seçiniz', style: TextStyle(color: Colors.grey)),
                validator: (value) => value == null ? 'Lütfen ürünün durumunu seçin' : null,
                items: _conditionOptions.map((String condition) {
                  return DropdownMenuItem<String>(
                    value: condition,
                    child: Text(condition),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCondition = newValue;
                  });
                },
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category, color: Colors.blueAccent),
                ),
                hint: const Text('Kategori Seçiniz', style: TextStyle(color: Colors.grey)),
                validator: (value) => value == null ? 'Lütfen bir kategori seçin' : null,
                items: _categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
              ),

              const SizedBox(height: 30),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('İlanı Yayınla', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}