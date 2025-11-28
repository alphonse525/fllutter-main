import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../service/weather_api_client.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';

class WeatherService {
  late final WeatherApiClient _client;

  WeatherService() {
    final dio = Dio();
    _client = WeatherApiClient(
      dio,
      baseUrl: AppConstants.openWeatherBaseUrl,
    );
  }
  Future<WeatherModel> getWeatherByCity(String cityName, String country) async {
    try {
      return await _client.getWeatherByCity(
        "$cityName,$country",
        AppConstants.openWeatherApiKey,
        "metric",
        "fr",
      );
    } catch (e) {
      throw Exception("Erreur API Retrofit : $e");
    }
  }

  Future<WeatherModel> getWeatherByCoordinates(double lat, double lon) async {
    try {
      return await _client.getWeatherByCoordinates(
        lat,
        lon,
        AppConstants.openWeatherApiKey,
        "metric",
        "fr",
      );
    } catch (e) {
      throw Exception("Erreur API Retrofit : $e");
    }
  }

  Future<List<WeatherModel>> getAllCitiesWeather() async {
    List<WeatherModel> weatherList = [];

    for (var city in AppConstants.cities) {
      try {
        await Future.delayed(const Duration(milliseconds: 700)); // Anti-spam API

        final weather = await getWeatherByCoordinates(
          city['lat'],
          city['lon'],
        );

        weatherList.add(weather);
      } catch (e) {
        AlertDialog(semanticLabel: "Erreur pour ${city['name']}: $e");
      }
    }

    return weatherList;
  }
}
