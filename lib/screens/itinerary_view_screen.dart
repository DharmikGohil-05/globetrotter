import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../models/activity.dart';
import '../services/storage_service.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import 'trip_calendar_screen.dart';

class ItineraryViewScreen extends StatefulWidget {
  final String tripId;

  const ItineraryViewScreen({
    Key? key,
    required this.tripId,
  }) : super(key: key);

  @override
  State<ItineraryViewScreen> createState() => _ItineraryViewScreenState();
}

class _ItineraryViewScreenState extends State<ItineraryViewScreen> {
  final StorageService _storageService = StorageService();
  bool _isListView = true; // toggle between List and Calendar View
  int _selectedDayIndex = 0; // for calendar view day select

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

  // Returns which stop is active on a given date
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

  // Group activities of a stop into its days (simulated by dividing index or custom time slots)
  List<Activity> _getActivitiesForDate(Stop? stop, DateTime date, List<DateTime> allTripDates) {
    if (stop == null) return [];
    
    // Find the relative day of the stop
    final stopDates = _getTripDates(stop.startDate, stop.endDate);
    final dayOffset = stopDates.indexWhere((d) => d.year == date.year && d.month == date.month && d.day == date.day);
    
    if (dayOffset == -1) return [];

    // Distribute stop's activities across its days for realistic timeline simulation
    final List<Activity> dayActs = [];
    for (int i = 0; i < stop.activities.length; i++) {
      // Simple hash to distribute activities evenly among stay nights
      if (i % stopDates.length == dayOffset) {
        dayActs.add(stop.activities[i]);
      }
    }

    // Sort by scheduled time string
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

  @override
  Widget build(BuildContext context) {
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
                  'The requested journey details could not be found. It may have been removed.',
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

    final tripDates = _getTripDates(trip.startDate, trip.endDate);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Luxurious Editorial Header Banner
          SliverAppBar(
            expandedHeight: 220.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.deepForest,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.softWhite, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_month_outlined, color: AppColors.softWhite),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TripCalendarScreen(tripId: widget.tripId),
                    ),
                  );
                },
                tooltip: 'Visual Grid Timeline',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(
                'Digital Travel Journal',
                style: AppStyles.titleSerif(
                  fontSize: 16,
                  color: AppColors.softWhite,
                  fontWeight: FontWeight.w400,
                ),
              ),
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
                          Colors.black.withOpacity(0.4),
                          Colors.black.withOpacity(0.1),
                          Colors.black.withOpacity(0.6),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  // Trip metadata layout
                  Positioned(
                    bottom: 24,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_formatDateShort(trip.startDate)} – ${_formatDateShort(trip.endDate)} • ${trip.totalStopsCount} stops',
                          style: AppStyles.bodySans(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.softSage,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          trip.name,
                          style: AppStyles.titleSerif(
                            fontSize: 28,
                            color: AppColors.softWhite,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Layout Views View Toggler Selector
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: MediaQuery.of(context).size.width > 1024 ? 40.0 : 20.0,
                right: MediaQuery.of(context).size.width > 1024 ? 40.0 : 20.0,
                top: 20.0,
                bottom: 10.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isListView ? 'CHRONOLOGICAL JOURNAL' : 'DAILY AGENDA VIEW',
                    style: AppStyles.bodySans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mutedGray,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Row(
                    children: [
                      _buildToggleButton(
                        icon: Icons.splitscreen_outlined,
                        isActive: _isListView,
                        onTap: () => setState(() => _isListView = true),
                        tooltip: 'List View',
                      ),
                      const SizedBox(width: 8),
                      _buildToggleButton(
                        icon: Icons.calendar_view_day_outlined,
                        isActive: !_isListView,
                        onTap: () => setState(() => _isListView = false),
                        tooltip: 'Agenda View',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Conditional View Rendering
          if (_isListView)
            _buildSliverList(trip, tripDates)
          else
            _buildSliverAgenda(trip, tripDates),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.sageGreen : AppColors.softWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? Colors.transparent : AppColors.softSage,
          ),
          boxShadow: isActive ? AppStyles.shadowSoft : null,
        ),
        child: Icon(
          icon,
          size: 16,
          color: isActive ? AppColors.softWhite : AppColors.mutedGray,
        ),
      ),
    );
  }

  // 1. CHRONOLOGICAL JOURNAL - List View Builder
  Widget _buildSliverList(Trip trip, List<DateTime> dates) {
    if (dates.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Text('Itinerary empty.', style: AppStyles.bodySans(color: AppColors.mutedGray)),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final date = dates[index];
          final stop = _getStopForDate(trip.stops, date);
          final activities = _getActivitiesForDate(stop, date, dates);

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width > 1024 ? 40.0 : 20.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day Title Banner
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'DAY ${(index + 1).toString().padLeft(2, '0')}',
                          style: AppStyles.titleSerif(
                            fontSize: 22,
                            color: AppColors.deepForest,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${_formatDayName(date)}, ${_formatDateShort(date)}',
                          style: AppStyles.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                    if (stop != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.softSage,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          stop.cityName.toUpperCase(),
                          style: AppStyles.bodySans(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForest,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // Activities list for this day
                if (activities.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      borderRadius: AppStyles.radiusMd,
                      border: Border.all(color: AppColors.softSage.withOpacity(0.3)),
                    ),
                    child: Text(
                      'No activities scheduled. Time to wander and explore local paths.',
                      style: AppStyles.bodySans(
                        fontSize: 13,
                        color: AppColors.mutedGray.withOpacity(0.8),
                        height: 1.4,
                      ),
                    ),
                  )
                else
                  Column(
                    children: activities.map((act) => _buildJournalActivityCard(act)).toList(),
                  ),
                
                const SizedBox(height: 8),
                const Divider(color: AppColors.softSage, height: 1),
              ],
            ),
          );
        },
        childCount: dates.length,
      ),
    );
  }

  // Visual card representing journal activity item
  Widget _buildJournalActivityCard(Activity act) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusMd,
        boxShadow: AppStyles.shadowSoft,
        border: Border.all(
          color: AppColors.softSage.withOpacity(0.3),
        ),
      ),
      child: ClipRRect(
        borderRadius: AppStyles.radiusMd,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left color line indicating category
              Container(
                width: 4,
                color: _getCategoryColor(act.category),
              ),
              
              // Image display
              SizedBox(
                width: 70,
                child: Image.asset(
                  act.imagePath,
                  fit: BoxFit.cover,
                ),
              ),
              
              // Activity Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            act.timeString,
                            style: AppStyles.bodySans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sageGreen,
                            ),
                          ),
                          Text(
                            '\$${act.cost.toStringAsFixed(0)}',
                            style: AppStyles.bodySans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        act.name,
                        style: AppStyles.bodySans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForest,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        act.description,
                        style: AppStyles.bodySans(
                          fontSize: 12,
                          color: AppColors.mutedGray,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. DAILY AGENDA - Timeline Day agenda View Builder
  Widget _buildSliverAgenda(Trip trip, List<DateTime> dates) {
    if (dates.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox());
    }

    final activeDate = dates[_selectedDayIndex];
    final activeStop = _getStopForDate(trip.stops, activeDate);
    final activeActivities = _getActivitiesForDate(activeStop, activeDate, dates);

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Horizontal Day select list
          SizedBox(
            height: 76,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final date = dates[index];
                final isSelected = _selectedDayIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  child: Container(
                    width: 56,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.deepForest : AppColors.softWhite,
                      borderRadius: AppStyles.radiusMd,
                      border: Border.all(
                        color: isSelected ? Colors.transparent : AppColors.softSage,
                      ),
                      boxShadow: isSelected ? AppStyles.shadowSoft : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'DAY',
                          style: AppStyles.bodySans(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? AppColors.softSage : AppColors.mutedGray,
                          ),
                        ),
                        Text(
                          (index + 1).toString().padLeft(2, '0'),
                          style: AppStyles.titleSerif(
                            fontSize: 16,
                            color: isSelected ? AppColors.softWhite : AppColors.deepForest,
                          ),
                        ),
                        Text(
                          _formatDateShort(date),
                          style: AppStyles.bodySans(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? AppColors.softSage : AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const Divider(color: AppColors.softSage, height: 1),

          // Selected Day Agenda Detail Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_formatDayName(activeDate)}, ${_formatDateShort(activeDate)}'
                      .toUpperCase(),
                  style: AppStyles.bodySans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.mutedGray,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  activeStop != null 
                      ? 'Stay in ${activeStop.cityName}, ${activeStop.country}'
                      : 'Transit day / Wander freely',
                  style: AppStyles.titleSerif(fontSize: 22, color: AppColors.deepForest),
                ),
              ],
            ),
          ),

          // Visual Agenda timeline entries list
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: activeActivities.isEmpty
                  ? Center(
                      child: Text(
                        'No activities scheduled for today.',
                        style: AppStyles.bodySans(color: AppColors.mutedGray),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeActivities.length,
                      itemBuilder: (context, index) {
                        final act = activeActivities[index];
                        return _buildAgendaTimelineItem(act, index == activeActivities.length - 1);
                      },
                    ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildAgendaTimelineItem(Activity act, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hour label
          SizedBox(
            width: 50,
            child: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                act.timeString,
                style: AppStyles.bodySans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForest,
                ),
              ),
            ),
          ),
          
          // Timeline connector
          SizedBox(
            width: 24,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 1.5,
                    color: isLast ? Colors.transparent : AppColors.sageGreen.withOpacity(0.5),
                  ),
                ),
                Positioned(
                  top: 10,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.sageGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Details Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(color: AppColors.softSage.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          act.name,
                          style: AppStyles.bodySans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForest,
                          ),
                        ),
                        Text(
                          '\$${act.cost.toStringAsFixed(0)}',
                          style: AppStyles.bodySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      act.description,
                      style: AppStyles.bodySans(
                        fontSize: 12,
                        color: AppColors.mutedGray,
                      ),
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

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return AppColors.terracotta;
      case 'adventure':
        return AppColors.warning;
      case 'culture':
        return AppColors.dustyRose;
      default:
        return AppColors.sageGreen;
    }
  }
}
