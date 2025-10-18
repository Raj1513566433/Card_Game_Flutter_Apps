import 'dart:math';
import 'poker_models.dart';
import 'poker_hand_evaluator.dart';
import 'poker_ai.dart';

class PokerGame {
  GameState _gameState;
  final Map<int, PokerAI> _botAIs = {};
  final Random _random = Random();

  PokerGame(GameConfig config) : _gameState = _initializeGame(config) {
    // Initialize AI for bot players
    for (Player player in _gameState.players) {
      if (player.type == PlayerType.bot) {
        _botAIs[player.id] = PokerAI(PokerAI.getPersonalityForBot(player.id));
      }
    }
  }

  GameState get gameState => _gameState;

  static GameState _initializeGame(GameConfig config) {
    // Create players from config
    List<Player> players = [];
    for (int i = 0; i < config.playerConfigs.length; i++) {
      var playerConfig = config.playerConfigs[i];
      players.add(Player(
        id: playerConfig['id'] ?? i + 1,
        name: playerConfig['name'] ?? 'Player ${i + 1}',
        type:
            i == 0 ? PlayerType.human : PlayerType.bot, // First player is human
        chips: config.startingChips,
      ));
    }

    // Create deck from config
    List<Card> deck =
        config.deckCards.map((cardStr) => Card.fromString(cardStr)).toList();

    return GameState(
      players: players,
      deck: deck,
      smallBlind: config.smallBlind,
      bigBlind: config.bigBlind,
    );
  }

  void startNewHand() {
    // Reset players for new hand
    for (Player player in _gameState.players) {
      player.resetForNewHand();
    }

    // Set dealer, small blind, big blind positions
    _assignPositions();

    // Shuffle deck
    _shuffleDeck();

    // Deal hole cards
    _dealHoleCards();

    // Post blinds
    _postBlinds();

    // Set starting player (after big blind)
    int startingPlayer =
        (_gameState.dealerIndex + 3) % _gameState.players.length;

    _gameState = _gameState.copyWith(
      phase: GamePhase.preFlop,
      currentPlayerIndex: startingPlayer,
      communityCards: [],
      pot: _gameState.smallBlind + _gameState.bigBlind,
      currentBet: _gameState.bigBlind,
    );
  }

  void _assignPositions() {
    // Clear all position flags
    for (Player player in _gameState.players) {
      player.isDealer = false;
      player.isSmallBlind = false;
      player.isBigBlind = false;
    }

    // Set new positions
    _gameState.players[_gameState.dealerIndex].isDealer = true;

    int smallBlindIndex =
        (_gameState.dealerIndex + 1) % _gameState.players.length;
    int bigBlindIndex =
        (_gameState.dealerIndex + 2) % _gameState.players.length;

    _gameState.players[smallBlindIndex].isSmallBlind = true;
    _gameState.players[bigBlindIndex].isBigBlind = true;
  }

  void _shuffleDeck() {
    List<Card> deck = List.from(_gameState.deck);
    deck.shuffle(_random);
    _gameState = _gameState.copyWith(deck: deck);
  }

  void _dealHoleCards() {
    List<Card> deck = List.from(_gameState.deck);
    List<Player> players = List.from(_gameState.players);

    // Deal 2 cards to each player
    for (int round = 0; round < 2; round++) {
      for (Player player in players) {
        if (deck.isNotEmpty) {
          player.holeCards = [...player.holeCards, deck.removeAt(0)];
        }
      }
    }

    _gameState = _gameState.copyWith(deck: deck, players: players);
  }

  void _postBlinds() {
    List<Player> players = List.from(_gameState.players);

    int smallBlindIndex = (_gameState.dealerIndex + 1) % players.length;
    int bigBlindIndex = (_gameState.dealerIndex + 2) % players.length;

    // Post small blind
    Player smallBlindPlayer = players[smallBlindIndex];
    int smallBlindAmount =
        _gameState.smallBlind.clamp(0, smallBlindPlayer.chips);
    smallBlindPlayer.currentBet = smallBlindAmount;
    smallBlindPlayer.chips -= smallBlindAmount;
    if (smallBlindPlayer.chips == 0) smallBlindPlayer.isAllIn = true;

    // Post big blind
    Player bigBlindPlayer = players[bigBlindIndex];
    int bigBlindAmount = _gameState.bigBlind.clamp(0, bigBlindPlayer.chips);
    bigBlindPlayer.currentBet = bigBlindAmount;
    bigBlindPlayer.chips -= bigBlindAmount;
    if (bigBlindPlayer.chips == 0) bigBlindPlayer.isAllIn = true;

    _gameState = _gameState.copyWith(players: players);
  }

