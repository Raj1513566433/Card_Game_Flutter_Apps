// bridge_ai.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';

class BridgeAI extends StatefulWidget {
  const BridgeAI({super.key});

  @override
  State<BridgeAI> createState() => _BridgeAIState();
}

class _BridgeAIState extends State<BridgeAI> {
  Map<String, dynamic> gameConfig = {};
  List<Map<String, dynamic>> deck = [];
  Map<String, List<Map<String, dynamic>>> playerHands = {};
  List<Map<String, dynamic>> currentTrick = [];
  String currentPlayer = '';
  String trumpSuit = '';
  int currentRound = 1;
  Map<String, int> scores = {};
  Map<String, int> tricksWon = {}; // Track tricks won by each team
  String gamePhase = 'bidding'; // bidding, playing, finished
  Map<String, dynamic> biddingInfo = {};
  List<Map<String, dynamic>> biddingHistory = [];
  int consecutivePasses = 0;
  String gameStatus = '';
  String winner = '';

  @override
  void initState() {
    super.initState();
    _loadGameConfiguration();
  }

  void _loadGameConfiguration() {
    // Soft code JSON configuration for Bridge game
    const String configJson = '''
    {
      "gameSettings": {
        "name": "Bridge",
        "players": ["North", "South", "East", "West"],
        "maxRounds": 13,
        "tricksPerRound": 13,
        "partnerships": {
          "team1": ["North", "South"],
          "team2": ["East", "West"]
        }
      },
      "deck": {
        "suits": [
          {"name": "Spades", "symbol": "♠", "color": "black", "value": 4},
          {"name": "Hearts", "symbol": "♥", "color": "red", "value": 3},
          {"name": "Diamonds", "symbol": "♦", "color": "red", "value": 2},
          {"name": "Clubs", "symbol": "♣", "color": "black", "value": 1}
        ],
        "ranks": [
          {"name": "2", "value": 2},
          {"name": "3", "value": 3},
          {"name": "4", "value": 4},
          {"name": "5", "value": 5},
          {"name": "6", "value": 6},
          {"name": "7", "value": 7},
          {"name": "8", "value": 8},
          {"name": "9", "value": 9},
          {"name": "10", "value": 10},
          {"name": "J", "value": 11},
          {"name": "Q", "value": 12},
          {"name": "K", "value": 13},
          {"name": "A", "value": 14}
        ]
      },
      "bidding": {
        "minBid": 1,
        "maxBid": 7,
        "suits": ["Clubs", "Diamonds", "Hearts", "Spades"],
        "noTrump": "No Trump",
        "specialBids": ["Pass", "Double", "Redouble"]
      },
      "scoring": {
        "gamePoints": 100,
        "partGameBonus": 50,
        "gameBonus": 300,
        "slamBonus": {
          "small": 500,
          "grand": 1000
        },
        "undertrickPenalty": 50
      },
      "ui": {
        "cardWidth": 50.0,
        "cardHeight": 70.0,
        "animationDuration": 500,
        "colors": {
          "background": "#1e3a8a",
          "cardBackground": "#ffffff",
          "playerArea": "#374151",
          "trumpColor": "#ef4444"
        }
      },
      "aiSettings": {
        "difficulty": "medium",
        "thinkingTime": 1500,
        "strategies": {
          "bidding": "standard",
          "cardPlay": "defensive"
        }
      }
    }
    ''';

    setState(() {
      gameConfig = json.decode(configJson);
      _initializeGame();
    });
  }

  void _initializeGame() {
    _createDeck();
    _dealCards();
    _initializeScores();
    currentPlayer = gameConfig['gameSettings']['players'][0];
    gamePhase = 'bidding';
    biddingInfo = {
      'currentBid': 0,
      'currentSuit': '',
      'declarer': '',
      'contract': '',
      'level': 0
    };
    biddingHistory.clear();
    consecutivePasses = 0;
    tricksWon = {'team1': 0, 'team2': 0};
    gameStatus = 'Bidding Phase - ${currentPlayer}\'s turn';

    // Start AI bidding if first player is not South
    Future.delayed(const Duration(milliseconds: 500), () {
      _processBiddingTurn();
    });
  }

  void _createDeck() {
    deck.clear();
    List suits = gameConfig['deck']['suits'];
    List ranks = gameConfig['deck']['ranks'];

    for (var suit in suits) {
      for (var rank in ranks) {
        deck.add({
          'suit': suit['name'],
          'rank': rank['name'],
          'suitSymbol': suit['symbol'],
          'suitColor': suit['color'],
          'suitValue': suit['value'],
          'rankValue': rank['value'],
          'id': '${rank['name']}_${suit['name']}'
        });
      }
    }
    deck.shuffle();
  }

