class AppConstants {
  // API Configuration
  static const String openWeatherApiKey = 'de461215be5405f7bc2f9e5bbfa2f480';
  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
//de461215be5405f7bc2f9e5bbfa2f480
  // Cities to fetch weather for
  static const List<Map<String, dynamic>> cities = [
    {
      'name': 'Paris',
      'country': 'FR',
      'flag': '🇫🇷',
      'lat': 48.8566,
      'lon': 2.3522,
    },
    {
      'name': 'Tokyo',
      'country': 'JP',
      'flag': '🇯🇵',
      'lat': 35.6762,
      'lon': 139.6503,
    },
    {
      'name': 'New York',
      'country': 'US',
      'flag': '🇺🇸',
      'lat': 40.7128,
      'lon': -74.0060,
    },
    {
      'name': 'Sydney',
      'country': 'AU',
      'flag': '🇦🇺',
      'lat': -33.8688,
      'lon': 151.2093,
    },
    {
      'name': 'Rio de Janeiro',
      'country': 'BR',
      'flag': '🇧🇷',
      'lat': -22.9068,
      'lon': -43.1729,
    },
  ];

  // Loading messages
  static const List<String> loadingMessages = [
    '📡 Nous téléchargeons les données...',
    '🌍 Connexion aux serveurs météo...',
    '⚡ C\'est presque fini...',
    '🎯 Plus que quelques secondes avant d\'avoir le résultat...',
    '✨ Finalisation en cours...',
  ];

  // Weather icons mapping
  static String getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'drizzle':
        return '🌦️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
        return '🌫️';
      default:
        return '🌤️';
    }
  }
}
