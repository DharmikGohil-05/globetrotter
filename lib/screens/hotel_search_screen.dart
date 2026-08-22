import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../models/hotel.dart';
import '../services/hotel_service.dart';
import '../services/storage_service.dart';

class HotelSearchScreen extends StatefulWidget {
  final String tripId;
  final String stopId;
  final String cityName;

  const HotelSearchScreen({
    Key? key,
    required this.tripId,
    required this.stopId,
    required this.cityName,
  }) : super(key: key);

  @override
  State<HotelSearchScreen> createState() => _HotelSearchScreenState();
}

class _HotelSearchScreenState extends State<HotelSearchScreen> {
  final HotelService _hotelService = HotelService();
  final StorageService _storageService = StorageService();
  
  bool _isLoading = true;
  List<Hotel> _hotels = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHotels();
  }

  Future<void> _fetchHotels() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await _hotelService.searchHotels(widget.cityName);
      setState(() {
        _hotels = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load hotels. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _selectHotel(Hotel hotel) async {
    final trip = _storageService.trips.firstWhere((t) => t.id == widget.tripId);
    final stop = trip.stops.firstWhere((s) => s.id == widget.stopId);
    
    final updatedStop = stop.copyWith(hotel: hotel);
    await _storageService.updateStopInTrip(widget.tripId, updatedStop);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hotel "${hotel.name}" added to your stay!', style: AppStyles.bodySans(color: AppColors.softWhite)),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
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
        title: Text('Select Hotel: ${widget.cityName}', style: AppStyles.titleSerif(fontSize: 20)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10),
              child: Text(
                'CURATED STAYS',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray, letterSpacing: 1.5),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.sageGreen))
                  : _error != null
                      ? _buildErrorState()
                      : _hotels.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              padding: EdgeInsets.only(left: hPad, right: hPad, bottom: 40),
                              itemCount: _hotels.length,
                              itemBuilder: (context, index) {
                                final hotel = _hotels[index];
                                return _buildHotelCard(hotel);
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotelCard(Hotel hotel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusLg,
        boxShadow: AppStyles.shadowSoft,
        border: Border.all(color: AppColors.softSage.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            child: Image.asset(
              hotel.imagePath,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hotel.name,
                        style: AppStyles.titleSerif(fontSize: 18),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.softSage, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(hotel.rating.toString(), style: AppStyles.bodySans(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  hotel.description,
                  style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price per night', style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray)),
                        Text('\$${hotel.pricePerNight.toStringAsFixed(0)}', style: AppStyles.titleSerif(fontSize: 20, color: AppColors.deepForest)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => _selectHotel(hotel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sageGreen,
                        foregroundColor: AppColors.softWhite,
                        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                        elevation: 0,
                      ),
                      child: Text('Select Stay', style: AppStyles.bodySans(fontWeight: FontWeight.bold, color: AppColors.softWhite)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.terracotta),
          const SizedBox(height: 16),
          Text(_error!, style: AppStyles.titleSerif(fontSize: 18)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchHotels,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.hotel_outlined, size: 48, color: AppColors.mutedGray),
          const SizedBox(height: 16),
          Text('No hotels found in ${widget.cityName}', style: AppStyles.titleSerif(fontSize: 18)),
        ],
      ),
    );
  }
}
