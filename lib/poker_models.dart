enum Suit { spades, hearts, diamonds, clubs }

enum Rank {
  two,
  three,
  four,
  five,
  six,
  seven,
  eight,
  nine,
  ten,
  jack,
  queen,
  king,
  ace
}

enum HandRank {
  highCard,
  onePair,
  twoPair,
  threeOfAKind,
  straight,
  flush,
  fullHouse,
  fourOfAKind,
  straightFlush,
  royalFlush
}

enum GamePhase { preFlop, flop, turn, river, showdown }

enum PlayerAction { fold, check, call, bet, raise, allIn }

enum PlayerType { human, bot }

class Card {
  final Suit suit;
  final Rank rank;

  Card(this.suit, this.rank);

  String get displayName {
    String rankStr = rank == Rank.ace
        ? 'A'
        : rank == Rank.king
            ? 'K'
            : rank == Rank.queen
                ? 'Q'
                : rank == Rank.jack
                    ? 'J'
                    : rank == Rank.ten
                        ? '10'
                        : (rank.index + 2).toString();

    String suitStr = suit == Suit.spades
        ? '♠'
        : suit == Suit.hearts
            ? '♥'
            : suit == Suit.diamonds
                ? '♦'
                : '♣';

    return '$rankStr$suitStr';
  }

  int get value => rank.index + 2;

  @override
  bool operator ==(Object other) =>
      other is Card && other.suit == suit && other.rank == rank;

  @override
  int get hashCode => suit.hashCode ^ rank.hashCode;

  @override
  String toString() => displayName;

  static Card fromString(String cardStr) {
    String rankStr = cardStr.replaceAll(RegExp(r'[♠♥♦♣]'), '');
    String suitStr = cardStr.replaceAll(RegExp(r'[^♠♥♦♣]'), '');

    Rank rank;
    switch (rankStr) {
      case 'A':
        rank = Rank.ace;
        break;
      case 'K':
        rank = Rank.king;
        break;
      case 'Q':
        rank = Rank.queen;
        break;
      case 'J':
        rank = Rank.jack;
        break;
      case '10':
        rank = Rank.ten;
        break;
      default:
        rank = Rank.values[int.parse(rankStr) - 2];
    }

    Suit suit;
    switch (suitStr) {
      case '♠':
        suit = Suit.spades;
        break;
      case '♥':
        suit = Suit.hearts;
        break;
      case '♦':
        suit = Suit.diamonds;
        break;
      case '♣':
        suit = Suit.clubs;
        break;
      default:
        throw ArgumentError('Invalid suit: $suitStr');
    }

    return Card(suit, rank);
  }
}

class Hand {
  final List<Card> cards;
  final HandRank rank;
  final List<int> values;

  Hand(this.cards, this.rank, this.values);

  int compareTo(Hand other) {
    if (rank.index != other.rank.index) {
      return other.rank.index - rank.index; // Higher rank wins
    }

    // Compare values in order
    for (int i = 0; i < values.length && i < other.values.length; i++) {
      if (values[i] != other.values[i]) {
        return other.values[i] - values[i]; // Higher value wins
      }
    }

    return 0; // Tie
  }

  @override
  String toString() {
    return '${rank.name}: ${cards.join(', ')}';
  }
}

class Player {
  final int id;
  final String name;
  final PlayerType type;
  int chips;
  List<Card> holeCards;
  int currentBet;
  bool hasFolded;
  bool isAllIn;
  bool isDealer;
  bool isSmallBlind;
  bool isBigBlind;
  PlayerAction? lastAction;

  Player({
    required this.id,
    required this.name,
    required this.type,
    required this.chips,
    this.holeCards = const [],
    this.currentBet = 0,
    this.hasFolded = false,
    this.isAllIn = false,
    this.isDealer = false,
    this.isSmallBlind = false,
    this.isBigBlind = false,
    this.lastAction,
  });

  bool get canAct => !hasFolded && !isAllIn && chips > 0;

  void fold() {
    hasFolded = true;
    lastAction = PlayerAction.fold;
  }

  void check() {
    lastAction = PlayerAction.check;
  }

  void call(int amount) {
    int callAmount = amount - currentBet;
    if (callAmount >= chips) {
      // All in
      currentBet += chips;
      chips = 0;
      isAllIn = true;
      lastAction = PlayerAction.allIn;
    } else {
      currentBet += callAmount;
      chips -= callAmount;
      lastAction = PlayerAction.call;
    }
  }

  void bet(int amount) {
    if (amount >= chips) {
      // All in
      currentBet += chips;
      chips = 0;
      isAllIn = true;
      lastAction = PlayerAction.allIn;
    } else {
      currentBet += amount;
      chips -= amount;
      lastAction = currentBet == amount ? PlayerAction.bet : PlayerAction.raise;
    }
  }

