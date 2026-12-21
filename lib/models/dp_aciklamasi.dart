import 'zorluk_modu.dart';

/// Zor (Dinamik Programlama) modunda bilgisayarın bir hamlesinin karar anı özeti.
class DpExplanation {
  const DpExplanation({
    required this.chestsBeforeMove,
    required this.leftValue,
    required this.rightValue,
    required this.leftScoreDiff,
    required this.rightScoreDiff,
    required this.priorScoreDiff,
    required this.chosenSide,
    required this.chosenValue,
  });

  /// Hamle yapılmadan hemen önceki bitişik sandık dizisi.
  final List<int> chestsBeforeMove;

  /// Sol uçtaki sandığın altın değeri.
  final int leftValue;

  /// Sağ uçtaki sandığın altın değeri.
  final int rightValue;

  /// Kalan dizi için sol uç seçildiğinde beklenen optimal puan farkı.
  final int leftScoreDiff;

  /// Kalan dizi için sağ uç seçildiğinde beklenen optimal puan farkı.
  final int rightScoreDiff;

  /// Önceki hamlelerden gelen (bilgisayar - oyuncu) puan farkı.
  final int priorScoreDiff;

  /// Bilgisayarın seçtiği uç.
  final ChestSide chosenSide;

  /// Seçilen sandığın altın değeri.
  final int chosenValue;

  bool get isSingleChest => chestsBeforeMove.length == 1;

  /// Önceki skorlar dâhil oyun sonu toplam beklenen puan farkı (sol uç).
  int get totalLeftScoreDiff => priorScoreDiff + leftScoreDiff;

  /// Önceki skorlar dâhil oyun sonu toplam beklenen puan farkı (sağ uç).
  int get totalRightScoreDiff => priorScoreDiff + rightScoreDiff;

  /// İşaretli tamsayı biçimlendirme (+6, -2, 0).
  static String formatSigned(int value) {
    if (value > 0) return '+$value';
    if (value < 0) return '−${value.abs()}';
    return '0';
  }
}
