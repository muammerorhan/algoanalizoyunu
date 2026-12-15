import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/engine/level_generator.dart';
import 'package:korsan_hazinesi/models/difficulty.dart';

void main() {
  group('LevelGenerator', () {
    test('PDF tablosundaki sandık sayılarını 1–200 arası doğru üretir', () {
      expect(LevelGenerator.chestCountForLevel(1), 4);
      expect(LevelGenerator.chestCountForLevel(2), 4);
      expect(LevelGenerator.chestCountForLevel(3), 6);
      expect(LevelGenerator.chestCountForLevel(4), 6);
      expect(LevelGenerator.chestCountForLevel(5), 8);
      expect(LevelGenerator.chestCountForLevel(6), 8);
      expect(LevelGenerator.chestCountForLevel(7), 10);
      expect(LevelGenerator.chestCountForLevel(8), 10);
      expect(LevelGenerator.chestCountForLevel(95), 98);
      expect(LevelGenerator.chestCountForLevel(96), 98);
      expect(LevelGenerator.chestCountForLevel(97), 100);
      expect(LevelGenerator.chestCountForLevel(150), 100);
      expect(LevelGenerator.chestCountForLevel(200), 100);
    });

    test('Tüm 200 bölümde n farklı tam sayı 1..2n aralığındadır', () {
      final generator = LevelGenerator();

      for (var level = 1; level <= 200; level++) {
        final config = generator.generate(level);
        final expectedCount = LevelGenerator.chestCountForLevel(level);
        final maxGold = 2 * expectedCount;

        expect(config.level, level);
        expect(config.chests.length, expectedCount);
        expect(config.chests.toSet().length, expectedCount,
            reason: 'Bölüm $level sandık değerleri benzersiz olmalıdır.');

        for (final value in config.chests) {
          expect(value, inInclusiveRange(1, maxGold),
              reason: 'Bölüm $level değeri 1..$maxGold aralığında olmalıdır.');
        }
      }
    });

    test('Aynı bölüm için sandık dizilimi ve ilk hamle deterministiktir', () {
      final genA = LevelGenerator();
      final genB = LevelGenerator();

      var humanFirstCount = 0;
      var computerFirstCount = 0;

      for (var level = 1; level <= 200; level++) {
        final a = genA.generate(level);
        final b = genB.generate(level);

        expect(a.chests, equals(b.chests));
        expect(a.firstTurn, equals(b.firstTurn));

        if (a.firstTurn == PlayerTurn.human) {
          humanFirstCount++;
        } else {
          computerFirstCount++;
        }
      }

      // Her iki tarafın da ilk hamleyi yaptığı bölümler bulunmalıdır.
      expect(humanFirstCount, greaterThan(50));
      expect(computerFirstCount, greaterThan(50));
    });
  });
}
