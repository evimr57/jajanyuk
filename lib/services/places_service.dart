import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../config/api_config.dart';

class PlacesService {
  Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        print('GPS tidak aktif');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          print('Izin lokasi ditolak');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Izin lokasi ditolak permanen');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      print('ERROR getCurrentLocation: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> searchKuliner(
    double lat,
    double lng,
    String keyword, {
    int radius = 10000,
  }) async {
    try {
      final url =
          'https://api.geoapify.com/v2/places'
          '?categories=catering.restaurant,catering.cafe,catering.fast_food'
          '&filter=circle:$lng,$lat,$radius'
          '&limit=50'
          '&apiKey=${ApiConfig.geoapifyApiKey}';

      final response = await http.get(Uri.parse(url));

      print('STATUS: ${response.statusCode}');

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body);
      final features = data['features'] as List;

      final results = features
          .map<Map<String, dynamic>>((item) {
            final props = item['properties'];

            final categories =
                (props['categories'] as List?)
                    ?.map((c) => c.toString())
                    .toList() ??
                [];

            final jenisUtama = categories.firstWhere(
              (c) => c.contains('.'),
              orElse: () => categories.isNotEmpty ? categories.first : '',
            );

            final fotoUrl = getFotoGenerik(jenisUtama);
            print(
              'NAMA: ${props['name']} | JENIS: $jenisUtama | FOTO: $fotoUrl',
            );

            return {
              'place_id': props['place_id']?.toString() ?? '',
              'nama': props['name'] ?? 'Tanpa Nama',
              'alamat': props['formatted'] ?? '',
              'jenis': jenisUtama,
              'lat': props['lat'],
              'lng': props['lon'],
              'rating': null,
              'foto_url': fotoUrl,

              'distance': Geolocator.distanceBetween(
                lat,
                lng,
                props['lat'],
                props['lon'],
              ),
            };
          })
          .where((item) {
            if (keyword.isEmpty) return true;

            String q = keyword.toLowerCase();

            if (q == 'fast food') q = 'fast_food';
            if (q == 'restoran') q = 'restaurant';
            if (q == 'rumah makan') q = 'restaurant';

            return item['nama'].toString().toLowerCase().contains(q) ||
                item['jenis'].toString().toLowerCase().contains(q) ||
                item['alamat'].toString().toLowerCase().contains(q);
          })
          .toList();

      results.sort(
        (a, b) => (a['distance'] as double).compareTo(b['distance'] as double),
      );

      return results;
    } catch (e) {
      print('ERROR GEOAPIFY: $e');
      return [];
    }
  }

  double hitungJarak(
    double userLat,
    double userLng,
    double destLat,
    double destLng,
  ) {
    return Geolocator.distanceBetween(userLat, userLng, destLat, destLng) /
        1000;
  }

  /// Mapping jenis tempat ke foto generik (Unsplash, gratis tanpa API key)
  String getFotoGenerik(String jenisUtama) {
    if (jenisUtama.contains('cafe')) {
      return 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=400&q=80';
    } else if (jenisUtama.contains('fast_food')) {
      return 'https://images.unsplash.com/photo-1561758033-d89a9ad46330?w=400&q=80';
    } else if (jenisUtama.contains('restaurant')) {
      return 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80';
    } else if (jenisUtama.contains('food_court')) {
      return 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=400&q=80';
    } else if (jenisUtama.contains('bar')) {
      return 'https://images.unsplash.com/photo-1572116469696-31de0f17cc34?w=400&q=80';
    }
    return 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400&q=80';
  }
}
