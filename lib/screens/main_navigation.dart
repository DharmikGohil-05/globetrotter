import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../services/storage_service.dart';
import '../widgets/custom_nav_bar.dart';
import '../widgets/add_trip_bottom_sheet.dart';
import 'dashboard_screen.dart';
import 'trips_screen.dart';
import 'login_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  final StorageService _storageService = StorageService();

  // Trigger adding a trip bottom sheet
  void _showPlanNewTripSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddTripBottomSheet(
          onSave: (newTrip) {
            _storageService.addTrip(newTrip);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Journey to "${newTrip.destination}" created!',
                  style: AppStyles.bodySans(color: AppColors.softWhite),
                ),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
              ),
            );
          },
        );
      },
    );
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Explore screen stub (Part 1 constraint)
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
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Curated Inspirations',
                style: AppStyles.titleSerif(fontSize: 28),
              ),
              const SizedBox(height: 16),
              Text(
                'This section is undergoing curation by our travel guides. Premium destinations, itineraries, and localized recommendations will appear in Part 2.',
                style: AppStyles.bodySans(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.deepCharcoal,
                ),
              ),
              const SizedBox(height: 24),
              Icon(
                Icons.auto_awesome_outlined,
                size: 40,
                color: AppColors.sageGreen.withOpacity(0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Profile screen stub with logout (Part 1 constraint)
  Widget _buildProfileStub() {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'USER PROFILE',
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Wanderer Account',
                style: AppStyles.titleSerif(fontSize: 28),
              ),
              const SizedBox(height: 30),
              
              // Profile Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusLg,
                  boxShadow: AppStyles.shadowSoft,
                  border: Border.all(color: AppColors.softSage.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.softSage,
                      child: Text(
                        _storageService.currentUserEmail != null 
                            ? _storageService.currentUserEmail![0].toUpperCase()
                            : 'E',
                        style: AppStyles.titleSerif(fontSize: 24, color: AppColors.deepForest),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Explorer',
                            style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _storageService.currentUserEmail ?? 'explorer@globetrotter.com',
                            style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              
              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    _storageService.logout();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.terracotta),
                    shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                  ),
                  child: Text(
                    'Logout Session',
                    style: AppStyles.bodySans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.terracotta,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 100), // padding above navigation bar
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current Active Screen
    Widget activeScreen;
    switch (_selectedIndex) {
      case 0:
        activeScreen = DashboardScreen(
          onNavigateToTab: _onTabSelected,
          onTriggerPlanNewTrip: _showPlanNewTripSheet,
        );
        break;
      case 1:
        activeScreen = TripsScreen(
          onTriggerPlanNewTrip: _showPlanNewTripSheet,
        );
        break;
      case 2:
        activeScreen = _buildExploreStub();
        break;
      case 3:
        activeScreen = _buildProfileStub();
        break;
      default:
        activeScreen = DashboardScreen(
          onNavigateToTab: _onTabSelected,
          onTriggerPlanNewTrip: _showPlanNewTripSheet,
        );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Screen contents
          Positioned.fill(
            child: activeScreen,
          ),
          
          // Navigation Bar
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