  void _dealCards() {
    playerHands.clear();
    List<String> players =
        List<String>.from(gameConfig['gameSettings']['players']);

    for (String player in players) {
      playerHands[player] = [];
    }

    // Deal 13 cards to each player
    for (int i = 0; i < 52; i++) {
      String player = players[i % 4];
      playerHands[player]!.add(deck[i]);
    }

    // Sort hands by suit and rank
    for (String player in players) {
      playerHands[player]!.sort((a, b) {
        if (a['suitValue'] != b['suitValue']) {
          return b['suitValue'].compareTo(a['suitValue']);
        }
        return b['rankValue'].compareTo(a['rankValue']);
      });
    }
  }

  void _initializeScores() {
    scores.clear();
    List<String> teams = ['team1', 'team2'];
    for (String team in teams) {
      scores[team] = 0;
    }
  }

  void _makeBid(int level, String suit) {
    setState(() {
      String bidString = level > 0 ? '$level $suit' : 'Pass';

      biddingHistory.add({
        'player': currentPlayer,
        'bid': bidString,
        'level': level,
        'suit': suit
      });

      if (level > 0) {
        biddingInfo['currentBid'] = level;
        biddingInfo['currentSuit'] = suit;
        biddingInfo['declarer'] = currentPlayer;
        biddingInfo['contract'] = '$level $suit';
        biddingInfo['level'] = level;
        trumpSuit = suit == 'No Trump' ? '' : suit;
        gameStatus = 'Bid: $level $suit by $currentPlayer';
        consecutivePasses = 0;
      } else {
        consecutivePasses++;
        gameStatus = '$currentPlayer passes';
      }

      _nextPlayer();

      // Check if bidding should end
      if (_shouldEndBidding()) {
        if (biddingInfo['contract'] != null &&
            biddingInfo['contract'].toString().isNotEmpty) {
          _startCardPlay();
        } else {
          // All players passed, redeal
          gameStatus = 'All players passed. Redealing...';
          Future.delayed(const Duration(seconds: 2), () {
            _initializeGame();
          });
        }
      } else {
        // Continue bidding - handle AI turns
        _processBiddingTurn();
      }
    });
  }

  void _processBiddingTurn() {
    if (currentPlayer != 'South' && !_shouldEndBidding()) {
      // AI player's turn
      Future.delayed(
          Duration(milliseconds: gameConfig['aiSettings']['thinkingTime']), () {
        if (mounted && gamePhase == 'bidding') {
          _aiMakeBid();
        }
      });
    }
  }

  bool _shouldEndBidding() {
    // Bidding ends when 3 consecutive passes after a bid, or 4 consecutive passes from start
    if (biddingHistory.length >= 4 && consecutivePasses >= 3) {
      return true;
    }
    if (biddingHistory.length >= 4 && consecutivePasses >= 4) {
      return true;
    }
    return false;
  }

  void _aiMakeBid() {
    // Improved AI bidding strategy
    Random random = Random();
    int currentBidLevel = biddingInfo['level'] ?? 0;

    // Calculate hand strength
    int handStrength = _calculateHandStrength(currentPlayer);

    // AI decision making
    if (handStrength < 12 || currentBidLevel >= 4) {
      // Weak hand or high bidding level - pass
      _makeBid(0, 'Pass');
    } else if (handStrength >= 12 && currentBidLevel == 0) {
      // Opening bid
      String bestSuit = _findBestSuit(currentPlayer);
      _makeBid(1, bestSuit);
    } else if (handStrength >= 15 && currentBidLevel < 3) {
      // Strong hand - make competitive bid
      int newLevel = currentBidLevel + 1;
      String bestSuit = _findBestSuit(currentPlayer);
      _makeBid(newLevel, bestSuit);
    } else {
      // Default to pass
      _makeBid(0, 'Pass');
    }
  }

  int _calculateHandStrength(String player) {
    List<Map<String, dynamic>> hand = playerHands[player] ?? [];
    int points = 0;

    for (var card in hand) {
      switch (card['rank']) {
        case 'A':
          points += 4;
          break;
        case 'K':
          points += 3;
          break;
        case 'Q':
          points += 2;
          break;
        case 'J':
          points += 1;
          break;
      }
    }
    return points;
  }

