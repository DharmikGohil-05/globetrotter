import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../models/trip.dart';
import '../services/storage_service.dart';
import '../widgets/trip_card.dart';
import '../widgets/add_trip_bottom_sheet.dart';
import 'itinerary_builder_screen.dart';
import 'itinerary_view_screen.dart';
import 'budget_breakdown_screen.dart';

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

  void _showJourneyOptions(BuildContext context, Trip trip) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.warmCream,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'JOURNEY PATHWAYS',
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                trip.name,
                style: AppStyles.titleSerif(fontSize: 22, color: AppColors.deepForest),
              ),
              const SizedBox(height: 20),
              
              // 1. View Journal
              _buildOptionTile(
                icon: Icons.splitscreen_outlined,
                title: 'View Day-by-Day Journal',
                subtitle: 'Read-only editorial travel timeline',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ItineraryViewScreen(tripId: trip.id),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              
              // 2. Edit stops
              _buildOptionTile(
                icon: Icons.map_outlined,
                title: 'Edit Stops & Timeline',
                subtitle: 'Reorder destinations and daily activities',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ItineraryBuilderScreen(tripId: trip.id),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              
              // 3. Financial breakdown
              _buildOptionTile(
                icon: Icons.pie_chart_outline_outlined,
                title: 'Financial Breakdown',
                subtitle: 'Estimated cost analysis and daily graphs',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => BudgetBreakdownScreen(tripId: trip.id),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: AppStyles.radiusMd,
          border: Border.all(color: AppColors.softSage.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.softSage,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.deepForest, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppStyles.bodySans(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppStyles.bodySans(fontSize: 12, color: AppColors.mutedGray),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.sageGreen),
          ],
        ),
      ),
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

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Title
            Padding(
              padding: EdgeInsets.only(
                left: isDesktop ? 40.0 : 20.0,
                right: isDesktop ? 40.0 : 20.0,
                top: isDesktop ? 32.0 : 24.0,
                bottom: 16.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop)
                        Text(
                          'MY JOURNEYS',
                          style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.5),
                        ),
                      if (isDesktop) const SizedBox(height: 4),
                      Text(
                        'Curated Journeys',
                        style: AppStyles.titleSerif(fontSize: isDesktop ? 36 : 28),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: widget.onTriggerPlanNewTrip,
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(
                      isDesktop ? 'Plan New Trip' : 'New',
                      style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.softWhite),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageGreen,
                      foregroundColor: AppColors.softWhite,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 20 : 14, vertical: 10),
                      shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40.0 : 20.0),
              child: Row(
                children: [
                  _buildTabButton(title: 'UPCOMING', isActive: _showUpcoming, onTap: () => setState(() => _showUpcoming = true)),
                  const SizedBox(width: 24),
                  _buildTabButton(title: 'PAST', isActive: !_showUpcoming, onTap: () => setState(() => _showUpcoming = false)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40.0 : 20.0),
              child: const Divider(color: AppColors.softSage, height: 1),
            ),
            const SizedBox(height: 16),

            // Trips List
            Expanded(
              child: filteredTrips.isEmpty
                  ? _buildEmptyState()
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final bool isWide = constraints.maxWidth > 1024;
                        final bool isMedium = constraints.maxWidth > 700 && constraints.maxWidth <= 1024;
                        final double hPad = isWide ? 40.0 : 20.0;
                        if (isWide || isMedium) {
                          final int cols = isWide ? 3 : 2;
                          return GridView.builder(
                            padding: EdgeInsets.only(left: hPad, right: hPad, bottom: isWide ? 40.0 : 100.0),
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: isWide ? 0.9 : 1.1,
                            ),
                            itemCount: filteredTrips.length,
                            itemBuilder: (context, index) {
                              final trip = filteredTrips[index];
                              return TripCard(
                                trip: trip,
                                onEdit: () => _editTrip(trip),
                                onDelete: () => _deleteTrip(trip),
                                onTap: () => _showJourneyOptions(context, trip),
                              );
                            },
                          );
                        } else {
                          return ListView.builder(
                            padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 100.0),
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredTrips.length,
                            itemBuilder: (context, index) {
                              final trip = filteredTrips[index];
                              return TripCard(
                                trip: trip,
                                onEdit: () => _editTrip(trip),
                                onDelete: () => _deleteTrip(trip),
                                onTap: () => _showJourneyOptions(context, trip),
                              );
                            },
                          );
                        }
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
