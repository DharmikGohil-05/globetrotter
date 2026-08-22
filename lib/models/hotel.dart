class Hotel {
  final String id;
  final String name;
  final String imagePath;
  final double rating;
  final double pricePerNight;
  final String location;
  final String description;

  Hotel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.pricePerNight,
    required this.location,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'rating': rating,
      'pricePerNight': pricePerNight,
      'location': location,
      'description': description,
    };
  }

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Hotel',
      imagePath: json['imagePath'] ?? 'assets/images/auth_bg.png',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      pricePerNight: (json['pricePerNight'] as num?)?.toDouble() ?? 0.0,
      location: json['location'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
