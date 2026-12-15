import 'dart:math' as math;

import '../models/difficulty.dart';
import '../models/dp_explanation.dart';
import 'dp_solver.dart';

/// Bilgisayar hamle sonucu.
class AiDecision {
  const AiDecision({
    required this.side,
    this.explanation,
  });

  final ChestSide side;
  final DpExplanation? explanation;
}

/// Üç rakip stratejisini (Kolay, Orta, Zor) uygulayan karar verici.
class AiOpponent {
  AiOpponent({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;

  AiDecision chooseMove({
    required Difficulty difficulty,
    required List<int> chests,
    required int leftIndex,
    required int rightIndex,
    DpSolver? dpSolver,
    int priorScoreDiff = 0,
  }) {
    if (leftIndex < 0 || rightIndex >= chests.length || leftIndex > rightIndex) {
      throw RangeError('Geçersiz sandık aralığı [$leftIndex, $rightIndex].');
    }

    if (leftIndex == rightIndex && difficulty != Difficulty.hard) {
      return const AiDecision(side: ChestSide.left);
    }

    switch (difficulty) {
      case Difficulty.easy:
        final pickLeft = _random.nextBool();
        return AiDecision(side: pickLeft ? ChestSide.left : ChestSide.right);

      case Difficulty.medium:
        final leftVal = chests[leftIndex];
        final rightVal = chests[rightIndex];
        return AiDecision(
          side: leftVal >= rightVal ? ChestSide.left : ChestSide.right,
        );

      case Difficulty.hard:
        final solver = dpSolver ?? DpSolver(chests);
        final explanation = solver.explainMove(
          leftIndex,
          rightIndex,
          priorScoreDiff: priorScoreDiff,
        );
        return AiDecision(
          side: explanation.chosenSide,
          explanation: explanation,
        );
    }
  }
}
