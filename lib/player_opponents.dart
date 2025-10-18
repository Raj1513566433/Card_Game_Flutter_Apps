import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'create_games.dart';
import 'lobby.dart';
import 'all_bot.dart';

class PlayerOpponentsPage extends StatefulWidget {
  const PlayerOpponentsPage({super.key});

  @override
  State<PlayerOpponentsPage> createState() => _PlayerOpponentsPageState();
}

class _PlayerOpponentsPageState extends State<PlayerOpponentsPage> {
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("About"),
        content: const Text(
            "Card Game Creator App\nVersion 1.0\nCreated in Flutter."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("OK")),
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
                    MaterialPageRoute(
                        builder: (context) => const CreateGamesPage()));
              },
            ),
          ],
        );
      },
    );
  }

  void _navigateToLobby() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const LobbyPage()));
  }

  void _navigateToBot() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const AllBotPage()));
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
              decoration: BoxDecoration(color: Color(0xFF0000FF)),
              child: Text('Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24)),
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
              onTap: _exitApp,
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text("Player Opponents"),
        backgroundColor: const Color(0xFF0000FF),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () => _showSettingsBottomSheet(context)),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0000FF), Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              children: [
                // BOT CARD
                Expanded(
                  child: GestureDetector(
                    onTap: _navigateToBot,
                    child: Card(
                      color: Colors.white12,
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Text("Bot",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16)),
                            const SizedBox(height: 8),
                            const Text("Strength",
                                style: TextStyle(color: Colors.white70)),
                            const SizedBox(height: 5),
                            LinearProgressIndicator(
                              value: 0.7,
                              backgroundColor: Colors.white24,
                              color: Colors.greenAccent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // PERSON 1
                Expanded(
                  child: Card(
                    color: Colors.white12,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          const Text("Person 1",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _navigateToLobby,
                            child: const Text("Lobby",
                                style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _navigateToLobby,
                            child: const Text("Invite",
                                style: TextStyle(
                                    color: Colors.yellow,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // PERSON 2
                Expanded(
                  child: Card(
                    color: Colors.white12,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          const Text("Person 2",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _navigateToLobby,
                            child: const Text("Lobby",
                                style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _navigateToLobby,
                            child: const Text("Invite",
                                style: TextStyle(
                                    color: Colors.yellow,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              "This is the Player Opponents Page",
              style: TextStyle(fontSize: 20, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
