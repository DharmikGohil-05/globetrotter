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
              size: 24,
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
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        // Frosted Glass Navigation Bar
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.softWhite.withOpacity(0.85),
                border: Border(
                  top: BorderSide(
                    color: AppColors.softWhite.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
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
                    const SizedBox(width: 68), // Spacer for central FAB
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
          top: -24,
          child: GestureDetector(
            onTap: onFabTap,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.deepForest,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepForest.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: AppColors.softWhite,
                  width: 3.5,
                ),
              ),
              child: const Icon(
                Icons.add,
                color: AppColors.softWhite,
                size: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
