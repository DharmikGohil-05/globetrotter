import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hotel.dart';

class HotelService {
  final String _baseUrl = 'https://api.makcorps.com/free';

  Future<List<Hotel>> searchHotels(String city) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/$city'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Hotel.fromJson({
          'id': json['hotelId']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
          'name': json['name'],
          'imagePath': json['image'] ?? 'assets/images/auth_bg.png',
          'rating': (json['rating'] as num?)?.toDouble() ?? 4.0,
          'pricePerNight': (json['price'] as num?)?.toDouble() ?? 150.0,
          'location': city,
          'description': 'Premium stay in the heart of $city.',
        })).toList();
      } else {
        throw Exception('Failed to load hotels');
      }
    } catch (e) {
      // Return mock data if API fails or for development
      return [
        Hotel(
          id: 'mock_1',
          name: 'Grand $city Plaza',
          imagePath: 'assets/images/auth_bg.png',
          rating: 4.8,
          pricePerNight: 240.0,
          location: city,
          description: 'A luxurious stay with breathtaking views of $city.',
        ),
        Hotel(
          id: 'mock_2',
          name: '$city Boutique Inn',
          imagePath: 'assets/images/splash_bg.png',
          rating: 4.5,
          pricePerNight: 180.0,
          location: city,
          description: 'Charming boutique hotel located in the historic district.',
        ),
      ];
    }
  }
}
