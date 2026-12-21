import 'dart:math' as math;

import '../models/dp_aciklamasi.dart';
import '../models/zorluk_modu.dart';
import 'dinamik_programlama_cozucu.dart';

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
  AiOpponent({math.Random? random})
      : _rastgeleUretec = random ?? math.Random();

  final math.Random _rastgeleUretec;

  AiDecision chooseMove({
    required Difficulty difficulty,
    required List<int> chests,
    required int leftIndex,
    required int rightIndex,
    DpSolver? dpSolver,
    int priorScoreDiff = 0,
  }) {
    if (leftIndex < 0 ||
        rightIndex >= chests.length ||
        leftIndex > rightIndex) {
      throw RangeError('Geçersiz sandık aralığı [$leftIndex, $rightIndex].');
    }

    if (leftIndex == rightIndex && difficulty != Difficulty.hard) {
      return const AiDecision(side: ChestSide.left);
    }

    switch (difficulty) {
      case Difficulty.easy:
        // Kolay mod: sol veya sağ ucu eşit olasılıkla (%50 - %50) seç.
        final solUcuMuSecsin = _rastgeleUretec.nextBool();
        return AiDecision(
          side: solUcuMuSecsin ? ChestSide.left : ChestSide.right,
        );

      case Difficulty.medium:
        // Orta (Açgözlü / Greedy) mod: iki uçtan altını büyük olanı seç.
        final solUcAltini = chests[leftIndex];
        final sagUcAltini = chests[rightIndex];
        return AiDecision(
          side: solUcAltini >= sagUcAltini ? ChestSide.left : ChestSide.right,
        );

      case Difficulty.hard:
        // Zor (Dinamik Programlama) mod: en yüksek beklenen puan farkını veren ucu seç.
        final cozucu = dpSolver ?? DpSolver(chests);
        final kararAciklamasi = cozucu.explainMove(
          leftIndex,
          rightIndex,
          priorScoreDiff: priorScoreDiff,
        );
        return AiDecision(
          side: kararAciklamasi.chosenSide,
          explanation: kararAciklamasi,
        );
    }
  }
}
