import 'dart:math';
import 'poker_models.dart';
import 'poker_hand_evaluator.dart';

enum BotPersonality { tight, loose, aggressive, passive, balanced }

class PokerAI {
  final Random _random = Random();
  final BotPersonality personality;

  PokerAI(this.personality);

  PlayerAction decideAction(Player bot, GameState gameState) {
    // Get available actions
    List<PlayerAction> availableActions = _getAvailableActions(bot, gameState);

    if (availableActions.isEmpty) {
      return PlayerAction.fold;
    }

    // Calculate hand strength
    double handStrength = _calculateHandStrength(bot, gameState);

    // Calculate pot odds
    double potOdds = _calculatePotOdds(bot, gameState);

    // Get position factor (early/middle/late position)
    double positionFactor = _getPositionFactor(bot, gameState);

    // Apply personality modifiers
    double aggression = _getAggressionLevel();
    double tightness = _getTightnessLevel();

    // Make decision based on factors
    return _makeDecision(availableActions, handStrength, potOdds,
        positionFactor, aggression, tightness, gameState, bot);
  }

  int decideBetAmount(Player bot, GameState gameState) {
    double handStrength = _calculateHandStrength(bot, gameState);
    int maxBet = bot.chips;
    int currentBet = gameState.currentBet - bot.currentBet;
    int pot = gameState.pot;

    // Base bet sizing on hand strength and pot size
    double betRatio;

    if (handStrength > 0.8) {
      // Very strong hand - bet big
      betRatio = 0.7 + _random.nextDouble() * 0.3; // 70-100% of pot
    } else if (handStrength > 0.6) {
      // Good hand - moderate bet
      betRatio = 0.4 + _random.nextDouble() * 0.3; // 40-70% of pot
    } else if (handStrength > 0.4) {
      // Decent hand - small bet or call
      betRatio = 0.2 + _random.nextDouble() * 0.2; // 20-40% of pot
    } else {
      // Weak hand - minimal bet
      betRatio = 0.1 + _random.nextDouble() * 0.1; // 10-20% of pot
    }

    // Apply personality modifiers
    switch (personality) {
      case BotPersonality.aggressive:
        betRatio *= 1.5;
        break;
      case BotPersonality.tight:
        betRatio *= 0.7;
        break;
      case BotPersonality.loose:
        betRatio *= 1.2;
        break;
      case BotPersonality.passive:
        betRatio *= 0.8;
        break;
      case BotPersonality.balanced:
        // No modifier
        break;
    }

    int betAmount = (pot * betRatio).round();

    // Ensure bet is within valid range
    betAmount = betAmount.clamp(gameState.bigBlind, maxBet);

    // For raises, ensure we're raising above current bet
    if (currentBet > 0 && betAmount <= currentBet * 2) {
      betAmount = (currentBet * 2.5)
          .round()
          .clamp(currentBet + gameState.bigBlind, maxBet);
    }

    return betAmount;
  }

  List<PlayerAction> _getAvailableActions(Player bot, GameState gameState) {
    List<PlayerAction> actions = [];

    if (bot.hasFolded || bot.isAllIn) return actions;

    // Can always fold
    actions.add(PlayerAction.fold);

    int callAmount = gameState.currentBet - bot.currentBet;

    if (callAmount == 0) {
      // No one has bet, can check
      actions.add(PlayerAction.check);
      // Can also bet
      if (bot.chips > 0) {
        actions.add(PlayerAction.bet);
      }
    } else {
      // Someone has bet
      if (callAmount < bot.chips) {
        actions.add(PlayerAction.call);
        actions.add(PlayerAction.raise);
      } else if (callAmount == bot.chips) {
        actions.add(PlayerAction.allIn);
      }
      // If call amount > chips, can only fold or go all-in
      if (callAmount >= bot.chips && bot.chips > 0) {
        actions.add(PlayerAction.allIn);
      }
    }

    return actions;
  }

  double _calculateHandStrength(Player bot, GameState gameState) {
    if (bot.holeCards.length < 2) return 0.0;

    return PokerHandEvaluator.getHandStrength(
        bot.holeCards, gameState.communityCards);
  }

  double _calculatePotOdds(Player bot, GameState gameState) {
    int callAmount = gameState.currentBet - bot.currentBet;
    if (callAmount <= 0) return 1.0; // No cost to continue

    double potOdds = gameState.pot / (gameState.pot + callAmount);
    return potOdds;
  }

  double _getPositionFactor(Player bot, GameState gameState) {
    int playerIndex = gameState.players.indexOf(bot);
    int dealerIndex = gameState.dealerIndex;
    int totalPlayers = gameState.players.length;

    // Calculate position relative to dealer
    int positionFromDealer = (playerIndex - dealerIndex) % totalPlayers;

    // Early position: 0.3, Middle: 0.6, Late: 0.9
    return (positionFromDealer / (totalPlayers - 1)) * 0.6 + 0.3;
  }

  double _getAggressionLevel() {
    switch (personality) {
      case BotPersonality.aggressive:
        return 0.8 + _random.nextDouble() * 0.2; // 0.8-1.0
      case BotPersonality.passive:
        return 0.1 + _random.nextDouble() * 0.3; // 0.1-0.4
      case BotPersonality.tight:
        return 0.3 + _random.nextDouble() * 0.3; // 0.3-0.6
      case BotPersonality.loose:
        return 0.5 + _random.nextDouble() * 0.4; // 0.5-0.9
      case BotPersonality.balanced:
        return 0.4 + _random.nextDouble() * 0.4; // 0.4-0.8
    }
  }

