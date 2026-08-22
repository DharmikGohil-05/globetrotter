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
        width: 250,
        height: 310,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: AppStyles.radiusLg,
          boxShadow: AppStyles.shadowSoft,
        ),
        child: ClipRRect(
          borderRadius: AppStyles.radiusLg,
          child: Stack(
            children: [
              // Destination image
              Positioned.fill(
                child: Image.asset(
                  destination.imagePath,
                  fit: BoxFit.cover,
                ),
              ),

              // Dark gradient overlay
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.35),
                        Colors.transparent,
                        Colors.black.withOpacity(0.15),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // Glass information card
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: ClipRRect(
                  borderRadius: AppStyles.radiusMd,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 8,
                      sigmaY: 8,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softWhite.withOpacity(0.72),
                        border: Border.all(
                          color: AppColors.softWhite.withOpacity(0.55),
                          width: 1.2,
                        ),
                        borderRadius: AppStyles.radiusMd,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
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

                          const SizedBox(height: 3),

                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 12,
                                color: AppColors.mutedGray,
                              ),
                              const SizedBox(width: 3),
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