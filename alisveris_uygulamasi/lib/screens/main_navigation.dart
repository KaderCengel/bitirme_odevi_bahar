import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'cart_screen.dart';
import 'messages_screen.dart';
import 'favorites_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final ApiService _apiService = ApiService();
  int _selectedIndex = 0;
  int _unreadMessageCount = 0;

  Widget _accountScreen = const Center(child: CircularProgressIndicator());

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    _loadUnreadMessages();
  }

  _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('userId');

    setState(() {
      _accountScreen = userId != null ? const ProfileScreen() : const LoginScreen();
    });
  }

  Future<void> _loadUnreadMessages() async {
    int count = await _apiService.getUnreadMessageCount();
    if (mounted) {
      setState(() {
        _unreadMessageCount = count;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const HomeScreen(),
      const CartScreen(),
      const FavoritesScreen(),
      MessagesScreen(onRefreshBadge: _loadUnreadMessages),
      _accountScreen,
    ];

    return Scaffold(
      body: screens[_selectedIndex],

      bottomNavigationBar: ListenableBuilder(
          listenable: CartService(),
          builder: (context, child) {
            return BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
                _loadUnreadMessages();
              },
              selectedItemColor: Colors.blueAccent,
              unselectedItemColor: Colors.grey,
              items: [
                const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'İlanlar'),

                BottomNavigationBarItem(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.shopping_cart),
                      if (CartService().items.isNotEmpty)
                        Positioned(
                          right: -6, top: -6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            child: Text(
                              '${CartService().items.length}',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: 'Sepetim',
                ),

                const BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favoriler'),

                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: _unreadMessageCount > 0,
                    label: Text(
                      _unreadMessageCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                    child: const Icon(Icons.chat_outlined),
                  ),
                  activeIcon: Badge(
                    isLabelVisible: _unreadMessageCount > 0,
                    label: Text(
                      _unreadMessageCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                    child: const Icon(Icons.chat),
                  ),
                  label: 'Mesajlar',
                ),

                const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Hesabım'),
              ],
            );
          }
      ),
    );
  }
}