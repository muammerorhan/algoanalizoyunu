import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/engine/oyun_kontrolcusu.dart';
import 'package:korsan_hazinesi/engine/rakip_karar_verici.dart';
import 'package:korsan_hazinesi/models/zorluk_modu.dart';

void main() {
  group('GameController & Rakip Modları', () {
    test('Mod değiştirince aynı bölümün dizilimi ve ilk hamlesi korunur', () {
      final controller = GameController(
        computerThinkDelay: Duration.zero,
        initialLevel: 12,
        initialDifficulty: Difficulty.easy,
      );

      final easyChests = List<int>.from(controller.state.initialChests);
      final easyFirstTurn = controller.state.firstTurn;

      controller.selectDifficulty(Difficulty.medium);
      expect(controller.state.level, 12);
      expect(controller.state.initialChests, equals(easyChests));
      expect(controller.state.firstTurn, equals(easyFirstTurn));

      controller.selectDifficulty(Difficulty.hard);
      expect(controller.state.level, 12);
      expect(controller.state.initialChests, equals(easyChests));
      expect(controller.state.firstTurn, equals(easyFirstTurn));

      controller.dispose();
    });

    test('Her üç modda da tam oyun hatasız tamamlanır', () {
      for (final difficulty in Difficulty.values) {
        final controller = GameController(
          computerThinkDelay: Duration.zero,
          initialLevel: 3,
          initialDifficulty: difficulty,
        );

        final totalGold =
            controller.state.initialChests.fold<int>(0, (sum, v) => sum + v);

        var safetySteps = 0;
        while (!controller.state.isGameOver && safetySteps < 50) {
          expect(controller.state.currentTurn, PlayerTurn.human);
          final took = controller.humanTakeSide(
            safetySteps.isEven ? ChestSide.left : ChestSide.right,
          );
          expect(took, isTrue);
          safetySteps++;
        }

        expect(controller.state.isGameOver, isTrue);
        expect(controller.state.remainingCount, 0);
        expect(
          controller.state.humanScore + controller.state.computerScore,
          totalGold,
        );

        if (difficulty == Difficulty.hard) {
          expect(controller.state.canExplainLastMove, isTrue);
        } else {
          expect(controller.state.canExplainLastMove, isFalse);
        }

        controller.dispose();
      }
    });

    test('Kolay (rastgele) mod her iki ucu da seçebilir', () {
      final ai = AiOpponent(random: math.Random(42));
      var leftCount = 0;
      var rightCount = 0;

      for (var i = 0; i < 100; i++) {
        final decision = ai.chooseMove(
          difficulty: Difficulty.easy,
          chests: const [1, 2, 3, 4],
          leftIndex: 0,
          rightIndex: 3,
        );
        if (decision.side == ChestSide.left) {
          leftCount++;
        } else {
          rightCount++;
        }
      }

      expect(leftCount, greaterThan(20));
      expect(rightCount, greaterThan(20));
    });
  });
}