  Future<bool> processPlayerAction(PlayerAction action,
      [int? betAmount]) async {
    Player currentPlayer = _gameState.currentPlayer;

    if (!currentPlayer.canAct) return false;

    List<Player> players = List.from(_gameState.players);
    Player player = players[_gameState.currentPlayerIndex];

    switch (action) {
      case PlayerAction.fold:
        player.fold();
        break;

      case PlayerAction.check:
        if (_gameState.currentBet == player.currentBet) {
          player.check();
        } else {
          return false; // Can't check when there's a bet
        }
        break;

      case PlayerAction.call:
        int callAmount = _gameState.currentBet - player.currentBet;
        if (callAmount > 0) {
          player.call(_gameState.currentBet);
        }
        break;

      case PlayerAction.bet:
      case PlayerAction.raise:
        if (betAmount == null || betAmount <= 0) return false;

        int totalBet = player.currentBet + betAmount;
        if (totalBet <= _gameState.currentBet && action == PlayerAction.raise) {
          return false; // Raise must be higher than current bet
        }

        player.bet(betAmount);
        _gameState = _gameState.copyWith(currentBet: player.currentBet);
        break;

      case PlayerAction.allIn:
        int allInAmount = player.chips;
        player.bet(allInAmount);
        if (player.currentBet > _gameState.currentBet) {
          _gameState = _gameState.copyWith(currentBet: player.currentBet);
        }
        break;
    }

    _gameState = _gameState.copyWith(players: players);

    // Move to next player or next phase
    await _advanceGame();

    return true;
  }

  Future<void> _advanceGame() async {
    // Check if betting round is complete
    if (_isBettingRoundComplete()) {
      await _moveToNextPhase();
    } else {
      _moveToNextPlayer();
    }
  }

  bool _isBettingRoundComplete() {
    List<Player> activePlayers =
        _gameState.players.where((p) => p.canAct).toList();

    if (activePlayers.length <= 1) return true;

    // Check if all active players have acted and matched the current bet
    for (Player player in activePlayers) {
      if (player.lastAction == null) return false;
      if (player.currentBet < _gameState.currentBet && !player.isAllIn)
        return false;
    }

    return true;
  }

  void _moveToNextPlayer() {
    int nextIndex = _gameState.currentPlayerIndex;

    do {
      nextIndex = (nextIndex + 1) % _gameState.players.length;
    } while (!_gameState.players[nextIndex].canAct &&
        nextIndex != _gameState.currentPlayerIndex);

    _gameState = _gameState.copyWith(currentPlayerIndex: nextIndex);
  }

  Future<void> _moveToNextPhase() async {
    // Collect bets into pot
    int totalBets = 0;
    for (Player player in _gameState.players) {
      totalBets += player.currentBet;
      player.resetForNewRound();
    }

    int newPot = _gameState.pot + totalBets;

    switch (_gameState.phase) {
      case GamePhase.preFlop:
        _dealFlop();
        _gameState = _gameState.copyWith(
          phase: GamePhase.flop,
          currentBet: 0,
          pot: newPot,
          currentPlayerIndex:
              (_gameState.dealerIndex + 1) % _gameState.players.length,
        );
        break;

      case GamePhase.flop:
        _dealTurn();
        _gameState = _gameState.copyWith(
          phase: GamePhase.turn,
          currentBet: 0,
          pot: newPot,
          currentPlayerIndex:
              (_gameState.dealerIndex + 1) % _gameState.players.length,
        );
        break;

      case GamePhase.turn:
        _dealRiver();
        _gameState = _gameState.copyWith(
          phase: GamePhase.river,
          currentBet: 0,
          pot: newPot,
          currentPlayerIndex:
              (_gameState.dealerIndex + 1) % _gameState.players.length,
        );
        break;

      case GamePhase.river:
        await _showdown();
        break;

      case GamePhase.showdown:
        // Hand is over
        break;
    }

    // Skip to next active player
    while (!_gameState.currentPlayer.canAct &&
        _gameState.phase != GamePhase.showdown) {
      _moveToNextPlayer();
    }
  }

  void _dealFlop() {
    List<Card> deck = List.from(_gameState.deck);
    List<Card> communityCards = List.from(_gameState.communityCards);

    // Burn one card
    if (deck.isNotEmpty) deck.removeAt(0);

    // Deal 3 community cards
    for (int i = 0; i < 3 && deck.isNotEmpty; i++) {
      communityCards.add(deck.removeAt(0));
    }

    _gameState = _gameState.copyWith(
      deck: deck,
      communityCards: communityCards,
    );
  }

