/// Rakip zorluk modları.
enum Difficulty {
  easy,
  medium,
  hard;

  /// Arayüzde gösterilen kısa ad.
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Kolay';
      case Difficulty.medium:
        return 'Orta';
      case Difficulty.hard:
        return 'Zor';
    }
  }

  /// Algoritma açıklamalı etiket.
  String get algorithmLabel {
    switch (this) {
      case Difficulty.easy:
        return 'Kolay (Rastgele)';
      case Difficulty.medium:
        return 'Orta (Açgözlü)';
      case Difficulty.hard:
        return 'Zor (Dinamik Programlama)';
    }
  }

  /// Modun kısa karar özeti.
  String get description {
    switch (this) {
      case Difficulty.easy:
        return 'Sol veya sağ ucu eşit olasılıkla seçer.';
      case Difficulty.medium:
        return 'İki uçtan altın değeri büyük olanı alır.';
      case Difficulty.hard:
        return 'Tüm alt aralıkları DP ile hesaplayıp en iyi puan farkını seçer.';
    }
  }
}

/// Alınabilecek sandık ucu.
enum ChestSide {
  left,
  right;

  String get label => this == ChestSide.left ? 'Sol uç' : 'Sağ uç';
}

/// Sırası gelen taraf.
enum PlayerTurn { human, computer }

/// Oyun sonu sonucu.
enum GameResult { humanWin, computerWin, draw }
