import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../services/storage_service.dart';
import '../widgets/brand_logo.dart';

class WebSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  final VoidCallback onPlanNewTrip;

  const WebSidebar({
    Key? key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onPlanNewTrip,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final email = storage.currentUserEmail ?? 'explorer@globetrotter.com';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : 'E';

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: AppColors.warmCream,
        border: Border(
          right: BorderSide(
            color: AppColors.softSage.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
            child: const GlobeTrotterLogo(iconSize: 28, fontSize: 13, showText: true, horizontal: true),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(color: AppColors.softSage.withOpacity(0.5), height: 1),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPlanNewTrip,
                icon: const Icon(Icons.add, size: 16),
                label: Text('Plan New Trip', style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.softWhite)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sageGreen,
                  foregroundColor: AppColors.softWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          _SidebarNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home', isSelected: selectedIndex == 0, onTap: () => onTabSelected(0)),
          _SidebarNavItem(icon: Icons.card_travel_outlined, activeIcon: Icons.card_travel_rounded, label: 'My Trips', isSelected: selectedIndex == 1, onTap: () => onTabSelected(1)),
          _SidebarNavItem(icon: Icons.travel_explore_outlined, activeIcon: Icons.travel_explore_rounded, label: 'Explore', isSelected: selectedIndex == 2, onTap: () => onTabSelected(2)),
          _SidebarNavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile', isSelected: selectedIndex == 3, onTap: () => onTabSelected(3)),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(color: AppColors.softSage.withOpacity(0.5), height: 1),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => onTabSelected(3),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: const BoxDecoration(color: AppColors.deepForest, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(initial, style: AppStyles.titleSerif(fontSize: 14, color: AppColors.softWhite)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Travel Explorer', style: AppStyles.bodySans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.deepForest), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 1),
                        Text(email, style: AppStyles.bodySans(fontSize: 10, color: AppColors.mutedGray), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const Icon(Icons.settings_outlined, size: 16, color: AppColors.mutedGray),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarNavItem({required this.icon, required this.activeIcon, required this.label, required this.isSelected, required this.onTap});

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: widget.isSelected ? AppColors.sageGreen.withOpacity(0.12) : _isHovered ? AppColors.softSage.withOpacity(0.35) : Colors.transparent,
            borderRadius: AppStyles.radiusMd,
          ),
          child: Row(
            children: [
              Icon(widget.isSelected ? widget.activeIcon : widget.icon, size: 20, color: widget.isSelected ? AppColors.sageGreen : AppColors.mutedGray),
              const SizedBox(width: 14),
              Text(widget.label, style: AppStyles.bodySans(fontSize: 14, fontWeight: widget.isSelected ? FontWeight.w700 : FontWeight.w500, color: widget.isSelected ? AppColors.sageGreen : AppColors.deepCharcoal)),
              if (widget.isSelected) ...[
                const Spacer(),
                Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.sageGreen, shape: BoxShape.circle)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class TabletRail extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  final VoidCallback onPlanNewTrip;

  const TabletRail({Key? key, required this.selectedIndex, required this.onTabSelected, required this.onPlanNewTrip}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      decoration: BoxDecoration(
        color: AppColors.warmCream,
        border: Border(right: BorderSide(color: AppColors.softSage.withOpacity(0.5), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: const GlobeTrotterLogo(iconSize: 32, showText: false)),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onPlanNewTrip,
            child: Container(
              width: 44, height: 44,
              decoration: const BoxDecoration(color: AppColors.sageGreen, shape: BoxShape.circle),
              child: const Icon(Icons.add, color: AppColors.softWhite, size: 20),
            ),
          ),
          const SizedBox(height: 20),
          _RailItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home', isSelected: selectedIndex == 0, onTap: () => onTabSelected(0)),
          _RailItem(icon: Icons.card_travel_outlined, activeIcon: Icons.card_travel_rounded, label: 'Trips', isSelected: selectedIndex == 1, onTap: () => onTabSelected(1)),
          _RailItem(icon: Icons.travel_explore_outlined, activeIcon: Icons.travel_explore_rounded, label: 'Explore', isSelected: selectedIndex == 2, onTap: () => onTabSelected(2)),
          _RailItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile', isSelected: selectedIndex == 3, onTap: () => onTabSelected(3)),
        ],
      ),
    );
  }
}

class _RailItem extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RailItem({required this.icon, required this.activeIcon, required this.label, required this.isSelected, required this.onTap});

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Tooltip(
          message: widget.label,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: widget.isSelected ? AppColors.sageGreen.withOpacity(0.15) : _isHovered ? AppColors.softSage.withOpacity(0.4) : Colors.transparent,
              borderRadius: AppStyles.radiusMd,
            ),
            child: Icon(widget.isSelected ? widget.activeIcon : widget.icon, size: 22, color: widget.isSelected ? AppColors.sageGreen : AppColors.mutedGray),
          ),
        ),
      ),
    );
  }
}
