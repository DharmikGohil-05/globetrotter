import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class ActivityCard extends StatelessWidget {
  final Map<String, dynamic> activityData;
  final VoidCallback onAddTap;

  const ActivityCard({
    Key? key,
    required this.activityData,
    required this.onAddTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final name = activityData['name'] ?? '';
    final description = activityData['desc'] ?? '';
    final duration = activityData['duration'] ?? 2.0;
    final cost = activityData['cost'] ?? 0.0;
    final category = activityData['category'] ?? 'Sightseeing';
    final imagePath = activityData['image'] ?? 'assets/images/amalfi.png';

    // Pick category color badge
    Color categoryBg;
    Color categoryText = AppColors.softWhite;
    switch (category.toLowerCase()) {
      case 'food':
        categoryBg = AppColors.terracotta;
        break;
      case 'adventure':
        categoryBg = AppColors.warning;
        categoryText = AppColors.deepForest;
        break;
      case 'culture':
        categoryBg = AppColors.dustyRose;
        categoryText = AppColors.deepForest;
        break;
      default:
        categoryBg = AppColors.sageGreen;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
            child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Activity Image Left Section
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(15),
              bottomLeft: Radius.circular(15),
            ),
            child: SizedBox(
              width: 110,
              height: 140,
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Activity Information Right Section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Category Badge & Cost/Duration Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: categoryBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          category.toUpperCase(),
                          style: AppStyles.bodySans(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: categoryText,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Text(
                        '${duration.toStringAsFixed(0)}h • \$${cost.toStringAsFixed(0)}',
                        style: AppStyles.bodySans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  
                  // Activity Name
                  Text(
                    name,
                    style: AppStyles.bodySans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepForest,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // Description
                  Text(
                    description,
                    style: AppStyles.bodySans(
                      fontSize: 12,
                      color: AppColors.mutedGray,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // Add Activity Button
                  Align(
                    alignment: Alignment.bottomRight,
                    child: TextButton.icon(
                      onPressed: onAddTap,
                      icon: const Icon(Icons.add, size: 14, color: AppColors.sageGreen),
                      label: Text(
                        'Add Activity',
                        style: AppStyles.bodySans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sageGreen,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  ),
),
    );
  }
}