  String _findBestSuit(String player) {
    List<Map<String, dynamic>> hand = playerHands[player] ?? [];
    Map<String, int> suitCounts = {};

    for (var card in hand) {
      String suit = card['suit'];
      suitCounts[suit] = (suitCounts[suit] ?? 0) + 1;
    }

    // Find longest suit
    String bestSuit = 'Clubs';
    int maxCount = 0;

    for (var entry in suitCounts.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        bestSuit = entry.key;
      }
    }

    return bestSuit;
  }

  void _startCardPlay() {
    setState(() {
      gamePhase = 'playing';
      currentPlayer = _getPlayerToLeft(biddingInfo['declarer']);
      gameStatus = 'Playing Phase - ${currentPlayer}\'s turn';
      currentTrick.clear();
    });
  }

  void _playCard(Map<String, dynamic> card) {
    setState(() {
      // Remove card from player's hand
      playerHands[currentPlayer]!.removeWhere((c) => c['id'] == card['id']);

      // Add card to current trick
      currentTrick.add({
        'card': card,
        'player': currentPlayer,
        'position': currentTrick.length
      });

      gameStatus = '$currentPlayer played ${card['rank']}${card['suitSymbol']}';

      if (currentTrick.length == 4) {
        // Trick is complete, determine winner
        Future.delayed(const Duration(seconds: 2), () {
          _evaluateTrick();
        });
      } else {
        _nextPlayer();

        // AI plays card
        if (currentPlayer != 'South') {
          Future.delayed(
              Duration(milliseconds: gameConfig['aiSettings']['thinkingTime']),
              () {
            if (mounted && gamePhase == 'playing') {
              _aiPlayCard();
            }
          });
        }
      }
    });
  }

  void _aiPlayCard() {
    if (playerHands[currentPlayer]!.isEmpty) return;
    if (!mounted || gamePhase != 'playing') return;

    List<Map<String, dynamic>> validCards = _getValidCards();
    if (validCards.isNotEmpty) {
      Map<String, dynamic> cardToPlay = _selectBestCard(validCards);
      _playCard(cardToPlay);
    }
  }

  Map<String, dynamic> _selectBestCard(List<Map<String, dynamic>> validCards) {
    // Improved AI card selection
    if (currentTrick.isEmpty) {
      // Leading - play highest card of longest suit
      return validCards
          .reduce((a, b) => a['rankValue'] > b['rankValue'] ? a : b);
    } else {
      // Following - try to win or play lowest card
      String leadSuit = currentTrick[0]['card']['suit'];
      List<Map<String, dynamic>> sameSuitCards =
          validCards.where((card) => card['suit'] == leadSuit).toList();

      if (sameSuitCards.isNotEmpty) {
        // Can follow suit - play highest to try to win
        return sameSuitCards
            .reduce((a, b) => a['rankValue'] > b['rankValue'] ? a : b);
      } else {
        // Can't follow suit - play lowest card or trump
        return validCards
            .reduce((a, b) => a['rankValue'] < b['rankValue'] ? a : b);
      }
    }
  }

  List<Map<String, dynamic>> _getValidCards() {
    if (currentTrick.isEmpty) {
      return List<Map<String, dynamic>>.from(playerHands[currentPlayer]!);
    }

    String leadSuit = currentTrick[0]['card']['suit'];
    List<Map<String, dynamic>> sameSuitCards = playerHands[currentPlayer]!
        .where((card) => card['suit'] == leadSuit)
        .toList();

    if (sameSuitCards.isNotEmpty) {
      return sameSuitCards;
    } else {
      return List<Map<String, dynamic>>.from(playerHands[currentPlayer]!);
    }
  }

  void _evaluateTrick() {
    if (currentTrick.isEmpty) return;

    String leadSuit = currentTrick[0]['card']['suit'];
    Map<String, dynamic> winningPlay = currentTrick[0];

    for (var play in currentTrick) {
      Map<String, dynamic> card = play['card'];

      // Trump cards beat non-trump cards
      if (trumpSuit.isNotEmpty &&
          card['suit'] == trumpSuit &&
          winningPlay['card']['suit'] != trumpSuit) {
        winningPlay = play;
      }
      // Higher trump beats lower trump
      else if (trumpSuit.isNotEmpty &&
          card['suit'] == trumpSuit &&
          winningPlay['card']['suit'] == trumpSuit) {
        if (card['rankValue'] > winningPlay['card']['rankValue']) {
          winningPlay = play;
        }
      }
      // Same suit, higher rank wins
      else if (card['suit'] == leadSuit &&
          winningPlay['card']['suit'] == leadSuit) {
        if (card['rankValue'] > winningPlay['card']['rankValue']) {
          winningPlay = play;
        }
      }
    }

    String trickWinner = winningPlay['player'];
    String winningTeam = _getPlayerTeam(trickWinner);

    setState(() {
      currentPlayer = trickWinner;
      gameStatus = '$trickWinner wins the trick!';
      tricksWon[winningTeam] = (tricksWon[winningTeam] ?? 0) + 1;
      currentTrick.clear();

      // Check if all cards are played
      if (playerHands.values.every((hand) => hand.isEmpty)) {
        _endRound();
      } else {
        // Continue with next trick
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted && gamePhase == 'playing') {
            setState(() {
              gameStatus = 'Next trick - ${currentPlayer}\'s turn';
            });
            // Start next trick with AI if needed
            if (currentPlayer != 'South') {
              Future.delayed(
                  Duration(
                      milliseconds: gameConfig['aiSettings']['thinkingTime']),
                  () {
                if (mounted && gamePhase == 'playing') {
                  _aiPlayCard();
                }
              });
            }
          }
        });
      }
    });
  }

  String _getPlayerTeam(String player) {
    if (gameConfig['gameSettings']['partnerships']['team1'].contains(player)) {
      return 'team1';
    } else {
      return 'team2';
    }
  }

  void _endRound() {
    setState(() {
      gamePhase = 'finished';

      // Calculate final results
      String declarerTeam = _getPlayerTeam(biddingInfo['declarer']);
      int contractLevel = biddingInfo['level'] ?? 0;
      int tricksNeeded = 6 + contractLevel; // 6 basic tricks + bid level
      int tricksWonByDeclarer = tricksWon[declarerTeam] ?? 0;

      bool contractMade = tricksWonByDeclarer >= tricksNeeded;

      if (contractMade) {
        winner = 'Contract made! ${biddingInfo['declarer']} team wins!';
        scores[declarerTeam] =
            (scores[declarerTeam] ?? 0) + (contractLevel * 20);
      } else {
        String otherTeam = declarerTeam == 'team1' ? 'team2' : 'team1';
        winner = 'Contract failed! ${_getTeamName(otherTeam)} wins!';
        scores[otherTeam] = (scores[otherTeam] ?? 0) + 50;
      }

      gameStatus = 'Game finished - $winner';
    });
  }

  String _getTeamName(String team) {
    if (team == 'team1') {
      return 'North-South';
    } else {
      return 'East-West';
    }
  }

  void _nextPlayer() {
    List<String> players =
        List<String>.from(gameConfig['gameSettings']['players']);
    int currentIndex = players.indexOf(currentPlayer);
    currentPlayer = players[(currentIndex + 1) % players.length];
  }

  String _getPlayerToLeft(String player) {
    List<String> players =
        List<String>.from(gameConfig['gameSettings']['players']);
    int index = players.indexOf(player);
    return players[(index + 1) % players.length];
  }

  void _resetGame() {
    setState(() {
      _initializeGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (gameConfig.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Color(int.parse(
              gameConfig['ui']['colors']['background'].substring(1),
              radix: 16) +
          0xFF000000),
      appBar: AppBar(
        title: Text(gameConfig['gameSettings']['name']),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
          ),
        ],
      ),
      body: Column(
        children: [
          // Game Status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade900,
            child: Column(
              children: [
                Text(
                  gameStatus,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                if (biddingInfo['contract'] != null &&
                    biddingInfo['contract'].toString().isNotEmpty) ...[
                  Text(
                    'Contract: ${biddingInfo['contract']} by ${biddingInfo['declarer']}',
                    style:
                        TextStyle(color: Colors.yellow.shade300, fontSize: 14),
                  ),
                  if (trumpSuit.isNotEmpty)
                    Text(
                      'Trump: $trumpSuit',
                      style:
                          TextStyle(color: Colors.red.shade300, fontSize: 14),
                    ),
                ],
                if (gamePhase == 'playing' || gamePhase == 'finished') ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        'N-S: ${tricksWon['team1']} tricks',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        'E-W: ${tricksWon['team2']} tricks',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Playing Area
          Expanded(
            child: gamePhase == 'bidding'
                ? _buildBiddingInterface()
                : _buildPlayingInterface(),
          ),

          // Player's Hand (South)
          if (gamePhase != 'finished') _buildPlayerHand(),
        ],
      ),
    );
  }

  Widget _buildBiddingInterface() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Bidding Phase',
            style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Bidding History
          if (biddingHistory.isNotEmpty) ...[
            const Text(
              'Bidding History:',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              height: 100,
              child: ListView.builder(
                itemCount: biddingHistory.length,
                itemBuilder: (context, index) {
                  var bid = biddingHistory[index];
                  return Text(
                    '${bid['player']}: ${bid['bid']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],

          Text(
            'Current Turn: $currentPlayer',
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 30),

          if (currentPlayer == 'South') ...[
            const Text(
              'Make your bid:',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 20),

            // Bid levels
            Wrap(
              spacing: 10,
              children: List.generate(7, (index) {
                int level = index + 1;
                bool canBid = level > (biddingInfo['level'] ?? 0);
                return ElevatedButton(
                  onPressed: canBid ? () => _showSuitSelection(level) : null,
                  child: Text('$level'),
                );
              }),
            ),
            const SizedBox(height: 20),

            // Pass button
            ElevatedButton(
              onPressed: () => _makeBid(0, 'Pass'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              child: const Text('Pass'),
            ),
          ] else ...[
            const CircularProgressIndicator(),
            const SizedBox(height: 10),
            Text(
              '$currentPlayer is thinking...',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }

  void _showSuitSelection(int level) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Suit for $level'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...gameConfig['bidding']['suits']
                .map<Widget>(
                  (suit) => ListTile(
                    title: Text(suit),
                    onTap: () {
                      Navigator.pop(context);
                      _makeBid(level, suit);
                    },
                  ),
                )
                .toList(),
            ListTile(
              title: const Text('No Trump'),
              onTap: () {
                Navigator.pop(context);
                _makeBid(level, 'No Trump');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayingInterface() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // North player
          _buildOpponentHand('North', Alignment.topCenter),

          Expanded(
            child: Row(
              children: [
                // West player
                Expanded(
                    child: _buildOpponentHand('West', Alignment.centerLeft)),

                // Center playing area
                Expanded(
                  flex: 2,
                  child: _buildTrickArea(),
                ),

                // East player
                Expanded(
                    child: _buildOpponentHand('East', Alignment.centerRight)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpponentHand(String player, Alignment alignment) {
    int cardCount = playerHands[player]?.length ?? 0;
    return Container(
      alignment: alignment,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            player,
            style: TextStyle(
              color: currentPlayer == player ? Colors.yellow : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$cardCount cards',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTrickArea() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.green.shade800,
        borderRadius: BorderRadius.circular(100),
      ),
      child: currentTrick.isEmpty
          ? const Center(
              child: Text(
                'Play area',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : Stack(
              children: currentTrick.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> play = entry.value;
                double top = 50 + (index * 20.0);
                double left = 50 + (index * 30.0);
                return Positioned(
                  top: top,
                  left: left,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        play['player'],
                        style:
                            const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                      _buildCard(play['card'], isPlayable: false),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildPlayerHand() {
    List<Map<String, dynamic>> hand = playerHands['South'] ?? [];

    return Container(
      height: 120,
      padding: const EdgeInsets.all(8),
      color: Color(int.parse(
              gameConfig['ui']['colors']['playerArea'].substring(1),
              radix: 16) +
          0xFF000000),
      child: Column(
        children: [
          const Text(
            'Your Hand (South)',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: hand.length,
              itemBuilder: (context, index) {
                Map<String, dynamic> card = hand[index];
                bool isPlayable = gamePhase == 'playing' &&
                    currentPlayer == 'South' &&
                    _getValidCards().any((c) => c['id'] == card['id']);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _buildCard(card, isPlayable: isPlayable),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> card, {required bool isPlayable}) {
    double cardWidth = gameConfig['ui']['cardWidth'].toDouble();
    double cardHeight = gameConfig['ui']['cardHeight'].toDouble();

    return GestureDetector(
      onTap: isPlayable ? () => _playCard(card) : null,
      child: Container(
        width: cardWidth,
        height: cardHeight,
        decoration: BoxDecoration(
          color: isPlayable ? Colors.white : Colors.white70,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isPlayable ? Colors.blue : Colors.grey,
            width: isPlayable ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              card['rank'],
              style: TextStyle(
                color: card['suitColor'] == 'red' ? Colors.red : Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              card['suitSymbol'],
              style: TextStyle(
                color: card['suitColor'] == 'red' ? Colors.red : Colors.black,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
