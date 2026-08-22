import 'stop.dart';

class Trip {
  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final int stopsCount; // Legacy count fallback
  final double budget;
  final double spent;
  final String imagePath;
  final String description;
  final List<Stop> stops;

  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.stopsCount = 0,
    required this.budget,
    required this.spent,
    required this.imagePath,
    this.description = '',
    this.stops = const [],
  });

  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }

  int get totalStopsCount {
    return stops.isNotEmpty ? stops.length : stopsCount;
  }

  int get totalNights {
    int nightsSum = 0;
    for (var stop in stops) {
      nightsSum += stop.nights;
    }
    return nightsSum > 0 ? nightsSum : durationInDays - 1;
  }

  double get totalSpentCalculated {
    if (stops.isEmpty) return spent;
    double total = 0;
    for (var stop in stops) {
      total += stop.totalSpentInStop;
    }
    return total > 0 ? total : spent;
  }

  double get progressPercentage {
    if (budget <= 0) return 0.0;
    return (totalSpentCalculated / budget).clamp(0.0, 1.0);
  }

  bool get isPast {
    return endDate.isBefore(DateTime.now());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'destination': destination,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'stopsCount': totalStopsCount,
      'budget': budget,
      'spent': totalSpentCalculated,
      'imagePath': imagePath,
      'description': description,
      'stops': stops.map((s) => s.toJson()).toList(),
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    var stopsList = json['stops'] as List? ?? [];
    return Trip(
      id: json['id'],
      name: json['name'],
      destination: json['destination'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      stopsCount: json['stopsCount'] ?? 0,
      budget: (json['budget'] as num).toDouble(),
      spent: (json['spent'] as num).toDouble(),
      imagePath: json['imagePath'],
      description: json['description'] ?? '',
      stops: stopsList.map((s) => Stop.fromJson(s)).toList(),
    );
  }

  Trip copyWith({
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    int? stopsCount,
    double? budget,
    double? spent,
    String? imagePath,
    String? description,
    List<Stop>? stops,
  }) {
    return Trip(
      id: this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      stopsCount: stopsCount ?? this.stopsCount,
      budget: budget ?? this.budget,
      spent: spent ?? this.spent,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      stops: stops ?? this.stops,
    );
  }
}
