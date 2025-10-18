import 'poker_models.dart';

class PokerHandEvaluator {
  static Hand evaluateHand(List<Card> playerCards, List<Card> communityCards) {
    List<Card> allCards = [...playerCards, ...communityCards];

    if (allCards.length < 5) {
      throw ArgumentError('Need at least 5 cards to evaluate a hand');
    }

    // Generate all possible 5-card combinations
    List<List<Card>> combinations = _generateCombinations(allCards, 5);

    Hand? bestHand;

    for (List<Card> combo in combinations) {
      Hand hand = _evaluateFiveCards(combo);
      if (bestHand == null || hand.compareTo(bestHand) < 0) {
        bestHand = hand;
      }
    }

    return bestHand!;
  }

  static List<List<Card>> _generateCombinations(List<Card> cards, int r) {
    List<List<Card>> combinations = [];

    void backtrack(int start, List<Card> current) {
      if (current.length == r) {
        combinations.add(List.from(current));
        return;
      }

      for (int i = start; i < cards.length; i++) {
        current.add(cards[i]);
        backtrack(i + 1, current);
        current.removeLast();
      }
    }

    backtrack(0, []);
    return combinations;
  }

  static Hand _evaluateFiveCards(List<Card> cards) {
    if (cards.length != 5) {
      throw ArgumentError('Must evaluate exactly 5 cards');
    }

    // Sort cards by rank (descending)
    List<Card> sortedCards = List.from(cards);
    sortedCards.sort((a, b) => b.rank.index.compareTo(a.rank.index));

    // Check for flush
    bool isFlush = _isFlush(sortedCards);

    // Check for straight
    List<int>? straightValues = _getStraightValues(sortedCards);
    bool isStraight = straightValues != null;

    // Get rank counts
    Map<Rank, int> rankCounts = {};
    for (Card card in sortedCards) {
      rankCounts[card.rank] = (rankCounts[card.rank] ?? 0) + 1;
    }

    // Sort ranks by count (descending), then by rank value (descending)
    List<MapEntry<Rank, int>> sortedRanks = rankCounts.entries.toList();
    sortedRanks.sort((a, b) {
      int countCompare = b.value.compareTo(a.value);
      if (countCompare != 0) return countCompare;
      return b.key.index.compareTo(a.key.index);
    });

    // Determine hand type
    List<int> counts = sortedRanks.map((e) => e.value).toList();
    List<int> values = sortedRanks.map((e) => e.key.index + 2).toList();

    if (isStraight && isFlush) {
      if (straightValues![0] == 14) {
        // Ace high straight flush
        return Hand(sortedCards, HandRank.royalFlush, [14]);
      } else {
        return Hand(sortedCards, HandRank.straightFlush, straightValues);
      }
    }

    if (counts[0] == 4) {
      return Hand(sortedCards, HandRank.fourOfAKind, [values[0], values[1]]);
    }

    if (counts[0] == 3 && counts[1] == 2) {
      return Hand(sortedCards, HandRank.fullHouse, [values[0], values[1]]);
    }

    if (isFlush) {
      return Hand(sortedCards, HandRank.flush,
          sortedCards.map((c) => c.rank.index + 2).toList());
    }

    if (isStraight) {
      return Hand(sortedCards, HandRank.straight, straightValues);
    }

    if (counts[0] == 3) {
      return Hand(sortedCards, HandRank.threeOfAKind, values);
    }

    if (counts[0] == 2 && counts[1] == 2) {
      return Hand(sortedCards, HandRank.twoPair, values);
    }

    if (counts[0] == 2) {
      return Hand(sortedCards, HandRank.onePair, values);
    }

    return Hand(sortedCards, HandRank.highCard, values);
  }

  static bool _isFlush(List<Card> cards) {
    Suit firstSuit = cards[0].suit;
    return cards.every((card) => card.suit == firstSuit);
  }

  static List<int>? _getStraightValues(List<Card> cards) {
    List<int> values = cards.map((c) => c.rank.index + 2).toList();
    values.sort((a, b) => b.compareTo(a)); // Sort descending

    // Check for regular straight
    bool isStraight = true;
    for (int i = 1; i < values.length; i++) {
      if (values[i - 1] - values[i] != 1) {
        isStraight = false;
        break;
      }
    }

    if (isStraight) {
      return [values[0]]; // Return high card of straight
    }

    // Check for A-2-3-4-5 straight (wheel)
    if (values.contains(14) &&
        values.contains(2) &&
        values.contains(3) &&
        values.contains(4) &&
        values.contains(5)) {
      return [5]; // In wheel, 5 is the high card
    }

    return null;
  }

