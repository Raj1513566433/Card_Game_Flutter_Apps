import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';

class RummyAiPage extends StatefulWidget {
  @override
  _RummyAiPageState createState() => _RummyAiPageState();
}

class _RummyAiPageState extends State<RummyAiPage>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> playerCards = [];
  List<Map<String, dynamic>> aiCards = [];
  List<Map<String, dynamic>> discardPile = [];
  Map<String, dynamic>? drawCard;
  int playerScore = 0;
  int aiScore = 0;
  bool gameStarted = false;
  String gameStatus = "Ready to Start";
  bool isPlayerTurn = true;
  late AnimationController _cardAnimationController;
  late AnimationController _backgroundController;
  late Animation<double> _cardAnimation;
  late Animation<double> _backgroundAnimation;

  // Enhanced Soft JSON data with more configuration options
  String cardsJsonData = '''
  {
    "deck": [
      {"id": "spade_a", "suit": "♠", "value": "A", "points": 1, "color": "black", "rank": 1},
      {"id": "spade_2", "suit": "♠", "value": "2", "points": 2, "color": "black", "rank": 2},
      {"id": "spade_3", "suit": "♠", "value": "3", "points": 3, "color": "black", "rank": 3},
      {"id": "spade_4", "suit": "♠", "value": "4", "points": 4, "color": "black", "rank": 4},
      {"id": "spade_5", "suit": "♠", "value": "5", "points": 5, "color": "black", "rank": 5},
      {"id": "spade_6", "suit": "♠", "value": "6", "points": 6, "color": "black", "rank": 6},
      {"id": "spade_7", "suit": "♠", "value": "7", "points": 7, "color": "black", "rank": 7},
      {"id": "spade_8", "suit": "♠", "value": "8", "points": 8, "color": "black", "rank": 8},
      {"id": "spade_9", "suit": "♠", "value": "9", "points": 9, "color": "black", "rank": 9},
      {"id": "spade_10", "suit": "♠", "value": "10", "points": 10, "color": "black", "rank": 10},
      {"id": "spade_j", "suit": "♠", "value": "J", "points": 11, "color": "black", "rank": 11},
      {"id": "spade_q", "suit": "♠", "value": "Q", "points": 12, "color": "black", "rank": 12},
      {"id": "spade_k", "suit": "♠", "value": "K", "points": 13, "color": "black", "rank": 13},
      
      {"id": "heart_a", "suit": "♥", "value": "A", "points": 1, "color": "red", "rank": 1},
      {"id": "heart_2", "suit": "♥", "value": "2", "points": 2, "color": "red", "rank": 2},
      {"id": "heart_3", "suit": "♥", "value": "3", "points": 3, "color": "red", "rank": 3},
      {"id": "heart_4", "suit": "♥", "value": "4", "points": 4, "color": "red", "rank": 4},
      {"id": "heart_5", "suit": "♥", "value": "5", "points": 5, "color": "red", "rank": 5},
      {"id": "heart_6", "suit": "♥", "value": "6", "points": 6, "color": "red", "rank": 6},
      {"id": "heart_7", "suit": "♥", "value": "7", "points": 7, "color": "red", "rank": 7},
      {"id": "heart_8", "suit": "♥", "value": "8", "points": 8, "color": "red", "rank": 8},
      {"id": "heart_9", "suit": "♥", "value": "9", "points": 9, "color": "red", "rank": 9},
      {"id": "heart_10", "suit": "♥", "value": "10", "points": 10, "color": "red", "rank": 10},
      {"id": "heart_j", "suit": "♥", "value": "J", "points": 11, "color": "red", "rank": 11},
      {"id": "heart_q", "suit": "♥", "value": "Q", "points": 12, "color": "red", "rank": 12},
      {"id": "heart_k", "suit": "♥", "value": "K", "points": 13, "color": "red", "rank": 13},
      
      {"id": "diamond_a", "suit": "♦", "value": "A", "points": 1, "color": "red", "rank": 1},
      {"id": "diamond_2", "suit": "♦", "value": "2", "points": 2, "color": "red", "rank": 2},
      {"id": "diamond_3", "suit": "♦", "value": "3", "points": 3, "color": "red", "rank": 3},
      {"id": "diamond_4", "suit": "♦", "value": "4", "points": 4, "color": "red", "rank": 4},
      {"id": "diamond_5", "suit": "♦", "value": "5", "points": 5, "color": "red", "rank": 5},
      {"id": "diamond_6", "suit": "♦", "value": "6", "points": 6, "color": "red", "rank": 6},
      {"id": "diamond_7", "suit": "♦", "value": "7", "points": 7, "color": "red", "rank": 7},
      {"id": "diamond_8", "suit": "♦", "value": "8", "points": 8, "color": "red", "rank": 8},
      {"id": "diamond_9", "suit": "♦", "value": "9", "points": 9, "color": "red", "rank": 9},
      {"id": "diamond_10", "suit": "♦", "value": "10", "points": 10, "color": "red", "rank": 10},
      {"id": "diamond_j", "suit": "♦", "value": "J", "points": 11, "color": "red", "rank": 11},
      {"id": "diamond_q", "suit": "♦", "value": "Q", "points": 12, "color": "red", "rank": 12},
      {"id": "diamond_k", "suit": "♦", "value": "K", "points": 13, "color": "red", "rank": 13},
      
      {"id": "club_a", "suit": "♣", "value": "A", "points": 1, "color": "black", "rank": 1},
      {"id": "club_2", "suit": "♣", "value": "2", "points": 2, "color": "black", "rank": 2},
      {"id": "club_3", "suit": "♣", "value": "3", "points": 3, "color": "black", "rank": 3},
      {"id": "club_4", "suit": "♣", "value": "4", "points": 4, "color": "black", "rank": 4},
      {"id": "club_5", "suit": "♣", "value": "5", "points": 5, "color": "black", "rank": 5},
      {"id": "club_6", "suit": "♣", "value": "6", "points": 6, "color": "black", "rank": 6},
      {"id": "club_7", "suit": "♣", "value": "7", "points": 7, "color": "black", "rank": 7},
      {"id": "club_8", "suit": "♣", "value": "8", "points": 8, "color": "black", "rank": 8},
      {"id": "club_9", "suit": "♣", "value": "9", "points": 9, "color": "black", "rank": 9},
      {"id": "club_10", "suit": "♣", "value": "10", "points": 10, "color": "black", "rank": 10},
      {"id": "club_j", "suit": "♣", "value": "J", "points": 11, "color": "black", "rank": 11},
      {"id": "club_q", "suit": "♣", "value": "Q", "points": 12, "color": "black", "rank": 12},
      {"id": "club_k", "suit": "♣", "value": "K", "points": 13, "color": "black", "rank": 13}
    ],
    "gameConfig": {
      "initialCards": 7,
      "maxScore": 100,
      "minSequence": 3,
      "aiDifficulty": "medium",
      "animationDuration": 500,
      "theme": {
        "primaryColor": "#2E8B57",
        "secondaryColor": "#48D1CC",
        "accentColor": "#FFD700",
        "cardBackColor": "#1E3A8A",
        "backgroundColor": ["#0F172A", "#1E293B", "#334155"]
      }
    },
    "gameRules": {
      "winCondition": "First to meld all cards or lowest score",
      "turnOrder": ["player", "ai"],
      "meldTypes": ["sequence", "set"],
      "jokerRules": "No jokers in basic version"
    },
    "messages": {
      "gameStart": "Game Started! Your turn to play",
      "playerTurn": "Your turn - Draw or pick from discard pile",
      "aiTurn": "AI is thinking...",
      "playerWin": "🎉 Congratulations! You Won!",
      "aiWin": "🤖 AI Wins! Better luck next time",
      "invalidMove": "Invalid move, please try again",
      "gameEnd": "Game Over",
      "cardDrawn": "Card drawn successfully",
      "cardDiscarded": "Card discarded"
    }
  }
  ''';

  List<Map<String, dynamic>> allCards = [];
  Map<String, dynamic> gameConfig = {};
  Map<String, dynamic> gameRules = {};
  Map<String, dynamic> messages = {};
  Map<String, dynamic> theme = {};

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _parseJsonData();
  }

  void _initializeAnimations() {
    _cardAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _cardAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.elasticOut,
    ));

    _backgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _cardAnimationController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  // Enhanced Soft JSON Parsing Method with error handling
  void _parseJsonData() {
    try {
      final jsonData = json.decode(cardsJsonData);

      // Parse deck data
      if (jsonData.containsKey('deck') && jsonData['deck'] is List) {
        allCards = List<Map<String, dynamic>>.from(jsonData['deck']);
      }

      // Parse game configuration
      if (jsonData.containsKey('gameConfig') && jsonData['gameConfig'] is Map) {
        gameConfig = Map<String, dynamic>.from(jsonData['gameConfig']);

        // Parse theme from config
        if (gameConfig.containsKey('theme') && gameConfig['theme'] is Map) {
          theme = Map<String, dynamic>.from(gameConfig['theme']);
        }
      }

      // Parse game rules
      if (jsonData.containsKey('gameRules') && jsonData['gameRules'] is Map) {
        gameRules = Map<String, dynamic>.from(jsonData['gameRules']);
      }

      // Parse messages
      if (jsonData.containsKey('messages') && jsonData['messages'] is Map) {
        messages = Map<String, dynamic>.from(jsonData['messages']);
      }

      setState(() {
        gameStatus = "Game Ready - JSON Data Loaded Successfully";
      });

      debugPrint("✅ JSON Parsing successful:");
      debugPrint("Cards loaded: ${allCards.length}");
      debugPrint("Game config: ${gameConfig.keys}");
      debugPrint("Theme colors: ${theme.keys}");
    } catch (e) {
      setState(() {
        gameStatus = "⚠️ JSON Parsing Error: ${e.toString()}";
      });
      debugPrint("❌ JSON Parsing failed: $e");
    }
  }

  // Start Game with enhanced logic
  void _startGame() {
    if (allCards.isEmpty || gameConfig.isEmpty) {
      setState(() {
        gameStatus = "Cannot start - JSON data not loaded properly";
      });
      return;
    }

    List<Map<String, dynamic>> shuffledCards = List.from(allCards);
    shuffledCards.shuffle(Random());

    int initialCardCount = gameConfig['initialCards'] ?? 7;

    playerCards = shuffledCards.take(initialCardCount).toList();
    aiCards =
        shuffledCards.skip(initialCardCount).take(initialCardCount).toList();

    int startIndex = initialCardCount * 2;
    if (startIndex < shuffledCards.length) {
      discardPile = [shuffledCards[startIndex]];
      if (startIndex + 1 < shuffledCards.length) {
        drawCard = shuffledCards[startIndex + 1];
      }
    }

    setState(() {
      gameStarted = true;
      isPlayerTurn = true;
      gameStatus = messages['gameStart'] ?? "Game Started!";
      _calculateScores();
    });

    _cardAnimationController.forward();
  }

  // Enhanced score calculation with validation
  void _calculateScores() {
    playerScore = 0;
    aiScore = 0;

    for (var card in playerCards) {
      if (card.containsKey('points') && card['points'] is int) {
        playerScore += card['points'] as int;
      }
    }

    for (var card in aiCards) {
      if (card.containsKey('points') && card['points'] is int) {
        aiScore += card['points'] as int;
      }
    }
  }

  // Enhanced draw card with animations
  void _drawCard() {
    if (drawCard != null && isPlayerTurn) {
      setState(() {
        playerCards.add(Map<String, dynamic>.from(drawCard!));
        _generateNewDrawCard();
        isPlayerTurn = false;
        _calculateScores();
        gameStatus = messages['cardDrawn'] ?? "Card drawn successfully";
      });

      _cardAnimationController.reset();
      _cardAnimationController.forward();

      _aiTurn();
    }
  }

  // Enhanced discard with validation
  void _discardCard(int index) {
    if (index < 0 || index >= playerCards.length || !isPlayerTurn) {
      setState(() {
        gameStatus = messages['invalidMove'] ?? "Invalid move";
      });
      return;
    }

    setState(() {
      discardPile.add(Map<String, dynamic>.from(playerCards[index]));
      playerCards.removeAt(index);
      isPlayerTurn = false;
      _calculateScores();
      gameStatus = messages['cardDiscarded'] ?? "Card discarded";
    });

    _aiTurn();
  }

  // Enhanced AI with difficulty from JSON
  void _aiTurn() {
    if (!gameStarted) return;

    setState(() {
      gameStatus = messages['aiTurn'] ?? "AI is thinking...";
    });

    String difficulty = gameConfig['aiDifficulty'] ?? 'medium';
    int thinkingTime = difficulty == 'easy'
        ? 800
        : difficulty == 'hard'
            ? 1500
            : 1200;

    Future.delayed(Duration(milliseconds: thinkingTime), () {
      if (!gameStarted) return;

      // AI decision logic based on difficulty
      bool shouldDrawFromDeck = _aiDecisionLogic(difficulty);

      if (shouldDrawFromDeck) {
        if (drawCard != null) {
          setState(() {
            aiCards.add(Map<String, dynamic>.from(drawCard!));
            _generateNewDrawCard();
          });
        }
      } else {
        if (discardPile.isNotEmpty) {
          setState(() {
            aiCards.add(Map<String, dynamic>.from(discardPile.last));
            discardPile.removeLast();
          });
        }
      }

      // AI discards a card
      if (aiCards.isNotEmpty) {
        int discardIndex = _aiSelectDiscardCard(difficulty);
        setState(() {
          discardPile.add(Map<String, dynamic>.from(aiCards[discardIndex]));
          aiCards.removeAt(discardIndex);
          isPlayerTurn = true;
          _calculateScores();
          gameStatus = messages['playerTurn'] ?? "Your turn";
        });
      }

      _checkGameEnd();
    });
  }

  bool _aiDecisionLogic(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return Random().nextDouble() > 0.3;
      case 'hard':
        // More strategic AI logic
        if (discardPile.isNotEmpty) {
          var topDiscard = discardPile.last;
          return !_isCardUsefulForAI(topDiscard);
        }
        return Random().nextDouble() > 0.6;
      default: // medium
        return Random().nextDouble() > 0.5;
    }
  }

  bool _isCardUsefulForAI(Map<String, dynamic> card) {
    // Simple logic to check if card is useful for AI
    return card['points'] <= 5; // Prefer low point cards
  }

  int _aiSelectDiscardCard(String difficulty) {
    if (difficulty == 'hard') {
      // AI tries to discard highest point cards
      int maxPoints = -1;
      int maxIndex = 0;
      for (int i = 0; i < aiCards.length; i++) {
        if (aiCards[i]['points'] > maxPoints) {
          maxPoints = aiCards[i]['points'];
          maxIndex = i;
        }
      }
      return maxIndex;
    }
    return Random().nextInt(aiCards.length);
  }

  void _generateNewDrawCard() {
    List<Map<String, dynamic>> remainingCards = List.from(allCards);
    remainingCards.removeWhere((card) =>
        _isCardInList(card, playerCards) ||
        _isCardInList(card, aiCards) ||
        _isCardInList(card, discardPile));

    if (remainingCards.isNotEmpty) {
      drawCard = remainingCards[Random().nextInt(remainingCards.length)];
    } else {
      drawCard = null;
    }
  }

  bool _isCardInList(
      Map<String, dynamic> card, List<Map<String, dynamic>> cardList) {
    return cardList.any((c) => c['id'] == card['id']);
  }

  void _checkGameEnd() {
    int winCondition = 3; // Cards remaining to win

    if (playerCards.length <= winCondition || aiCards.length <= winCondition) {
      setState(() {
        gameStarted = false;
        if (playerScore < aiScore) {
          gameStatus = messages['playerWin'] ?? "🎉 You Win!";
        } else {
          gameStatus = messages['aiWin'] ?? "🤖 AI Wins!";
        }
      });
    }
  }

  // Enhanced card widget with improved design and spacing
  Widget _buildCard(Map<String, dynamic> cardData,
      {VoidCallback? onTap, bool isHidden = false}) {
    Color cardColor = theme.containsKey('cardBackColor')
        ? Color(int.parse(theme['cardBackColor'].replaceAll('#', '0xFF')))
        : Colors.blue[800]!;

    return ScaleTransition(
      scale: _cardAnimation,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 55,
          height: 75,
          margin: EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          decoration: BoxDecoration(
            color: isHidden ? cardColor : Colors.white,
            border: Border.all(
              color:
                  isHidden ? Colors.white.withOpacity(0.3) : Colors.grey[300]!,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                spreadRadius: 1,
                blurRadius: 5,
                offset: Offset(0, 2),
              )
            ],
            gradient: isHidden
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cardColor,
                      cardColor.withOpacity(0.8),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Colors.grey[50]!],
                  ),
          ),
          child: isHidden
              ? Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.help_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                )
              : Padding(
                  padding: EdgeInsets.all(6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top section - Suit
                      Container(
                        alignment: Alignment.center,
                        child: Text(
                          cardData['suit'] ?? '',
                          style: TextStyle(
                            fontSize: 20,
                            color: cardData['color'] == 'red'
                                ? Colors.red[600]
                                : Colors.grey[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Middle section - Value
                      Expanded(
                        child: Center(
                          child: Text(
                            cardData['value'] ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: cardData['color'] == 'red'
                                  ? Colors.red[600]
                                  : Colors.grey[800],
                            ),
                          ),
                        ),
                      ),

                      // Bottom section - Points
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${cardData['points'] ?? 0}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(Color(0xFF0F172A), Color(0xFF1E293B),
                      _backgroundAnimation.value)!,
                  Color.lerp(Color(0xFF1E293B), Color(0xFF334155),
                      _backgroundAnimation.value)!,
                  Color.lerp(Color(0xFF334155), Color(0xFF475569),
                      _backgroundAnimation.value)!,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  children: [
                    // Header with game status
                    _buildGameHeader(),
                    SizedBox(height: 15),

                    // Start game button or game area
                    if (!gameStarted)
                      _buildStartGameSection()
                    else
                      Expanded(child: _buildGameArea()),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05)
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            '🃏 Rummy AI Championship',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            gameStatus,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          if (gameStarted) ...[
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildScoreCard(
                    "Your Score", playerScore, Colors.blue, Icons.person),
                _buildScoreCard(
                    "AI Score", aiScore, Colors.red, Icons.smart_toy),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScoreCard(String title, int score, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
              Text(
                score.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStartGameSection() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.casino,
            size: 70,
            color: Colors.white.withOpacity(0.7),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _startGame,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black87,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow, size: 22),
                SizedBox(width: 8),
                Text(
                  'Start New Game',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameArea() {
    return Column(
      children: [
        // Draw and discard area
        _buildDrawDiscardArea(),
        SizedBox(height: 20),

        // AI cards section
        _buildAICardsSection(),

        Spacer(),

        // Player cards section
        _buildPlayerCardsSection(),
      ],
    );
  }

  Widget _buildDrawDiscardArea() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Draw pile
        _buildDrawPile(),
        // Discard pile
        _buildDiscardPile(),
      ],
    );
  }

  Widget _buildDrawPile() {
    return Column(
      children: [
        Text(
          'Draw Pile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: drawCard != null && isPlayerTurn ? _drawCard : null,
          child: Container(
            width: 60,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: Center(
              child: Icon(
                Icons.help_outline,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDiscardPile() {
    return Column(
      children: [
        Text(
          'Discard Pile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 8),
        if (discardPile.isNotEmpty)
          _buildCard(discardPile.last)
        else
          Container(
            width: 60,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child: Center(
              child: Text(
                'Empty',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAICardsSection() {
    return Column(
      children: [
        Text(
          'AI Cards (${aiCards.length})',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 85,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: aiCards
                .map((card) => _buildCard(card, isHidden: true))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCardsSection() {
    return Column(
      children: [
        Text(
          'Your Cards (${playerCards.length})',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 85,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: playerCards
                .asMap()
                .entries
                .map((entry) => _buildCard(
                      entry.value,
                      onTap:
                          isPlayerTurn ? () => _discardCard(entry.key) : null,
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}
