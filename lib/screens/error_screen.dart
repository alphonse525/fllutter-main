import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'loading_screen.dart';

class ErrorScreen extends StatelessWidget {
  final String message;

  const ErrorScreen({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // 🔴 Icône d’erreur
              const Icon(Icons.error_outline, color: Colors.red, size: 90),

              const SizedBox(height: 20),

              // 📝 Message principal
              Text(
                "Une erreur s'est produite",
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              // 📌 Message dynamique envoyé par LoadingScreen
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              // 🔄 Bouton Réessayer
              ElevatedButton.icon(
                onPressed:  () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoadingScreen()));
        },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text("Réessayer"),
              ),

              const SizedBox(height: 15),

              // 🏠 Retour à l’accueil
              TextButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                        (route) => false,
                  );
                },
                icon: const Icon(Icons.home),
                label: const Text("Retour à l'accueil"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
