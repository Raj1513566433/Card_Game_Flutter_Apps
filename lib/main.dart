// main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'create_games.dart';
import 'player_opponents.dart';
import 'solitaire_ai.dart';
import 'rummy_ai.dart';
import 'go_fish_ai.dart';
import 'whist_ai.dart' as whist; // Add alias to avoid naming conflict
import 'bridge_ai.dart'; // Import Bridge AI page

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Game Creator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SelectingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          'Card Game Creator',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class SelectingScreen extends StatelessWidget {
  const SelectingScreen({super.key});

  final List<String> gameNames = const [
    "Poker",
    "Rummy",
    "Go Fish",
    "Solitaire",
    "Bridge",
    "Whist"
  ];

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("About"),
        content: const Text(
            "Card Game Creator App\nVersion 1.0\nCreated in Flutter."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _exitApp() {
    SystemNavigator.pop();
  }

  void _showSettingsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.add, color: Colors.white),
              title: const Text("Create Games",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateGamesPage()),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Updated function to handle game navigation including Whist and Bridge
  void _navigateToGame(BuildContext context, String gameName) {
    if (gameName == "Solitaire") {
      // Navigate to Solitaire game
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SolitaireAI()),
      );
    } else if (gameName == "Rummy") {
      // Navigate to Rummy AI game
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RummyAiPage()),
      );
    } else if (gameName == "Go Fish") {
      // Navigate to Go Fish AI game
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const GoFishAiPage()),
      );
    } else if (gameName == "Whist") {
      // Navigate to Whist AI game
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => whist.WhistAI()),
      );
    } else if (gameName == "Bridge") {
      // Navigate to Bridge AI game
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BridgeAI()),
      );
    } else {
      // Navigate to other games (existing functionality)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PlayerOpponentsPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0000FF),
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      drawer: Drawer(
        backgroundColor: Colors.black87,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF0000FF),
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info, color: Colors.white),
              title: const Text('About', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showAboutDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.white),
              title: const Text('Exit', style: TextStyle(color: Colors.white)),
              onTap: () => _exitApp(),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0000FF), Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                    ),
                    const Text(
                      'All Card Games',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white),
                      onPressed: () {
                        _showSettingsBottomSheet(context);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: gameNames.length,
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      color: Colors.white10,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () {
                          // Use the updated navigation function
                          _navigateToGame(context, gameNames[index]);
                        },
                        title: Text(
                          gameNames[index],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Standard French 52',
                          style: TextStyle(color: Colors.white70),
                        ),
                        trailing: const Text(
                          'Play',
                          style: TextStyle(
                              color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
