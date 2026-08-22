import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../models/trip.dart';
import '../models/destination.dart';
import '../services/storage_service.dart';
import '../widgets/brand_logo.dart';
import 'itinerary_builder_screen.dart';
import 'itinerary_view_screen.dart';
import 'budget_breakdown_screen.dart';
import '../widgets/destination_card.dart';
import '../widgets/add_trip_bottom_sheet.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavigateToTab;
  final VoidCallback onTriggerPlanNewTrip;

  const DashboardScreen({
    Key? key,
    required this.onNavigateToTab,
    required this.onTriggerPlanNewTrip,
  }) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    // Rebuild when data changes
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

  @override
  Widget build(BuildContext context) {
    final trips = _storageService.trips;
    
    // Find the next upcoming trip (chronologically first that is not past)
    Trip? upcomingTrip;
    final now = DateTime.now();
    for (var trip in trips) {
      if (trip.startDate.isAfter(now)) {
        upcomingTrip = trip;
        break;
      }
    }

    // Aggregate overall budget & spent
    double totalBudget = 0;
    double totalSpent = 0;
    for (var trip in trips) {
      totalBudget += trip.budget;
      totalSpent += trip.spent;
    }
    double overallSpentPercentage = totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Editorial Greeting Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GOOD MORNING,',
                        style: AppStyles.bodySans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedGray,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'EXPLORER.',
                        style: AppStyles.titleSerif(
                          fontSize: 32,
                          fontWeight: FontWeight.w400,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ],
                  ),
                  const GlobeTrotterLogo(
                    showText: false,
                    iconSize: 36,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Minimal Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(
                    color: AppColors.softSage.withOpacity(0.5),
                    width: 1,
                  ),
                  boxShadow: AppStyles.shadowSoft,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      color: AppColors.mutedGray,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Where will you go next?',
                          hintStyle: AppStyles.bodySans(
                            color: AppColors.mutedGray.withOpacity(0.6),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: AppStyles.bodySans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Upcoming Trip Section
              if (upcomingTrip != null) ...[
                Text(
                  'UPCOMING TRIP',
                  style: AppStyles.bodySans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mutedGray,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => _showJourneyOptions(context, upcomingTrip!),
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: AppStyles.radiusLg,
                      boxShadow: AppStyles.shadowMedium,
                    ),
                    child: ClipRRect(
                      borderRadius: AppStyles.radiusLg,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Destination photo
                          Image.asset(
                            upcomingTrip.imagePath,
                            fit: BoxFit.cover,
                          ),
                          // Dark gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.2),
                                  Colors.black.withOpacity(0.5),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          // Details overlay
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  upcomingTrip.destination.toUpperCase(),
                                  style: AppStyles.bodySans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.softSage,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  upcomingTrip.name,
                                  style: AppStyles.titleSerif(
                                    fontSize: 26,
                                    color: AppColors.softWhite,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                // Days Left & Budget Progress Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${upcomingTrip.durationInDays} Days • ${upcomingTrip.stopsCount} Stops',
                                      style: AppStyles.bodySans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.softWhite.withOpacity(0.9),
                                      ),
                                    ),
                                    Text(
                                      'Budget Progress: ${(upcomingTrip.progressPercentage * 100).toStringAsFixed(0)}%',
                                      style: AppStyles.bodySans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.softWhite.withOpacity(0.9),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                
                                // Clean minimalist progress bar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: upcomingTrip.progressPercentage,
                                    minHeight: 4,
                                    backgroundColor: AppColors.softWhite.withOpacity(0.25),
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.softWhite),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // Quick Actions Section
              Text(
                'QUICK ACTIONS',
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              
              // Action Grid Layout
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildActionCard(
                    icon: Icons.add_circle_outline,
                    title: 'Plan New Trip',
                    color: AppColors.softSage.withOpacity(0.3),
                    textColor: AppColors.deepForest,
                    onTap: widget.onTriggerPlanNewTrip,
                  ),
                  _buildActionCard(
                    icon: Icons.travel_explore_outlined,
                    title: 'Explore',
                    color: AppColors.softWhite,
                    textColor: AppColors.deepCharcoal,
                    onTap: () => widget.onNavigateToTab(2), // Switch to Explore
                  ),
                  _buildActionCard(
                    icon: Icons.card_travel_outlined,
                    title: 'My Trips',
                    color: AppColors.softWhite,
                    textColor: AppColors.deepCharcoal,
                    onTap: () => widget.onNavigateToTab(1), // Switch to Trips list
                  ),
                  _buildActionCard(
                    icon: Icons.pie_chart_outline_outlined,
                    title: 'Budget Summary',
                    color: AppColors.softWhite,
                    textColor: AppColors.deepCharcoal,
                    onTap: () {
                      final activeTrip = upcomingTrip ?? (trips.isNotEmpty ? trips.first : null);
                      if (activeTrip == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please plan a journey first to view budget logs.',
                              style: AppStyles.bodySans(color: AppColors.softWhite),
                            ),
                            backgroundColor: AppColors.terracotta,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => BudgetBreakdownScreen(tripId: activeTrip.id),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Recommended For You Section
              Text(
                'RECOMMENDED FOR YOU',
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              
              // Recommended scrollable carousel
              SizedBox(
                height: 250,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _storageService.recommendedDestinations.length,
                  itemBuilder: (context, index) {
                    final dest = _storageService.recommendedDestinations[index];
                    return DestinationCard(
                      destination: dest,
                      onTap: () {
                        // Quick details dialog
                        _showDestinationDetails(dest);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),

              // Budget Highlight Section
              Text(
                'BUDGET HIGHLIGHT',
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              
              // Elegant Budget summary card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusLg,
                  boxShadow: AppStyles.shadowSoft,
                  border: Border.all(
                    color: AppColors.softSage.withOpacity(0.4),
                  ),
                ),
                child: Row(
                  children: [
                    // Circular progress chart
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: overallSpentPercentage,
                            strokeWidth: 6,
                            backgroundColor: AppColors.softSage.withOpacity(0.5),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.sageGreen),
                          ),
                          Center(
                            child: Text(
                              '${(overallSpentPercentage * 100).toStringAsFixed(0)}%',
                              style: AppStyles.bodySans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    
                    // Budget figures
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AGGREGATE SPEND',
                            style: AppStyles.bodySans(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mutedGray,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${totalSpent.toStringAsFixed(0)} spent',
                            style: AppStyles.titleSerif(
                              fontSize: 20,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'out of \$${totalBudget.toStringAsFixed(0)} total budget',
                            style: AppStyles.bodySans(
                              fontSize: 12,
                              color: AppColors.mutedGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Action card builder helper
  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppStyles.radiusMd,
          border: color == AppColors.softWhite 
              ? Border.all(color: AppColors.softSage.withOpacity(0.4)) 
              : null,
          boxShadow: AppStyles.shadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 24, color: AppColors.deepForest),
            Text(
              title,
              style: AppStyles.bodySans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDestinationDetails(Destination dest) {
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
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dest.name.toUpperCase(),
                style: AppStyles.bodySans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.sageGreen,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Explore ${dest.name}',
                style: AppStyles.titleSerif(fontSize: 26),
              ),
              const SizedBox(height: 12),
              Text(
                dest.description,
                style: AppStyles.bodySans(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.deepCharcoal,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Open plan new trip with preset destination!
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => AddTripBottomSheet(
                        initialTrip: Trip(
                          id: '',
                          name: 'Journey to ${dest.name}',
                          destination: '${dest.name}, ${dest.country}',
                          startDate: DateTime.now().add(const Duration(days: 30)),
                          endDate: DateTime.now().add(const Duration(days: 37)),
                          stopsCount: 3,
                          budget: 3500,
                          spent: 0,
                          imagePath: dest.imagePath,
                        ),
                        onSave: (newTrip) async {
                          await _storageService.addTrip(newTrip);
                          if (mounted) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ItineraryBuilderScreen(tripId: newTrip.id),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: AppColors.softWhite,
                    shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                    elevation: 0,
                  ),
                  child: Text(
                    'Plan Trip to ${dest.name}',
                    style: AppStyles.bodySans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.softWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
}
