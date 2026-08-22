class Activity {
  final String id;
  final String name;
  final String description;
  final double durationHours;
  final double cost;
  final String imagePath;
  final String category; // Sightseeing, Food, Adventure, Culture

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.durationHours,
    required this.cost,
    required this.imagePath,
    required this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'durationHours': durationHours,
      'cost': cost,
      'imagePath': imagePath,
      'category': category,
    };
  }

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      durationHours: (json['durationHours'] as num).toDouble(),
      cost: (json['cost'] as num).toDouble(),
      imagePath: json['imagePath'],
      category: json['category'],
    );
  }

  Activity copyWith({
    String? name,
    String? description,
    double? durationHours,
    double? cost,
    String? imagePath,
    String? category,
  }) {
    return Activity(
      id: this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      durationHours: durationHours ?? this.durationHours,
      cost: cost ?? this.cost,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
    );
  }
}
