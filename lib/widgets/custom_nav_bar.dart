import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class CustomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  final VoidCallback onFabTap;

  const CustomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onFabTap,
  }) : super(key: key);

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required BuildContext context,
  }) {
    final isSelected = selectedIndex == index;
    final activeColor = AppColors.sageGreen;
    final inactiveColor = AppColors.mutedGray.withOpacity(0.7);

    return Expanded(
      child: InkWell(
        onTap: () => onTabSelected(index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppStyles.bodySans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 18.0, right: 18.0, bottom: 22.0),
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Frosted Glass Floating Navigation Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.softWhite.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.softWhite.withOpacity(0.6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(
                        icon: Icons.roofing_outlined,
                        label: 'Home',
                        index: 0,
                        context: context,
                      ),
                      _buildNavItem(
                        icon: Icons.map_outlined,
                        label: 'My Trips',
                        index: 1,
                        context: context,
                      ),
                      const SizedBox(width: 56), // Spacer for central FAB
                      _buildNavItem(
                        icon: Icons.explore_outlined,
                        label: 'Explore',
                        index: 2,
                        context: context,
                      ),
                      _buildNavItem(
                        icon: Icons.person_outline_outlined,
                        label: 'Profile',
                        index: 3,
                        context: context,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Central Refined FAB
          Positioned(
            top: -20,
            child: GestureDetector(
              onTap: onFabTap,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.deepForest,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepForest.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: AppColors.softWhite,
                    width: 3.0,
                  ),
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.softWhite,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
