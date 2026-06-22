import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'main_navigation.dart';
import 'my_products_screen.dart';
import 'transaction_list_screen.dart';
import '../services/cart_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  String _userName = "";
  String? _profilePictureBase64;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final profileData = await _apiService.getMyProfileInfo();

    if (profileData != null) {
      setState(() {
        _userName = profileData['fullName'] ?? "Değerli Kullanıcımız";
        _profilePictureBase64 = profileData['profilePictureUrl'];
        _isLoading = false;
      });
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _userName = prefs.getString('userName') ?? "Değerli Kullanıcımız";
        _isLoading = false;
      });
    }
  }

  Future<void> _changeProfilePicture() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blueAccent),
                title: const Text('Galeriden Seç'),
                onTap: () => Navigator.pop(context, ImageSource.gallery)
            ),
            ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blueAccent),
                title: const Text('Kamera ile Çek'),
                onTap: () => Navigator.pop(context, ImageSource.camera)
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 50);
    if (pickedFile == null) return;

    setState(() => _isLoading = true);

    File imageFile = File(pickedFile.path);
    List<int> imageBytes = await imageFile.readAsBytes();
    String base64Image = base64Encode(imageBytes);

    bool success = await _apiService.uploadProfilePicture(base64Image);

    if (success) {
      await _loadUserProfile();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil fotoğrafı güncellendi!")));
    } else {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yükleme başarısız."), backgroundColor: Colors.red));
    }
  }

  _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    CartService().clearCart();

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profilim', style: TextStyle(color: Colors.white),), backgroundColor: Colors.blueAccent, elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.blueAccent.withOpacity(0.1),
                  backgroundImage: (_profilePictureBase64 != null && _profilePictureBase64!.isNotEmpty)
                      ? MemoryImage(base64Decode(_profilePictureBase64!))
                      : null,
                  child: (_profilePictureBase64 == null || _profilePictureBase64!.isEmpty)
                      ? const Icon(Icons.person, size: 60, color: Colors.blueAccent)
                      : null,
                ),
                GestureDetector(
                  onTap: _changeProfilePicture,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text("Hoş Geldin,\n$_userName", textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),

            _buildMenuCard(
              icon: Icons.list_alt,
              title: "Aktif İlanlarım",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MyProductsScreen()));
              },
            ),
            _buildMenuCard(
              icon: Icons.shopping_bag_outlined,
              title: "Aldıklarım",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionListScreen(
                  title: "Aldıklarım",
                  fetchFunction: _apiService.getMyPurchases(),
                )));
              },
            ),
            _buildMenuCard(
              icon: Icons.monetization_on_outlined,
              title: "Sattıklarım",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionListScreen(
                  title: "Sattıklarım",
                  fetchFunction: _apiService.getMySales(),
                )));
              },
            ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.exit_to_app, color: Colors.white),
              label: const Text("Çıkış Yap", style: TextStyle(color: Colors.white, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({required IconData icon, required String title, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: ListTile(
          leading: Icon(icon, color: Colors.blueAccent, size: 28),
          title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}