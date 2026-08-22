import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class DestinationCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback? onTap;

  const DestinationCard({
    Key? key,
    required this.destination,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: AppStyles.radiusLg,
          boxShadow: AppStyles.shadowSoft,
        ),
        child: ClipRRect(
          borderRadius: AppStyles.radiusLg,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              Image.asset(
                destination.imagePath,
                fit: BoxFit.cover,
              ),
              // Dark gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.4),
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.1),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // Glass card for labels at the bottom
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: ClipRRect(
                  borderRadius: AppStyles.radiusMd,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softWhite.withOpacity(0.65),
                        border: Border.all(
                          color: AppColors.softWhite.withOpacity(0.55),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            destination.name,
                            style: AppStyles.bodySans(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AppColors.deepForest,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 12,
                                color: AppColors.mutedGray,
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  destination.country,
                                  style: AppStyles.bodySans(
                                    fontSize: 12,
                                    color: AppColors.mutedGray,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
