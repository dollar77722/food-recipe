import 'package:flutter/material.dart';
import './customer_home_screen.dart';
import './favorites_screen.dart';
import './profile_screen.dart';

class CustomerTabsScreen extends StatefulWidget {
  static const routeName = '/customer-tabs';
  const CustomerTabsScreen({super.key});

  @override
  State<CustomerTabsScreen> createState() => _CustomerTabsScreenState();
}

class _CustomerTabsScreenState extends State<CustomerTabsScreen> {
  late List<Map<String, Object>> _pages;
  int _selectedPageIndex = 0;

  @override
  void initState() {
    _pages = [
      {'page': const CustomerHomeScreen(), 'title': 'Home'},
      {'page': const FavoritesScreen(), 'title': 'Favorites'},
      {'page': const ProfileScreen(), 'title': 'Profile'},
    ];
    super.initState();
  }

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We don't need AppBar here If each screen has one or if we want a global one.
      // CustomerHomeScreen has an AppBar. Favorites/Profile don't yet.
      // Let's rely on child screens or put one here.
      // Actually CustomerHomeScreen has AppBar with Logout.
      // Let's remove AppBar from CustomerHomeScreen and put it here if consistent, OR keep simpler structure.
      // If we use nested Scaffold body, that's fine.
      body: _pages[_selectedPageIndex]['page'] as Widget,
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        backgroundColor: Colors.white,
        unselectedItemColor: Colors.grey,
        selectedItemColor: const Color.fromARGB(255, 225, 137, 5), // Dark Blue
        showSelectedLabels: true,
        showUnselectedLabels: true,
        currentIndex: _selectedPageIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Person',
          ),
        ],
      ),
    );
  }
}
