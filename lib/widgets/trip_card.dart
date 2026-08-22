import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const TripCard({
    Key? key,
    required this.trip,
    this.onEdit,
    this.onDelete,
    this.onTap,
  }) : super(key: key);

  String _formatDateRange(DateTime start, DateTime end) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final startMonth = months[start.month - 1];
    final startDay = start.day;
    final endMonth = months[end.month - 1];
    final endDay = end.day;
    final year = end.year;

    if (start.year != end.year) {
      return '$startMonth $startDay, ${start.year} – $endMonth $endDay, $year';
    } else if (start.month != end.month) {
      return '$startMonth $startDay – $endMonth $endDay, $year';
    } else if (startDay != endDay) {
      return '$startMonth $startDay – $endDay, $year';
    } else {
      return '$startMonth $startDay, $year';
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = trip.progressPercentage;
    final isPastTrip = trip.isPast;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: ClipRRect(
          borderRadius: AppStyles.radiusLg,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.softWhite.withOpacity(0.65),
                borderRadius: AppStyles.radiusLg,
                border: Border.all(
                  color: AppColors.softWhite.withOpacity(0.55),
                  width: 1.5,
                ),
                boxShadow: AppStyles.shadowSoft,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Header
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                    child: SizedBox(
                      height: 160,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            trip.imagePath,
                            fit: BoxFit.cover,
                          ),
                          // Elegant dark vignette gradient
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.3),
                                  Colors.black.withOpacity(0.0),
                                  Colors.black.withOpacity(0.4),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          // Destination Text & Title Overlay
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  trip.destination.toUpperCase(),
                                  style: AppStyles.bodySans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.softSage,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  trip.name,
                                  style: AppStyles.titleSerif(
                                    fontSize: 22,
                                    color: AppColors.softWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Past/Upcoming Badge
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isPastTrip 
                                    ? AppColors.deepCharcoal.withOpacity(0.8)
                                    : AppColors.sageGreen.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isPastTrip ? 'PAST' : 'UPCOMING',
                                style: AppStyles.bodySans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.softWhite,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Trip Details
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dates & Duration & Stops Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DATES',
                                  style: AppStyles.bodySans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mutedGray,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDateRange(trip.startDate, trip.endDate),
                                  style: AppStyles.bodySans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'DETAILS',
                                  style: AppStyles.bodySans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mutedGray,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${trip.durationInDays} days • ${trip.stopsCount} stops',
                                  style: AppStyles.bodySans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.softSage, height: 1),
                        const SizedBox(height: 16),
                        
                        // Budget Progress
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'BUDGET PROGRESS',
                              style: AppStyles.bodySans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            Text(
                              '\$${trip.spent.toStringAsFixed(0)} / \$${trip.budget.toStringAsFixed(0)}',
                              style: AppStyles.bodySans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Linear progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: AppColors.softSage.withOpacity(0.5),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress > 0.9 ? AppColors.warning : AppColors.sageGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Actions Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: onEdit,
                              icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.sageGreen),
                              label: Text(
                                'Edit',
                                style: AppStyles.bodySans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.sageGreen,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: onDelete,
                              icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.terracotta),
                              label: Text(
                                'Delete',
                                style: AppStyles.bodySans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.terracotta,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
