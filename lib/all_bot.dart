import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'poker_models.dart';
import 'poker_hand_evaluator.dart';
import 'poker_ai.dart';
import 'complete_poker_game.dart';

class AllBotPage extends StatefulWidget {
  const AllBotPage({super.key});

  @override
  State<AllBotPage> createState() => _AllBotPageState();
}

class _AllBotPageState extends State<AllBotPage> with TickerProviderStateMixin {
  PokerGame? _pokerGame;
  bool isLoading = true;
  String? error;
  Timer? _botActionTimer;
  late AnimationController _cardAnimationController;
  late AnimationController _chipAnimationController;
  bool _showWinnerDialog = false;

  @override
  void initState() {
    super.initState();
    _cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _chipAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _initializePokerGame();
  }

  @override
  void dispose() {
    _botActionTimer?.cancel();
    _cardAnimationController.dispose();
    _chipAnimationController.dispose();
    super.dispose();
  }

  Future<void> _initializePokerGame() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/poker_game_config.json');
      final Map<String, dynamic> pokerData = jsonDecode(jsonString);
      final GameConfig config = GameConfig.fromJson(pokerData);

      _pokerGame = PokerGame(config);
      _pokerGame!.startNewHand();

      setState(() {
        isLoading = false;
      });

      _cardAnimationController.forward();
      _processBotActions();
    } catch (e) {
      setState(() {
        error = 'Error initializing poker game: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _processBotActions() async {
    if (_pokerGame == null) return;

    await _pokerGame!.processBotActions();

    if (_pokerGame!.gameState.phase == GamePhase.showdown) {
      _showHandResult();
    } else if (_pokerGame!.isGameOver()) {
      _showGameOverDialog();
    }

    setState(() {});
  }

  void _showHandResult() {
    if (_pokerGame!.gameState.winner != null && !_showWinnerDialog) {
      _showWinnerDialog = true;
      _chipAnimationController.forward().then((_) {
        _chipAnimationController.reset();
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            _showWinnerDialog = false;
            if (!_pokerGame!.isGameOver()) {
              _startNextHand();
            }
          }
        });
      });
    }
  }

  void _showGameOverDialog() {
    Player? winner = _pokerGame!.getWinner();

    // Show the game over dialog after a 5-second delay
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text(
                'Game Over!',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
              content: Text(
                winner != null
                    ? '🎉 ${winner.name} wins the game!\n\nFinal chips: ${winner.chips}'
                    : 'Game ended in a draw',
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _restartGame();
                  },
                  child: const Text('Play Again',
                      style: TextStyle(color: Colors.blue)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  child:
                      const Text('Exit', style: TextStyle(color: Colors.red)),
                ),
              ],
            );
          },
        );
      }
    });
  }

  void _restartGame() async {
    setState(() {
      isLoading = true;
    });
    await _initializePokerGame();
  }

  void _startNextHand() {
    _pokerGame!.startNextHand();
    _cardAnimationController.reset();
    _cardAnimationController.forward();
    _processBotActions();
    setState(() {});
  }

  Future<void> _handlePlayerAction(PlayerAction action,
      [int? betAmount]) async {
    if (_pokerGame == null) return;

    bool success = await _pokerGame!.processPlayerAction(action, betAmount);
    if (success) {
      setState(() {});
      _processBotActions();
    }
  }

  void _showBetDialog() {
    if (_pokerGame == null) return;

    Player humanPlayer = _pokerGame!.gameState.currentPlayer;
    int maxBet = humanPlayer.chips;
    int minBet = _pokerGame!.gameState.bigBlind;
    int callAmount = _pokerGame!.gameState.currentBet - humanPlayer.currentBet;

    if (callAmount > 0) {
      minBet = callAmount + _pokerGame!.gameState.bigBlind;
    }

    TextEditingController betController =
        TextEditingController(text: minBet.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text(
            callAmount > 0 ? 'Raise Amount' : 'Bet Amount',
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: betController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                  hintText: 'Min: $minBet, Max: $maxBet',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 11),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildQuickBetButton('Min', minBet, betController),
                  _buildQuickBetButton(
                      'Pot', _pokerGame!.gameState.pot, betController),
                  _buildQuickBetButton('All-In', maxBet, betController),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () {
                int betAmount = int.tryParse(betController.text) ?? 0;
                if (betAmount >= minBet && betAmount <= maxBet) {
                  Navigator.of(context).pop();
                  PlayerAction action =
                      callAmount > 0 ? PlayerAction.raise : PlayerAction.bet;
                  _handlePlayerAction(action, betAmount);
                }
              },
              child:
                  const Text('Confirm', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickBetButton(
      String label, int amount, TextEditingController controller) {
    return ElevatedButton(
      onPressed: () => controller.text = amount.toString(),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[700],
        foregroundColor: Colors.white,
        minimumSize: const Size(50, 28),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.blue),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Poker Game'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  error!,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _restartGame,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D4A2D), // Poker table green
      appBar: AppBar(
        title: Text(
          'Texas Hold\'em - Hand ${_pokerGame!.gameState.handNumber}',
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildPokerTable(),
    );
  }

  Widget _buildPokerTable() {
    return Stack(
      children: [
        // Background table
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              colors: [
                const Color(0xFF0F5132),
                const Color(0xFF0D4A2D),
              ],
            ),
          ),
        ),

        // Main game content
        SafeArea(
          child: Column(
            children: [
              // Game status and pot
              _buildGameStatus(),

              // Players arrangement
              Expanded(
                child: Stack(
                  children: [
                    // Community cards in center
                    _buildCommunityCards(),

                    // Players positioned around the table
                    ..._buildPlayersAroundTable(),

                    // Winner announcement
                    if (_showWinnerDialog) _buildWinnerAnnouncement(),
                  ],
                ),
              ),

              // Human player actions
              if (_pokerGame!.gameState.currentPlayer.type ==
                      PlayerType.human &&
                  _pokerGame!.gameState.currentPlayer.canAct)
                _buildActionButtons(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGameStatus() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatusItem(
              'Pot', '\$${_pokerGame!.gameState.pot}', Colors.yellow),
          _buildStatusItem('Phase', _getPhaseDisplayName(), Colors.white),
          _buildStatusItem('Current Bet',
              '\$${_pokerGame!.gameState.currentBet}', Colors.red),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 10)),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _getPhaseDisplayName() {
    switch (_pokerGame!.gameState.phase) {
      case GamePhase.preFlop:
        return 'Pre-Flop';
      case GamePhase.flop:
        return 'Flop';
      case GamePhase.turn:
        return 'Turn';
      case GamePhase.river:
        return 'River';
      case GamePhase.showdown:
        return 'Showdown';
    }
  }

  Widget _buildCommunityCards() {
    return Center(
      child: AnimatedBuilder(
        animation: _cardAnimationController,
        builder: (context, child) {
          return Transform.scale(
            scale: 0.7 + (0.3 * _cardAnimationController.value),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.yellow, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ..._pokerGame!.gameState.communityCards.map(
                    (card) => _buildCard(card, size: 45),
                  ),
                  // Placeholder cards for cards not yet dealt
                  ...List.generate(
                    5 - _pokerGame!.gameState.communityCards.length,
                    (index) => _buildPlaceholderCard(size: 45),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildPlayersAroundTable() {
    List<Widget> playerWidgets = [];
    List<Player> players = _pokerGame!.gameState.players;

    for (int i = 0; i < players.length; i++) {
      playerWidgets.add(_buildPlayerPosition(players[i], i));
    }

    return playerWidgets;
  }

  Widget _buildPlayerPosition(Player player, int index) {
    // Position players around the table
    Alignment alignment;
    EdgeInsets margin;

    switch (index) {
      case 0: // Bottom (Human)
        alignment = Alignment.bottomCenter;
        margin = const EdgeInsets.only(bottom: 16);
        break;
      case 1: // Left
        alignment = Alignment.centerLeft;
        margin = const EdgeInsets.only(left: 8);
        break;
      case 2: // Top
        alignment = Alignment.topCenter;
        margin = const EdgeInsets.only(top: 16);
        break;
      case 3: // Right
        alignment = Alignment.centerRight;
        margin = const EdgeInsets.only(right: 8);
        break;
      default:
        alignment = Alignment.center;
        margin = EdgeInsets.zero;
    }

    return Align(
      alignment: alignment,
      child: Container(
        margin: margin,
        child: _buildPlayerCard(player, index),
      ),
    );
  }

  Widget _buildPlayerCard(Player player, int index) {
    bool isCurrentPlayer = _pokerGame!.gameState.currentPlayerIndex == index;
    bool isHuman = player.type == PlayerType.human;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxWidth: 120),
      decoration: BoxDecoration(
        color: isCurrentPlayer ? Colors.blue.withOpacity(0.3) : Colors.black54,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrentPlayer ? Colors.blue : Colors.grey,
          width: isCurrentPlayer ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Player name and status
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isHuman ? Icons.person : Icons.smart_toy,
                color: isHuman ? Colors.green : Colors.orange,
                size: 12,
              ),
              const SizedBox(width: 2),
              Flexible(
                child: Text(
                  player.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight:
                        isCurrentPlayer ? FontWeight.bold : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          // Dealer/Blind indicators
          if (player.isDealer || player.isSmallBlind || player.isBigBlind)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (player.isDealer) _buildChip('D', Colors.white),
                  if (player.isSmallBlind) _buildChip('SB', Colors.blue),
                  if (player.isBigBlind) _buildChip('BB', Colors.red),
                ],
              ),
            ),

          const SizedBox(height: 4),

          // Player cards (show for human, hide for bots unless showdown)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isHuman || _pokerGame!.gameState.phase == GamePhase.showdown)
                ...player.holeCards.map((card) => _buildCard(card, size: 28))
              else ...[_buildBackCard(size: 28), _buildBackCard(size: 28)],
            ],
          ),

          const SizedBox(height: 4),

          // Chips and bet info
          Column(
            children: [
              Text(
                'Chips: \$${player.chips}',
                style: const TextStyle(color: Colors.white, fontSize: 9),
              ),
              if (player.currentBet > 0)
                Text(
                  'Bet: \$${player.currentBet}',
                  style: const TextStyle(color: Colors.yellow, fontSize: 9),
                ),
              if (player.lastAction != null)
                Text(
                  _getActionDisplayName(player.lastAction!),
                  style: TextStyle(
                    color: _getActionColor(player.lastAction!),
                    fontSize: 8,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),

          // Player status indicators
          if (player.hasFolded)
            const Text('FOLDED',
                style: TextStyle(color: Colors.red, fontSize: 8))
          else if (player.isAllIn)
            const Text('ALL-IN',
                style: TextStyle(color: Colors.orange, fontSize: 8)),
        ],
      ),
    );
  }

  Widget _buildChip(String text, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 6,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getActionDisplayName(PlayerAction action) {
    switch (action) {
      case PlayerAction.fold:
        return 'Fold';
      case PlayerAction.check:
        return 'Check';
      case PlayerAction.call:
        return 'Call';
      case PlayerAction.bet:
        return 'Bet';
      case PlayerAction.raise:
        return 'Raise';
      case PlayerAction.allIn:
        return 'All-In';
    }
  }

  Color _getActionColor(PlayerAction action) {
    switch (action) {
      case PlayerAction.fold:
        return Colors.red;
      case PlayerAction.check:
        return Colors.grey;
      case PlayerAction.call:
        return Colors.blue;
      case PlayerAction.bet:
      case PlayerAction.raise:
        return Colors.green;
      case PlayerAction.allIn:
        return Colors.orange;
    }
  }

  Widget _buildCard(card, {double size = 40}) {
    Color cardColor = (card.suit == Suit.hearts || card.suit == Suit.diamonds)
        ? Colors.red
        : Colors.black;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      width: size,
      height: size * 1.4,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            card.displayName,
            style: TextStyle(
              color: cardColor,
              fontSize: size * 0.22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard({double size = 40}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      width: size,
      height: size * 1.4,
      decoration: BoxDecoration(
        color: Colors.blue[900],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey),
      ),
      child: Center(
        child: Icon(
          Icons.casino,
          color: Colors.white,
          size: size * 0.3,
        ),
      ),
    );
  }

  Widget _buildPlaceholderCard({double size = 40}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      width: size,
      height: size * 1.4,
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[600]!),
      ),
    );
  }

  Widget _buildWinnerAnnouncement() {
    return Positioned(
      top: 80,
      left: 20,
      right: 20,
      child: AnimatedBuilder(
        animation: _chipAnimationController,
        builder: (context, child) {
          var gold = Colors.amber;
          var gold2 = Colors.amber;
          var gold3 = Colors.amber;
          return Transform.scale(
            scale: _chipAnimationController.value,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.9),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: gold3, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.celebration, color: gold2, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    '🎉 ${_pokerGame!.gameState.winner!.name} Wins! 🎉',
                    style: TextStyle(
                      color: gold,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pot: \${_pokerGame!.gameState.pot}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButtons() {
    List<PlayerAction> availableActions =
        _pokerGame!.getAvailableActionsForHuman();

    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              _pokerGame!.getGameStatusMessage(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: availableActions.map((action) {
              return _buildActionButton(action);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(PlayerAction action) {
    String label = _getActionDisplayName(action);
    Color color = _getActionColor(action);

    // Add bet amount info for call actions
    if (action == PlayerAction.call) {
      int callAmount = _pokerGame!.gameState.currentBet -
          _pokerGame!.gameState.currentPlayer.currentBet;
      label += ' (\$${callAmount})';
    }

    return ElevatedButton(
      onPressed: () {
        if (action == PlayerAction.bet || action == PlayerAction.raise) {
          _showBetDialog();
        } else {
          _handlePlayerAction(action);
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(70, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
