import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';

class WhistAI extends StatefulWidget {
  @override
  _WhistAIState createState() => _WhistAIState();
}

class _WhistAIState extends State<WhistAI> {
  List<GameCard> deck = [];
  List<GameCard> playerHand = [];
  List<GameCard> aiHand = [];
  List<GameCard> currentTrick = [];
  String trumpSuit = '';
  int playerScore = 0;
  int aiScore = 0;
  int currentRound = 1;
  bool isPlayerTurn = true;
  bool gameStarted = false;
  String gameStatus = 'Press Start Game to begin';
  List<String> gameLog = [];

  @override
  void initState() {
    super.initState();
    _initializeDeck();
  }

  // Simplified card data - much smaller and cleaner
  void _initializeDeck() {
    try {
      final suits = ['Hearts', 'Diamonds', 'Clubs', 'Spades'];
      final ranks = [
        '2',
        '3',
        '4',
        '5',
        '6',
        '7',
        '8',
        '9',
        '10',
        'J',
        'Q',
        'K',
        'A'
      ];
      final values = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14];

      deck.clear();

      for (String suit in suits) {
        String color =
            (suit == 'Hearts' || suit == 'Diamonds') ? 'red' : 'black';
        for (int i = 0; i < ranks.length; i++) {
          deck.add(GameCard(
            suit: suit,
            rank: ranks[i],
            value: values[i],
            color: color,
          ));
        }
      }
    } catch (e) {
      // Soft error handling - fallback to basic deck
      _createFallbackDeck();
    }
  }

  void _createFallbackDeck() {
    // Fallback deck creation if anything goes wrong
    deck = [
      GameCard(suit: 'Hearts', rank: 'A', value: 14, color: 'red'),
      GameCard(suit: 'Hearts', rank: 'K', value: 13, color: 'red'),
      // Add a few basic cards for testing
      GameCard(suit: 'Spades', rank: 'A', value: 14, color: 'black'),
      GameCard(suit: 'Spades', rank: 'K', value: 13, color: 'black'),
    ];
  }

  void _startGame() {
    setState(() {
      _shuffleDeck();
      _dealCards();
      _setTrumpSuit();
      gameStarted = true;
      isPlayerTurn = true;
      currentTrick.clear();
      gameStatus = 'Game Started! Trump: ${_getSuitSymbol(trumpSuit)}';
      gameLog.clear();
      gameLog.add('New game started. Trump: $trumpSuit');
    });
  }

  void _shuffleDeck() {
    deck.shuffle(Random());
  }

  void _dealCards() {
    playerHand.clear();
    aiHand.clear();

    int cardsPerPlayer = min(13, deck.length ~/ 2);

    for (int i = 0; i < cardsPerPlayer; i++) {
      if (i < deck.length) playerHand.add(deck[i]);
      if (i + cardsPerPlayer < deck.length)
        aiHand.add(deck[i + cardsPerPlayer]);
    }

    playerHand.sort((a, b) => a.suit.compareTo(b.suit));
    aiHand.sort((a, b) => a.suit.compareTo(b.suit));
  }

  void _setTrumpSuit() {
    List<String> suits = ['Hearts', 'Diamonds', 'Clubs', 'Spades'];
    trumpSuit = suits[Random().nextInt(suits.length)];
  }

  void _playCard(GameCard card, bool isPlayer) {
    setState(() {
      currentTrick.add(card);

      if (isPlayer) {
        playerHand.remove(card);
        gameLog.add('You: ${card.rank}${_getSuitSymbol(card.suit)}');
      } else {
        aiHand.remove(card);
        gameLog.add('AI: ${card.rank}${_getSuitSymbol(card.suit)}');
      }

      if (currentTrick.length == 2) {
        _evaluateTrick();
      } else {
        isPlayerTurn = !isPlayerTurn;
        if (!isPlayerTurn) {
          _aiPlayCard();
        }
      }
    });
  }

  void _aiPlayCard() {
    if (aiHand.isEmpty) return;

    GameCard aiCard;

    try {
      if (currentTrick.isEmpty) {
        List<GameCard> trumpCards =
            aiHand.where((c) => c.suit == trumpSuit).toList();
        if (trumpCards.isNotEmpty) {
          aiCard = trumpCards.reduce((a, b) => a.value > b.value ? a : b);
        } else {
          aiCard = aiHand[Random().nextInt(aiHand.length)];
        }
      } else {
        GameCard playerCard = currentTrick[0];
        List<GameCard> sameSuit =
            aiHand.where((c) => c.suit == playerCard.suit).toList();

        if (sameSuit.isNotEmpty) {
          List<GameCard> winningCards =
              sameSuit.where((c) => c.value > playerCard.value).toList();
          if (winningCards.isNotEmpty) {
            aiCard = winningCards.reduce((a, b) => a.value < b.value ? a : b);
          } else {
            aiCard = sameSuit.reduce((a, b) => a.value < b.value ? a : b);
          }
        } else {
          List<GameCard> trumpCards =
              aiHand.where((c) => c.suit == trumpSuit).toList();
          if (trumpCards.isNotEmpty && playerCard.suit != trumpSuit) {
            aiCard = trumpCards.reduce((a, b) => a.value < b.value ? a : b);
          } else {
            aiCard = aiHand[Random().nextInt(aiHand.length)];
          }
        }
      }
    } catch (e) {
      // Soft fallback - just pick first available card
      aiCard = aiHand.first;
    }

    Future.delayed(Duration(milliseconds: 800), () {
      _playCard(aiCard, false);
    });
  }

  void _evaluateTrick() {
    if (currentTrick.length < 2) return;

    GameCard playerCard = currentTrick[0];
    GameCard aiCard = currentTrick[1];

    bool playerWins = false;

    if (playerCard.suit == aiCard.suit) {
      playerWins = playerCard.value > aiCard.value;
    } else if (playerCard.suit == trumpSuit && aiCard.suit != trumpSuit) {
      playerWins = true;
    } else if (aiCard.suit == trumpSuit && playerCard.suit != trumpSuit) {
      playerWins = false;
    } else {
      playerWins = true;
    }

    if (playerWins) {
      playerScore++;
      isPlayerTurn = true;
      gameLog.add('You won!');
    } else {
      aiScore++;
      isPlayerTurn = false;
      gameLog.add('AI won!');
    }

    currentTrick.clear();

    if (playerHand.isEmpty) {
      _endRound();
    } else {
      gameStatus = playerWins ? 'You won the trick!' : 'AI won the trick!';
      if (!isPlayerTurn) {
        _aiPlayCard();
      }
    }
  }

  void _endRound() {
    gameStatus = 'Round $currentRound done! You: $playerScore, AI: $aiScore';
    gameLog.add('Round complete! You: $playerScore, AI: $aiScore');

    if (playerScore > aiScore) {
      gameLog.add('You won this round!');
    } else if (aiScore > playerScore) {
      gameLog.add('AI won this round!');
    } else {
      gameLog.add('Tie round!');
    }

    currentRound++;
    gameStarted = false;
  }

  Widget _buildCard(GameCard card, bool isClickable) {
    return GestureDetector(
      onTap: isClickable && isPlayerTurn ? () => _playCard(card, true) : null,
      child: Container(
        width: 50,
        height: 70,
        margin: EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isClickable && isPlayerTurn ? Colors.blue : Colors.grey,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(1, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              card.rank,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: card.color == 'red' ? Colors.red : Colors.black,
              ),
            ),
            Text(
              _getSuitSymbol(card.suit),
              style: TextStyle(
                fontSize: 14,
                color: card.color == 'red' ? Colors.red : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSuitSymbol(String suit) {
    switch (suit) {
      case 'Hearts':
        return '♥';
      case 'Diamonds':
        return '♦';
      case 'Clubs':
        return '♣';
      case 'Spades':
        return '♠';
      default:
        return '?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Whist Game'),
        backgroundColor: Colors.green[700],
        elevation: 2,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Compact score and status
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.green[50],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('You: $playerScore',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('R$currentRound', style: TextStyle(fontSize: 14)),
                      Text('AI: $aiScore',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (trumpSuit.isNotEmpty) ...[
                    SizedBox(height: 4),
                    Text('Trump: ${_getSuitSymbol(trumpSuit)}',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
            ),

            // AI hand (compact)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('AI (${aiHand.length})',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Container(
                    height: 30,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: aiHand.length,
                      itemBuilder: (context, index) => Container(
                        width: 25,
                        height: 30,
                        margin: EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: Colors.blue[800],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                            child: Text('?',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12))),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Current trick (compact)
            if (currentTrick.isNotEmpty)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Current Trick',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: currentTrick
                          .map((card) => _buildCard(card, false))
                          .toList(),
                    ),
                  ],
                ),
              ),

            // Flexible space
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    gameStatus,
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            // Player hand
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Your Hand',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Container(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: playerHand.length,
                      itemBuilder: (context, index) =>
                          _buildCard(playerHand[index], gameStarted),
                    ),
                  ),
                ],
              ),
            ),

            // Game controls (compact)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: gameStarted ? null : _startGame,
                    child: Text('Start', style: TextStyle(fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        playerScore = 0;
                        aiScore = 0;
                        currentRound = 1;
                        gameStarted = false;
                        gameStatus = 'Press Start Game to begin';
                        gameLog.clear();
                      });
                    },
                    child: Text('Reset', style: TextStyle(fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),

            // Compact game log
            if (gameLog.isNotEmpty)
              Container(
                height: 60,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Log:',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    Expanded(
                      child: ListView.builder(
                        itemCount: min(3, gameLog.length),
                        itemBuilder: (context, index) {
                          int logIndex = gameLog.length - 1 - index;
                          return Text(
                            gameLog[logIndex],
                            style: TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class GameCard {
  final String suit;
  final String rank;
  final int value;
  final String color;

  GameCard({
    required this.suit,
    required this.rank,
    required this.value,
    required this.color,
  });

  // Soft JSON parsing with fallbacks
  factory GameCard.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return GameCard(suit: 'Hearts', rank: 'A', value: 14, color: 'red');
    }

    try {
      return GameCard(
        suit: json['suit']?.toString() ?? 'Hearts',
        rank: json['rank']?.toString() ?? 'A',
        value: json['value'] is int
            ? json['value']
            : int.tryParse(json['value']?.toString() ?? '14') ?? 14,
        color: json['color']?.toString() ?? 'red',
      );
    } catch (e) {
      // Soft fallback
      return GameCard(suit: 'Hearts', rank: 'A', value: 14, color: 'red');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'suit': suit,
      'rank': rank,
      'value': value,
      'color': color,
    };
  }

  @override
  String toString() => '$rank of $suit';
}