  double _getTightnessLevel() {
    switch (personality) {
      case BotPersonality.tight:
        return 0.8 + _random.nextDouble() * 0.2; // 0.8-1.0
      case BotPersonality.loose:
        return 0.1 + _random.nextDouble() * 0.3; // 0.1-0.4
      case BotPersonality.aggressive:
        return 0.4 + _random.nextDouble() * 0.3; // 0.4-0.7
      case BotPersonality.passive:
        return 0.6 + _random.nextDouble() * 0.3; // 0.6-0.9
      case BotPersonality.balanced:
        return 0.4 + _random.nextDouble() * 0.4; // 0.4-0.8
    }
  }

  PlayerAction _makeDecision(
    List<PlayerAction> availableActions,
    double handStrength,
    double potOdds,
    double positionFactor,
    double aggression,
    double tightness,
    GameState gameState,
    Player bot,
  ) {
    // Calculate decision score
    double decisionScore = handStrength * 0.5 +
        potOdds * 0.2 +
        positionFactor * 0.15 +
        aggression * 0.1 +
        (1 - tightness) * 0.05;

    // Add some randomness
    decisionScore += (_random.nextDouble() - 0.5) * 0.2;
    decisionScore = decisionScore.clamp(0.0, 1.0);

    // Special case handling based on game phase
    if (gameState.phase == GamePhase.preFlop) {
      decisionScore = _adjustPreFlopDecision(decisionScore, bot.holeCards);
    }

    // Make decision based on score and available actions
    if (decisionScore < 0.2) {
      // Very weak - fold unless we can check
      if (availableActions.contains(PlayerAction.check)) {
        return PlayerAction.check;
      }
      return PlayerAction.fold;
    } else if (decisionScore < 0.4) {
      // Weak - check/call
      if (availableActions.contains(PlayerAction.check)) {
        return PlayerAction.check;
      }
      if (availableActions.contains(PlayerAction.call)) {
        // Only call if pot odds are good
        if (potOdds > 0.3 || handStrength > 0.3) {
          return PlayerAction.call;
        }
      }
      return PlayerAction.fold;
    } else if (decisionScore < 0.6) {
      // Medium - call/small bet
      if (availableActions.contains(PlayerAction.call)) {
        return PlayerAction.call;
      }
      if (availableActions.contains(PlayerAction.bet)) {
        return PlayerAction.bet;
      }
      if (availableActions.contains(PlayerAction.check)) {
        return PlayerAction.check;
      }
    } else if (decisionScore < 0.8) {
      // Strong - bet/raise
      if (availableActions.contains(PlayerAction.raise)) {
        return PlayerAction.raise;
      }
      if (availableActions.contains(PlayerAction.bet)) {
        return PlayerAction.bet;
      }
      if (availableActions.contains(PlayerAction.call)) {
        return PlayerAction.call;
      }
    } else {
      // Very strong - aggressive play
      if (availableActions.contains(PlayerAction.raise)) {
        return PlayerAction.raise;
      }
      if (availableActions.contains(PlayerAction.bet)) {
        return PlayerAction.bet;
      }
      if (availableActions.contains(PlayerAction.allIn) && handStrength > 0.9) {
        return PlayerAction.allIn;
      }
      if (availableActions.contains(PlayerAction.call)) {
        return PlayerAction.call;
      }
    }

    // Fallback
    if (availableActions.contains(PlayerAction.check)) {
      return PlayerAction.check;
    }
    return availableActions.first;
  }

  double _adjustPreFlopDecision(double baseScore, List<Card> holeCards) {
    if (holeCards.length < 2) return baseScore;

    Card card1 = holeCards[0];
    Card card2 = holeCards[1];

    // Premium pairs
    if (card1.rank == card2.rank) {
      if (card1.rank.index >= Rank.jack.index) {
        // JJ, QQ, KK, AA
        return (baseScore + 0.4).clamp(0.0, 1.0);
      } else if (card1.rank.index >= Rank.seven.index) {
        // 77-TT
        return (baseScore + 0.2).clamp(0.0, 1.0);
      }
    }

    // High cards
    if (card1.rank.index >= Rank.ten.index &&
        card2.rank.index >= Rank.ten.index) {
      return (baseScore + 0.3).clamp(0.0, 1.0);
    }

    // Suited connectors
    if (card1.suit == card2.suit &&
        (card1.rank.index - card2.rank.index).abs() <= 2) {
      return (baseScore + 0.1).clamp(0.0, 1.0);
    }

    return baseScore;
  }

  static BotPersonality getPersonalityForBot(int botId) {
    switch (botId % 3) {
      case 0:
        return BotPersonality.tight;
      case 1:
        return BotPersonality.aggressive;
      case 2:
        return BotPersonality.balanced;
      default:
        return BotPersonality.balanced;
    }
  }

  String getPersonalityDescription() {
    switch (personality) {
      case BotPersonality.tight:
        return "Plays few hands but plays them aggressively";
      case BotPersonality.loose:
        return "Plays many hands, likes to see flops";
      case BotPersonality.aggressive:
        return "Bets and raises frequently, applies pressure";
      case BotPersonality.passive:
        return "Prefers to call and check, rarely bluffs";
      case BotPersonality.balanced:
        return "Adapts play style based on situation";
    }
  }
}
