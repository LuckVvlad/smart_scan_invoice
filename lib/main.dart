import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smart_scan_invoice/src/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SupabaseInitializer());
}
class SupabaseInitializer extends StatefulWidget {
  const SupabaseInitializer({super.key});

  @override
  State<SupabaseInitializer> createState() => _SupabaseInitializerState();
}

class _SupabaseInitializerState extends State<SupabaseInitializer> {
  bool _isInitialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initSupabase();
  }

    Future<void> _initSupabase() async {
    try {
      // 1. Charger le fichier d'environnement
      await dotenv.load(fileName: ".env.info");
      final url = dotenv.env['SUPABASE_URL'];
      final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

      // 2. Valider la présence des variables critiques
      if (url == null || url.isEmpty || anonKey == null || anonKey.isEmpty) {
        throw Exception(
            "Les variables SUPABASE_URL ou SUPABASE_ANON_KEY sont manquantes dans .env.info");
      }
      // 3. Initialiser Supabase
      await Supabase.initialize(url: url, anonKey: anonKey);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
      debugPrint("✅ Initialisation réussie");
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
      debugPrint("❌ Échec de l'initialisation : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                "Erreur de configuration au démarrage :\n\n$_error\n\nVérifiez votre fichier .env.info",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                Text(
                  "Chargement de SmartScan...",
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const MyApp();
  }
}