import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/wether_controller.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherContorller _controller = WeatherContorller();
  final TextEditingController _cityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Entrer une ville',
              ),
              onSubmitted: (value) {
                // Call the fetchWeather method from the controller
                final city = _cityController.text;
                if (city.isNotEmpty) {
                  _controller.fetchWeather(city);
                }
              },
            ),
            
            SizedBox(height: 20),

            Expanded(
              child: Obx(() {
                if (_controller.isloading.value) {
                  return Center(child: CircularProgressIndicator());
                } else if (_controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Text('Error: ${_controller.errorMessage.value}'),
                  );
                } else if (_controller.wather.value != null) {
                  final weather = _controller.wather.value!;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weather.city,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${weather.temperature} °C',
                        style: TextStyle(fontSize: 24),
                      ),
                      Text(weather.description, style: TextStyle(fontSize: 18)),
                    ],
                  );
                } else {
                  return Center(
                    child: Text('Enter a city to get weather information'),
                  );
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
