import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/destination.dart';

class StorageService extends ChangeNotifier {
  // Singleton Pattern
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal() {
    _loadInitialData();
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

  void _loadInitialData() {
    // Add default mock trips so the app opens with data
    _trips.addAll([
      Trip(
        id: 'trip_1',
        name: 'Mediterranean Summer',
        destination: 'Amalfi Coast, Italy',
        startDate: DateTime.now().add(const Duration(days: 45)),
        endDate: DateTime.now().add(const Duration(days: 57)),
        stopsCount: 4,
        budget: 4500.0,
        spent: 1250.0,
        imagePath: 'assets/images/amalfi.png',
      ),
      Trip(
        id: 'trip_2',
        name: 'Spring Cherry Blossoms',
        destination: 'Kyoto, Japan',
        startDate: DateTime.now().subtract(const Duration(days: 120)),
        endDate: DateTime.now().subtract(const Duration(days: 110)),
        stopsCount: 3,
        budget: 3200.0,
        spent: 3180.0,
        imagePath: 'assets/images/kyoto.png',
      ),
    ]);
  }

  // Authentication Mock Operations
  Future<bool> login(String email, String password) async {
    // Simulate API request delay
    await Future.delayed(const Duration(milliseconds: 1200));
    
    // Very simple check - accept anything with a minimum length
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
  void addTrip(Trip trip) {
    _trips.add(trip);
    // Sort upcoming trips to be chronological, and past trips to be reverse chronological
    _sortTrips();
    notifyListeners();
  }

  void updateTrip(Trip updatedTrip) {
    final index = _trips.indexWhere((t) => t.id == updatedTrip.id);
    if (index != -1) {
      _trips[index] = updatedTrip;
      _sortTrips();
      notifyListeners();
    }
  }

  void deleteTrip(String id) {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void _sortTrips() {
    _trips.sort((a, b) => a.startDate.compareTo(b.startDate));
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
