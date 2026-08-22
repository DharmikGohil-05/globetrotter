import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/trip.dart';
import '../models/stop.dart';
import '../models/activity.dart';
import '../models/destination.dart';

class StorageService extends ChangeNotifier {
  // Singleton Pattern
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;
    await _loadInitialData();
    _isInitialized = true;
  }

  // Auth State
  bool _isLoggedIn = false;
  String? _currentUserEmail;
  
  bool get isLoggedIn => _isLoggedIn;
  String? get currentUserEmail => _currentUserEmail;

  // Trips lists
  final List<Trip> _trips = [];
  List<Trip> get trips => List.unmodifiable(_trips);

  // Recommended Destinations
  final List<Destination> recommendedDestinations = [
    Destination(
      id: 'dest_1',
      name: 'Amalfi Coast',
      country: 'Italy',
      imagePath: 'assets/images/amalfi.png',
      description: 'Stunning cliffside villas, vibrant culture, and serene Mediterranean views.',
    ),
    Destination(
      id: 'dest_2',
      name: 'Kyoto',
      country: 'Japan',
      imagePath: 'assets/images/kyoto.png',
      description: 'Tranquil Buddhist temples, bamboo gardens, and ancient traditional teahouses.',
    ),
    Destination(
      id: 'dest_3',
      name: 'Chamonix',
      country: 'France',
      imagePath: 'assets/images/chamonix.png',
      description: 'Luxurious Alpine resort overlooking snowy peaks, ideal for winter adventures.',
    ),
    Destination(
      id: 'dest_4',
      name: 'Reykjavik',
      country: 'Iceland',
      imagePath: 'assets/images/reykjavik.png',
      description: 'Pristine geothermal hot springs, volcanic landscapes, and glowing aurora views.',
    ),
  ];

  // Available Cities for search
  final List<Map<String, dynamic>> availableCities = [
    {'name': 'Amalfi Coast', 'country': 'Italy', 'cost': r'$$$', 'popularity': 'Popular', 'region': 'Europe', 'image': 'assets/images/amalfi.png'},
    {'name': 'Kyoto', 'country': 'Japan', 'cost': r'$$', 'popularity': 'Highly Visited', 'region': 'Asia', 'image': 'assets/images/kyoto.png'},
    {'name': 'Chamonix', 'country': 'France', 'cost': r'$$$', 'popularity': 'Seasonal Peak', 'region': 'Europe', 'image': 'assets/images/chamonix.png'},
    {'name': 'Reykjavik', 'country': 'Iceland', 'cost': r'$$$', 'popularity': 'Trending', 'region': 'Nordics', 'image': 'assets/images/reykjavik.png'},
    {'name': 'Paris', 'country': 'France', 'cost': r'$$$', 'popularity': 'Iconic', 'region': 'Europe', 'image': 'assets/images/auth_bg.png'},
    {'name': 'Tokyo', 'country': 'Japan', 'cost': r'$$', 'popularity': 'High Energy', 'region': 'Asia', 'image': 'assets/images/splash_bg.png'},
    {'name': 'Santorini', 'country': 'Greece', 'cost': r'$$$$', 'popularity': 'Dreamy Views', 'region': 'Europe', 'image': 'assets/images/amalfi.png'},
    {'name': 'Swiss Alps', 'country': 'Switzerland', 'cost': r'$$$$', 'popularity': 'Alpine Luxury', 'region': 'Europe', 'image': 'assets/images/chamonix.png'},
    {'name': 'Bali', 'country': 'Indonesia', 'cost': r'$$', 'popularity': 'Tropical Haven', 'region': 'Asia', 'image': 'assets/images/kyoto.png'},
    {'name': 'Sydney', 'country': 'Australia', 'cost': r'$$$', 'popularity': 'Harbor Life', 'region': 'Oceania', 'image': 'assets/images/splash_bg.png'},
    {'name': 'Barcelona', 'country': 'Spain', 'cost': r'$$$', 'popularity': 'Art & Sea', 'region': 'Europe', 'image': 'assets/images/auth_bg.png'},
  ];

  // Available Activities for search
  final List<Map<String, dynamic>> availableActivities = [
    {'name': 'Louvre Museum Tour', 'desc': 'Explore legendary art exhibits including Mona Lisa with an editorial guide.', 'duration': 3.0, 'cost': 80.0, 'category': 'Culture', 'image': 'assets/images/auth_bg.png'},
    {'name': 'Seine River Sunset Cruise', 'desc': 'Sail past historic Parisian monuments while enjoying champagne.', 'duration': 2.0, 'cost': 45.0, 'category': 'Sightseeing', 'image': 'assets/images/splash_bg.png'},
    {'name': 'Positano Cliffside Dinner', 'desc': 'Indulge in organic Italian seafood overlooking the Positano bay lights.', 'duration': 3.0, 'cost': 150.0, 'category': 'Food', 'image': 'assets/images/amalfi.png'},
    {'name': 'Path of the Gods Trekking', 'desc': 'Hike along breathtaking mountain paths high above the Amalfi Coast.', 'duration': 5.0, 'cost': 50.0, 'category': 'Adventure', 'image': 'assets/images/chamonix.png'},
    {'name': 'Sagano Bamboo Forest Walk', 'desc': 'Meditate under towering green stalks in Arashiyama garden.', 'duration': 2.0, 'cost': 30.0, 'category': 'Sightseeing', 'image': 'assets/images/kyoto.png'},
    {'name': 'Traditional Tea Ceremony', 'desc': 'Participate in a serene powdered matcha host ceremony inside a historical teahouse.', 'duration': 2.0, 'cost': 120.0, 'category': 'Culture', 'image': 'assets/images/kyoto.png'},
    {'name': 'Blue Lagoon Soak', 'desc': 'Relax in mineral-rich, warm volcanic pool water inside Reykjavik lava fields.', 'duration': 4.0, 'cost': 95.0, 'category': 'Adventure', 'image': 'assets/images/reykjavik.png'},
    {'name': 'Icelandic Culinary Tour', 'desc': 'Sample organic cured meats, sourdough, and local dairy creations.', 'duration': 3.0, 'cost': 110.0, 'category': 'Food', 'image': 'assets/images/reykjavik.png'},
    {'name': 'Santorini Caldera Sail', 'desc': 'Sail around the volcanic caldera on a catamaran with local wine and dinner.', 'duration': 4.5, 'cost': 220.0, 'category': 'Sightseeing', 'image': 'assets/images/amalfi.png'},
    {'name': 'Matterhorn Glacier Heli', 'desc': 'Fly over the snow-covered peak of the Matterhorn and land on a high glacier.', 'duration': 1.5, 'cost': 380.0, 'category': 'Adventure', 'image': 'assets/images/chamonix.png'},
    {'name': 'Ubud Rice Terrace Trek', 'desc': 'Walk the Ubud Tegalalang terraces followed by a flower petal bath.', 'duration': 3.0, 'cost': 75.0, 'category': 'Adventure', 'image': 'assets/images/kyoto.png'},
    {'name': 'Michelin Tapas Masterclass', 'desc': 'Learn secrets of authentic Spanish tapas and paella cooking with a Michelin chef.', 'duration': 4.0, 'cost': 140.0, 'category': 'Food', 'image': 'assets/images/auth_bg.png'},
    {'name': 'Sydney Opera Backstage VIP', 'desc': 'Access private backstage chambers followed by dinner in the harbor.', 'duration': 2.5, 'cost': 180.0, 'category': 'Culture', 'image': 'assets/images/splash_bg.png'},
  ];

  // File system database helpers
  Future<File> _getDatabaseFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/globetrotter_db.json');
  }

  Future<void> _saveToDatabase() async {
    try {
      final file = await _getDatabaseFile();
      final jsonList = _trips.map((t) => t.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Database write error: $e');
    }
  }

  Future<void> _loadInitialData() async {
    try {
      final file = await _getDatabaseFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final List<dynamic> jsonList = jsonDecode(content);
          _trips.clear();
          for (var item in jsonList) {
            _trips.add(Trip.fromJson(item));
          }
          _sortTrips();
          notifyListeners();
          return;
        }
      }
    } catch (e) {
      debugPrint('Database read error: $e');
    }

    // Fallback: Populate default mock trips and save
    _populateDefaultTrips();
    await _saveToDatabase();
  }

  void _populateDefaultTrips() {
    _trips.clear();
    
    final t1Start = DateTime.now().add(const Duration(days: 45));
    final t1End = DateTime.now().add(const Duration(days: 57));
    
    final t2Start = DateTime.now().subtract(const Duration(days: 120));
    final t2End = DateTime.now().subtract(const Duration(days: 110));

    _trips.addAll([
      Trip(
        id: 'trip_1',
        name: 'Mediterranean Summer',
        destination: 'Amalfi Coast, Italy',
        startDate: t1Start,
        endDate: t1End,
        budget: 6500.0,
        spent: 325.0,
        imagePath: 'assets/images/amalfi.png',
        description: 'A luxurious journey encompassing Parisian art collections and the scenic shores of the Amalfi Coast.',
        stops: [
          Stop(
            id: 'stop_1_1',
            cityName: 'Paris',
            country: 'France',
            startDate: t1Start,
            endDate: t1Start.add(const Duration(days: 4)),
            imagePath: 'assets/images/auth_bg.png',
            activities: [
              Activity(
                id: 'act_1_1_1',
                name: 'Louvre Museum Tour',
                description: 'Explore legendary art exhibits including Mona Lisa with an editorial guide.',
                durationHours: 3.0,
                cost: 80.0,
                imagePath: 'assets/images/auth_bg.png',
                category: 'Culture',
                timeString: '09:00',
                expenseCategory: 'Activities',
              ),
              Activity(
                id: 'act_1_1_2',
                name: 'Seine River Sunset Cruise',
                description: 'Sail past historic Parisian monuments while enjoying champagne.',
                durationHours: 2.0,
                cost: 45.0,
                imagePath: 'assets/images/splash_bg.png',
                category: 'Sightseeing',
                timeString: '17:30',
                expenseCategory: 'Transport',
              ),
            ],
          ),
          Stop(
            id: 'stop_1_2',
            cityName: 'Amalfi Coast',
            country: 'Italy',
            startDate: t1Start.add(const Duration(days: 4)),
            endDate: t1End,
            imagePath: 'assets/images/amalfi.png',
            activities: [
              Activity(
                id: 'act_1_2_1',
                name: 'Positano Cliffside Dinner',
                description: 'Indulge in organic Italian seafood overlooking the Positano bay lights.',
                durationHours: 3.0,
                cost: 150.0,
                imagePath: 'assets/images/amalfi.png',
                category: 'Food',
                timeString: '19:30',
                expenseCategory: 'Meals',
              ),
              Activity(
                id: 'act_1_2_2',
                name: 'Path of the Gods Trekking',
                description: 'Hike along breathtaking mountain paths high above the Amalfi Coast.',
                durationHours: 5.0,
                cost: 50.0,
                imagePath: 'assets/images/chamonix.png',
                category: 'Adventure',
                timeString: '08:00',
                expenseCategory: 'Activities',
              ),
            ],
          ),
        ],
      ),
      Trip(
        id: 'trip_2',
        name: 'Spring Cherry Blossoms',
        destination: 'Kyoto, Japan',
        startDate: t2Start,
        endDate: t2End,
        budget: 4200.0,
        spent: 350.0,
        imagePath: 'assets/images/kyoto.png',
        description: 'An elegant immersion into traditional Japanese teahouses, zen gardens, and cherry blossom walking paths.',
        stops: [
          Stop(
            id: 'stop_2_1',
            cityName: 'Kyoto',
            country: 'Japan',
            startDate: t2Start,
            endDate: t2End,
            imagePath: 'assets/images/kyoto.png',
            activities: [
              Activity(
                id: 'act_2_1_1',
                name: 'Sagano Bamboo Forest Walk',
                description: 'Meditate under towering green stalks in Arashiyama garden.',
                durationHours: 2.0,
                cost: 30.0,
                imagePath: 'assets/images/kyoto.png',
                category: 'Sightseeing',
                timeString: '10:00',
                expenseCategory: 'Activities',
              ),
              Activity(
                id: 'act_2_1_2',
                name: 'Traditional Tea Ceremony',
                description: 'Participate in a serene powdered matcha host ceremony inside a historical teahouse.',
                durationHours: 2.0,
                cost: 120.0,
                imagePath: 'assets/images/kyoto.png',
                category: 'Culture',
                timeString: '14:30',
                expenseCategory: 'Activities',
              ),
              Activity(
                id: 'act_2_1_3',
                name: 'Gion District Dinner',
                description: 'Experience an authentic multi-course Kaiseki culinary journey in Gion.',
                durationHours: 3.0,
                cost: 200.0,
                imagePath: 'assets/images/splash_bg.png',
                category: 'Food',
                timeString: '20:00',
                expenseCategory: 'Meals',
              ),
            ],
          ),
        ],
      ),
    ]);
    _sortTrips();
    notifyListeners();
  }

  // Authentication Mock Operations
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (email.contains('@') && password.length >= 6) {
      _isLoggedIn = true;
      _currentUserEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> signup(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (email.contains('@') && password.length >= 6) {
      _isLoggedIn = true;
      _currentUserEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _isLoggedIn = false;
    _currentUserEmail = null;
    notifyListeners();
  }

  // CRUD Operations on Trips
  Future<void> addTrip(Trip trip) async {
    _trips.add(trip);
    _sortTrips();
    await _saveToDatabase();
    notifyListeners();
  }

  Future<void> updateTrip(Trip updatedTrip) async {
    final index = _trips.indexWhere((t) => t.id == updatedTrip.id);
    if (index != -1) {
      _trips[index] = updatedTrip;
      _sortTrips();
      await _saveToDatabase();
      notifyListeners();
    }
  }

  Future<void> deleteTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    await _saveToDatabase();
    notifyListeners();
  }

  void _sortTrips() {
    _trips.sort((a, b) => a.startDate.compareTo(b.startDate));
  }

  // CRUD Operations on Stops (Nested inside a Trip)
  Future<void> addStopToTrip(String tripId, Stop stop) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final List<Stop> updatedStops = List.from(trip.stops)..add(stop);
      
      // Sort stops chronologically
      updatedStops.sort((a, b) => a.startDate.compareTo(b.startDate));
      
      _trips[index] = trip.copyWith(stops: updatedStops);
      await _saveToDatabase();
      notifyListeners();
    }
  }

  Future<void> updateStopInTrip(String tripId, Stop updatedStop) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final List<Stop> updatedStops = trip.stops.map((stop) {
        return stop.id == updatedStop.id ? updatedStop : stop;
      }).toList();

      updatedStops.sort((a, b) => a.startDate.compareTo(b.startDate));
      
      _trips[index] = trip.copyWith(stops: updatedStops);
      await _saveToDatabase();
      notifyListeners();
    }
  }

  Future<void> deleteStopFromTrip(String tripId, String stopId) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final List<Stop> updatedStops = trip.stops.where((stop) => stop.id != stopId).toList();
      
      _trips[index] = trip.copyWith(stops: updatedStops);
      await _saveToDatabase();
      notifyListeners();
    }
  }

  Future<void> reorderStopsInTrip(String tripId, int oldIndex, int newIndex) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final List<Stop> updatedStops = List.from(trip.stops);
      
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final Stop stop = updatedStops.removeAt(oldIndex);
      updatedStops.insert(newIndex, stop);
      
      // Dynamically adjust dates based on order to maintain logical chronology
      // We take the start date of the trip and space each stop by e.g. 5 days or keep their relative duration
      DateTime currentStart = trip.startDate;
      final List<Stop> adjustedStops = [];
      for (var s in updatedStops) {
        final duration = s.endDate.difference(s.startDate);
        final nextStart = currentStart;
        final nextEnd = currentStart.add(duration);
        adjustedStops.add(s.copyWith(
          startDate: nextStart,
          endDate: nextEnd,
        ));
        currentStart = nextEnd.add(const Duration(days: 1)); // 1 day travel gap
      }

      _trips[index] = trip.copyWith(stops: adjustedStops);
      await _saveToDatabase();
      notifyListeners();
    }
  }

  // CRUD Operations on Activities (Nested inside a Stop of a Trip)
  Future<void> addActivityToStop(String tripId, String stopId, Activity activity) async {
    final tripIndex = _trips.indexWhere((t) => t.id == tripId);
    if (tripIndex != -1) {
      final trip = _trips[tripIndex];
      final List<Stop> updatedStops = trip.stops.map((stop) {
        if (stop.id == stopId) {
          final List<Activity> updatedActivities = List.from(stop.activities)..add(activity);
          return stop.copyWith(activities: updatedActivities);
        }
        return stop;
      }).toList();

      _trips[tripIndex] = trip.copyWith(stops: updatedStops);
      await _saveToDatabase();
      notifyListeners();
    }
  }

  Future<void> deleteActivityFromStop(String tripId, String stopId, String activityId) async {
    final tripIndex = _trips.indexWhere((t) => t.id == tripId);
    if (tripIndex != -1) {
      final trip = _trips[tripIndex];
      final List<Stop> updatedStops = trip.stops.map((stop) {
        if (stop.id == stopId) {
          final List<Activity> updatedActivities = stop.activities.where((act) => act.id != activityId).toList();
          return stop.copyWith(activities: updatedActivities);
        }
        return stop;
      }).toList();

      _trips[tripIndex] = trip.copyWith(stops: updatedStops);
      await _saveToDatabase();
      notifyListeners();
    }
  }

  Future<void> clearAllData() async {
    _trips.clear();
    try {
      final file = await _getDatabaseFile();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error clearing database file: $e');
    }
    notifyListeners();
  }

  // Helper to pick default cover photos based on destination text match
  String getImagePathForDestination(String destinationName) {
    final lower = destinationName.toLowerCase();
    if (lower.contains('kyoto') || lower.contains('japan')) {
      return 'assets/images/kyoto.png';
    } else if (lower.contains('chamonix') || lower.contains('france') || lower.contains('alp')) {
      return 'assets/images/chamonix.png';
    } else if (lower.contains('reykjavik') || lower.contains('iceland')) {
      return 'assets/images/reykjavik.png';
    } else {
      return 'assets/images/amalfi.png'; // default fallback
    }
  }
}
