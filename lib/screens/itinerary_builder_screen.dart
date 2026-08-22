import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../services/storage_service.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../widgets/timeline_item_widget.dart';
import 'city_search_screen.dart';
import 'activity_search_screen.dart';
import 'hotel_search_screen.dart';

class ItineraryBuilderScreen extends StatefulWidget {
  final String tripId;

  const ItineraryBuilderScreen({
    Key? key,
    required this.tripId,
  }) : super(key: key);

  @override
  State<ItineraryBuilderScreen> createState() => _ItineraryBuilderScreenState();
}

class _ItineraryBuilderScreenState extends State<ItineraryBuilderScreen> {
  final StorageService _storageService = StorageService();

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

  void _addStop() {
    final trip = _storageService.trips.firstWhere((t) => t.id == widget.tripId);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CitySearchScreen(targetTrip: trip),
      ),
    );
  }

  void _editStopDates(Stop stop) async {
    final trip = _storageService.trips.firstWhere((t) => t.id == widget.tripId);
    
    final pickedRange = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: stop.startDate, end: stop.endDate),
      firstDate: trip.startDate,
      lastDate: trip.endDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.sageGreen,
              onPrimary: AppColors.softWhite,
              surface: AppColors.warmCream,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      final updatedStop = stop.copyWith(
        startDate: pickedRange.start,
        endDate: pickedRange.end,
      );
      await _storageService.updateStopInTrip(widget.tripId, updatedStop);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Dates updated for ${stop.cityName}.',
              style: AppStyles.bodySans(color: AppColors.softWhite),
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
          ),
        );
      }
    }
  }

  void _deleteStop(Stop stop) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.warmCream,
        shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
        title: Text(
          'Remove City Stop',
          style: AppStyles.titleSerif(fontSize: 20),
        ),
        content: Text(
          'Are you sure you want to remove the stop "${stop.cityName}" and all its activities?',
          style: AppStyles.bodySans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppStyles.bodySans(color: AppColors.mutedGray, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _storageService.deleteStopFromTrip(widget.tripId, stop.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Stop removed from journey.',
                    style: AppStyles.bodySans(color: AppColors.softWhite),
                  ),
                  backgroundColor: AppColors.terracotta,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              foregroundColor: AppColors.softWhite,
            ),
            child: Text(
              'Remove',
              style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _addActivity(Stop stop) {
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

  void _deleteActivity(String stopId, String activityId) {
    _storageService.deleteActivityFromStop(widget.tripId, stopId, activityId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Activity removed.',
          style: AppStyles.bodySans(color: AppColors.softWhite),
        ),
        backgroundColor: AppColors.terracotta,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
      ),
    );
  }

  void _addHotel(Stop stop) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HotelSearchScreen(
          tripId: widget.tripId,
          stopId: stop.id,
          cityName: stop.cityName,
        ),
      ),
    );
  }

  void _deleteHotel(Stop stop) {
    final updatedStop = stop.copyWith(hotel: null);
    _storageService.updateStopInTrip(widget.tripId, updatedStop);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Hotel reservation removed.',
          style: AppStyles.bodySans(color: AppColors.softWhite),
        ),
        backgroundColor: AppColors.terracotta,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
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

    final totalSpent = trip.totalSpentCalculated;
    final progress = trip.progressPercentage;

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
        title: Text('Itinerary Builder', style: AppStyles.titleSerif(fontSize: 20)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: hPad, vertical: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    borderRadius: AppStyles.radiusLg,
                    border: Border.all(color: AppColors.softSage.withOpacity(0.4)),
                    boxShadow: AppStyles.shadowSoft,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  trip.name.toUpperCase(),
                                  style: AppStyles.bodySans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.sageGreen,
                                    letterSpacing: 1.0,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${trip.totalNights} Nights • ${trip.totalStopsCount} Stops',
                                  style: AppStyles.titleSerif(fontSize: 18),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.deepForest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '\$${totalSpent.toStringAsFixed(0)} / \$${trip.budget.toStringAsFixed(0)}',
                              style: AppStyles.bodySans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.softWhite,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor: AppColors.softSage.withOpacity(0.5),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            progress > 0.9 ? AppColors.warning : AppColors.sageGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatDate(trip.startDate)}  –  ${_formatDate(trip.endDate)}',
                        style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: trip.stops.isEmpty
                      ? _buildEmptyState()
                      : Theme(
                          data: Theme.of(context).copyWith(
                            canvasColor: Colors.transparent,
                          ),
                          child: ReorderableListView.builder(
                            padding: const EdgeInsets.only(bottom: 100),
                            physics: const BouncingScrollPhysics(),
                            itemCount: trip.stops.length,
                            itemBuilder: (context, index) {
                              final stop = trip.stops[index];
                              return ReorderableDelayedDragStartListener(
                                key: ValueKey(stop.id),
                                index: index,
                                child: TimelineItemWidget(
                                  stop: stop,
                                  index: index,
                                  isFirst: index == 0,
                                  isLast: index == trip.stops.length - 1,
                                  onEditStop: () => _editStopDates(stop),
                                  onDeleteStop: () => _deleteStop(stop),
                                  onAddActivity: () => _addActivity(stop),
                                  onDeleteActivity: (actId) => _deleteActivity(stop.id, actId),
                                  onAddHotel: () => _addHotel(stop),
                                  onDeleteHotel: () => _deleteHotel(stop),
                                  dragHandle: const Icon(
                                    Icons.drag_indicator,
                                    color: AppColors.softWhite,
                                    size: 20,
                                  ),
                                ),
                              );
                            },
                            onReorder: (oldIndex, newIndex) async {
                              await _storageService.reorderStopsInTrip(widget.tripId, oldIndex, newIndex);
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: trip.stops.isNotEmpty 
          ? FloatingActionButton.extended(
              onPressed: _addStop,
              backgroundColor: AppColors.deepForest,
              foregroundColor: AppColors.softWhite,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(
                'Add City Stop',
                style: AppStyles.bodySans(fontWeight: FontWeight.w600, color: AppColors.softWhite),
              ),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 64, color: AppColors.mutedGray.withOpacity(0.4)),
            const SizedBox(height: 20),
            Text(
              'Your journey timeline is empty',
              style: AppStyles.titleSerif(fontSize: 20, color: AppColors.deepForest),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add multi-city stops to begin visual construction of your itinerary.',
              style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addStop,
              icon: const Icon(Icons.add_location_alt_outlined, size: 16),
              label: Text(
                'Add First Stop',
                style: AppStyles.bodySans(fontWeight: FontWeight.w600, color: AppColors.softWhite),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sageGreen,
                foregroundColor: AppColors.softWhite,
                shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
