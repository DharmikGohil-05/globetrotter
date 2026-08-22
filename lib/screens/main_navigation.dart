import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../services/storage_service.dart';
import '../widgets/custom_nav_bar.dart';
import '../widgets/web_sidebar.dart';
import '../widgets/add_trip_bottom_sheet.dart';
import 'dashboard_screen.dart';
import 'trips_screen.dart';
import 'login_screen.dart';
import 'create_trip_screen.dart';
import 'city_search_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  final StorageService _storageService = StorageService();

  void _showPlanNewTripSheet() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CreateTripScreen()),
    );
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildExploreStub() {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'EXPLORE THE WORLD',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.5),
              ),
              const SizedBox(height: 8),
              Text('Curated Inspirations', style: AppStyles.titleSerif(fontSize: 28)),
              const SizedBox(height: 16),
              Text(
                'This section is undergoing curation by our travel guides. Premium destinations, itineraries, and localized recommendations will appear soon.',
                style: AppStyles.bodySans(fontSize: 14, height: 1.5, color: AppColors.deepCharcoal),
              ),
              const SizedBox(height: 24),
              Icon(Icons.auto_awesome_outlined, size: 40, color: AppColors.sageGreen.withOpacity(0.7)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;
    final bool isTablet = screenWidth >= 600 && screenWidth <= 1024;

    Widget activeScreen;
    switch (_selectedIndex) {
      case 0:
        activeScreen = DashboardScreen(onNavigateToTab: _onTabSelected, onTriggerPlanNewTrip: _showPlanNewTripSheet);
        break;
      case 1:
        activeScreen = TripsScreen(onTriggerPlanNewTrip: _showPlanNewTripSheet);
        break;
      case 2:
        activeScreen = const CitySearchScreen();
        break;
      case 3:
        activeScreen = const ProfileScreen();
        break;
      default:
        activeScreen = DashboardScreen(onNavigateToTab: _onTabSelected, onTriggerPlanNewTrip: _showPlanNewTripSheet);
    }

    // ── Desktop: Sidebar + Content ────────────────────────────────────────────
    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            WebSidebar(
              selectedIndex: _selectedIndex,
              onTabSelected: _onTabSelected,
              onPlanNewTrip: _showPlanNewTripSheet,
            ),
            Expanded(child: activeScreen),
          ],
        ),
      );
    }

    // ── Tablet: Compact Rail + Content ────────────────────────────────────────
    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            TabletRail(
              selectedIndex: _selectedIndex,
              onTabSelected: _onTabSelected,
              onPlanNewTrip: _showPlanNewTripSheet,
            ),
            Expanded(child: activeScreen),
          ],
        ),
      );
    }

    // ── Mobile: Bottom Nav ────────────────────────────────────────────────────
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: activeScreen),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomNavBar(
              selectedIndex: _selectedIndex,
              onTabSelected: _onTabSelected,
              onFabTap: _showPlanNewTripSheet,
            ),
          ),
        ],
      ),
    );
  }
}
