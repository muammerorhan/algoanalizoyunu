import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/engine/dinamik_programlama_cozucu.dart';
import 'package:korsan_hazinesi/engine/rakip_karar_verici.dart';
import 'package:korsan_hazinesi/models/zorluk_modu.dart';

int _bruteforceMinimax(List<int> chests, int l, int r) {
  if (l == r) return chests[l];
  final left = chests[l] - _bruteforceMinimax(chests, l + 1, r);
  final right = chests[r] - _bruteforceMinimax(chests, l, r - 1);
  return math.max(left, right);
}

void main() {
  group('DpSolver & PDF Kontrol Örneği', () {
    test('PDF kontrol örneği [4, 8, 1, 3]: Sol -2, Sağ +6 ve Sağ uç seçilir', () {
      const chests = [4, 8, 1, 3];
      final solver = DpSolver(chests);
      final explanation = solver.explainMove(0, 3);

      expect(explanation.chestsBeforeMove, [4, 8, 1, 3]);
      expect(explanation.leftValue, 4);
      expect(explanation.rightValue, 3);
      expect(explanation.leftScoreDiff, -2);
      expect(explanation.rightScoreDiff, 6);
      expect(explanation.chosenSide, ChestSide.right);
      expect(explanation.chosenValue, 3);
      expect(solver.optimalDiff(0, 3), 6);

      // En iyi karşılıklarla oyun 11-5 biter.
      var l = 0;
      var r = 3;
      var compScore = 0;
      var humanScore = 0;
      var compTurn = true;

      while (l <= r) {
        final move = solver.explainMove(l, r);
        if (move.chosenSide == ChestSide.left) {
          if (compTurn) {
            compScore += chests[l];
          } else {
            humanScore += chests[l];
          }
          l++;
        } else {
          if (compTurn) {
            compScore += chests[r];
          } else {
            humanScore += chests[r];
          }
          r--;
        }
        compTurn = !compTurn;
      }

      expect(compScore, 11);
      expect(humanScore, 5);
    });

    test('Orta (Açgözlü) mod [4, 8, 1, 3] dizisinde sol uçtaki 4 ü alır', () {
      final ai = AiOpponent();
      final decision = ai.chooseMove(
        difficulty: Difficulty.medium,
        chests: const [4, 8, 1, 3],
        leftIndex: 0,
        rightIndex: 3,
      );

      expect(decision.side, ChestSide.left);
      expect(decision.explanation, isNull);
    });

    test('Tek sandık kaldığında DP güvenli çalışır', () {
      final solver = DpSolver(const [42]);
      final explanation = solver.explainMove(0, 0, priorScoreDiff: -5);

      expect(explanation.isSingleChest, isTrue);
      expect(explanation.chestsBeforeMove, [42]);
      expect(explanation.leftScoreDiff, 42);
      expect(explanation.rightScoreDiff, 42);
      expect(explanation.totalLeftScoreDiff, 37);
      expect(explanation.chosenValue, 42);
    });

    test('Rastgele küçük dizilerde minimax kahiniyle birebir eşleşir', () {
      final rng = math.Random(12345);
      for (var n = 1; n <= 9; n++) {
        for (var trial = 0; trial < 10; trial++) {
          final chests = List<int>.generate(n, (_) => rng.nextInt(50) + 1);
          final solver = DpSolver(chests);
          for (var l = 0; l < n; l++) {
            for (var r = l; r < n; r++) {
              expect(
                solver.optimalDiff(l, r),
                _bruteforceMinimax(chests, l, r),
              );
            }
          }
        }
      }
    });

    test('100 sandıklı bölüm DP tablosu hızlı hesaplanır', () {
      final chests = List<int>.generate(100, (i) => (i * 17) % 200 + 1);
      final sw = Stopwatch()..start();
      final solver = DpSolver(chests);
      final explanation = solver.explainMove(0, 99);
      sw.stop();

      expect(explanation.chestsBeforeMove.length, 100);
      expect(sw.elapsedMilliseconds, lessThan(200));
    });
  });
}
