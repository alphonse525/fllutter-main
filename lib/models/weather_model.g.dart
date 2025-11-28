// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeatherModel _$WeatherModelFromJson(Map<String, dynamic> json) => WeatherModel(
  cityName: json['cityName'] as String,
  country: json['country'] as String,
  temperature: (json['temperature'] as num).toDouble(),
  description: json['description'] as String,
  icon: json['icon'] as String,
  humidity: (json['humidity'] as num).toInt(),
  windSpeed: (json['windSpeed'] as num).toDouble(),
  windDirection: json['windDirection'] as String,
  pressure: (json['pressure'] as num).toInt(),
  visibility: (json['visibility'] as num).toInt(),
  feelsLike: (json['feelsLike'] as num).toDouble(),
  lat: (json['lat'] as num).toDouble(),
  lon: (json['lon'] as num).toDouble(),
  sunrise: DateTime.parse(json['sunrise'] as String),
  sunset: DateTime.parse(json['sunset'] as String),
  timezone: json['timezone'] as String,
);

Map<String, dynamic> _$WeatherModelToJson(WeatherModel instance) =>
    <String, dynamic>{
      'cityName': instance.cityName,
      'country': instance.country,
      'temperature': instance.temperature,
      'description': instance.description,
      'icon': instance.icon,
      'humidity': instance.humidity,
      'windSpeed': instance.windSpeed,
      'windDirection': instance.windDirection,
      'pressure': instance.pressure,
      'visibility': instance.visibility,
      'feelsLike': instance.feelsLike,
      'lat': instance.lat,
      'lon': instance.lon,
      'sunrise': instance.sunrise.toIso8601String(),
      'sunset': instance.sunset.toIso8601String(),
      'timezone': instance.timezone,
    };