  void _dealTurn() {
    List<Card> deck = List.from(_gameState.deck);
    List<Card> communityCards = List.from(_gameState.communityCards);

    // Burn one card
    if (deck.isNotEmpty) deck.removeAt(0);

    // Deal 1 community card
    if (deck.isNotEmpty) {
      communityCards.add(deck.removeAt(0));
    }

    _gameState = _gameState.copyWith(
      deck: deck,
      communityCards: communityCards,
    );
  }

  void _dealRiver() {
    List<Card> deck = List.from(_gameState.deck);
    List<Card> communityCards = List.from(_gameState.communityCards);

    // Burn one card
    if (deck.isNotEmpty) deck.removeAt(0);

    // Deal 1 community card
    if (deck.isNotEmpty) {
      communityCards.add(deck.removeAt(0));
    }

    _gameState = _gameState.copyWith(
      deck: deck,
      communityCards: communityCards,
    );
  }

  Future<void> _showdown() async {
    List<Player> winners = PokerHandEvaluator.rankPlayers(
        _gameState.players, _gameState.communityCards);

    if (winners.isNotEmpty) {
      // Award pot to winner(s)
      int potPerWinner = _gameState.pot ~/ winners.length;
      for (Player winner in winners) {
        winner.chips += potPerWinner;
      }

      _gameState = _gameState.copyWith(
        phase: GamePhase.showdown,
        winner: winners.first,
        pot: 0,
      );
    }
  }

  Future<void> processBotActions() async {
    while (_gameState.currentPlayer.type == PlayerType.bot &&
        _gameState.currentPlayer.canAct &&
        _gameState.phase != GamePhase.showdown) {
      Player bot = _gameState.currentPlayer;
      PokerAI? ai = _botAIs[bot.id];

      if (ai != null) {
        // Small delay to simulate thinking
        await Future.delayed(
            Duration(milliseconds: 500 + _random.nextInt(1000)));

        PlayerAction action = ai.decideAction(bot, _gameState);
        int? betAmount;

        if (action == PlayerAction.bet || action == PlayerAction.raise) {
          betAmount = ai.decideBetAmount(bot, _gameState);
        }

        await processPlayerAction(action, betAmount);
      } else {
        // Fallback if no AI
        await processPlayerAction(PlayerAction.fold);
      }
    }
  }

  void startNextHand() {
    // Move dealer button
    _gameState = _gameState.copyWith(
      dealerIndex: (_gameState.dealerIndex + 1) % _gameState.players.length,
      handNumber: _gameState.handNumber + 1,
      gameOver: false,
      winner: null,
    );

    startNewHand();
  }

  bool isGameOver() {
    int playersWithChips = _gameState.players.where((p) => p.chips > 0).length;
    return playersWithChips <= 1;
  }

  Player? getWinner() {
    List<Player> playersWithChips =
        _gameState.players.where((p) => p.chips > 0).toList();
    return playersWithChips.length == 1 ? playersWithChips.first : null;
  }

  String getGameStatusMessage() {
    if (_gameState.phase == GamePhase.showdown && _gameState.winner != null) {
      return '${_gameState.winner!.name} wins the hand!';
    }

    if (isGameOver()) {
      Player? winner = getWinner();
      return winner != null ? '${winner.name} wins the game!' : 'Game Over';
    }

    if (_gameState.currentPlayer.type == PlayerType.human) {
      return 'Your turn - choose an action';
    } else {
      return '${_gameState.currentPlayer.name} is thinking...';
    }
  }

  List<PlayerAction> getAvailableActionsForHuman() {
    if (_gameState.currentPlayer.type != PlayerType.human) return [];

    List<PlayerAction> actions = [];
    Player player = _gameState.currentPlayer;

    if (!player.canAct) return actions;

    actions.add(PlayerAction.fold);

    int callAmount = _gameState.currentBet - player.currentBet;

    if (callAmount == 0) {
      actions.add(PlayerAction.check);
      if (player.chips > 0) {
        actions.add(PlayerAction.bet);
      }
    } else {
      if (callAmount < player.chips) {
        actions.add(PlayerAction.call);
        actions.add(PlayerAction.raise);
      } else if (callAmount == player.chips) {
        actions.add(PlayerAction.allIn);
      } else if (player.chips > 0) {
        actions.add(PlayerAction.allIn);
      }
    }

    return actions;
  }

  static PokerGame? withPlayers(List<Player> list,
      {required int smallBlind, required int bigBlind}) {}
}
