import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../models/activity.dart';
import '../services/storage_service.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import 'activity_search_screen.dart';

class TripCalendarScreen extends StatefulWidget {
  final String tripId;

  const TripCalendarScreen({
    Key? key,
    required this.tripId,
  }) : super(key: key);

  @override
  State<TripCalendarScreen> createState() => _TripCalendarScreenState();
}

class _TripCalendarScreenState extends State<TripCalendarScreen> {
  final StorageService _storageService = StorageService();
  
  // Set which day index is currently expanded (null if none, default expands index 0)
  int? _expandedDayIndex = 0;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _storageService.addListener(_onStorageChanged);
    
    // Set default selected date as start date of trip
    final trips = _storageService.trips.where((t) => t.id == widget.tripId);
    if (trips.isNotEmpty) {
      _selectedDate = trips.first.startDate;
    }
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

  List<Activity> _getActivitiesForDate(Stop? stop, DateTime date, List<DateTime> allTripDates) {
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

  void _reorderActivity(Stop stop, Activity act, bool moveUp) {
    final index = stop.activities.indexOf(act);
    if (index == -1) return;

    final targetIndex = moveUp ? index - 1 : index + 1;
    if (targetIndex < 0 || targetIndex >= stop.activities.length) return;

    final List<Activity> updatedActivities = List.from(stop.activities);
    
    final tempTime = updatedActivities[index].timeString;
    final targetTime = updatedActivities[targetIndex].timeString;

    updatedActivities[index] = updatedActivities[index].copyWith(timeString: targetTime);
    updatedActivities[targetIndex] = updatedActivities[targetIndex].copyWith(timeString: tempTime);

    final temp = updatedActivities[index];
    updatedActivities[index] = updatedActivities[targetIndex];
    updatedActivities[targetIndex] = temp;

    final updatedStop = stop.copyWith(activities: updatedActivities);
    _storageService.updateStopInTrip(widget.tripId, updatedStop);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Activity order updated.', style: AppStyles.bodySans(color: AppColors.softWhite)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
      ),
    );
  }

  void _addActivityToStop(Stop stop) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActivitySearchScreen(
          tripId: widget.tripId,
          stopId: stop.id,
          cityName: stop.cityName,
        ),
      ),
    );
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final dates = _getTripDates(trip.startDate, trip.endDate);
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;
    final bool isTablet = screenWidth > 600 && screenWidth <= 1024;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepForest, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Visual Calendar',
          style: AppStyles.titleSerif(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                // Selected Date Summary Bar
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    border: Border(
                      bottom: BorderSide(color: AppColors.softSage.withOpacity(0.4)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SELECTED DATE',
                            style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.2),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatDayName(_selectedDate)}, ${_formatDateShort(_selectedDate)}',
                            style: AppStyles.titleSerif(fontSize: isDesktop ? 24 : 18),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.softSage,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getStopForDate(trip.stops, _selectedDate)?.cityName.toUpperCase() ?? 'TRANSIT',
                          style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.deepForest, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main calendar scroll list / grid
                Expanded(
                  child: isDesktop || isTablet
                      ? GridView.builder(
                          padding: EdgeInsets.only(
                            left: isDesktop ? 40 : 20,
                            right: isDesktop ? 40 : 20,
                            top: 24,
                            bottom: 100,
                          ),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isDesktop ? 3 : 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: dates.length,
                          itemBuilder: (context, index) => _buildDateCard(dates[index], index, trip, dates, true),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                          physics: const BouncingScrollPhysics(),
                          itemCount: dates.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _buildDateCard(dates[index], index, trip, dates, false),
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

  Widget _buildDateCard(DateTime date, int index, Trip trip, List<DateTime> dates, bool isGrid) {
    final stop = _getStopForDate(trip.stops, date);
    final activities = _getActivitiesForDate(stop, date, dates);
    final isExpanded = _expandedDayIndex == index;
    final isCurrentSelected = _selectedDate.year == date.year &&
        _selectedDate.month == date.month &&
        _selectedDate.day == date.day;

    return Container(
      decoration: BoxDecoration(
        color: isCurrentSelected ? AppColors.softWhite : AppColors.softWhite.withOpacity(0.7),
        borderRadius: AppStyles.radiusLg,
        border: Border.all(
          color: isCurrentSelected ? AppColors.sageGreen : AppColors.softSage.withOpacity(0.4),
          width: isCurrentSelected ? 1.5 : 1,
        ),
        boxShadow: isCurrentSelected ? AppStyles.shadowSoft : null,
      ),
      child: ClipRRect(
        borderRadius: AppStyles.radiusLg,
        child: Column(
          children: [
            // Day Header Section
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              onTap: () {
                setState(() {
                  _selectedDate = date;
                  if (!isGrid) {
                    _expandedDayIndex = isExpanded ? null : index;
                  } else {
                    _expandedDayIndex = index;
                  }
                });
              },
              title: Row(
                children: [
                  Text(
                    'Day ${(index + 1).toString().padLeft(2, '0')}',
                    style: AppStyles.titleSerif(fontSize: 16, color: AppColors.deepForest),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_formatDateShort(date)}',
                    style: AppStyles.bodySans(fontSize: 12, color: AppColors.mutedGray),
                  ),
                ],
              ),
              subtitle: stop != null
                  ? Text(
                      stop.cityName,
                      style: AppStyles.bodySans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.sageGreen,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : null,
              trailing: !isGrid ? Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                color: AppColors.mutedGray,
              ) : null,
            ),

            // Activities List
            if (isGrid || isExpanded) ...[
              const Divider(color: AppColors.softSage, height: 1),
              
              if (stop != null)
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 8.0, top: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'PLANNED',
                        style: AppStyles.bodySans(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.mutedGray),
                      ),
                      IconButton(
                        onPressed: () => _addActivityToStop(stop),
                        icon: const Icon(Icons.add, size: 14, color: AppColors.sageGreen),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                
              Expanded(
                flex: isGrid ? 1 : 0,
                child: activities.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'No activities.',
                          style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: !isGrid,
                        physics: isGrid ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                        itemCount: activities.length,
                        itemBuilder: (context, actIndex) {
                          final act = activities[actIndex];
                          return _buildActivityRow(stop!, act, actIndex == 0, actIndex == activities.length - 1, isGrid);
                        },
                      ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActivityRow(Stop stop, Activity act, bool isFirstAct, bool isLastAct, bool isGrid) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.warmCream.withOpacity(0.4),
        borderRadius: AppStyles.radiusMd,
        border: Border.all(color: AppColors.softSage.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(
            act.timeString,
            style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.sageGreen),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              act.name,
              style: AppStyles.bodySans(fontSize: 11, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!isGrid) // Only show reorder arrows on mobile/list for simplicity in grid
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_upward, size: 12, color: isFirstAct ? Colors.transparent : AppColors.sageGreen),
                  onPressed: isFirstAct ? null : () => _reorderActivity(stop, act, true),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                IconButton(
                  icon: Icon(Icons.arrow_downward, size: 12, color: isLastAct ? Colors.transparent : AppColors.sageGreen),
                  onPressed: isLastAct ? null : () => _reorderActivity(stop, act, false),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
