import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/weather_model.dart';
import '../main.dart';
import 'welcome_screen.dart';

class DetailScreen extends StatefulWidget {
  final WeatherModel weather;
  final String flag;

  const DetailScreen({
    Key? key,
    required this.weather,
    required this.flag,
  }) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  String _mapType = 'standard'; // 'standard', 'satellite', 'terrain'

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
                      activeThumbColor: const Color(0xFF3498db),
                    );
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.map),
                title: const Text('Type de carte'),
                trailing: DropdownButton<String>(
                  value: _mapType,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'standard', child: Text('Standard')),
                    DropdownMenuItem(value: 'satellite', child: Text('Satellite')),
                    DropdownMenuItem(value: 'terrain', child: Text('Terrain')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _mapType = value;
                      });
                      Navigator.of(dialogContext).pop();
                    }
                  },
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
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavButton(context, Icons.home, false, () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                            (route) => false,
                      );
                    }),
                    _buildNavButton(context, Icons.bar_chart, false, () {
                      // Statistiques - retour à la page d'accueil
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                            (route) => false,
                      );
                    }),
                    _buildNavButton(context, Icons.public, false, () {
                      Navigator.pop(context);
                    }),
                    _buildNavButton(context, Icons.location_on, true, () {
                      // Déjà sur la page détail
                    }),
                    _buildThemeButton(context, themeProvider),
                  ],
                ),
              ),
            ),

            // En-tête
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '${widget.flag} ${widget.weather.cityName}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${widget.weather.lat.toStringAsFixed(4)}° N, ${widget.weather.lon.toStringAsFixed(4)}° E',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Contenu scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    // Section météo principale
                    Container(
                      margin: const EdgeInsets.all(15),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Température principale
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                            ).createShader(bounds),
                            child: Text(
                              widget.weather.temperatureFormatted,
                              style: const TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Icône météo
                          Text(
                            widget.weather.icon == 'Clear' ? '☀️' :
                            widget.weather.icon == 'Clouds' ? '☁️' :
                            widget.weather.icon == 'Rain' ? '🌧️' : '🌤️',
                            style: const TextStyle(fontSize: 60),
                          ),

                          const SizedBox(height: 10),

                          // Description
                          Text(
                            widget.weather.description.toUpperCase(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),

                          const SizedBox(height: 10),

                          // Ressenti
                          Text(
                            'Ressenti: ${widget.weather.feelsLike.round()}°C',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Statistiques
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                      children: [
                        _buildStatCard('💨', 'Vent', widget.weather.windSpeedFormatted, widget.weather.windDirection),
                        _buildStatCard('💧', 'Humidité', widget.weather.humidityFormatted, widget.weather.humidityState),
                        _buildStatCard('🌡️', 'Pression', widget.weather.pressureFormatted, widget.weather.pressureState),
                        _buildStatCard('👁️', 'Visibilité', widget.weather.visibilityFormatted, widget.weather.visibilityState),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Section Google Maps
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📍 Localisation',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),

                        const SizedBox(height: 15),

                        // Carte OpenStreetMap avec flutter_map
                        Container(
                          height: MediaQuery.of(context).size.width,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: Theme.of(context).cardColor,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(widget.weather.lat, widget.weather.lon),
                              initialZoom: 12,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: _getMapUrl(),
                                subdomains: _mapType == 'satellite' ? const [] : const ['a', 'b', 'c'],
                                maxZoom: 19,
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: LatLng(widget.weather.lat, widget.weather.lon),
                                    width: 80,
                                    height: 80,
                                    child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),

                        // Bouton ouvrir dans Google Maps
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openInGoogleMaps(),
                            icon: const Icon(Icons.map),
                            label: const Text('Ouvrir dans Google Maps'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Informations supplémentaires
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ℹ️ Informations supplémentaires',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoRow('Lever du soleil', '🌅 ${widget.weather.sunriseFormatted}'),
                          _buildInfoRow('Coucher du soleil', '🌇 ${widget.weather.sunsetFormatted}'),
                          _buildInfoRow('Timezone', '🕐 UTC+${widget.weather.timezone}'),
                          _buildInfoRow('Dernière mise à jour', '⏰ ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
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

  Widget _buildNavButton(BuildContext context, IconData icon, bool isActive, VoidCallback onTap) {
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
        child: Icon(
          icon,
          size: 24,
          color: isActive ? Colors.white : Theme.of(context).iconTheme.color,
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
        child: Icon(
          themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          size: 20,
          color: const Color(0xFF3498db),
        ),
      ),
    );
  }

  Widget _buildStatCard(String icon, String label, String value, String sublabel) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF3498db),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sublabel,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _getMapUrl() {
    switch (_mapType) {
      case 'satellite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'terrain':
        return 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png';
      case 'standard':
      default:
        return 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  Future<void> _openInGoogleMaps() async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${widget.weather.lat},${widget.weather.lon}',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
