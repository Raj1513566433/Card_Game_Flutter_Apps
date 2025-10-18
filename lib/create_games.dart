import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:math';

// Universal JSON Game Engine
class GameEngine {
  static Map<String, dynamic> gameTemplates = {
    'poker': {
      'name': 'Texas Hold\'em',
      'icon': '🃏',
      'color': Colors.red,
      'minPlayers': 2,
      'maxPlayers': 8,
      'deckCount': 1,
      'handSize': 2,
      'areas': [
        {
          'id': 'deck',
          'name': 'Deck',
          'type': 'deck',
          'x': 0.1,
          'y': 0.1,
          'maxCards': 52
        },
        {
          'id': 'community',
          'name': 'Board',
          'type': 'community',
          'x': 0.3,
          'y': 0.3,
          'maxCards': 5
        },
        {
          'id': 'player1',
          'name': 'You',
          'type': 'hand',
          'x': 0.1,
          'y': 0.7,
          'maxCards': 2
        },
        {
          'id': 'player2',
          'name': 'AI',
          'type': 'hand',
          'x': 0.7,
          'y': 0.1,
          'maxCards': 2
        },
      ],
      'actions': [
        {'id': 'deal', 'name': 'Deal', 'icon': '🎯', 'color': Colors.green},
        {'id': 'fold', 'name': 'Fold', 'icon': '❌', 'color': Colors.red},
        {'id': 'call', 'name': 'Call', 'icon': '💰', 'color': Colors.blue},
        {'id': 'raise', 'name': 'Raise', 'icon': '📈', 'color': Colors.orange},
      ],
      'rules': {
        'betting': true,
        'rounds': ['preflop', 'flop', 'turn', 'river'],
        'winConditions': ['bestHand', 'allFold']
      }
    },
    'rummy': {
      'name': 'Rummy',
      'icon': '🎴',
      'color': Colors.purple,
      'minPlayers': 2,
      'maxPlayers': 6,
      'deckCount': 1,
      'handSize': 7,
      'areas': [
        {
          'id': 'deck',
          'name': 'Draw',
          'type': 'deck',
          'x': 0.1,
          'y': 0.1,
          'maxCards': 52
        },
        {
          'id': 'discard',
          'name': 'Discard',
          'type': 'discard',
          'x': 0.3,
          'y': 0.1,
          'maxCards': 52
        },
        {
          'id': 'hand',
          'name': 'Hand',
          'type': 'hand',
          'x': 0.1,
          'y': 0.6,
          'maxCards': 15
        },
        {
          'id': 'melds',
          'name': 'Melds',
          'type': 'meld',
          'x': 0.5,
          'y': 0.3,
          'maxCards': 52
        },
      ],
      'actions': [
        {'id': 'draw', 'name': 'Draw', 'icon': '⬇️', 'color': Colors.green},
        {'id': 'discard', 'name': 'Discard', 'icon': '⬆️', 'color': Colors.red},
        {'id': 'meld', 'name': 'Meld', 'icon': '🔗', 'color': Colors.blue},
        {'id': 'layoff', 'name': 'Layoff', 'icon': '➕', 'color': Colors.orange},
      ],
      'rules': {
        'melding': true,
        'sets': true,
        'runs': true,
        'winConditions': ['emptyHand', 'lowestScore']
      }
    },
    'solitaire': {
      'name': 'Klondike',
      'icon': '🂡',
      'color': Colors.green,
      'minPlayers': 1,
      'maxPlayers': 1,
      'deckCount': 1,
      'handSize': 0,
      'areas': [
        {
          'id': 'stock',
          'name': 'Stock',
          'type': 'stock',
          'x': 0.05,
          'y': 0.05,
          'maxCards': 24
        },
        {
          'id': 'waste',
          'name': 'Waste',
          'type': 'waste',
          'x': 0.2,
          'y': 0.05,
          'maxCards': 24
        },
        {
          'id': 'found1',
          'name': 'A♠',
          'type': 'foundation',
          'x': 0.5,
          'y': 0.05,
          'maxCards': 13,
          'suit': 'spades'
        },
        {
          'id': 'found2',
          'name': 'A♥',
          'type': 'foundation',
          'x': 0.65,
          'y': 0.05,
          'maxCards': 13,
          'suit': 'hearts'
        },
        {
          'id': 'tab1',
          'name': 'T1',
          'type': 'tableau',
          'x': 0.05,
          'y': 0.35,
          'maxCards': 13
        },
        {
          'id': 'tab2',
          'name': 'T2',
          'type': 'tableau',
          'x': 0.2,
          'y': 0.35,
          'maxCards': 13
        },
        {
          'id': 'tab3',
          'name': 'T3',
          'type': 'tableau',
          'x': 0.35,
          'y': 0.35,
          'maxCards': 13
        },
      ],
      'actions': [
        {'id': 'flip', 'name': 'Flip', 'icon': '🔄', 'color': Colors.blue},
        {'id': 'move', 'name': 'Move', 'icon': '↔️', 'color': Colors.green},
        {'id': 'auto', 'name': 'Auto', 'icon': '🤖', 'color': Colors.purple},
      ],
      'rules': {
        'foundation': true,
        'tableau': true,
        'alternating': true,
        'winConditions': ['allFoundation']
      }
    },
    'gofish': {
      'name': 'Go Fish',
      'icon': '🐠',
      'color': Colors.blue,
      'minPlayers': 2,
      'maxPlayers': 6,
      'deckCount': 1,
      'handSize': 7,
      'areas': [
        {
          'id': 'deck',
          'name': 'Ocean',
          'type': 'deck',
          'x': 0.4,
          'y': 0.1,
          'maxCards': 52
        },
        {
          'id': 'hand',
          'name': 'Hand',
          'type': 'hand',
          'x': 0.1,
          'y': 0.7,
          'maxCards': 15
        },
        {
          'id': 'books',
          'name': 'Books',
          'type': 'books',
          'x': 0.6,
          'y': 0.4,
          'maxCards': 52
        },
        {
          'id': 'opponent',
          'name': 'Opponent',
          'type': 'hand',
          'x': 0.1,
          'y': 0.1,
          'maxCards': 15
        },
      ],
      'actions': [
        {'id': 'ask', 'name': 'Ask', 'icon': '❓', 'color': Colors.orange},
        {'id': 'fish', 'name': 'Fish', 'icon': '🎣', 'color': Colors.blue},
        {'id': 'book', 'name': 'Book', 'icon': '📚', 'color': Colors.green},
      ],
      'rules': {
        'asking': true,
        'books': true,
        'winConditions': ['mostBooks', 'allBooks']
      }
    },
    'ginrummy': {
      'name': 'Gin Rummy',
      'icon': '🥃',
      'color': Colors.amber,
      'minPlayers': 2,
      'maxPlayers': 2,
      'deckCount': 1,
      'handSize': 10,
      'areas': [
        {
          'id': 'stock',
          'name': 'Stock',
          'type': 'deck',
          'x': 0.1,
          'y': 0.1,
          'maxCards': 52
        },
        {
          'id': 'discard',
          'name': 'Discard',
          'type': 'discard',
          'x': 0.3,
          'y': 0.1,
          'maxCards': 52
        },
        {
          'id': 'hand',
          'name': 'Hand',
          'type': 'hand',
          'x': 0.1,
          'y': 0.6,
          'maxCards': 11
        },
        {
          'id': 'opponent',
          'name': 'Opp',
          'type': 'hand',
          'x': 0.1,
          'y': 0.05,
          'maxCards': 11
        },
      ],
      'actions': [
        {'id': 'draw', 'name': 'Draw', 'icon': '⬇️', 'color': Colors.green},
        {'id': 'discard', 'name': 'Discard', 'icon': '⬆️', 'color': Colors.red},
        {'id': 'knock', 'name': 'Knock', 'icon': '✊', 'color': Colors.orange},
        {'id': 'gin', 'name': 'Gin!', 'icon': '🎉', 'color': Colors.purple},
      ],
      'rules': {
        'knocking': true,
        'gin': true,
        'deadwood': true,
        'winConditions': ['gin', 'knock', 'undercut']
      }
    },
    'whist': {
      'name': 'Whist',
      'icon': '🎯',
      'color': Colors.indigo,
      'minPlayers': 4,
      'maxPlayers': 4,
      'deckCount': 1,
      'handSize': 13,
      'areas': [
        {
          'id': 'north',
          'name': 'N',
          'type': 'hand',
          'x': 0.4,
          'y': 0.05,
          'maxCards': 13
        },
        {
          'id': 'south',
          'name': 'S',
          'type': 'hand',
          'x': 0.4,
          'y': 0.8,
          'maxCards': 13
        },
        {
          'id': 'east',
          'name': 'E',
          'type': 'hand',
          'x': 0.8,
          'y': 0.4,
          'maxCards': 13
        },
        {
          'id': 'west',
          'name': 'W',
          'type': 'hand',
          'x': 0.05,
          'y': 0.4,
          'maxCards': 13
        },
        {
          'id': 'trick',
          'name': 'Trick',
          'type': 'trick',
          'x': 0.4,
          'y': 0.4,
          'maxCards': 4
        },
      ],
      'actions': [
        {'id': 'play', 'name': 'Play', 'icon': '🃏', 'color': Colors.blue},
        {'id': 'trump', 'name': 'Trump', 'icon': '👑', 'color': Colors.yellow},
      ],
      'rules': {
        'tricks': true,
        'trump': true,
        'following': true,
        'winConditions': ['mostTricks']
      }
    }
  };
}

