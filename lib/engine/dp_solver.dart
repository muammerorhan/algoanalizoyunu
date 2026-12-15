import 'dart:typed_data';

import '../models/difficulty.dart';
import '../models/dp_explanation.dart';

/// Bitişik sandık aralıkları için bottom-up Dinamik Programlama çözücüsü.
///
/// `dp[l][r]`: `[l, r]` aralığı kaldığında sırası gelen tarafın (her iki tarafın da
/// en iyi hamleyi yapması varsayımıyla) rakibine karşı elde edebileceği en yüksek
/// puan farkını saklar.
class DpSolver {
  DpSolver(List<int> chests)
      : _chests = List<int>.unmodifiable(chests),
        _n = chests.length,
        _dp = Int32List(chests.length * chests.length) {
    if (_n == 0) {
      throw ArgumentError.value(chests, 'chests', 'En az 1 sandık olmalıdır.');
    }
    _buildTable();
  }

  final List<int> _chests;
  final int _n;
  final Int32List _dp;

  List<int> get chests => _chests;
  int get length => _n;

  void _buildTable() {
    // Uzunluk 1 (taban durum): tek sandık varken sıradaki taraf tüm altını alır.
    for (var i = 0; i < _n; i++) {
      _dp[i * _n + i] = _chests[i];
    }

    // Kısa aralıkların sonuçlarını daha uzun aralıklar için kullan.
    for (var len = 2; len <= _n; len++) {
      for (var l = 0; l <= _n - len; l++) {
        final r = l + len - 1;
        final takeLeft = _chests[l] - _dp[(l + 1) * _n + r];
        final takeRight = _chests[r] - _dp[l * _n + (r - 1)];
        _dp[l * _n + r] = takeLeft >= takeRight ? takeLeft : takeRight;
      }
    }
  }

  /// `[l, r]` aralığı için sırası gelen tarafın elde edebileceği en iyi puan farkı.
  int optimalDiff(int l, int r) {
    _validateRange(l, r);
    return _dp[l * _n + r];
  }

  /// `[l, r]` aralığında sol ve sağ seçimlerin beklenen puan farklarını ve
  /// seçilen ucu döndürür.
  DpExplanation explainMove(
    int l,
    int r, {
    int priorScoreDiff = 0,
  }) {
    _validateRange(l, r);

    final snapshot = List<int>.unmodifiable(_chests.sublist(l, r + 1));

    if (l == r) {
      final value = _chests[l];
      return DpExplanation(
        chestsBeforeMove: snapshot,
        leftValue: value,
        rightValue: value,
        leftScoreDiff: value,
        rightScoreDiff: value,
        priorScoreDiff: priorScoreDiff,
        chosenSide: ChestSide.left,
        chosenValue: value,
      );
    }

    final leftValue = _chests[l];
    final rightValue = _chests[r];
    final leftDiff = leftValue - _dp[(l + 1) * _n + r];
    final rightDiff = rightValue - _dp[l * _n + (r - 1)];

    final chosenSide = leftDiff >= rightDiff ? ChestSide.left : ChestSide.right;
    final chosenValue = chosenSide == ChestSide.left ? leftValue : rightValue;

    return DpExplanation(
      chestsBeforeMove: snapshot,
      leftValue: leftValue,
      rightValue: rightValue,
      leftScoreDiff: leftDiff,
      rightScoreDiff: rightDiff,
      priorScoreDiff: priorScoreDiff,
      chosenSide: chosenSide,
      chosenValue: chosenValue,
    );
  }

  void _validateRange(int l, int r) {
    if (l < 0 || r >= _n || l > r) {
      throw RangeError('Geçersiz aralık [$l, $r] (uzunluk: $_n).');
    }
  }
}
