import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleMapsService {
  static const String _apiKey = 'AIzaSyAJ83fqzRS3NmRJaOrmKfhG9zfz8ysP_LA';

  // Fetch address predictions
  static Future<List<Map<String, String>>> getSuggestions(String input) async {
    if (input.isEmpty) return [];

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${Uri.encodeComponent(input)}&key=$_apiKey&components=country:us'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['predictions'] != null) {
          final List predictions = data['predictions'];
          return predictions.map<Map<String, String>>((item) {
            return {
              'description': item['description'] as String,
              'place_id': item['place_id'] as String,
            };
          }).toList();
        }
      }
    } catch (e) {
      print('Autocomplete API error: $e');
    }
    return [];
  }

  // Fetch Distance Matrix between two place IDs
  static Future<double?> getDistanceInMiles(String originPlaceId, String destinationPlaceId) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/distancematrix/json?origins=place_id:$originPlaceId&destinations=place_id:$destinationPlaceId&key=$_apiKey&units=imperial'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['rows'] != null && data['rows'].isNotEmpty) {
          final elements = data['rows'][0]['elements'];
          if (elements != null && elements.isNotEmpty) {
            final element = elements[0];
            if (element['status'] == 'OK' && element['distance'] != null) {
              final int meters = element['distance']['value'] as int;
              return meters * 0.000621371;
            }
          }
        }
      }
    } catch (e) {
      print('Distance Matrix API error: $e');
    }
    return null;
  }

  // Fetch Lat/Lng coordinates for a place ID using Places Details API
  static Future<Map<String, double>?> getPlaceLatLng(String placeId) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$_apiKey'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['result'] != null && data['result']['geometry'] != null) {
          final location = data['result']['geometry']['location'];
          return {
            'lat': (location['lat'] as num).toDouble(),
            'lng': (location['lng'] as num).toDouble(),
          };
        }
      }
    } catch (e) {
      print('Place Details API error: $e');
    }
    return null;
  }
}