// Card Model
class GameCard {
  final String suit;
  final String value;
  final int rank;
  bool faceUp;
  String? areaId;

  GameCard({
    required this.suit,
    required this.value,
    required this.rank,
    this.faceUp = true,
    this.areaId,
  });

  Map<String, dynamic> toJson() => {
        'suit': suit,
        'value': value,
        'rank': rank,
        'faceUp': faceUp,
        'areaId': areaId,
      };

  factory GameCard.fromJson(Map<String, dynamic> json) => GameCard(
        suit: json['suit'],
        value: json['value'],
        rank: json['rank'],
        faceUp: json['faceUp'] ?? true,
        areaId: json['areaId'],
      );

  String get emoji {
    final suitEmojis = {
      'spades': '♠',
      'hearts': '♥',
      'diamonds': '♦',
      'clubs': '♣'
    };
    return '${value}${suitEmojis[suit] ?? suit}';
  }

  Color get color =>
      (suit == 'hearts' || suit == 'diamonds') ? Colors.red : Colors.black;
}

// Game Area Model
class GameArea {
  final String id;
  final String name;
  final String type;
  double x, y;
  final int maxCards;
  final List<GameCard> cards;
  final Map<String, dynamic> properties;

  GameArea({
    required this.id,
    required this.name,
    required this.type,
    required this.x,
    required this.y,
    required this.maxCards,
    required this.cards,
    this.properties = const {},
  });

