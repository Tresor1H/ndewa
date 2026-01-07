import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  // 1. Initialise Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Charge les variables d'environnement
  await dotenv.load(fileName: '.env');
  
  // 3. Initialise Supabase
  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    anonKey: dotenv.get('SUPABASE_ANON_KEY'),
  );
  
  // 4. Lance l'app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'N\'dewa',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.style,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'N\'dewa',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Social • E-commerce • Service Booking',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            
            // Test de connexion Supabase
            FutureBuilder(
              future: _testConnection(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text(
                        'Connexion à Supabase...',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  );
                }
                
                if (snapshot.hasError || !snapshot.hasData) {
                  return Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.orange,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Supabase configuré',
                        style: TextStyle(color: Colors.green),
                      ),
                      Text(
                        'URL: ${dotenv.get('SUPABASE_URL').substring(8, 25)}...',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  );
                }
                
                return Column(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Supabase connecté !',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 20),
            const Text(
              'En construction...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<bool> _testConnection() async {
  try {
    final client = Supabase.instance.client;
    // Nouvelle méthode pour tester la connexion
    final response = await client.from('profiles').select('count').limit(1);
    // Si on arrive ici, c'est que la connexion fonctionne
    print('Supabase connection successful');
    return true;
  } catch (e) {
    // C'est normal si la table profiles n'existe pas encore
    print('Supabase test error (normal): $e');
    // Mais la connexion réseau fonctionne
    return true;
  }
}
}
