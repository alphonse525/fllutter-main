import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';
import 'detail_screen.dart';
import 'welcome_screen.dart';
import '../main.dart';

class ResultsScreen extends StatelessWidget {
  final List<WeatherModel> weatherData;

  const ResultsScreen({Key? key, required this.weatherData}) : super(key: key);

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.settings, color: Color(0xFF3498db)),
              SizedBox(width: 10),
              Text('Paramètres'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('Thème'),
                trailing: Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme();
                      },
                      activeColor: const Color(0xFF3498db),
                    );
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Localisation'),
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeColor: const Color(0xFF3498db),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.notifications),
                title: const Text('Notifications'),
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeColor: const Color(0xFF3498db),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [

            // Navigation mobile intégrée
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavButton(context, '🏠', false, () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                            (route) => false,
                      );
                    }),
                    _buildNavButton(context, '📊', false, () {
                      // Statistiques - retour à la page d'accueil
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                            (route) => false,
                      );
                    }),
                    _buildNavButton(context, '🌍', true, () {
                      // Déjà sur la page résultats
                    }),
                    _buildNavButton(context, '📍', false, () {
                      // Afficher un message pour sélectionner une ville
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sélectionnez une ville pour voir les détails')),
                      );
                    }),
                    _buildThemeButton(context, themeProvider),
                  ],
                ),
              ),
            ),

            // En-tête
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                                (route) => false,
                          );
                        },
                      ),
                      Expanded(
                        child: Text(
                          '🌍 Météo Mondiale',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  Text(
                    'Mis à jour: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            // Liste des cartes météo
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: weatherData.length,
                itemBuilder: (context, index) {
                  final weather = weatherData[index];
                  final city = AppConstants.cities[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15.0),
                    child: _WeatherCard(
                      weather: weather,
                      flag: city['flag'],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(weather: weather, flag: city['flag']),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),

            // Bouton recommencer
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                          (route) => false,
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Recommencer'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSettingsDialog(context),
        backgroundColor: const Color(0xFF3498db),
        child: const Icon(Icons.settings, color: Colors.white),
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String emoji, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
            colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
          )
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          emoji,
          style: TextStyle(
            fontSize: 24,
            color: isActive ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }

  Widget _buildThemeButton(BuildContext context, ThemeProvider themeProvider) {
    return GestureDetector(
      onTap: () => themeProvider.toggleTheme(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF3498db), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          themeProvider.isDarkMode ? '☀️' : '🌙',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final WeatherModel weather;
  final String flag;
  final VoidCallback onTap;

  const _WeatherCard({
    Key? key,
    required this.weather,
    required this.flag,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Text(
                      '$flag ${weather.cityName}',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  Text(
                    AppConstants.getWeatherIcon(weather.icon),
                    style: const TextStyle(fontSize: 40),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Température
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                ).createShader(bounds),
                child: Text(
                  weather.temperatureFormatted,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Détails
              Row(
                children: [
                  _buildDetail('💨', weather.windSpeedFormatted),
                  const SizedBox(width: 30),
                  _buildDetail('💧', weather.humidityFormatted),
                ],
              ),

              const SizedBox(height: 10),

              // Description
              Text(
                weather.description.toUpperCase(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 15),

              // Indication tap
              Center(
                child: Text(
                  '👆 Tap pour détails',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF3498db),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(String icon, String value) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Text(value),
      ],
    );
  }
}
