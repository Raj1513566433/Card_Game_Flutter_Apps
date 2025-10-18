import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';

class SolitaireAI extends StatefulWidget {
  @override
  _SolitaireAIState createState() => _SolitaireAIState();
}

class _SolitaireAIState extends State<SolitaireAI>
    with TickerProviderStateMixin {
  List<PlayingCard> deck = [];
  List<List<PlayingCard>> tableau = List.generate(7, (index) => []);
  List<PlayingCard> stock = [];
  List<PlayingCard> waste = [];
  List<List<PlayingCard>> foundations = List.generate(4, (index) => []);

  bool isGameWon = false;
  int score = 0;
  int moves = 0;
  PlayingCard? selectedCard;
  int? selectedTableauIndex;
  bool isWasteSelected = false;

  late AnimationController _winAnimationController;
  late Animation<double> _winAnimation;

  @override
  void initState() {
    super.initState();
    _winAnimationController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _winAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _winAnimationController, curve: Curves.bounceOut),
    );
    initializeGame();
  }

  @override
  void dispose() {
    _winAnimationController.dispose();
    super.dispose();
  }

  void initializeGame() {
    loadCardsFromJson();
    deck.shuffle(Random());
    dealCards();
    checkWinCondition();
  }

  void loadCardsFromJson() {
    String cardConfigJson = '''
    {
      "suits": [
        {"name": "Hearts", "symbol": "♥", "color": "red"},
        {"name": "Diamonds", "symbol": "♦", "color": "red"},
        {"name": "Clubs", "symbol": "♣", "color": "black"},
        {"name": "Spades", "symbol": "♠", "color": "black"}
      ],
      "ranks": [
        {"name": "A", "value": 1},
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
        {"name": "K", "value": 13}
      ],
      "gameSettings": {
        "deckSize": 52,
        "tableauColumns": 7,
        "foundationPiles": 4
      }
    }
    ''';

    try {
      Map<String, dynamic> config = json.decode(cardConfigJson);
      deck = _generateDeckFromConfig(config);
    } catch (e) {
      deck = _generateDefaultDeck();
    }
  }

  List<PlayingCard> _generateDeckFromConfig(Map<String, dynamic> config) {
    List<PlayingCard> generatedDeck = [];
    List<dynamic> suits = config['suits'] ?? [];
    List<dynamic> ranks = config['ranks'] ?? [];

    for (var suitData in suits) {
      String suitName = suitData['name']?.toString() ?? '';
      String suitSymbol = suitData['symbol']?.toString() ?? '';
      String suitColor = suitData['color']?.toString() ?? 'black';

      for (var rankData in ranks) {
        String rankName = rankData['name']?.toString() ?? '';
        int rankValue = rankData['value']?.toInt() ?? 1;

        generatedDeck.add(PlayingCard(
          suit: suitName,
          rank: rankName,
          value: rankValue,
          color: suitColor,
          symbol: suitSymbol,
        ));
      }
    }
    return generatedDeck;
  }

  List<PlayingCard> _generateDefaultDeck() {
    List<PlayingCard> defaultDeck = [];
    List<String> suits = ['Hearts', 'Diamonds', 'Clubs', 'Spades'];
    List<String> symbols = ['♥', '♦', '♣', '♠'];
    List<String> colors = ['red', 'red', 'black', 'black'];
    List<String> ranks = [
      'A',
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
      'K'
    ];

    for (int i = 0; i < suits.length; i++) {
      for (int j = 0; j < ranks.length; j++) {
        defaultDeck.add(PlayingCard(
          suit: suits[i],
          rank: ranks[j],
          value: j + 1,
          color: colors[i],
          symbol: symbols[i],
        ));
      }
    }
    return defaultDeck;
  }

  void dealCards() {
    int cardIndex = 0;
    for (int col = 0; col < 7; col++) {
      tableau[col].clear();
      for (int row = 0; row <= col; row++) {
        if (cardIndex < deck.length) {
          PlayingCard card = deck[cardIndex];
          card.isFaceUp = (row == col);
          tableau[col].add(card);
          cardIndex++;
        }
      }
    }

    stock.clear();
    for (int i = cardIndex; i < deck.length; i++) {
      stock.add(deck[i]);
    }
  }

  void drawFromStock() {
    if (stock.isNotEmpty) {
      PlayingCard card = stock.removeLast();
      card.isFaceUp = true;
      waste.add(card);
      moves++;
      setState(() {});
    } else if (waste.isNotEmpty) {
      stock.addAll(waste.reversed);
      waste.clear();
      for (PlayingCard card in stock) {
        card.isFaceUp = false;
      }
      setState(() {});
    }
  }

  bool canMoveCard(PlayingCard card, List<PlayingCard> destination) {
    if (destination.isEmpty) {
      return card.value == 13; // Only King can be placed on empty tableau
    }
    PlayingCard topCard = destination.last;
    return topCard.color != card.color && topCard.value == card.value + 1;
  }

  bool canMoveToFoundation(PlayingCard card, List<PlayingCard> foundation) {
    if (foundation.isEmpty) {
      return card.value == 1; // Only Ace can start foundation
    }
    PlayingCard topCard = foundation.last;
    return topCard.suit == card.suit && topCard.value == card.value - 1;
  }

  void selectCard(PlayingCard card,
      {int? tableauIndex, bool fromWaste = false}) {
    setState(() {
      if (selectedCard == card) {
        // Deselect if same card is tapped
        selectedCard = null;
        selectedTableauIndex = null;
        isWasteSelected = false;
      } else {
        selectedCard = card;
        selectedTableauIndex = tableauIndex;
        isWasteSelected = fromWaste;
      }
    });
  }

  void moveSelectedCard(List<PlayingCard> destination,
      {bool isFoundation = false}) {
    if (selectedCard == null) return;

    bool canMove = isFoundation
        ? canMoveToFoundation(selectedCard!, destination)
        : canMoveCard(selectedCard!, destination);

    if (canMove) {
      List<PlayingCard>? sourcePile;
      int cardIndexInSource = -1;

      // Find the source pile
      if (isWasteSelected && waste.isNotEmpty && selectedCard == waste.last) {
        sourcePile = waste;
        cardIndexInSource = waste.length - 1;
      } else if (selectedTableauIndex != null) {
        sourcePile = tableau[selectedTableauIndex!];
        cardIndexInSource = sourcePile.indexOf(selectedCard!);
      }

      if (sourcePile != null && cardIndexInSource >= 0) {
        if (isFoundation) {
          // Only single card moves to foundation
          if (cardIndexInSource == sourcePile.length - 1) {
            PlayingCard cardToMove = sourcePile.removeAt(cardIndexInSource);
            destination.add(cardToMove);
            score += 15;
          } else {
            return; // Can't move non-top card to foundation
          }
        } else {
          // Tableau moves - can move sequences
          List<PlayingCard> cardsToMove = sourcePile.sublist(cardIndexInSource);

          // Validate sequence for tableau moves
          bool validSequence = true;
          for (int i = 0; i < cardsToMove.length - 1; i++) {
            PlayingCard current = cardsToMove[i];
            PlayingCard next = cardsToMove[i + 1];
            if (current.color == next.color ||
                current.value != next.value + 1) {
              validSequence = false;
              break;
            }
          }

          if (validSequence) {
            // Remove cards from source
            sourcePile.removeRange(cardIndexInSource, sourcePile.length);
            // Add to destination
            destination.addAll(cardsToMove);
            score += 10;
          } else {
            return; // Invalid sequence
          }
        }

        // Flip next card if exists and face down
        if (sourcePile.isNotEmpty && !sourcePile.last.isFaceUp) {
          sourcePile.last.isFaceUp = true;
        }

        moves++;
        setState(() {
          selectedCard = null;
          selectedTableauIndex = null;
          isWasteSelected = false;
        });

        checkWinCondition();
      }
    }
  }

  void checkWinCondition() {
    int totalFoundationCards =
        foundations.fold(0, (sum, foundation) => sum + foundation.length);
    if (totalFoundationCards == 52 && !isGameWon) {
      isGameWon = true;
      _winAnimationController.forward();
      setState(() {});
    }
  }

  void resetGame() {
    setState(() {
      tableau = List.generate(7, (index) => []);
      stock.clear();
      waste.clear();
      foundations = List.generate(4, (index) => []);
      isGameWon = false;
      score = 0;
      moves = 0;
      selectedCard = null;
      selectedTableauIndex = null;
      isWasteSelected = false;
    });
    _winAnimationController.reset();
    initializeGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green[600]!,
              Colors.green[800]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with game info
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Score: $score',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                        Text('Moves: $moves',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 10)),
                      ],
                    ),
                    if (isGameWon)
                      AnimatedBuilder(
                        animation: _winAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + (_winAnimation.value * 0.3),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.yellow[600],
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text('🎉 YOU WON! 🎉',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ),
                          );
                        },
                      ),
                    IconButton(
                      icon: Icon(Icons.refresh, color: Colors.white, size: 24),
                      onPressed: resetGame,
                    ),
                  ],
                ),
              ),

              // Top area: Stock, Waste, and Foundations
              Container(
                height: 60,
                margin: EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    // Stock pile
                    Expanded(
                      child: GestureDetector(
                        onTap: drawFromStock,
                        child: Container(
                          margin: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            border: Border.all(color: Colors.white24, width: 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: stock.isNotEmpty
                                ? CardWidget(
                                    card: PlayingCard(
                                        suit: 'Back',
                                        rank: '',
                                        value: 0,
                                        color: 'back',
                                        symbol: ''),
                                    isSelected: false,
                                  )
                                : Icon(Icons.refresh,
                                    size: 24, color: Colors.white54),
                          ),
                        ),
                      ),
                    ),

                    // Waste pile
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (waste.isNotEmpty) {
                            selectCard(waste.last, fromWaste: true);
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            border: Border.all(
                              color: (isWasteSelected &&
                                      waste.isNotEmpty &&
                                      selectedCard == waste.last)
                                  ? Colors.yellow
                                  : Colors.white24,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: waste.isNotEmpty
                              ? Center(
                                  child: CardWidget(
                                    card: waste.last,
                                    isSelected: isWasteSelected &&
                                        selectedCard == waste.last,
                                  ),
                                )
                              : Container(),
                        ),
                      ),
                    ),

                    // Spacer
                    SizedBox(width: 4),

                    // Foundations
                    ...List.generate(
                      4,
                      (index) => Expanded(
                        child: GestureDetector(
                          onTap: () => moveSelectedCard(foundations[index],
                              isFoundation: true),
                          child: Container(
                            margin: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              border:
                                  Border.all(color: Colors.white24, width: 1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: foundations[index].isNotEmpty
                                ? Center(
                                    child: CardWidget(
                                      card: foundations[index].last,
                                      isSelected: false,
                                    ),
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.home,
                                      size: 18,
                                      color: Colors.white38,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tableau
              Expanded(
                child: Container(
                  margin: EdgeInsets.all(4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      7,
                      (colIndex) => Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (tableau[colIndex].isEmpty) {
                              moveSelectedCard(tableau[colIndex]);
                            }
                          },
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 1),
                            child: Column(
                              children: [
                                if (tableau[colIndex].isEmpty)
                                  Container(
                                    height: 55,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      border: Border.all(
                                          color: Colors.white24, width: 1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Center(
                                      child: Icon(Icons.crop_portrait,
                                          size: 18, color: Colors.white38),
                                    ),
                                  ),
                                ...tableau[colIndex]
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  int cardIndex = entry.key;
                                  PlayingCard card = entry.value;
                                  bool isSelected = selectedCard == card &&
                                      selectedTableauIndex == colIndex;

                                  return GestureDetector(
                                    onTap: () {
                                      if (card.isFaceUp) {
                                        if (selectedCard != null &&
                                            selectedCard != card) {
                                          // Try to move selected card here
                                          moveSelectedCard(tableau[colIndex]);
                                        } else {
                                          selectCard(card,
                                              tableauIndex: colIndex);
                                        }
                                      }
                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(
                                          top: cardIndex > 0 ? 15.0 : 0),
                                      child: CardWidget(
                                        card: card.isFaceUp
                                            ? card
                                            : PlayingCard(
                                                suit: 'Back',
                                                rank: '',
                                                value: 0,
                                                color: 'back',
                                                symbol: ''),
                                        isSelected: isSelected,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlayingCard {
  final String suit;
  final String rank;
  final int value;
  final String color;
  final String symbol;
  bool isFaceUp;

  PlayingCard({
    required this.suit,
    required this.rank,
    required this.value,
    required this.color,
    required this.symbol,
    this.isFaceUp = false,
  });

  String get suitSymbol {
    if (symbol.isNotEmpty) return symbol;
    switch (suit.toLowerCase()) {
      case 'hearts':
        return '♥';
      case 'diamonds':
        return '♦';
      case 'clubs':
        return '♣';
      case 'spades':
        return '♠';
      default:
        return '';
    }
  }
}

class CardWidget extends StatelessWidget {
  final PlayingCard card;
  final bool isSelected;

  const CardWidget({Key? key, required this.card, this.isSelected = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (card.suit == 'Back') {
      return Container(
        width: 38,
        height: 55,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue[800]!, Colors.blue[900]!],
          ),
          border: Border.all(color: Colors.black54, width: 1),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.casino, color: Colors.white70, size: 14),
          ),
        ),
      );
    }

    return Container(
      width: 38,
      height: 55,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: isSelected ? Colors.yellow[600]! : Colors.black54,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: isSelected ? Colors.yellow.withOpacity(0.3) : Colors.black26,
            blurRadius: isSelected ? 4 : 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            card.rank,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: card.color == 'red' ? Colors.red[700] : Colors.black87,
            ),
          ),
          Text(
            card.suitSymbol,
            style: TextStyle(
              fontSize: 14,
              color: card.color == 'red' ? Colors.red[700] : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
