import 'package:json_annotation/json_annotation.dart';

part 'weather_model.g.dart';

@JsonSerializable()
class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final String windDirection;
  final int pressure;
  final int visibility;
  final double feelsLike;
  final double lat;
  final double lon;
  final DateTime sunrise;
  final DateTime sunset;
  final String timezone;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
    required this.visibility,
    required this.feelsLike,
    required this.lat,
    required this.lon,
    required this.sunrise,
    required this.sunset,
    required this.timezone,
  });

  // Factory pour la désérialisation JSON (utilisé par Retrofit)
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // Fonction utilitaire pour gérer la conversion 'num' (int ou double) en double
    double numToDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return 0.0;
    }

    // Fonction utilitaire pour gérer la conversion 'num' en int
    int numToInt(dynamic value) {
      if (value is num) return value.toInt();
      return 0;
    }

    final main = json['main'] ?? {};
    final sys = json['sys'] ?? {};
    final weather = (json['weather'] as List?)?.first ?? {};
    final wind = json['wind'] ?? {};
    final coord = json['coord'] ?? {};

    // S'assurer que les dates sont créées même si la valeur est null
    DateTime createDate(dynamic timestamp) {
      if (timestamp is int) {
        return DateTime.fromMillisecondsSinceEpoch(
          timestamp * 1000,
          isUtc: true,
        );
      }
      return DateTime.now().toUtc();
    }

    return WeatherModel(
      cityName: json['name'] ?? 'N/A',
      country: sys['country'] ?? 'N/A',
      temperature: numToDouble(main['temp']),
      description: weather['description'] ?? 'Pas de description',
      icon: weather['main'] ?? 'Clear',
      humidity: numToInt(main['humidity']),
      windSpeed: numToDouble(wind['speed']),
      windDirection: _getWindDirection(numToInt(wind['deg'])),
      pressure: numToInt(main['pressure']),
      visibility: numToInt(json['visibility'] ?? 10000),
      feelsLike: numToDouble(main['feels_like']),
      lat: numToDouble(coord['lat']),
      lon: numToDouble(coord['lon']),
      sunrise: createDate(sys['sunrise']),
      sunset: createDate(sys['sunset']),
      timezone: (json['timezone'] ?? 0).toString(),
    );
  }

  // Sérialisation JSON (utilisé par Retrofit)
  Map<String, dynamic> toJson() => _$WeatherModelToJson(this);

  // Logique métier et formatage
  static String _getWindDirection(int degrees) {
    if (degrees < 0 || degrees > 360) return 'Variable';
    if (degrees >= 337.5 || degrees < 22.5) return 'Nord';
    if (degrees >= 22.5 && degrees < 67.5) return 'Nord-Est';
    if (degrees >= 67.5 && degrees < 112.5) return 'Est';
    if (degrees >= 112.5 && degrees < 157.5) return 'Sud-Est';
    if (degrees >= 157.5 && degrees < 202.5) return 'Sud';
    if (degrees >= 202.5 && degrees < 247.5) return 'Sud-Ouest';
    if (degrees >= 247.5 && degrees < 292.5) return 'Ouest';
    return 'Nord-Ouest';
  }

  String get temperatureFormatted => '${temperature.round()}°C';
  String get windSpeedFormatted => '${windSpeed.round()} km/h';
  String get pressureFormatted => '$pressure hPa';
  String get visibilityFormatted => '${(visibility / 1000).round()} km';
  String get humidityFormatted => '$humidity%';

  String get sunriseFormatted {
    final localTime = sunrise.toLocal();
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }

  String get sunsetFormatted {
    final localTime = sunset.toLocal();
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }

  String get humidityState {
    if (humidity < 30) return 'Faible';
    if (humidity < 60) return 'Normale';
    if (humidity < 80) return 'Élevée';
    return 'Très élevée';
  }

  String get pressureState {
    if (pressure < 1000) return 'Basse';
    if (pressure < 1020) return 'Normale';
    return 'Haute';
  }

  String get visibilityState {
    if (visibility < 1000) return 'Faible';
    if (visibility < 5000) return 'Moyenne';
    return 'Bonne';
  }
}