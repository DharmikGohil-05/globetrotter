import 'package:flutter/material.dart';
import '../models/stop.dart';
import '../models/activity.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class TimelineItemWidget extends StatelessWidget {
  final Stop stop;
  final int index;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onEditStop;
  final VoidCallback onDeleteStop;
  final VoidCallback onAddActivity;
  final Function(String) onDeleteActivity;
  final VoidCallback onAddHotel;
  final VoidCallback onDeleteHotel;
  final Widget? dragHandle;

  const TimelineItemWidget({
    Key? key,
    required this.stop,
    required this.index,
    this.isFirst = false,
    this.isLast = false,
    required this.onEditStop,
    required this.onDeleteStop,
    required this.onAddActivity,
    required this.onDeleteActivity,
    required this.onAddHotel,
    required this.onDeleteHotel,
    this.dragHandle,
  }) : super(key: key);

  String _formatDateRange(DateTime start, DateTime end) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[start.month - 1]} ${start.day} – ${months[end.month - 1]} ${end.day}';
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Vertical Timeline Line & Node Dot Left Column
          SizedBox(
            width: 40,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // Vertical Connector Line
                Positioned(
                  top: isFirst ? 24 : 0,
                  bottom: isLast ? 0 : 0,
                  child: Container(
                    width: 2.0,
                    color: isLast ? Colors.transparent : AppColors.sageGreen.withOpacity(0.5),
                  ),
                ),
                // Circular Node Dot
                Positioned(
                  top: 24,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.sageGreen,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.sageGreen.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Stop Information Card Right Column
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12.0, bottom: 20.0, right: 16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusLg,
                  boxShadow: AppStyles.shadowSoft,
                  border: Border.all(
                    color: AppColors.softSage.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // City Image Banner Header
                    SizedBox(
                      height: 100,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              topRight: Radius.circular(15),
                            ),
                            child: Image.asset(
                              stop.imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(15),
                                topRight: Radius.circular(15),
                              ),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.1),
                                  Colors.black.withOpacity(0.55),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          // City Details Overlay
                          Positioned(
                            bottom: 12,
                            left: 16,
                            right: 12,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'STOP ${index + 1}',
                                      style: AppStyles.bodySans(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.softSage,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    Text(
                                      '${stop.cityName}, ${stop.country}',
                                      style: AppStyles.titleSerif(
                                        fontSize: 20,
                                        color: AppColors.softWhite,
                                      ),
                                    ),
                                  ],
                                ),
                                // Drag Reorder handle injection (if active)
                                if (dragHandle != null) dragHandle!,
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Stay Dates & Actions Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDateRange(stop.startDate, stop.endDate),
                                style: AppStyles.bodySans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${stop.nights} nights stay',
                                style: AppStyles.bodySans(
                                  fontSize: 11,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.sageGreen),
                                onPressed: onEditStop,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Edit Stop Dates',
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.terracotta),
                                onPressed: onDeleteStop,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Remove Stop',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const Divider(color: AppColors.softSage, height: 1),

                    // Accommodations Section
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ACCOMMODATION',
                            style: AppStyles.bodySans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mutedGray,
                              letterSpacing: 1.0,
                            ),
                          ),
                          if (stop.hotel == null)
                            TextButton.icon(
                              onPressed: onAddHotel,
                              icon: const Icon(Icons.add, size: 12, color: AppColors.sageGreen),
                              label: Text(
                                'Book',
                                style: AppStyles.bodySans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.sageGreen,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                        ],
                      ),
                    ),

                    if (stop.hotel == null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Text(
                          'No hotel selected for this city.',
                          style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray.withOpacity(0.6)),
                        ),
                      )
                    else
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        padding: const EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                          color: AppColors.softSage.withOpacity(0.1),
                          borderRadius: AppStyles.radiusMd,
                          border: Border.all(color: AppColors.softSage.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.hotel, size: 18, color: AppColors.sageGreen),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    stop.hotel!.name,
                                    style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '\$${stop.hotel!.pricePerNight.toStringAsFixed(0)}/night • ${stop.hotel!.rating} ★',
                                    style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 14, color: AppColors.terracotta),
                              onPressed: onDeleteHotel,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),

                    const Divider(color: AppColors.softSage, height: 1),

                    // Activities Section Header
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ACTIVITIES',
                            style: AppStyles.bodySans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mutedGray,
                              letterSpacing: 1.0,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: onAddActivity,
                            icon: const Icon(Icons.add, size: 12, color: AppColors.sageGreen),
                            label: Text(
                              'Add',
                              style: AppStyles.bodySans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.sageGreen,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Nested Activities List
                    if (stop.activities.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Text(
                          'No activities added to this stop yet.',
                          style: AppStyles.bodySans(
                            fontSize: 12,
                            color: AppColors.mutedGray.withOpacity(0.7),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: stop.activities.length,
                        itemBuilder: (context, actIndex) {
                          final act = stop.activities[actIndex];
                          return _buildActivityItem(act);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Activity act) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: AppColors.warmCream.withOpacity(0.4),
        borderRadius: AppStyles.radiusMd,
        border: Border.all(
          color: AppColors.softSage.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Activity Category Icon
          Icon(
            _getCategoryIcon(act.category),
            size: 16,
            color: AppColors.sageGreen,
          ),
          const SizedBox(width: 10),
          
          // Activity Name & Duration
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  act.name,
                  style: AppStyles.bodySans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepForest,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  '${act.durationHours.toStringAsFixed(0)}h • \$${act.cost.toStringAsFixed(0)}',
                  style: AppStyles.bodySans(
                    fontSize: 11,
                    color: AppColors.mutedGray,
                  ),
                ),
              ],
            ),
          ),
          
          // Delete Activity Button
          IconButton(
            icon: const Icon(Icons.close, size: 14, color: AppColors.terracotta),
            onPressed: () => onDeleteActivity(act.id),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Remove Activity',
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'adventure':
        return Icons.hiking_outlined;
      case 'culture':
        return Icons.menu_book_outlined;
      default:
        return Icons.tour_outlined;
    }
  }
}
