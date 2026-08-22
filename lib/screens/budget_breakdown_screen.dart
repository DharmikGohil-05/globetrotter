import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../models/activity.dart';
import '../services/storage_service.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../widgets/budget_chart_painter.dart';
import '../widgets/daily_bar_painter.dart';

class BudgetBreakdownScreen extends StatefulWidget {
  final String tripId;

  const BudgetBreakdownScreen({
    Key? key,
    required this.tripId,
  }) : super(key: key);

  @override
  State<BudgetBreakdownScreen> createState() => _BudgetBreakdownScreenState();
}

class _BudgetBreakdownScreenState extends State<BudgetBreakdownScreen> {
  final StorageService _storageService = StorageService();
  bool _isLoading = false;
  String? _errorMessage;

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

  Map<String, double> _calculateCategoryCosts(Trip trip) {
    double stayTotal = 0;
    double transportTotal = 0;
    double activitiesTotal = 0;
    double mealsTotal = 0;

    for (var stop in trip.stops) {
      final nights = stop.nights;
      if (stop.hotel != null) {
        stayTotal += nights * stop.hotel!.pricePerNight;
      } else {
        stayTotal += nights * 150.0; // Lodging base fallback
      }
      
      transportTotal += 120.0; // Transit transition base fee

      for (var act in stop.activities) {
        final cost = act.cost;
        final category = act.expenseCategory.toLowerCase();
        if (category == 'stay') {
          stayTotal += cost;
        } else if (category == 'transport') {
          transportTotal += cost;
        } else if (category == 'meals' || category == 'food') {
          mealsTotal += cost;
        } else {
          activitiesTotal += cost;
        }
      }
    }

    return {
      'Stay': stayTotal,
      'Transport': transportTotal,
      'Activities': activitiesTotal,
      'Meals': mealsTotal,
    };
  }

