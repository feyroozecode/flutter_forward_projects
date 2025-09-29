

import 'package:get/get.dart';
import 'package:meteo_app/features/meteo/data/wather_service.dart';

import '../models/weather.dart';

class WeatherContorller extends GetxController {
  final WeatherService _weatherService = WeatherService();

  // state 
  var isloading = false.obs;
  var wather = Rxn<Weather>();
  var errorMessage = ''.obs;

  // action
  Future<void> fetchWeather(String city) async {
    try {
      isloading.value = true;
      errorMessage.value = '';
      final weatherData = await _weatherService.fetchWeather(city);
      wather.value = weatherData;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isloading.value = false;
    }
  }
}