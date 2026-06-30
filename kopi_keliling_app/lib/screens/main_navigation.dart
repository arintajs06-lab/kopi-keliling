import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/screens/admin_drivers_screen.dart';
import 'package:kopi_keliling_app/screens/admin_stock_screen.dart';
import 'package:kopi_keliling_app/screens/home_screen.dart';
import 'package:kopi_keliling_app/screens/order_screen.dart';
import 'package:kopi_keliling_app/screens/report_screen.dart';
import 'package:kopi_keliling_app/screens/route_screen.dart';
import 'package:kopi_keliling_app/screens/stock_screen.dart';
import 'package:kopi_keliling_app/store/app_store.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({
    super.key,
    required this.store,
    required this.onLogout,
  });

  final AppStore store;
  final VoidCallback onLogout;

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  bool get _isAdmin => widget.store.currentUser?.isAdmin == true;

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final destinations = _isAdmin ? _adminDestinations : _driverDestinations;

    return Scaffold(
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) => _buildPage(_currentIndex),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex.clamp(0, destinations.length - 1),
        onDestinationSelected: (value) => setState(() => _currentIndex = value),
        destinations: destinations,
      ),
    );
  }

  Widget _buildPage(int index) {
    if (_isAdmin) {
      switch (index) {
        case 0:
          return HomeScreen(
            store: widget.store,
            onLogout: widget.onLogout,
            onNavigateToTab: _goToTab,
          );
        case 1:
          return AdminStockScreen(store: widget.store);
        case 2:
          return AdminDriversScreen(store: widget.store);
        case 3:
          return ReportScreen(store: widget.store);
        default:
          return HomeScreen(
            store: widget.store,
            onLogout: widget.onLogout,
            onNavigateToTab: _goToTab,
          );
      }
    }

    switch (index) {
      case 0:
        return HomeScreen(
          store: widget.store,
          onLogout: widget.onLogout,
          onNavigateToTab: _goToTab,
        );
      case 1:
        return OrderScreen(store: widget.store);
      case 2:
        return StockScreen(store: widget.store);
      case 3:
        return RouteScreen(store: widget.store);
      case 4:
        return ReportScreen(store: widget.store);
      default:
        return HomeScreen(
          store: widget.store,
          onLogout: widget.onLogout,
          onNavigateToTab: _goToTab,
        );
    }
  }

  List<NavigationDestination> get _adminDestinations => [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          label: widget.store.translate('nav_home'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.admin_panel_settings_outlined),
          label: widget.store.translate('nav_admin_stock'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.people_outlined),
          label: widget.store.translate('nav_drivers'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          label: widget.store.translate('nav_reports'),
        ),
      ];

  List<NavigationDestination> get _driverDestinations => [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          label: widget.store.translate('nav_home'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.receipt_long_outlined),
          label: widget.store.translate('nav_orders'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.inventory_2_outlined),
          label: widget.store.translate('nav_stock'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.map_outlined),
          label: widget.store.translate('nav_routes'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          label: widget.store.translate('nav_reports'),
        ),
      ];
}
