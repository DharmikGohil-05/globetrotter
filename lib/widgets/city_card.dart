import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class CityCard extends StatelessWidget {
  final Map<String, dynamic> cityData;
  final VoidCallback onAddTap;

  const CityCard({
    Key? key,
    required this.cityData,
    required this.onAddTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cityName = cityData['name'] ?? '';
    final country = cityData['country'] ?? '';
    final cost = cityData['cost'] ?? '\$\$';
    final popularity = cityData['popularity'] ?? '';
    final imagePath = cityData['image'] ?? 'assets/images/amalfi.png';

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: ClipRRect(
        borderRadius: AppStyles.radiusLg,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.softWhite.withValues(alpha: 0.65),
              borderRadius: AppStyles.radiusLg,
              border: Border.all(
                color: AppColors.softWhite.withValues(alpha: 0.55),
                width: 1.5,
              ),
              boxShadow: AppStyles.shadowSoft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.2),
                                Colors.black.withValues(alpha: 0.5),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          right: 12,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.deepForest.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  popularity.toUpperCase(),
                                  style: AppStyles.bodySans(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.softWhite,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.softWhite.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  cost,
                                  style: AppStyles.bodySans(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cityName,
                                style: AppStyles.titleSerif(
                                  fontSize: 22,
                                  color: AppColors.softWhite,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 11,
                                    color: AppColors.softSage,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    country,
                                    style: AppStyles.bodySans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.softSage,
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recommended Destination',
                          style: AppStyles.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedGray,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: onAddTap,
                        icon: const Icon(Icons.add, size: 14, color: AppColors.softWhite),
                        label: Text(
                          'Add to Trip',
                          style: AppStyles.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.softWhite,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.sageGreen,
                          foregroundColor: AppColors.softWhite,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppStyles.radiusMd,
                          ),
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
    );
  }
}
