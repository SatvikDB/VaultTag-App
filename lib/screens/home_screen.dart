import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/nft_provider.dart';
import '../providers/order_provider.dart';
import 'my_nfts_screen.dart';
import 'scan_nfc_screen.dart';
import 'profile_screen.dart';
import 'mint_nft_screen.dart';
import 'marketplace_screen.dart';
import 'my_orders_screen.dart';
import 'admin/program_nfc_screen.dart';
import 'admin/nfc_inspector_screen.dart';
import 'admin/dashboard_screen.dart';
import 'admin/orders_screen.dart';
import 'user/dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;
    final role = user?['role']?.toString().toLowerCase() ?? 'buyer';

    // Screens per role
    final List<Widget> buyerScreens = [
      const BuyerDashboardScreen(),
      const MarketplaceScreen(),
      const MyNFTsScreen(),
      const MyOrdersScreen(),
      const ProfileScreen(),
    ];

    final List<Widget> adminScreens = [
      const AdminDashboardScreen(),
      const ProgramNFCScreen(),
      const AdminOrdersScreen(),
      const NFCInspectorScreen(),
      const ProfileScreen(),
    ];

    final List<Widget> sellerScreens = [
      const AdminDashboardScreen(), // Shared stats for now
      const MintNFTScreen(),
      const AdminOrdersScreen(),
      const ProfileScreen(),
    ];

    List<Widget> screens = buyerScreens;
    if (role == 'superadmin' || role == 'admin') {
      screens = adminScreens;
    } else if (role == 'seller') {
      screens = sellerScreens;
    }
    
    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    final isStaff = role == 'superadmin' || role == 'admin' || role == 'seller';
    // Logic for FAB visibility
    bool showFab = false;
    if (isStaff) {
      if ((role == 'seller' && _selectedIndex == 1) || 
          ((role == 'admin' || role == 'superadmin') && _selectedIndex == 1)) {
        showFab = true;
      }
    }

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          
          // Trigger refresh for certain screens when tapped
          final auth = Provider.of<AuthProvider>(context, listen: false);
          if (auth.token != null) {
            if (role == 'buyer') {
              if (index == 0) Provider.of<NFTProvider>(context, listen: false).fetchMyNfts(auth.token!);
              if (index == 2) Provider.of<NFTProvider>(context, listen: false).fetchMyNfts(auth.token!);
              if (index == 3) Provider.of<OrderProvider>(context, listen: false).fetchMyOrders(auth.token!);
            } else {
              if (index == 0) Provider.of<NFTProvider>(context, listen: false).fetchStats(auth.token!);
              if (index == 2) Provider.of<OrderProvider>(context, listen: false).fetchAllOrders(auth.token!);
            }
          }
        },
        selectedItemColor: _getRoleColor(role),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        items: _buildNavBarItems(role),
      ),
      floatingActionButton: showFab
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MintNFTScreen()),
                );
              },
              backgroundColor: _getRoleColor(role),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'superadmin': return const Color(0xFFFFB932);
      case 'admin': return const Color(0xFFA855F7);
      case 'seller': return const Color(0xFF5B8DEF);
      default: return const Color(0xFF00D4AA);
    }
  }

  List<BottomNavigationBarItem> _buildNavBarItems(String role) {
    if (role == 'superadmin' || role == 'admin') {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Stats'),
        BottomNavigationBarItem(icon: Icon(Icons.nfc_outlined), activeIcon: Icon(Icons.nfc), label: 'Program'),
        BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Orders'),
        BottomNavigationBarItem(icon: Icon(Icons.radar), activeIcon: Icon(Icons.radar), label: 'Inspect'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
      ];
    } else if (role == 'seller') {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics), label: 'Stats'),
        BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), activeIcon: Icon(Icons.add_circle), label: 'Mint'),
        BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'Orders'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
      ];
    } else {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Dash'),
        BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), activeIcon: Icon(Icons.shopping_bag), label: 'Shop'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet), label: 'Vault'),
        BottomNavigationBarItem(icon: Icon(Icons.history_outlined), activeIcon: Icon(Icons.history), label: 'Orders'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
      ];
    }
  }
}
