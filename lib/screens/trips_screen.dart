import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../models/trip.dart';
import '../services/storage_service.dart';
import '../widgets/trip_card.dart';
import '../widgets/add_trip_bottom_sheet.dart';
import 'itinerary_builder_screen.dart';

class TripsScreen extends StatefulWidget {
  final VoidCallback onTriggerPlanNewTrip;

  const TripsScreen({
    Key? key,
    required this.onTriggerPlanNewTrip,
  }) : super(key: key);

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final StorageService _storageService = StorageService();
  bool _showUpcoming = true; // toggle between Upcoming and Past

  @override
  void initState() {
    super.initState();
    _storageService.addListener(_onStorageChanged);
  }

  @override
  void dispose() {
    _storageService.removeListener(_onStorageChanged);
    super.dispose();
  }

  void _onStorageChanged() {
    if (mounted) setState(() {});
  }

  void _editTrip(Trip trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddTripBottomSheet(
          initialTrip: trip,
          onSave: (updatedTrip) {
            _storageService.updateTrip(updatedTrip);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Trip "${updatedTrip.name}" updated successfully.',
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

  void _deleteTrip(Trip trip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.warmCream,
        shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
        title: Text(
          'Delete Travel Plan',
          style: AppStyles.titleSerif(fontSize: 20),
        ),
        content: Text(
          'Are you sure you want to remove your journey "${trip.name}"? This action cannot be undone.',
          style: AppStyles.bodySans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppStyles.bodySans(color: AppColors.mutedGray, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _storageService.deleteTrip(trip.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Journey deleted.',
                    style: AppStyles.bodySans(color: AppColors.softWhite),
                  ),
                  backgroundColor: AppColors.terracotta,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              foregroundColor: AppColors.softWhite,
            ),
            child: Text(
              'Delete',
              style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final allTrips = _storageService.trips;
    
    // Filter trips
    final filteredTrips = allTrips.where((trip) {
      if (_showUpcoming) {
        return trip.startDate.isAfter(now) || 
               (trip.startDate.isBefore(now) && trip.endDate.isAfter(now)); // ongoing is upcoming
      } else {
        return trip.endDate.isBefore(now);
      }
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Title
            Padding(
              padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 24.0, bottom: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Curated Journeys',
                    style: AppStyles.titleSerif(fontSize: 28),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: AppColors.deepForest),
                    onPressed: widget.onTriggerPlanNewTrip,
                  ),
                ],
              ),
            ),

            // Tab bar toggle (Upcoming vs Past)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  _buildTabButton(
                    title: 'UPCOMING',
                    isActive: _showUpcoming,
                    onTap: () => setState(() => _showUpcoming = true),
                  ),
                  const SizedBox(width: 24),
                  _buildTabButton(
                    title: 'PAST',
                    isActive: !_showUpcoming,
                    onTap: () => setState(() => _showUpcoming = false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Divider(color: AppColors.softSage, height: 1),
            ),
            const SizedBox(height: 16),

            // Trips List
            Expanded(
              child: filteredTrips.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredTrips.length,
                      itemBuilder: (context, index) {
                        final trip = filteredTrips[index];
                        return TripCard(
                          trip: trip,
                          onEdit: () => _editTrip(trip),
                          onDelete: () => _deleteTrip(trip),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ItineraryBuilderScreen(tripId: trip.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        decoration: BoxDecoration(
          border: isActive
              ? const Border(
                  bottom: BorderSide(
                    color: AppColors.sageGreen,
                    width: 2,
                  ),
                )
              : null,
        ),
        child: Text(
          title,
          style: AppStyles.bodySans(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
            color: isActive ? AppColors.sageGreen : AppColors.mutedGray,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              _showUpcoming ? Icons.auto_awesome_outlined : Icons.history_outlined,
              size: 64,
              color: AppColors.mutedGray.withOpacity(0.4),
            ),
            const SizedBox(height: 20),
            Text(
              _showUpcoming ? 'No upcoming journeys planned' : 'No past journeys found',
              style: AppStyles.titleSerif(fontSize: 18, color: AppColors.deepForest),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _showUpcoming 
                  ? 'Your future plans are a blank canvas. Let’s chart a new adventure.'
                  : 'Your completed travels will appear here.',
              style: AppStyles.bodySans(
                fontSize: 13,
                color: AppColors.mutedGray,
              ),
              textAlign: TextAlign.center,
            ),
            if (_showUpcoming) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: widget.onTriggerPlanNewTrip,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sageGreen,
                  foregroundColor: AppColors.softWhite,
                  shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: Text(
                  'Plan New Journey',
                  style: AppStyles.bodySans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.softWhite,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
