class Weather {
  const Weather({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.campusTime,
  });

  final double temperature;
  final int humidity;
  final double windSpeed;
  final String campusTime;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Missing current conditions.');
    }
    final temperature = current['temperature_2m'];
    final humidity = current['relative_humidity_2m'];
    final windSpeed = current['wind_speed_10m'];
    final time = current['time'];
    if (temperature is! num ||
        humidity is! num ||
        windSpeed is! num ||
        time is! String ||
        DateTime.tryParse(time) == null) {
      throw const FormatException('Invalid current conditions.');
    }

    return Weather(
      temperature: temperature.toDouble(),
      humidity: humidity.toInt(),
      windSpeed: windSpeed.toDouble(),
      campusTime: time.replaceFirst('T', ' at '),
    );
  }
}
