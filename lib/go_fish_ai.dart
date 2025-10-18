import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';

class GoFishAI {
  late Map<String, dynamic> gameConfig;
  late Map<String, dynamic> aiConfig;
  late List<String> cards;
  late Map<String, List<String>> playerHands;
  late Map<String, int> playerBooks;
  late List<String> deck;
  late String currentPlayer;
  late Random random;

  // JSON Configuration for the game
  final String gameConfigJson = '''
  {
    "game_rules": {
      "total_cards": 52,
      "cards_per_suit": 13,
      "suits": ["Hearts", "Diamonds", "Clubs", "Spades"],
      "ranks": ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"],
      "initial_hand_size": 7,
      "min_players": 2,
      "max_players": 6,
      "books_to_win": 4
    },
    "ai_behavior": {
      "difficulty_levels": {
        "easy": {
          "memory_retention": 0.3,
          "strategy_complexity": 0.2,
          "bluff_detection": 0.1
        },
        "medium": {
          "memory_retention": 0.6,
          "strategy_complexity": 0.5,
          "bluff_detection": 0.4
        },
        "hard": {
          "memory_retention": 0.9,
          "strategy_complexity": 0.8,
          "bluff_detection": 0.7
        }
      },
      "current_difficulty": "medium",
      "decision_weights": {
        "ask_for_known_cards": 0.7,
        "ask_for_random_cards": 0.2,
        "defensive_play": 0.1
      }
    },
    "game_messages": {
      "welcome": "Welcome to Go Fish!",
      "your_turn": "Your Turn",
      "ai_turn": "AI Turn",
      "go_fish": "Go Fish!",
      "book_completed": "Book Completed!",
      "game_over": "Game Over!",
      "you_win": "You Win!",
      "ai_wins": "AI Wins!",
      "draw": "Draw!"
    }
  }
  ''';

  GoFishAI() {
    random = Random();
    _loadConfiguration();
    _initializeGame();
  }

  void _loadConfiguration() {
    try {
      gameConfig = json.decode(gameConfigJson);
      aiConfig = gameConfig['ai_behavior'];
    } catch (e) {
      gameConfig = _getDefaultConfig();
      aiConfig = gameConfig['ai_behavior'];
    }
  }

  Map<String, dynamic> _getDefaultConfig() {
    return {
      "game_rules": {
        "ranks": [
          "A",
          "2",
          "3",
          "4",
          "5",
          "6",
          "7",
          "8",
          "9",
          "10",
          "J",
          "Q",
          "K"
        ],
        "suits": ["Hearts", "Diamonds", "Clubs", "Spades"],
        "initial_hand_size": 7,
        "books_to_win": 4
      },
      "ai_behavior": {
        "difficulty_levels": {
          "medium": {
            "memory_retention": 0.6,
            "strategy_complexity": 0.5,
            "bluff_detection": 0.4
          }
        },
        "current_difficulty": "medium"
      },
      "game_messages": {"welcome": "Welcome to Go Fish!", "go_fish": "Go Fish!"}
    };
  }

  void _initializeGame() {
    _createDeck();
    _initializePlayers();
    _dealCards();
    currentPlayer = "player";
  }

  void _createDeck() {
    deck = [];
    List<String> suits = List<String>.from(gameConfig['game_rules']['suits']);
    List<String> ranks = List<String>.from(gameConfig['game_rules']['ranks']);

    for (String suit in suits) {
      for (String rank in ranks) {
        deck.add('$rank of $suit');
      }
    }
    deck.shuffle(random);
  }

  void _initializePlayers() {
    playerHands = {"player": [], "ai": []};
    playerBooks = {"player": 0, "ai": 0};
  }

  void _dealCards() {
    int initialHandSize = gameConfig['game_rules']['initial_hand_size'];

    for (int i = 0; i < initialHandSize; i++) {
      if (deck.isNotEmpty) {
        playerHands["player"]!.add(deck.removeLast());
      }
      if (deck.isNotEmpty) {
        playerHands["ai"]!.add(deck.removeLast());
      }
    }

    _checkForBooks("player");
    _checkForBooks("ai");
  }

  void _checkForBooks(String player) {
    List<String> hand = playerHands[player]!;
    Map<String, List<String>> rankGroups = {};

    for (String card in hand) {
      String rank = _getRankFromCard(card);
      rankGroups[rank] = rankGroups[rank] ?? [];
      rankGroups[rank]!.add(card);
    }

    rankGroups.forEach((rank, cards) {
      if (cards.length == 4) {
        playerBooks[player] = playerBooks[player]! + 1;
        for (String card in cards) {
          hand.remove(card);
        }
      }
    });
  }

  String _getRankFromCard(String card) {
    return card.split(' of ')[0];
  }

