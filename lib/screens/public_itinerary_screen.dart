import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../models/activity.dart';
import '../services/storage_service.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class PublicItineraryScreen extends StatelessWidget {
  final Trip trip;
  final StorageService _storageService = StorageService();

  PublicItineraryScreen({
    Key? key,
    required this.trip,
  }) : super(key: key);

  List<DateTime> _getTripDates(DateTime start, DateTime end) {
    final List<DateTime> dates = [];
    DateTime date = DateTime(start.year, start.month, start.day);
    final endClean = DateTime(end.year, end.month, end.day);
    while (date.isBefore(endClean) || date.isAtSameMomentAs(endClean)) {
      dates.add(date);
      date = date.add(const Duration(days: 1));
    }
    return dates;
  }

  Stop? _getStopForDate(List<Stop> stops, DateTime date) {
    final cleanDate = DateTime(date.year, date.month, date.day);
    for (var stop in stops) {
      final start = DateTime(stop.startDate.year, stop.startDate.month, stop.startDate.day);
      final end = DateTime(stop.endDate.year, stop.endDate.month, stop.endDate.day);
      if ((cleanDate.isAfter(start) || cleanDate.isAtSameMomentAs(start)) &&
          (cleanDate.isBefore(end) || cleanDate.isAtSameMomentAs(end))) {
        return stop;
      }
    }
    return null;
  }

  List<Activity> _getActivitiesForDate(Stop? stop, DateTime date) {
    if (stop == null) return [];
    
    final stopDates = _getTripDates(stop.startDate, stop.endDate);
    final dayOffset = stopDates.indexWhere((d) => d.year == date.year && d.month == date.month && d.day == date.day);
    
    if (dayOffset == -1) return [];

    final List<Activity> dayActs = [];
    for (int i = 0; i < stop.activities.length; i++) {
      if (i % stopDates.length == dayOffset) {
        dayActs.add(stop.activities[i]);
      }
    }
    dayActs.sort((a, b) => a.timeString.compareTo(b.timeString));
    return dayActs;
  }

  String _formatDateShort(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _formatDayName(DateTime date) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  void _onCopyTrip(BuildContext context) {
    // Generate a fresh copy of the trip with a new ID
    final copiedTrip = Trip(
      id: 'trip_copy_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Copy of ${trip.name}',
      destination: trip.destination,
      startDate: trip.startDate,
      endDate: trip.endDate,
      budget: trip.budget,
      spent: 0.0,
      imagePath: trip.imagePath,
      description: trip.description,
      stops: List.from(trip.stops),
    );

    _storageService.addTrip(copiedTrip);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Journey "${copiedTrip.name}" cloned into your curated catalog!',
          style: AppStyles.bodySans(color: AppColors.softWhite),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
      ),
    );
  }

  void _onShareTrip(BuildContext context) {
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
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.share_outlined, color: AppColors.sageGreen, size: 36),
              const SizedBox(height: 16),
              Text(
                'Share Your Story',
                style: AppStyles.titleSerif(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                'Copy and send the private link below to share this journal with fellow travelers.',
                style: AppStyles.bodySans(color: AppColors.mutedGray),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              
              // Mock link container
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(color: AppColors.softSage.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link, color: AppColors.mutedGray, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'https://globetrotter.com/itinerary/public/${trip.id}',
                        style: AppStyles.bodySans(fontSize: 12, color: AppColors.deepForest, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Public path copied to clipboard!', style: AppStyles.bodySans(color: AppColors.softWhite)),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: AppColors.softWhite,
                  shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: Text('Copy Share Link', style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tripDates = _getTripDates(trip.startDate, trip.endDate);
    
    // Aggregate stop names for route description
    final routeText = trip.stops.map((s) => s.cityName).join(' → ');

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;
    final double hPad = isDesktop ? 40.0 : 20.0;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Public Banner Header image
          SliverAppBar(
            expandedHeight: isDesktop ? 380.0 : 280.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.deepForest,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.softWhite, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    trip.imagePath,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.0),
                          Colors.black.withOpacity(0.7),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  
                  // Text elements overlays
                  Positioned(
                    bottom: 24,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.terracotta.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'PUBLIC JOURNAL',
                            style: AppStyles.bodySans(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: AppColors.softWhite,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          trip.name,
                          style: AppStyles.titleSerif(
                            fontSize: 30,
                            color: AppColors.softWhite,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_formatDateShort(trip.startDate)} – ${_formatDateShort(trip.endDate)} • ${trip.totalNights} Nights',
                          style: AppStyles.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softWhite.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Overview metrics cards & sharing controls
          SliverToBoxAdapter(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: EdgeInsets.all(hPad),
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action buttons bar
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _onCopyTrip(context),
                          icon: const Icon(Icons.copy, size: 14, color: AppColors.softWhite),
                          label: Text(
                            'Copy Journey',
                            style: AppStyles.bodySans(fontWeight: FontWeight.bold, color: AppColors.softWhite, fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sageGreen,
                            elevation: 0,
                            shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _onShareTrip(context),
                          icon: const Icon(Icons.share, size: 14, color: AppColors.deepForest),
                          label: Text(
                            'Share Story',
                            style: AppStyles.bodySans(fontWeight: FontWeight.bold, color: AppColors.deepForest, fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.softSage),
                            shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Route details
                  if (routeText.isNotEmpty) ...[
                    Text(
                      'ROUTE PATH',
                      style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.mutedGray, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      routeText,
                      style: AppStyles.titleSerif(fontSize: 18, color: AppColors.deepForest),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Description
                  if (trip.description.isNotEmpty) ...[
                    Text(
                      'JOURNEY DESCRIPTION',
                      style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.mutedGray, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      trip.description,
                      style: AppStyles.bodySans(fontSize: 14, color: AppColors.deepCharcoal.withOpacity(0.85), height: 1.5),
                    ),
                    const SizedBox(height: 24),
                  ],

                  const Divider(color: AppColors.softSage, height: 1),
                  const SizedBox(height: 16),

                  Text(
                    'DAY-BY-DAY STORY',
                    style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.mutedGray, letterSpacing: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
          ),

          // Chronological day journal (read-only view)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final date = tripDates[index];
                final stop = _getStopForDate(trip.stops, date);
                final activities = _getActivitiesForDate(stop, date);

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'DAY ${(index + 1).toString().padLeft(2, '0')} — ${_formatDayName(date)}, ${_formatDateShort(date)}',
                            style: AppStyles.bodySans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.deepForest),
                          ),
                          if (stop != null)
                            Text(
                              stop.cityName.toUpperCase(),
                              style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.sageGreen),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (activities.isEmpty)
                        Text(
                          'A free day in the city to explore and wander local paths.',
                          style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray, height: 1.4),
                        )
                      else
                        Column(
                          children: activities.map((act) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.softWhite,
                                borderRadius: AppStyles.radiusMd,
                                border: Border.all(color: AppColors.softSage.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: AppStyles.radiusSm,
                                    child: SizedBox(
                                      width: 48,
                                      height: 48,
                                      child: Image.asset(act.imagePath, fit: BoxFit.cover),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              act.name,
                                              style: AppStyles.bodySans(fontWeight: FontWeight.bold, fontSize: 13),
                                            ),
                                            Text(
                                              act.timeString,
                                              style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          act.description,
                                          style: AppStyles.bodySans(fontSize: 12, color: AppColors.mutedGray),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 12),
                      const Divider(color: AppColors.softSage, height: 1),
                    ],
                  ),
                );
              },
              childCount: tripDates.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}
