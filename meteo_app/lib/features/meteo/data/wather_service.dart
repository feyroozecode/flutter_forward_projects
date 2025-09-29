import 'dart:convert';

import '../models/weather.dart';
import 'package:http/http.dart' as http;
import '../../../core/constantes.dart';

class WeatherService {
  Future<Weather?> fetchWeather(String city) async {
    final url = Uri.parse(
      '$openWwatherBaseUrl/weather?q=$city&appid=$apiKey&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final weatherJson = jsonDecode(response.body);
      return Weather.fromJson(weatherJson);
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}
