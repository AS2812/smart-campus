// ignore_for_file: deprecated_member_use, Flutter material widgets are used throughout this screen.
import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/page_list.dart';

class CampusInfoScreen extends StatefulWidget {
  const CampusInfoScreen({super.key});

  @override
  State<CampusInfoScreen> createState() => _CampusInfoScreenState();
}

class _CampusInfoScreenState extends State<CampusInfoScreen> {
  Future<Weather> _weather = fetchWeather();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FutureBuilder<Weather>(
      future: _weather,
      builder: (context, snapshot) {
        final weather = snapshot.data;
        return PageList(
          children: [
            Text('Current weather', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('Alexandria, Egypt', style: textTheme.titleMedium),
            const SizedBox(height: 16),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Center(child: CircularProgressIndicator())
            else if (snapshot.hasError || weather == null) ...[
              const Text(
                'Weather could not be loaded. Check your internet connection and try again.',
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _weather = fetchWeather();
                  });
                },
                child: const Text('Try again'),
              ),
            ] else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${weather.temperature.toStringAsFixed(1)} °C',
                        style: textTheme.displaySmall,
                      ),
                      const SizedBox(height: 12),
                      Text('Humidity  ${weather.humidity}%'),
                      Text(
                        'Wind  ${weather.windSpeed.toStringAsFixed(1)} km/h',
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Open-Meteo · ${weather.campusTime}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
