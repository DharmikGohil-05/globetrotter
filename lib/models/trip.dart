class Trip {
  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final int stopsCount;
  final double budget;
  final double spent;
  final String imagePath;

  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.stopsCount,
    required this.budget,
    required this.spent,
    required this.imagePath,
  });

  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }

  double get progressPercentage {
    if (budget <= 0) return 0.0;
    return (spent / budget).clamp(0.0, 1.0);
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
      'stopsCount': stopsCount,
      'budget': budget,
      'spent': spent,
      'imagePath': imagePath,
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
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
    );
  }
}