  List<double> _calculateDailyCosts(Trip trip, List<DateTime> dates) {
    final List<double> dailyCosts = List.filled(dates.length, 0.0);

    for (int i = 0; i < dates.length; i++) {
      final date = dates[i];
      double dayTotal = 0;

      for (var stop in trip.stops) {
        final start = DateTime(stop.startDate.year, stop.startDate.month, stop.startDate.day);
        final end = DateTime(stop.endDate.year, stop.endDate.month, stop.endDate.day);
        final cleanDate = DateTime(date.year, date.month, date.day);
        
        if ((cleanDate.isAfter(start) || cleanDate.isAtSameMomentAs(start)) &&
            (cleanDate.isBefore(end) || cleanDate.isAtSameMomentAs(end))) {
          
          if (stop.hotel != null) {
            dayTotal += stop.hotel!.pricePerNight;
          } else {
            dayTotal += 150.0;
          }
          
          final stopDates = _getTripDates(stop.startDate, stop.endDate);
          final dayOffset = stopDates.indexWhere((d) => d.year == date.year && d.month == date.month && d.day == date.day);
          
          if (dayOffset != -1) {
            for (int actIdx = 0; actIdx < stop.activities.length; actIdx++) {
              if (actIdx % stopDates.length == dayOffset) {
                dayTotal += stop.activities[actIdx].cost;
              }
            }
          }
        }
      }
      dailyCosts[i] = dayTotal;
    }

    return dailyCosts;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.warmCream,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.sageGreen),
              SizedBox(height: 16),
              Text('Analyzing cost structures...', style: TextStyle(color: AppColors.mutedGray)),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.warmCream,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.terracotta),
                const SizedBox(height: 16),
                Text('Overview Error', style: AppStyles.titleSerif(fontSize: 20)),
                const SizedBox(height: 8),
                Text(_errorMessage!, style: AppStyles.bodySans(color: AppColors.mutedGray), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => _errorMessage = null),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepForest),
                  child: Text('Retry', style: AppStyles.bodySans(color: AppColors.softWhite)),
                )
              ],
            ),
          ),
        ),
      );
    }

    final trip = _storageService.trips.firstWhere(
      (t) => t.id == widget.tripId,
      orElse: () => Trip(
        id: '',
        name: 'Curated Journey',
        destination: '',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        budget: 0,
        spent: 0,
        imagePath: 'assets/images/amalfi.png',
      ),
    );

    if (trip.id.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.warmCream,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.terracotta),
                const SizedBox(height: 16),
                Text('Journey Not Found', style: AppStyles.titleSerif(fontSize: 22)),
                const SizedBox(height: 8),
                Text(
                  'The requested journey details could not be found.',
                  style: AppStyles.bodySans(color: AppColors.mutedGray),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: AppColors.softWhite,
                    shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                  ),
                  child: Text('Return to Dashboard', style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (trip.stops.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.warmCream,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepForest, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text('Financial Overview', style: AppStyles.titleSerif(fontSize: 20)),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pie_chart_outline_rounded, size: 64, color: AppColors.mutedGray.withValues(alpha: 0.4)),
                const SizedBox(height: 16),
                Text('No financial records yet', style: AppStyles.titleSerif(fontSize: 20)),
                const SizedBox(height: 8),
                Text(
                  'Add stops and schedule daily experiences to calculate visual category breakdowns and daily graphs.',
                  style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dates = _getTripDates(trip.startDate, trip.endDate);
    final categoryCosts = _calculateCategoryCosts(trip);
    final dailyCosts = _calculateDailyCosts(trip, dates);

    final double totalEstimatedCost = categoryCosts.values.fold(0, (sum, val) => sum + val);
    final double budget = trip.budget;
    final double remaining = budget - totalEstimatedCost;
    final double avgPerDay = dates.isNotEmpty ? totalEstimatedCost / dates.length : 0.0;
    
    const double limitThreshold = 350.0;
    final bool isOverTripBudget = totalEstimatedCost > budget;
    final List<int> overBudgetDays = [];
    for (int i = 0; i < dailyCosts.length; i++) {
      if (dailyCosts[i] > limitThreshold) {
        overBudgetDays.add(i + 1);
      }
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;
    final double hPad = isDesktop ? 40.0 : 20.0;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepForest, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Financial Overview', style: AppStyles.titleSerif(fontSize: 20)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: isDesktop ? 20.0 : 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.deepForest,
                      borderRadius: AppStyles.radiusLg,
                      boxShadow: AppStyles.shadowMedium,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL ESTIMATED COST',
                          style: AppStyles.bodySans(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.softSage,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '\$${totalEstimatedCost.toStringAsFixed(0)}',
                          style: AppStyles.titleSerif(
                            fontSize: 36,
                            color: AppColors.softWhite,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Trip Budget: \$${budget.toStringAsFixed(0)}',
                              style: AppStyles.bodySans(fontSize: 12, color: AppColors.softWhite.withValues(alpha: 0.9)),
                            ),
                            Text(
                              remaining >= 0
                                  ? 'Remaining: \$${remaining.toStringAsFixed(0)}'
                                  : 'Deficit: -\$${remaining.abs().toStringAsFixed(0)}',
                              style: AppStyles.bodySans(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: remaining >= 0 ? AppColors.softSage : AppColors.terracotta,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (totalEstimatedCost / budget).clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: AppColors.softWhite.withValues(alpha: 0.15),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isOverTripBudget ? AppColors.terracotta : AppColors.sageGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (isOverTripBudget) _buildTripBudgetWarningBanner(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      borderRadius: AppStyles.radiusLg,
                      border: Border.all(color: AppColors.softSage.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EXPENSE CHANNELS',
                          style: AppStyles.bodySans(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.mutedGray,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            SizedBox(
                              width: 100,
                              height: 100,
                              child: CustomPaint(
                                painter: BudgetChartPainter(
                                  categoryCosts: categoryCosts,
                                  colors: const [
                                    AppColors.sageGreen,
                                    AppColors.terracotta,
                                    AppColors.deepForest,
                                    AppColors.dustyRose,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                children: [
                                  _buildCategoryLegendItem('Stay', categoryCosts['Stay'] ?? 0, AppColors.sageGreen, totalEstimatedCost),
                                  _buildCategoryLegendItem('Transport', categoryCosts['Transport'] ?? 0, AppColors.terracotta, totalEstimatedCost),
                                  _buildCategoryLegendItem('Activities', categoryCosts['Activities'] ?? 0, AppColors.deepForest, totalEstimatedCost),
                                  _buildCategoryLegendItem('Meals', categoryCosts['Meals'] ?? 0, AppColors.dustyRose, totalEstimatedCost),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      borderRadius: AppStyles.radiusLg,
                      border: Border.all(color: AppColors.softSage.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'DAILY SPENDING TREND',
                              style: AppStyles.bodySans(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.mutedGray,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.warmCream,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Avg: \$${avgPerDay.toStringAsFixed(0)}/d',
                                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.deepForest),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 140,
                          child: CustomPaint(
                            painter: DailyBarPainter(
                              dailyCosts: dailyCosts,
                              limitThreshold: limitThreshold,
                              barColor: AppColors.sageGreen.withValues(alpha: 0.75),
                              alertColor: AppColors.terracotta,
                              limitLineColor: AppColors.mutedGray.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (overBudgetDays.isNotEmpty) ...[
                    Text(
                      'EXPENDITURE ALERTS',
                      style: AppStyles.bodySans(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.mutedGray,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Column(
                      children: overBudgetDays.map((dayNum) {
                        final cost = dailyCosts[dayNum - 1];
                        return _buildDayBudgetWarningItem(dayNum, cost, limitThreshold);
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripBudgetWarningBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.terracotta.withValues(alpha: 0.1),
        borderRadius: AppStyles.radiusMd,
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.terracotta, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trip Budget Exceeded',
                  style: AppStyles.bodySans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.terracotta),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your planned travel expenses exceed the target allocation. Consider trimming activities or adjusting stay limits.',
                  style: AppStyles.bodySans(fontSize: 12, color: AppColors.deepForest),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryLegendItem(String category, double cost, Color color, double total) {
    final double pct = total > 0 ? (cost / total) * 100 : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              category,
              style: AppStyles.bodySans(fontSize: 13, color: AppColors.deepForest),
            ),
          ),
          Text(
            '\$${cost.toStringAsFixed(0)} (${pct.toStringAsFixed(0)}%)',
            style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.deepForest),
          ),
        ],
      ),
    );
  }

  Widget _buildDayBudgetWarningItem(int dayNum, double cost, double threshold) {
    final double overAmount = cost - threshold;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusMd,
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.terracotta,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.trending_up, size: 14, color: AppColors.softWhite),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Day $dayNum Spikes',
                    style: AppStyles.bodySans(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    '\$${overAmount.toStringAsFixed(0)} above threshold limit',
                    style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray),
                  ),
                ],
              ),
            ],
          ),
          Text(
            '\$${cost.toStringAsFixed(0)}',
            style: AppStyles.bodySans(fontWeight: FontWeight.bold, color: AppColors.terracotta),
          ),
        ],
      ),
    );
  }
}
