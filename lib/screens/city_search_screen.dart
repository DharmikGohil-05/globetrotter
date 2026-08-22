import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../services/storage_service.dart';
import '../widgets/city_card.dart';

class CitySearchScreen extends StatefulWidget {
  final Trip? targetTrip;

  const CitySearchScreen({
    Key? key,
    this.targetTrip,
  }) : super(key: key);

  @override
  State<CitySearchScreen> createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final StorageService _storageService = StorageService();
  String _searchQuery = '';
  String _selectedRegion = 'All';

  final List<String> _regions = ['All', 'Europe', 'Asia', 'Nordics'];

  @override
  Widget build(BuildContext context) {
    // Filter list of cities based on search query and region
    final filteredCities = _storageService.availableCities.where((city) {
      final name = (city['name'] as String).toLowerCase();
      final country = (city['country'] as String).toLowerCase();
      final region = city['region'] as String;
      
      final matchesSearch = name.contains(_searchQuery.toLowerCase()) || 
                            country.contains(_searchQuery.toLowerCase());
      
      final matchesRegion = _selectedRegion == 'All' || region == _selectedRegion;

      return matchesSearch && matchesRegion;
    }).toList();

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;
    final bool isTablet = screenWidth >= 600 && screenWidth <= 1024;
    final double hPad = isDesktop ? 40.0 : 20.0;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.targetTrip != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.deepForest, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Text('Discover Cities', style: AppStyles.titleSerif(fontSize: 22)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(color: AppColors.softSage.withOpacity(0.5)),
                  boxShadow: AppStyles.shadowSoft,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.mutedGray, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search city or country...',
                          hintStyle: AppStyles.bodySans(color: AppColors.mutedGray.withOpacity(0.6), fontSize: 14),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Region Filter Chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _regions.length,
                itemBuilder: (context, index) {
                  final reg = _regions[index];
                  final isSelected = _selectedRegion == reg;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedRegion = reg),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.sageGreen : AppColors.softWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSelected ? Colors.transparent : AppColors.softSage),
                        boxShadow: isSelected ? AppStyles.shadowSoft : null,
                      ),
                      child: Text(
                        reg,
                        style: AppStyles.bodySans(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? AppColors.softWhite : AppColors.mutedGray),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Results
            Expanded(
              child: filteredCities.isEmpty
                  ? _buildEmptyState()
                  : (isDesktop || isTablet)
                      ? GridView.builder(
                          padding: EdgeInsets.only(left: hPad, right: hPad, bottom: isDesktop ? 40.0 : 100.0),
                          physics: const BouncingScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isDesktop ? 1.35 : 1.15,
                ),
                          itemCount: filteredCities.length,
                          itemBuilder: (context, index) {
                            final city = filteredCities[index];
                            return CityCard(cityData: city, onAddTap: () => _onAddCityToTrip(city));
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 100.0),
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredCities.length,
                          itemBuilder: (context, index) {
                            final city = filteredCities[index];
                            return CityCard(cityData: city, onAddTap: () => _onAddCityToTrip(city));
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAddCityToTrip(Map<String, dynamic> city) {
    if (widget.targetTrip != null) {
      // Direct add to target trip
      _promptStopDates(widget.targetTrip!, city);
    } else {
      // Prompt selector to choose which trip to add
      final activeTrips = _storageService.trips.where((t) => !t.isPast).toList();
      if (activeTrips.isEmpty) {
        // Warn no trip exists and route to Create
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No active trips found. Please curate a new trip first.',
              style: AppStyles.bodySans(color: AppColors.softWhite),
            ),
            backgroundColor: AppColors.terracotta,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
          ),
        );
        return;
      }
      
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.warmCream,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SELECT JOURNEY',
                  style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.0),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add ${city['name']} Stop To:',
                  style: AppStyles.titleSerif(fontSize: 22),
                ),
                const SizedBox(height: 16),
                
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: activeTrips.length,
                    itemBuilder: (context, index) {
                      final trip = activeTrips[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.softWhite,
                          borderRadius: AppStyles.radiusMd,
                          border: Border.all(color: AppColors.softSage.withOpacity(0.4)),
                        ),
                        child: ListTile(
                          title: Text(
                            trip.name,
                            style: AppStyles.bodySans(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          subtitle: Text(
                            '${trip.totalStopsCount} stops planned',
                            style: AppStyles.bodySans(fontSize: 12, color: AppColors.mutedGray),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.sageGreen),
                          onTap: () {
                            Navigator.of(context).pop(); // dismiss sheet
                            _promptStopDates(trip, city);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
  }

  void _promptStopDates(Trip trip, Map<String, dynamic> city) async {
    // Show date range picker for the stop stay dates. Ensure it fits within the trip dates.
    final pickedRange = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: trip.startDate,
        end: trip.startDate.add(const Duration(days: 4)),
      ),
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
      final stop = Stop(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cityName: city['name'],
        country: city['country'],
        startDate: pickedRange.start,
        endDate: pickedRange.end,
        imagePath: city['image'],
        activities: [],
      );

      await _storageService.addStopToTrip(trip.id, stop);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added ${stop.cityName} stop to "${trip.name}"!',
              style: AppStyles.bodySans(color: AppColors.softWhite),
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
          ),
        );
        
        // If we came from ItineraryBuilder, pop back
        if (widget.targetTrip != null) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off_outlined, size: 48, color: AppColors.mutedGray.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No cities match search.',
            style: AppStyles.titleSerif(fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            'Try filtering by region or clear the search query.',
            style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
          ),
        ],
      ),
    );
  }
}
