import 'activity.dart';
import 'hotel.dart';

class Stop {
  final String id;
  final String cityName;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final String imagePath;
  final List<Activity> activities;
  final Hotel? hotel;

  Stop({
    required this.id,
    required this.cityName,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.imagePath,
    required this.activities,
    this.hotel,
  });

  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }

  int get nights {
    final diff = endDate.difference(startDate).inDays;
    return diff > 0 ? diff : 1;
  }

  double get totalSpentInStop {
    double spent = 0;
    for (var act in activities) {
      spent += act.cost;
    }
    if (hotel != null) {
      spent += (hotel!.pricePerNight * nights);
    }
    return spent;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cityName': cityName,
      'country': country,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'imagePath': imagePath,
      'activities': activities.map((a) => a.toJson()).toList(),
      'hotel': hotel?.toJson(),
    };
  }

  factory Stop.fromJson(Map<String, dynamic> json) {
    var activityList = json['activities'] as List? ?? [];
    return Stop(
      id: json['id'],
      cityName: json['cityName'],
      country: json['country'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      imagePath: json['imagePath'],
      activities: activityList.map((a) => Activity.fromJson(a)).toList(),
      hotel: json['hotel'] != null ? Hotel.fromJson(json['hotel']) : null,
    );
  }

  Stop copyWith({
    String? cityName,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    String? imagePath,
    List<Activity>? activities,
    Hotel? hotel,
  }) {
    return Stop(
      id: this.id,
      cityName: cityName ?? this.cityName,
      country: country ?? this.country,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      imagePath: imagePath ?? this.imagePath,
      activities: activities ?? this.activities,
      hotel: hotel ?? this.hotel,
    );
  }
}