  Map<String, dynamic> makeAITurn() {
    if (playerHands["ai"]!.isEmpty) {
      return {"action": "game_over", "winner": "player"};
    }

    String difficulty = aiConfig['current_difficulty'];
    Map<String, dynamic> difficultyConfig =
        aiConfig['difficulty_levels'][difficulty];

    String targetRank = _aiDecideRank(difficultyConfig);
    List<String> receivedCards = _askPlayerForCards(targetRank);

    if (receivedCards.isNotEmpty) {
      playerHands["ai"]!.addAll(receivedCards);
      _checkForBooks("ai");

      return {
        "action": "received_cards",
        "rank": targetRank,
        "cards_count": receivedCards.length,
        "ai_continues": true
      };
    } else {
      if (deck.isNotEmpty) {
        String drawnCard = deck.removeLast();
        playerHands["ai"]!.add(drawnCard);
        _checkForBooks("ai");

        return {
          "action": "go_fish",
          "rank": targetRank,
          "drawn_card": _getRankFromCard(drawnCard) == targetRank,
          "message": gameConfig['game_messages']['go_fish']
        };
      }
    }

    return {"action": "turn_end"};
  }

  String _aiDecideRank(Map<String, dynamic> difficultyConfig) {
    List<String> aiHand = playerHands["ai"]!;
    Map<String, int> rankCounts = {};

    for (String card in aiHand) {
      String rank = _getRankFromCard(card);
      rankCounts[rank] = (rankCounts[rank] ?? 0) + 1;
    }

    double strategyComplexity = difficultyConfig['strategy_complexity'];

    if (random.nextDouble() < strategyComplexity) {
      List<String> preferredRanks =
          rankCounts.keys.where((rank) => rankCounts[rank]! > 1).toList();

      if (preferredRanks.isNotEmpty) {
        return preferredRanks[random.nextInt(preferredRanks.length)];
      }
    }

    if (rankCounts.isNotEmpty) {
      List<String> availableRanks = rankCounts.keys.toList();
      return availableRanks[random.nextInt(availableRanks.length)];
    }

    List<String> allRanks =
        List<String>.from(gameConfig['game_rules']['ranks']);
    return allRanks[random.nextInt(allRanks.length)];
  }

  List<String> _askPlayerForCards(String rank) {
    List<String> playerHand = playerHands["player"]!;
    List<String> matchingCards = [];

    for (String card in playerHand) {
      if (_getRankFromCard(card) == rank) {
        matchingCards.add(card);
      }
    }

    for (String card in matchingCards) {
      playerHand.remove(card);
    }

    return matchingCards;
  }

  Map<String, dynamic> handlePlayerTurn(String requestedRank) {
    List<String> aiHand = playerHands["ai"]!;
    List<String> matchingCards = [];

    for (String card in aiHand) {
      if (_getRankFromCard(card) == requestedRank) {
        matchingCards.add(card);
      }
    }

    if (matchingCards.isNotEmpty) {
      for (String card in matchingCards) {
        aiHand.remove(card);
        playerHands["player"]!.add(card);
      }
      _checkForBooks("player");

      return {
        "action": "received_cards",
        "cards": matchingCards,
        "player_continues": true
      };
    } else {
      if (deck.isNotEmpty) {
        String drawnCard = deck.removeLast();
        playerHands["player"]!.add(drawnCard);
        _checkForBooks("player");

        return {
          "action": "go_fish",
          "drawn_card": drawnCard,
          "got_requested_rank": _getRankFromCard(drawnCard) == requestedRank,
          "message": gameConfig['game_messages']['go_fish']
        };
      }
    }

    return {"action": "turn_end"};
  }

  Map<String, dynamic> checkGameStatus() {
    int booksToWin = gameConfig['game_rules']['books_to_win'];

    if (playerBooks["player"]! >= booksToWin) {
      return {
        "game_over": true,
        "winner": "player",
        "message": gameConfig['game_messages']['you_win']
      };
    }

    if (playerBooks["ai"]! >= booksToWin) {
      return {
        "game_over": true,
        "winner": "ai",
        "message": gameConfig['game_messages']['ai_wins']
      };
    }

    if (deck.isEmpty &&
        (playerHands["player"]!.isEmpty || playerHands["ai"]!.isEmpty)) {
      String winner = playerBooks["player"]! > playerBooks["ai"]!
          ? "player"
          : playerBooks["ai"]! > playerBooks["player"]!
              ? "ai"
              : "draw";

      return {
        "game_over": true,
        "winner": winner,
        "message": winner == "draw"
            ? gameConfig['game_messages']['draw']
            : winner == "player"
                ? gameConfig['game_messages']['you_win']
                : gameConfig['game_messages']['ai_wins']
      };
    }

    return {"game_over": false};
  }

  Map<String, dynamic> getGameState() {
    return {
      "player_hand": List<String>.from(playerHands["player"]!),
      "player_books": playerBooks["player"],
      "ai_hand_count": playerHands["ai"]!.length,
      "ai_books": playerBooks["ai"],
      "deck_count": deck.length,
      "current_player": currentPlayer,
      "game_status": checkGameStatus()
    };
  }

  void resetGame() {
    _initializeGame();
  }
}

class GoFishAiPage extends StatefulWidget {
  const GoFishAiPage({super.key});

  @override
  State<GoFishAiPage> createState() => _GoFishAiPageState();
}

