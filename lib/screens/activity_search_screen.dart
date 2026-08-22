import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../models/activity.dart';
import '../services/storage_service.dart';
import '../widgets/activity_card.dart';

class ActivitySearchScreen extends StatefulWidget {
  final String tripId;
  final String stopId;
  final String cityName;

  const ActivitySearchScreen({
    Key? key,
    required this.tripId,
    required this.stopId,
    required this.cityName,
  }) : super(key: key);

  @override
  State<ActivitySearchScreen> createState() => _ActivitySearchScreenState();
}

class _ActivitySearchScreenState extends State<ActivitySearchScreen> {
  final StorageService _storageService = StorageService();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', 'Sightseeing', 'Food', 'Adventure', 'Culture'];

  @override
  Widget build(BuildContext context) {
    // Filter list of activities based on search query, category, and matching city relevance if any
    final filteredActivities = _storageService.availableActivities.where((act) {
      final name = (act['name'] as String).toLowerCase();
      final desc = (act['desc'] as String).toLowerCase();
      final cat = act['category'] as String;
      
      final matchesSearch = name.contains(_searchQuery.toLowerCase()) || 
                            desc.contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory == 'All' || cat == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;
    final bool isTablet = screenWidth >= 600 && screenWidth <= 1024;
    final double hPad = isDesktop ? 40.0 : 20.0;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepForest, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${widget.cityName} Activities',
          style: AppStyles.titleSerif(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subtitle Context Header
            Padding(
              padding: EdgeInsets.only(left: hPad, right: hPad, top: 4.0),
              child: Text(
                'CURATE EXPERIENCES',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.5),
              ),
            ),
            
            // Search Input Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(
                    color: AppColors.softSage.withOpacity(0.5),
                  ),
                  boxShadow: AppStyles.shadowSoft,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.mutedGray, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search experiences, dining...',
                          hintStyle: AppStyles.bodySans(
                            color: AppColors.mutedGray.withOpacity(0.6),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(
              height: 40,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.sageGreen : AppColors.softWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : AppColors.softSage,
                        ),
                        boxShadow: isSelected ? AppStyles.shadowSoft : null,
                      ),
                      child: Text(
                        cat,
                        style: AppStyles.bodySans(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.softWhite : AppColors.mutedGray,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Results List
            Expanded(
              child: filteredActivities.isEmpty
                  ? _buildEmptyState()
                  : (isDesktop || isTablet)
                      ? GridView.builder(
                          padding: EdgeInsets.only(left: hPad, right: hPad, bottom: isDesktop ? 40.0 : 100.0),
                          physics: const BouncingScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.3,
                          ),
                          itemCount: filteredActivities.length,
                          itemBuilder: (context, index) {
                            final actData = filteredActivities[index];
                            return ActivityCard(activityData: actData, onAddTap: () => _onAddActivity(actData));
                          },
                        )
                      : ListView.builder(
                          padding: EdgeInsets.only(left: hPad, right: hPad, bottom: 100.0),
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredActivities.length,
                          itemBuilder: (context, index) {
                            final actData = filteredActivities[index];
                            return ActivityCard(activityData: actData, onAddTap: () => _onAddActivity(actData));
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAddActivity(Map<String, dynamic> actData) async {
    final activity = Activity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: actData['name'],
      description: actData['desc'],
      durationHours: actData['duration'],
      cost: actData['cost'],
      imagePath: actData['image'],
      category: actData['category'],
    );

    await _storageService.addActivityToStop(widget.tripId, widget.stopId, activity);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added "${activity.name}" activity!',
            style: AppStyles.bodySans(color: AppColors.softWhite),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
        ),
      );
      Navigator.of(context).pop(); // Go back to timeline itinerary builder
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hiking_outlined, size: 48, color: AppColors.mutedGray.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No activities match search.',
            style: AppStyles.titleSerif(fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            'Try filtering by category or clear the search query.',
            style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
          ),
        ],
      ),
    );
  }
}
