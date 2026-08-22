class Activity {
  final String id;
  final String name;
  final String description;
  final double durationHours;
  final double cost;
  final String imagePath;
  final String category; // Sightseeing, Food, Adventure, Culture
  final String timeString; // e.g. '09:00'
  final String expenseCategory; // Transport, Stay, Activities, Meals

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.durationHours,
    required this.cost,
    required this.imagePath,
    required this.category,
    this.timeString = '09:00',
    this.expenseCategory = 'Activities',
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
      'timeString': timeString,
      'expenseCategory': expenseCategory,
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
      timeString: json['timeString'] ?? '09:00',
      expenseCategory: json['expenseCategory'] ?? 'Activities',
    );
  }

  Activity copyWith({
    String? name,
    String? description,
    double? durationHours,
    double? cost,
    String? imagePath,
    String? category,
    String? timeString,
    String? expenseCategory,
  }) {
    return Activity(
      id: this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      durationHours: durationHours ?? this.durationHours,
      cost: cost ?? this.cost,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      timeString: timeString ?? this.timeString,
      expenseCategory: expenseCategory ?? this.expenseCategory,
    );
  }
}
