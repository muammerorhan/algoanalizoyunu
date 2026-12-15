import 'dart:math' as math;

import '../models/difficulty.dart';
import '../models/level_config.dart';

/// 1–200 arası tüm bölümler için deterministik sandık dizilimi ve ilk oyuncu üreteci.
///
/// Aynı bölüm numarası için (hangi modda veya hangi platformda olursa olsun)
/// her zaman birebir aynı sandık dizilimini ve ilk hamleyi yapan tarafı üretir.
class LevelGenerator {
  LevelGenerator();

  static const int minLevel = 1;
  static const int maxLevel = 200;

  final Map<int, LevelConfig> _cache = {};

  /// Bölüm numarasına göre sandık sayısını döndürür.
  ///
  /// 1–2: 4 sandık, 3–4: 6 sandık, ..., 95–96: 98 sandık, 97–200: 100 sandık.
  static int chestCountForLevel(int level) {
    RangeError.checkValueInInterval(level, minLevel, maxLevel, 'level');
    return math.min(100, 4 + 2 * ((level - 1) ~/ 2));
  }

  /// Bölüm için altın değerlerinin üst sınırını (`2 * n`) döndürür.
  static int maxGoldForLevel(int level) => chestCountForLevel(level) * 2;

  /// Belirtilen bölüm için deterministik [LevelConfig] oluşturur.
  LevelConfig generate(int level) {
    RangeError.checkValueInInterval(level, minLevel, maxLevel, 'level');
    return _cache.putIfAbsent(level, () => _buildLevel(level));
  }

  LevelConfig _buildLevel(int level) {
    final chestCount = chestCountForLevel(level);
    final maxGold = chestCount * 2;
    final rng = _DeterministicRng(_seedForLevel(level));

    // 1..2n (sınırlar dâhil) havuzundan Fisher-Yates ile n farklı sayı seç.
    final pool = List<int>.generate(maxGold, (index) => index + 1);
    for (var i = pool.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final temp = pool[i];
      pool[i] = pool[j];
      pool[j] = temp;
    }

    final chests = List<int>.unmodifiable(pool.sublist(0, chestCount));
    final firstTurn = rng.nextBool() ? PlayerTurn.human : PlayerTurn.computer;

    return LevelConfig(
      level: level,
      chests: chests,
      firstTurn: firstTurn,
    );
  }

  static int _seedForLevel(int level) {
    var hash = (level ^ 0x9E3779B9) & 0xFFFFFFFF;
    for (var i = 0; i < 8; i++) {
      hash ^= (hash << 13) & 0xFFFFFFFF;
      hash ^= hash >>> 17;
      hash ^= (hash << 5) & 0xFFFFFFFF;
    }
    return hash == 0 ? 0x6D2B79F5 : hash;
  }
}

/// Dart VM ve Dart Web üzerinde birebir aynı çıktıyı üreten Xorshift32 üreteci.
class _DeterministicRng {
  _DeterministicRng(int seed)
      : _state = (seed & 0xFFFFFFFF) == 0 ? 0x6D2B79F5 : (seed & 0xFFFFFFFF) {
    // İlk birkaç adımı ısıtarak ardışık bölümler arası korelasyonu kır.
    for (var i = 0; i < 4; i++) {
      _nextUint32();
    }
  }

  int _state;

  int _nextUint32() {
    var x = _state & 0xFFFFFFFF;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >>> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state;
  }

  int nextInt(int max) {
    if (max <= 0) {
      throw RangeError.value(max, 'max', 'Pozitif olmalıdır.');
    }
    return _nextUint32() % max;
  }

  bool nextBool() => (_nextUint32() & 1) == 1;
}