  static String getHandDescription(Hand hand) {
    switch (hand.rank) {
      case HandRank.royalFlush:
        return 'Royal Flush';
      case HandRank.straightFlush:
        return 'Straight Flush (${_getCardName(hand.values[0])} high)';
      case HandRank.fourOfAKind:
        return 'Four of a Kind (${_getCardName(hand.values[0])}s)';
      case HandRank.fullHouse:
        return 'Full House (${_getCardName(hand.values[0])}s over ${_getCardName(hand.values[1])}s)';
      case HandRank.flush:
        return 'Flush (${_getCardName(hand.values[0])} high)';
      case HandRank.straight:
        return 'Straight (${_getCardName(hand.values[0])} high)';
      case HandRank.threeOfAKind:
        return 'Three of a Kind (${_getCardName(hand.values[0])}s)';
      case HandRank.twoPair:
        return 'Two Pair (${_getCardName(hand.values[0])}s and ${_getCardName(hand.values[1])}s)';
      case HandRank.onePair:
        return 'One Pair (${_getCardName(hand.values[0])}s)';
      case HandRank.highCard:
        return 'High Card (${_getCardName(hand.values[0])})';
    }
  }

  static String _getCardName(int value) {
    switch (value) {
      case 14:
        return 'Ace';
      case 13:
        return 'King';
      case 12:
        return 'Queen';
      case 11:
        return 'Jack';
      default:
        return value.toString();
    }
  }

  static double getHandStrength(
      List<Card> playerCards, List<Card> communityCards) {
    try {
      Hand hand = evaluateHand(playerCards, communityCards);

      // Base strength based on hand rank (0.0 to 1.0)
      double baseStrength = (9 - hand.rank.index) / 9.0;

      // Adjust based on specific values within the rank
      double adjustment = 0.0;
      if (hand.values.isNotEmpty) {
        // Use the primary value to adjust within the rank
        double valueStrength =
            (hand.values[0] - 2) / 12.0; // 2-14 normalized to 0-1
        adjustment = valueStrength * 0.1; // Up to 10% adjustment within rank
      }

      return (baseStrength + adjustment).clamp(0.0, 1.0);
    } catch (e) {
      // If we can't evaluate (not enough cards), return based on hole cards only
      if (playerCards.length >= 2) {
        return _getHoleCardStrength(playerCards);
      }
      return 0.0;
    }
  }

  static double _getHoleCardStrength(List<Card> holeCards) {
    if (holeCards.length < 2) return 0.0;

    Card card1 = holeCards[0];
    Card card2 = holeCards[1];

    double strength = 0.0;

    // Pocket pairs are strong
    if (card1.rank == card2.rank) {
      strength = 0.6 + (card1.rank.index / 12.0) * 0.3; // 0.6-0.9
    }
    // High cards
    else {
      double highCard = ((card1.rank.index + card2.rank.index) / 2.0) / 12.0;
      strength = 0.2 + highCard * 0.4; // 0.2-0.6

      // Suited cards get bonus
      if (card1.suit == card2.suit) {
        strength += 0.1;
      }

      // Connected cards get small bonus
      if ((card1.rank.index - card2.rank.index).abs() == 1) {
        strength += 0.05;
      }
    }

    return strength.clamp(0.0, 1.0);
  }

  static List<Player> rankPlayers(
      List<Player> players, List<Card> communityCards) {
    List<Player> activePlayers = players.where((p) => !p.hasFolded).toList();

    // Evaluate each player's hand
    Map<Player, Hand> playerHands = {};
    for (Player player in activePlayers) {
      if (player.holeCards.length >= 2) {
        playerHands[player] = evaluateHand(player.holeCards, communityCards);
      }
    }

    // Sort players by hand strength (best first)
    activePlayers.sort((a, b) {
      Hand? handA = playerHands[a];
      Hand? handB = playerHands[b];

      if (handA == null && handB == null) return 0;
      if (handA == null) return 1;
      if (handB == null) return -1;

      return handA.compareTo(handB);
    });

    return activePlayers;
  }
}