  factory GameArea.fromJson(Map<String, dynamic> json) => GameArea(
        id: json['id'],
        name: json['name'],
        type: json['type'] ?? 'default',
        x: (json['x'] ?? 0.0).toDouble(),
        y: (json['y'] ?? 0.0).toDouble(),
        maxCards: json['maxCards'] ?? 52,
        cards: [],
        properties: Map<String, dynamic>.from(json),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'x': x,
        'y': y,
        'maxCards': maxCards,
        'cards': cards.map((c) => c.toJson()).toList(),
        ...properties,
      };
}

// Main Game Page
class UniversalCardGamePage extends StatefulWidget {
  const UniversalCardGamePage({super.key});

  @override
  State<UniversalCardGamePage> createState() => _UniversalCardGamePageState();
}

class _UniversalCardGamePageState extends State<UniversalCardGamePage>
    with TickerProviderStateMixin {
  String selectedGame = 'poker';
  bool isDesignMode = true;
  bool isPlaying = false;
  List<GameArea> gameAreas = [];
  List<GameCard> deck = [];
  Map<String, dynamic> gameState = {};
  String lastAction = '';
  int score = 0;

  late AnimationController _pulseController;
  late AnimationController _slideController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _loadGameTemplate();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _loadGameTemplate() {
    final template = GameEngine.gameTemplates[selectedGame]!;
    setState(() {
      gameAreas = (template['areas'] as List)
          .map((area) => GameArea.fromJson(area))
          .toList();
      deck = _createDeck();
      gameState = {
        'selectedGame': selectedGame,
        'currentPlayer': 0,
        'gamePhase': 'setup',
        'score': 0,
        'moves': 0,
        'actions': template['actions'],
        'rules': template['rules'],
      };
      isPlaying = false;
      _distributeCards();
    });
  }

  List<GameCard> _createDeck() {
    final suits = ['spades', 'hearts', 'diamonds', 'clubs'];
    final values = [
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
    List<GameCard> cards = [];

    for (var suit in suits) {
      for (int i = 0; i < values.length; i++) {
        cards.add(GameCard(
          suit: suit,
          value: values[i],
          rank: i + 1,
        ));
      }
    }
    cards.shuffle();
    return cards;
  }

  void _distributeCards() {
    final template = GameEngine.gameTemplates[selectedGame]!;
    final handSize = template['handSize'] as int;

    for (var area in gameAreas) {
      area.cards.clear();
    }

    final deckArea = gameAreas.firstWhere(
      (area) =>
          area.type == 'deck' ||
          area.id.contains('deck') ||
          area.id.contains('stock'),
      orElse: () => gameAreas.first,
    );

    deckArea.cards.addAll(deck);

    if (handSize > 0) {
      final handAreas = gameAreas.where((area) => area.type == 'hand').toList();
      for (int i = 0; i < handSize && deckArea.cards.isNotEmpty; i++) {
        for (var handArea in handAreas) {
          if (deckArea.cards.isNotEmpty) {
            final card = deckArea.cards.removeLast();
            card.areaId = handArea.id;
            handArea.cards.add(card);
          }
        }
      }
    }
  }

  void _executeAction(Map<String, dynamic> action) {
    if (!isPlaying) {
      _startGame();
    }

    setState(() {
      lastAction = action['name'];
      gameState['moves'] = (gameState['moves'] ?? 0) + 1;
    });

    // Execute game-specific logic based on JSON rules
    _processGameAction(action['id']);
    _checkWinCondition();

    HapticFeedback.lightImpact();
    _showActionFeedback(action['name']);
  }

  void _processGameAction(String actionId) {
    final rules = gameState['rules'] as Map<String, dynamic>;

    switch (actionId) {
      case 'deal':
        _distributeCards();
        break;
      case 'draw':
        _drawCard();
        break;
      case 'discard':
        _discardCard();
        break;
      case 'flip':
        _flipCard();
        break;
      case 'move':
        _showMessage('Drag cards to move them');
        break;
      case 'meld':
        _attemptMeld();
        break;
      case 'book':
        _checkBooks();
        break;
      case 'knock':
        _knockGin();
        break;
      case 'gin':
        _checkGin();
        break;
      case 'ask':
        _askForCards();
        break;
      case 'fish':
        _goFish();
        break;
      case 'play':
        _playCard();
        break;
      default:
        _showMessage('${actionId.toUpperCase()} executed!');
    }
  }

  void _drawCard() {
    final deckArea = gameAreas.firstWhere((area) => area.type == 'deck');
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');

    if (deckArea.cards.isNotEmpty) {
      final card = deckArea.cards.removeLast();
      card.areaId = handArea.id;
      handArea.cards.add(card);
      _showMessage('Drew ${card.emoji}');
    }
  }

  void _discardCard() {
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
    final discardArea = gameAreas.firstWhere((area) => area.type == 'discard');

    if (handArea.cards.isNotEmpty) {
      final card = handArea.cards.removeLast();
      card.areaId = discardArea.id;
      discardArea.cards.add(card);
      _showMessage('Discarded ${card.emoji}');
    }
  }

  void _flipCard() {
    final stockArea = gameAreas.firstWhere((area) => area.id == 'stock');
    final wasteArea = gameAreas.firstWhere((area) => area.id == 'waste');

    if (stockArea.cards.isNotEmpty) {
      final card = stockArea.cards.removeLast();
      card.faceUp = true;
      card.areaId = wasteArea.id;
      wasteArea.cards.add(card);
    }
  }

  void _attemptMeld() {
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
    final meldArea = gameAreas.firstWhere((area) => area.type == 'meld');

    final sets = _findSets(handArea.cards);
    if (sets.isNotEmpty) {
      for (var card in sets.first) {
        handArea.cards.remove(card);
        card.areaId = meldArea.id;
        meldArea.cards.add(card);
      }
      _showMessage('Melded ${sets.first.length} cards!');
    } else {
      _showMessage('No valid melds found');
    }
  }

  void _checkBooks() {
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
    final booksArea = gameAreas.firstWhere((area) => area.type == 'books');

    final books = _findBooks(handArea.cards);
    if (books.isNotEmpty) {
      for (var card in books.first) {
        handArea.cards.remove(card);
        card.areaId = booksArea.id;
        booksArea.cards.add(card);
      }
      score += 10;
      _showMessage('Made a book!');
    }
  }

  void _knockGin() {
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
    final deadwood = _calculateDeadwood(handArea.cards);

    if (deadwood <= 10) {
      _showMessage('Knocked with $deadwood deadwood!');
      score += 20;
    } else {
      _showMessage('Too much deadwood to knock');
    }
  }

  void _checkGin() {
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
    if (_calculateDeadwood(handArea.cards) == 0) {
      _showMessage('GIN! Perfect hand!');
      score += 50;
    } else {
      _showMessage('Not quite gin yet');
    }
  }

  void _askForCards() {
    _showMessage('What rank do you want?');
  }

  void _goFish() {
    _drawCard();
    _showMessage('Go Fish! Drew a card');
  }

  void _playCard() {
    final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
    final trickArea = gameAreas.firstWhere((area) => area.type == 'trick');

    if (handArea.cards.isNotEmpty) {
      final card = handArea.cards.removeLast();
      card.areaId = trickArea.id;
      trickArea.cards.add(card);
      _showMessage('Played ${card.emoji}');
    }
  }

  List<List<GameCard>> _findSets(List<GameCard> cards) {
    Map<String, List<GameCard>> groups = {};
    for (var card in cards) {
      groups.putIfAbsent(card.value, () => []).add(card);
    }
    return groups.values.where((group) => group.length >= 3).toList();
  }

  List<List<GameCard>> _findBooks(List<GameCard> cards) {
    Map<String, List<GameCard>> groups = {};
    for (var card in cards) {
      groups.putIfAbsent(card.value, () => []).add(card);
    }
    return groups.values.where((group) => group.length == 4).toList();
  }

  int _calculateDeadwood(List<GameCard> cards) {
    final sets = _findSets(cards);
    Set<GameCard> melded = {};
    for (var set in sets) {
      melded.addAll(set);
    }

    int deadwood = 0;
    for (var card in cards) {
      if (!melded.contains(card)) {
        deadwood += card.rank > 10 ? 10 : card.rank;
      }
    }
    return deadwood;
  }

  void _checkWinCondition() {
    final rules = gameState['rules'] as Map<String, dynamic>;
    final winConditions = rules['winConditions'] as List;

    for (var condition in winConditions) {
      switch (condition) {
        case 'emptyHand':
          final handArea = gameAreas.firstWhere((area) => area.type == 'hand');
          if (handArea.cards.isEmpty) {
            _showWin('Hand emptied!');
          }
          break;
        case 'allFoundation':
          final foundations =
              gameAreas.where((area) => area.type == 'foundation');
          if (foundations.every((f) => f.cards.length == f.maxCards)) {
            _showWin('All foundations complete!');
          }
          break;
      }
    }
  }

  void _startGame() {
    setState(() {
      isPlaying = true;
      gameState['gamePhase'] = 'playing';
    });
    _slideController.forward();
  }

  void _showWin(String message) {
    _showMessage('🎉 $message You win!');
    setState(() {
      score += 100;
      isPlaying = false;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: GameEngine.gameTemplates[selectedGame]!['color'],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showActionFeedback(String action) {
    // Visual feedback for actions
    _pulseController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildGameSelector(),
          Expanded(child: _buildGameBoard()),
          _buildActionPanel(),
          _buildStatusBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Universal Card Engine',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      backgroundColor: GameEngine.gameTemplates[selectedGame]!['color'],
      elevation: 0,
      actions: [
        IconButton(
          icon: Icon(isDesignMode ? Icons.play_arrow : Icons.design_services),
          onPressed: () => setState(() => isDesignMode = !isDesignMode),
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadGameTemplate,
        ),
        IconButton(
          icon: const Icon(Icons.save),
          onPressed: _saveGame,
        ),
      ],
    );
  }

  Widget _buildGameSelector() {
    return Container(
      height: 60,
      margin: const EdgeInsets.all(4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: GameEngine.gameTemplates.length,
        itemBuilder: (context, index) {
          final gameKey = GameEngine.gameTemplates.keys.elementAt(index);
          final game = GameEngine.gameTemplates[gameKey]!;
          final isSelected = selectedGame == gameKey;

          return GestureDetector(
            onTap: () {
              setState(() => selectedGame = gameKey);
              _loadGameTemplate();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 70,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isSelected ? game['color'] : Colors.grey.shade800,
                borderRadius: BorderRadius.circular(12),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: game['color'].withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(game['icon'], style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(
                    game['name'].split(' ').first,
                    style: TextStyle(
                      fontSize: 8,
                      color: isSelected ? Colors.white : Colors.grey.shade400,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameBoard() {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade800, Colors.green.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Background pattern
              Positioned.fill(
                child: CustomPaint(
                  painter: GameBoardPainter(),
                ),
              ),

              // Game areas
              ...gameAreas
                  .map((area) => _buildGameArea(area, constraints))
                  .toList(),

              // Design mode overlay
              if (isDesignMode)
                Positioned(
                  top: 10,
                  right: 10,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_pulseController.value * 0.1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            '✏️ DESIGN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

              // Playing mode indicator
              if (isPlaying && !isDesignMode)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '🎮 PLAYING',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGameArea(GameArea area, BoxConstraints constraints) {
    final left = area.x * constraints.maxWidth;
    final top = area.y * constraints.maxHeight;

    return Positioned(
      left: left,
      top: top,
      child: DragTarget<GameCard>(
        onAcceptWithDetails: (details) {
          setState(() {
            final card = details.data;
            // Remove from previous area
            for (var otherArea in gameAreas) {
              otherArea.cards.remove(card);
            }
            // Add to new area
            card.areaId = area.id;
            area.cards.add(card);
          });
          HapticFeedback.mediumImpact();
        },
        onWillAccept: (card) => area.cards.length < area.maxCards,
        builder: (context, candidateData, rejectedData) {
          final isHighlighted = candidateData.isNotEmpty;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 70,
            height: 90,
            decoration: BoxDecoration(
              color: isHighlighted
                  ? Colors.yellow.withOpacity(0.3)
                  : Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isHighlighted ? Colors.yellow : Colors.white38,
                width: isHighlighted ? 2 : 1,
              ),
              boxShadow: isHighlighted
                  ? [
                      BoxShadow(
                        color: Colors.yellow.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              children: [
                // Area label
                Positioned(
                  top: 2,
                  left: 2,
                  right: 2,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                    decoration: BoxDecoration(
                      color: _getAreaColor(area.type),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      area.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

                // Cards
                ...area.cards.asMap().entries.map((entry) {
                  int index = entry.key;
                  GameCard card = entry.value;
                  return Positioned(
                    left: 8 + (index * 2.0),
                    top: 15 + (index * 1.5),
                    child: _buildCard(card, index),
                  );
                }).toList(),

                // Card count
                if (area.cards.isNotEmpty)
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.red.shade600,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${area.cards.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 7,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // Type indicator
                Positioned(
                  bottom: 2,
                  left: 2,
                  child: Icon(
                    _getAreaIcon(area.type),
                    size: 10,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getAreaColor(String type) {
    switch (type) {
      case 'deck':
      case 'stock':
        return Colors.blue.shade700;
      case 'hand':
        return Colors.green.shade700;
      case 'discard':
      case 'waste':
        return Colors.red.shade700;
      case 'foundation':
        return Colors.purple.shade700;
      case 'tableau':
        return Colors.orange.shade700;
      case 'meld':
      case 'books':
        return Colors.teal.shade700;
      case 'trick':
        return Colors.indigo.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  IconData _getAreaIcon(String type) {
    switch (type) {
      case 'deck':
      case 'stock':
        return Icons.layers;
      case 'hand':
        return Icons.pan_tool;
      case 'discard':
      case 'waste':
        return Icons.delete;
      case 'foundation':
        return Icons.home;
      case 'tableau':
        return Icons.view_column;
      case 'meld':
      case 'books':
        return Icons.collections_bookmark;
      case 'trick':
        return Icons.psychology;
      default:
        return Icons.crop_square;
    }
  }

  Widget _buildCard(GameCard card, int stackIndex) {
    Widget cardWidget = Container(
      width: 28,
      height: 40,
      decoration: BoxDecoration(
        color: card.faceUp ? Colors.white : Colors.blue.shade800,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.black26, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 2,
            offset: const Offset(0.5, 1),
          ),
        ],
      ),
      child: card.faceUp
          ? Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  card.value,
                  style: TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    color: card.color,
                  ),
                ),
                Text(
                  _getSuitSymbol(card.suit),
                  style: TextStyle(
                    fontSize: 8,
                    color: card.color,
                  ),
                ),
              ],
            )
          : Icon(
              Icons.casino,
              color: Colors.white,
              size: 12,
            ),
    );

    if (isDesignMode) {
      return Draggable<GameCard>(
        data: card,
        feedback: Transform.scale(
          scale: 1.2,
          child: Opacity(opacity: 0.8, child: cardWidget),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: cardWidget),
        child: cardWidget,
      );
    }

    return GestureDetector(
      onTap: () => _cardTapped(card),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()
          ..translate(0.0, stackIndex * -1.0)
          ..rotateZ(stackIndex * 0.02),
        child: cardWidget,
      ),
    );
  }

  String _getSuitSymbol(String suit) {
    switch (suit) {
      case 'spades':
        return '♠';
      case 'hearts':
        return '♥';
      case 'diamonds':
        return '♦';
      case 'clubs':
        return '♣';
      default:
        return suit;
    }
  }

  void _cardTapped(GameCard card) {
    if (!isDesignMode) {
      setState(() {
        card.faceUp = !card.faceUp;
      });
      HapticFeedback.selectionClick();
    }
  }

  Widget _buildActionPanel() {
    final actions = gameState['actions'] as List;

    return Container(
      height: 60,
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          // Current action indicator
          Container(
            width: 60,
            decoration: BoxDecoration(
              color: GameEngine.gameTemplates[selectedGame]!['color']
                  .withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  lastAction.isEmpty ? '⚡' : '✓',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  lastAction.isEmpty ? 'Ready' : lastAction,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 7,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Action buttons
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: actions.length,
              itemBuilder: (context, index) {
                final action = actions[index] as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ElevatedButton(
                    onPressed: () => _executeAction(action),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: action['color'] ?? Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      minimumSize: const Size(50, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 2,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          action['icon'] ?? '🎮',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          action['name'],
                          style: const TextStyle(
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        border: Border(top: BorderSide(color: Colors.white24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${GameEngine.gameTemplates[selectedGame]!['name']}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Score: $score',
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Moves: ${gameState['moves'] ?? 0}',
            style: const TextStyle(
              color: Colors.blueAccent,
              fontSize: 10,
            ),
          ),
          Text(
            isPlaying ? '🎮 Playing' : '⚡ Ready',
            style: const TextStyle(
              color: Colors.orangeAccent,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  void _saveGame() {
    final gameData = {
      'selectedGame': selectedGame,
      'areas': gameAreas.map((area) => area.toJson()).toList(),
      'gameState': gameState,
      'score': score,
      'timestamp': DateTime.now().toIso8601String(),
    };

    final jsonString = jsonEncode(gameData);
    _showMessage('Game saved! ${jsonString.length} chars');

    // Copy to clipboard for easy sharing
    Clipboard.setData(ClipboardData(text: jsonString));
  }
}

// Custom painter for game board background
class GameBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    // Draw subtle grid pattern
    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }

    // Draw corner decorations
    final cornerPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(20, 20), 10, cornerPaint);
    canvas.drawCircle(Offset(size.width - 20, 20), 10, cornerPaint);
    canvas.drawCircle(Offset(20, size.height - 20), 10, cornerPaint);
    canvas.drawCircle(
        Offset(size.width - 20, size.height - 20), 10, cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Compatibility wrapper for existing navigation
class CreateGamesPage extends StatelessWidget {
  const CreateGamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const UniversalCardGamePage();
  }
}

// Export class for external use
class UniversalGameEngine extends StatelessWidget {
  const UniversalGameEngine({super.key});

  @override
  Widget build(BuildContext context) {
    return const UniversalCardGamePage();
  }
}

// Main App
class CardGameApp extends StatelessWidget {
  const CardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Universal Card Game Engine',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.compact,
        useMaterial3: true,
      ),
      home: const UniversalCardGamePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  runApp(const CardGameApp());
}