class _GoFishAiPageState extends State<GoFishAiPage> {
  late GoFishAI game;
  String? selectedRank;
  String gameMessage = "";
  bool isPlayerTurn = true;
  bool gameOver = false;

  @override
  void initState() {
    super.initState();
    game = GoFishAI();
    _updateGameState();
  }

  void _updateGameState() {
    var gameState = game.getGameState();
    var status = gameState['game_status'];

    setState(() {
      gameOver = status['game_over'] ?? false;
      if (gameOver) {
        gameMessage = status['message'] ?? '';
      }
    });
  }

  void _makePlayerTurn() {
    if (selectedRank == null || gameOver) return;

    var result = game.handlePlayerTurn(selectedRank!);

    setState(() {
      if (result['action'] == 'received_cards') {
        gameMessage =
            "You received ${result['cards'].length} ${selectedRank}s!";
        if (result['player_continues'] != true) {
          isPlayerTurn = false;
        }
      } else if (result['action'] == 'go_fish') {
        gameMessage = "Go Fish! You drew a card.";
        if (result['got_requested_rank'] == true) {
          gameMessage += " Lucky! You got the rank you asked for!";
        }
        isPlayerTurn = false;
      }
      selectedRank = null;
    });

    _updateGameState();

    if (!gameOver && !isPlayerTurn) {
      Future.delayed(const Duration(seconds: 1), _makeAITurn);
    }
  }

  void _makeAITurn() {
    if (gameOver) return;

    var result = game.makeAITurn();

    setState(() {
      if (result['action'] == 'received_cards') {
        gameMessage =
            "AI received ${result['cards_count']} ${result['rank']}s from you!";
        if (result['ai_continues'] != true) {
          isPlayerTurn = true;
        }
      } else if (result['action'] == 'go_fish') {
        gameMessage = "AI asked for ${result['rank']}s. Go Fish!";
        isPlayerTurn = true;
      }
    });

    _updateGameState();

    if (!gameOver && !isPlayerTurn) {
      Future.delayed(const Duration(seconds: 1), _makeAITurn);
    }
  }

  void _resetGame() {
    setState(() {
      game.resetGame();
      selectedRank = null;
      gameMessage = "New game started!";
      isPlayerTurn = true;
      gameOver = false;
    });
  }

  String _getCardSymbol(String card) {
    if (card.contains('Hearts')) return '♥️';
    if (card.contains('Diamonds')) return '♦️';
    if (card.contains('Clubs')) return '♣️';
    if (card.contains('Spades')) return '♠️';
    return '';
  }

  Color _getCardColor(String card) {
    if (card.contains('Hearts') || card.contains('Diamonds')) {
      return Colors.red;
    }
    return Colors.black;
  }

  @override
  Widget build(BuildContext context) {
    var gameState = game.getGameState();
    List<String> playerHand = gameState['player_hand'];
    int playerBooks = gameState['player_books'];
    int aiBooks = gameState['ai_books'];
    int aiHandCount = gameState['ai_hand_count'];
    int deckCount = gameState['deck_count'];

    // Get available ranks for player to choose from
    Set<String> availableRanks = {};
    for (String card in playerHand) {
      availableRanks.add(game._getRankFromCard(card));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Go Fish AI', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue[800],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[800]!, Colors.blue[600]!],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Game Status
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('Your Books',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('$playerBooks',
                                style: const TextStyle(
                                    fontSize: 24, color: Colors.green)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('AI Books',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('$aiBooks',
                                style: const TextStyle(
                                    fontSize: 24, color: Colors.red)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Deck',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('$deckCount',
                                style: const TextStyle(
                                    fontSize: 24, color: Colors.blue)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      gameMessage.isEmpty
                          ? (isPlayerTurn ? "Your turn!" : "AI's turn...")
                          : gameMessage,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // AI Hand (face down)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text('AI Hand',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        aiHandCount > 10 ? 10 : aiHandCount,
                        (index) => Container(
                          width: 30,
                          height: 45,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue[900],
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: const Icon(Icons.help,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                    if (aiHandCount > 10)
                      Text('+${aiHandCount - 10} more',
                          style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),

              const Spacer(),

              // Rank Selection (when it's player's turn)
              if (isPlayerTurn && !gameOver)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text('Ask AI for a rank:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: availableRanks
                            .map(
                              (rank) => ChoiceChip(
                                label: Text(rank),
                                selected: selectedRank == rank,
                                onSelected: (selected) {
                                  setState(() {
                                    selectedRank = selected ? rank : null;
                                  });
                                },
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed:
                            selectedRank != null ? _makePlayerTurn : null,
                        child: const Text('Ask AI'),
                      ),
                    ],
                  ),
                ),

              // Player Hand
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text('Your Hand',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: playerHand.length,
                        itemBuilder: (context, index) {
                          String card = playerHand[index];
                          return Container(
                            width: 50,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  game._getRankFromCard(card),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: _getCardColor(card),
                                  ),
                                ),
                                Text(
                                  _getCardSymbol(card),
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Game Over Dialog
              if (gameOver)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        gameMessage,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _resetGame,
                        child: const Text('Play Again'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