  void resetForNewHand() {
    holeCards = [];
    currentBet = 0;
    hasFolded = false;
    isAllIn = false;
    lastAction = null;
  }

  void resetForNewRound() {
    currentBet = 0;
    lastAction = null;
  }

  Player copyWith({
    int? chips,
    List<Card>? holeCards,
    int? currentBet,
    bool? hasFolded,
    bool? isAllIn,
    bool? isDealer,
    bool? isSmallBlind,
    bool? isBigBlind,
    PlayerAction? lastAction,
  }) {
    return Player(
      id: id,
      name: name,
      type: type,
      chips: chips ?? this.chips,
      holeCards: holeCards ?? this.holeCards,
      currentBet: currentBet ?? this.currentBet,
      hasFolded: hasFolded ?? this.hasFolded,
      isAllIn: isAllIn ?? this.isAllIn,
      isDealer: isDealer ?? this.isDealer,
      isSmallBlind: isSmallBlind ?? this.isSmallBlind,
      isBigBlind: isBigBlind ?? this.isBigBlind,
      lastAction: lastAction ?? this.lastAction,
    );
  }

  @override
  String toString() {
    return '$name: $chips chips, bet: $currentBet, cards: ${holeCards.join(', ')}';
  }
}

class GameConfig {
  final String gameName;
  final List<Map<String, dynamic>> playerConfigs;
  final List<String> deckCards;
  final int smallBlind;
  final int bigBlind;
  final int startingChips;
  final bool dealerRotates;
  final int maxPlayers;
  final int minPlayers;

  GameConfig({
    required this.gameName,
    required this.playerConfigs,
    required this.deckCards,
    required this.smallBlind,
    required this.bigBlind,
    required this.startingChips,
    required this.dealerRotates,
    required this.maxPlayers,
    required this.minPlayers,
    required List<dynamic> players,
  });

  factory GameConfig.fromJson(Map<String, dynamic> json) {
    return GameConfig(
      gameName: json['game_name'] ?? 'Texas Hold\'em Poker',
      playerConfigs: List<Map<String, dynamic>>.from(json['players'] ?? []),
      deckCards: List<String>.from(json['deck']['cards'] ?? []),
      smallBlind: json['blinds']['small_blind'] ?? 10,
      bigBlind: json['blinds']['big_blind'] ?? 20,
      startingChips: json['round_settings']['starting_chips'] ?? 1000,
      dealerRotates: json['round_settings']['dealer_rotates'] ?? true,
      maxPlayers: json['round_settings']['max_players'] ?? 4,
      minPlayers: json['round_settings']['min_players'] ?? 2,
      players: [],
    );
  }

  get players => null;
}

class GameState {
  final List<Player> players;
  final List<Card> deck;
  final List<Card> communityCards;
  final int pot;
  final int currentBet;
  final GamePhase phase;
  final int dealerIndex;
  final int currentPlayerIndex;
  final int smallBlind;
  final int bigBlind;
  final int handNumber;
  final bool gameOver;
  final Player? winner;

  GameState({
    required this.players,
    required this.deck,
    this.communityCards = const [],
    this.pot = 0,
    this.currentBet = 0,
    this.phase = GamePhase.preFlop,
    this.dealerIndex = 0,
    this.currentPlayerIndex = 0,
    this.smallBlind = 10,
    this.bigBlind = 20,
    this.handNumber = 1,
    this.gameOver = false,
    this.winner,
  });

  Player get currentPlayer => players[currentPlayerIndex];
  Player get dealer => players[dealerIndex];
  List<Player> get activePlayers => players.where((p) => !p.hasFolded).toList();
  List<Player> get playersInHand =>
      players.where((p) => !p.hasFolded && p.chips > 0).toList();

  GameState copyWith({
    List<Player>? players,
    List<Card>? deck,
    List<Card>? communityCards,
    int? pot,
    int? currentBet,
    GamePhase? phase,
    int? dealerIndex,
    int? currentPlayerIndex,
    int? smallBlind,
    int? bigBlind,
    int? handNumber,
    bool? gameOver,
    Player? winner,
  }) {
    return GameState(
      players: players ?? this.players,
      deck: deck ?? this.deck,
      communityCards: communityCards ?? this.communityCards,
      pot: pot ?? this.pot,
      currentBet: currentBet ?? this.currentBet,
      phase: phase ?? this.phase,
      dealerIndex: dealerIndex ?? this.dealerIndex,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      smallBlind: smallBlind ?? this.smallBlind,
      bigBlind: bigBlind ?? this.bigBlind,
      handNumber: handNumber ?? this.handNumber,
      gameOver: gameOver ?? this.gameOver,
      winner: winner ?? this.winner,
    );
  }
}
