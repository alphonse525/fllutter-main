import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../service/weather_service.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';
import '../main.dart';
import 'results_screen.dart';
import 'welcome_screen.dart';
import 'detail_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> with TickerProviderStateMixin {
  double _progress = 0.0;
  int _currentMessageIndex = 0;
  List<WeatherModel> _weatherData = [];
  final WeatherService _weatherService = WeatherService();
  Timer? _messageTimer;
  Timer? _progressTimer;
  bool _hasError = false;
  bool _showResults = false;
  late AnimationController _explosionController;
  late Animation<double> _scaleAnimation;

  final List<String> _loadingMessages = [
    '📡 Nous téléchargeons les données…',
    '⏱️ C\'est presque fini…',
    '✨ Plus que quelques secondes avant d\'avoir le résultat…',
    '🌍 Récupération des informations météo…',
    '☁️ Analyse des conditions actuelles…',
    '🔄 Synchronisation en cours…',
  ];

  @override
  void initState() {
    super.initState();
    _explosionController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _explosionController, curve: Curves.elasticOut),
    );
    _startLoading();
    _startMessageRotation();
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _progressTimer?.cancel();
    _explosionController.dispose();
    super.dispose();
  }

  void _startMessageRotation() {
    _messageTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted && !_showResults) {
        setState(() {
          _currentMessageIndex = (_currentMessageIndex + 1) % _loadingMessages.length;
        });
      }
    });
  }

  Future<void> _startLoading() async {
    // Animation de progression automatique
    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (mounted && _progress < 1.0) {
        setState(() {
          _progress += 0.02; // Augmente de 2% toutes les 100ms = ~5 secondes pour 100%
        });
      }
    });

    // Lancer les appels API en parallèle toutes les secondes
    try {
      for (int i = 0; i < AppConstants.cities.length; i++) {
        await Future.delayed(Duration(milliseconds: 480 * i));

        if (mounted) {
          final city = AppConstants.cities[i];
          _weatherService.getWeatherByCoordinates(
            city['lat'],
            city['lon'],
          ).then((weather) {
            if (mounted) {
              setState(() {
                _weatherData.add(weather);
              });
            }
          }).catchError((e) {
            print('Erreur pour ${city['name']}: $e');
          });
        }
      }

      // Attendre que la progression soit complète
      await Future.delayed(const Duration(seconds: 6));

      if (mounted) {
        setState(() {
          _progress = 1.0;
        });

        // Animation d'explosion
        await Future.delayed(const Duration(milliseconds: 300));
        _explosionController.forward();

        // Afficher le tableau avec animation BOOM
        await Future.delayed(const Duration(milliseconds: 500));
        setState(() {
          _showResults = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
        _showErrorDialog();
      }
    }
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.error_outline, color: Colors.red, size: 32),
            SizedBox(width: 10),
            Text('❌ Erreur de connexion'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Impossible de récupérer les données météo.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              '🔌 Vérifications possibles :',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text('• Vérifiez votre connexion internet'),
            Text('• Assurez-vous que l\'API est accessible'),
            Text('• Réessayez dans quelques instants'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                    (route) => false,
              );
            },
            icon: const Icon(Icons.home),
            label: const Text('Retour Accueil'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF95a5a6),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _progress = 0.0;
                _weatherData = [];
                _hasError = false;
                _showResults = false;
              });
              _startLoading();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer 🔄'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3498db),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        // Retour vers l'écran d'accueil
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
              (route) => false,
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // Bouton retour
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 24),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                              (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),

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
                      _buildNavButton(context, Icons.bar_chart, true, () {}),
                      _buildNavButton(context, Icons.public, false, () {}),
                      _buildNavButton(context, Icons.location_on, false, () {}),
                      _buildThemeButton(context, themeProvider),
                    ],
                  ),
                ),
              ),

              // Contenu principal
              Expanded(
                child: _showResults && _weatherData.isNotEmpty
                    ? _buildResultsTable()
                    : _buildLoadingContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingContent() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Titre animé
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 800),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: value,
                  child: child,
                ),
              );
            },
            child: Text(
              '🌤️ Récupération Météo',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 50),

          // Jauge de progression animée ou bouton Recommencer
          _progress >= 1.0 && _showResults
              ? GestureDetector(
            onTap: () {
              setState(() {
                _progress = 0.0;
                _weatherData = [];
                _showResults = false;
                _currentMessageIndex = 0;
              });
              _explosionController.reset();
              _startLoading();
              _startMessageRotation();
            },
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3498db).withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.refresh, color: Colors.white, size: 28),
                  SizedBox(width: 10),
                  Text(
                    'Recommencer 🔁',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
              : Stack(
            children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                height: 40,
                width: MediaQuery.of(context).size.width * 0.9 * _progress.clamp(0.0, 1.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF3498db),
                      const Color(0xFF2ecc71),
                      if (_progress > 0.9) const Color(0xFFf1c40f),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: _progress > 0.5
                      ? [
                    BoxShadow(
                      color: const Color(0xFF3498db).withOpacity(0.5),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                      : null,
                ),
                child: _progress >= 1.0
                    ? const Center(
                  child: Text(
                    '💥',
                    style: TextStyle(fontSize: 24),
                  ),
                )
                    : null,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Pourcentage
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: _progress * 100),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, child) {
              return Text(
                '${value.toInt()}%',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: const Color(0xFF3498db),
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),

          const SizedBox(height: 40),

          // Message dynamique qui tourne
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.3),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Container(
              key: ValueKey(_currentMessageIndex),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                _loadingMessages[_currentMessageIndex],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          const SizedBox(height: 50),

          // Indicateur de chargement des villes
          Text(
            '🌍 Données récupérées : ${_weatherData.length} / ${AppConstants.cities.length}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF95a5a6),
            ),
          ),

          const SizedBox(height: 20),

          // Animation de chargement circulaire
          if (_progress < 1.0)
            const SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3498db)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsTable() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // En-tête BOOM
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3498db).withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    '💥 BOOM ! 💥',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Données météo disponibles !',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Tableau interactif
            Expanded(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.of(context).size.width,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: DataTable(
                      showCheckboxColumn: false,
                      columnSpacing: 12,
                      headingRowColor: WidgetStateProperty.all(
                        const Color(0xFF3498db).withValues(alpha: 0.2),
                      ),
                      dataRowColor: WidgetStateProperty.resolveWith<Color?>(
                            (Set<WidgetState> states) {
                          if (states.contains(WidgetState.selected)) {
                            return const Color(0xFF3498db).withValues(alpha:0.3);
                          }
                          if (states.contains(WidgetState.hovered)) {
                            return const Color(0xFF2ecc71).withValues(alpha:0.1);
                          }
                          return null;
                        },
                      ),
                      border: TableBorder.all(
                        color: const Color(0xFF3498db).withValues(alpha: 0.3),
                        width: 2,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      columns: const [
                        DataColumn(
                          label: Flexible(
                            child: Text(
                              'Ville',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Flexible(
                            child: Text(
                              'Temp',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Flexible(
                            child: Text(
                              'Météo',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Flexible(
                            child: Text(
                              'Humid',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Flexible(
                            child: Text(
                              'Vent',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Flexible(
                            child: Text(
                              'Action',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      rows: _weatherData.map((weather) {
                        return DataRow(
                          onSelectChanged: (selected) {
                            if (selected == true) {
                              // Naviguer vers la page de détails
                              final city = AppConstants.cities.firstWhere(
                                    (c) => c['name'] == weather.cityName,
                                orElse: () => AppConstants.cities[0],
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetailScreen(
                                    weather: weather,
                                    flag: city['flag'] ,
                                  ),
                                ),
                              );
                            }
                          },
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  Text(
                                    _getCityFlag(weather.cityName),
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    weather.cityName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                '${weather.temperature.toStringAsFixed(1)}°C',
                                style: TextStyle(
                                  color: _getTemperatureColor(weather.temperature),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  Text(
                                    _getWeatherEmoji(weather.description),
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(weather.description),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                '${weather.humidity}%',
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${weather.windSpeed.toStringAsFixed(1)} km/h',
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                            DataCell(
                              ElevatedButton(
                                onPressed: () {
                                  final city = AppConstants.cities.firstWhere(
                                        (c) => c['name'] == weather.cityName,
                                    orElse: () => AppConstants.cities[0],
                                  );
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetailScreen(
                                        weather: weather,
                                        flag: city['flag'] ?? '🌍',
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF3498db),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Voir 🗺️',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Bouton pour voir plus de détails
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ResultsScreen(weatherData: _weatherData),
                    ),
                  );
                },
                icon: const Icon(Icons.visibility),
                label: const Text('Voir les détails complets'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: const Color(0xFF2ecc71),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCityFlag(String cityName) {
    final city = AppConstants.cities.firstWhere(
          (c) => c['name'] == cityName,
      orElse: () => {'flag': '🌍'},
    );
    return city['flag'] ?? '🌍';
  }

  String _getWeatherEmoji(String description) {
    final desc = description.toLowerCase();
    if (desc.contains('rain') || desc.contains('pluie')) return '🌧️';
    if (desc.contains('cloud') || desc.contains('nuage')) return '☁️';
    if (desc.contains('sun') || desc.contains('clear') || desc.contains('dégagé')) return '☀️';
    if (desc.contains('snow') || desc.contains('neige')) return '❄️';
    if (desc.contains('thunder') || desc.contains('orage')) return '⛈️';
    return '🌤️';
  }

  Color _getTemperatureColor(double temp) {
    if (temp < 0) return Colors.blue;
    if (temp < 10) return Colors.lightBlue;
    if (temp < 20) return Colors.green;
    if (temp < 30) return Colors.orange;
    return Colors.red;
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
}
