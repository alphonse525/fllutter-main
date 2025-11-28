import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/weather_model.dart';

part 'weather_api_client.g.dart';

@RestApi()
abstract class WeatherApiClient {
  factory WeatherApiClient(Dio dio, {String baseUrl}) = _WeatherApiClient;

  @GET('/weather')
  Future<WeatherModel> getWeatherByCity(
      @Query('q') String cityAndCountry,
      @Query('appid') String apiKey,
      @Query('units') String units,
      @Query('lang') String lang,
      );

  @GET('/weather')
  Future<WeatherModel> getWeatherByCoordinates(
      @Query('lat') double lat,
      @Query('lon') double lon,
      @Query('appid') String apiKey,
      @Query('units') String units,
      @Query('lang') String lang,
      );
}