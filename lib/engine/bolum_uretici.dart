import 'dart:math' as math;

import '../models/bolum_ayari.dart';
import '../models/zorluk_modu.dart';

/// 1–200 arası tüm bölümler için deterministik sandık dizilimi ve ilk oyuncu üreteci.
///
/// Aynı bölüm numarası için (hangi modda veya hangi platformda olursa olsun)
/// her zaman birebir aynı sandık dizilimini ve ilk hamleyi yapan tarafı üretir.
class LevelGenerator {
  LevelGenerator();

  static const int minLevel = 1;
  static const int maxLevel = 200;

  /// Daha önce üretilen bölümleri tekrar hesaplamamak için tutulan önbellek.
  final Map<int, LevelConfig> _bolumOnbellegi = {};

  /// Bölüm numarasına göre sandık sayısını döndürür.
  ///
  /// 1–2: 4 sandık, 3–4: 6 sandık, ..., 95–96: 98 sandık, 97–200: 100 sandık.
  static int chestCountForLevel(int level) {
    RangeError.checkValueInInterval(level, minLevel, maxLevel, 'level');
    return math.min(100, 4 + 2 * ((level - 1) ~/ 2));
  }

  /// Bölüm için altın değerlerinin üst sınırını (`2 * n`) döndürür.
  static int maxGoldForLevel(int level) => chestCountForLevel(level) * 2;

  /// Belirtilen bölüm için sabit tohumlu (deterministik) [LevelConfig] oluşturur.
  LevelConfig generate(int level) {
    RangeError.checkValueInInterval(level, minLevel, maxLevel, 'level');
    return _bolumOnbellegi.putIfAbsent(level, () => _bolumuOlustur(level));
  }

  LevelConfig _bolumuOlustur(int bolumNumarasi) {
    final sandikSayisi = chestCountForLevel(bolumNumarasi);
    final enBuyukAltinDegeri = sandikSayisi * 2;
    final rastgeleSayiUreteci = _SabitTohumluRastgeleUretec(
      _bolumTohumunuHesapla(bolumNumarasi),
    );

    // 1..2n (sınırlar dâhil) havuzundan Fisher-Yates ile n farklı sayı seç.
    final altinHavuzu = List<int>.generate(
      enBuyukAltinDegeri,
      (sira) => sira + 1,
    );
    for (var sonIndeks = altinHavuzu.length - 1; sonIndeks > 0; sonIndeks--) {
      final rastgeleIndeks = rastgeleSayiUreteci.sonrakiTamSayi(sonIndeks + 1);
      final geciciDeger = altinHavuzu[sonIndeks];
      altinHavuzu[sonIndeks] = altinHavuzu[rastgeleIndeks];
      altinHavuzu[rastgeleIndeks] = geciciDeger;
    }

    final secilenSandiklar = List<int>.unmodifiable(
      altinHavuzu.sublist(0, sandikSayisi),
    );
    final ilkBaslayanTaraf = rastgeleSayiUreteci.yaziTuraAt()
        ? PlayerTurn.human
        : PlayerTurn.computer;

    return LevelConfig(
      level: bolumNumarasi,
      chests: secilenSandiklar,
      firstTurn: ilkBaslayanTaraf,
    );
  }

  /// Bölüm numarasından o bölüme özel sabit başlangıç tohumunu (seed) üretir.
  static int _bolumTohumunuHesapla(int bolumNumarasi) {
    var tohum = (bolumNumarasi ^ 0x9E3779B9) & 0xFFFFFFFF;
    for (var tur = 0; tur < 8; tur++) {
      tohum ^= (tohum << 13) & 0xFFFFFFFF;
      tohum ^= tohum >>> 17;
      tohum ^= (tohum << 5) & 0xFFFFFFFF;
    }
    return tohum == 0 ? 0x6D2B79F5 : tohum;
  }
}

/// Dart VM ve Dart Web üzerinde birebir aynı çıktıyı üreten Xorshift32 üreteci.
class _SabitTohumluRastgeleUretec {
  _SabitTohumluRastgeleUretec(int baslangicTohumu)
      : _mevcutDurum = (baslangicTohumu & 0xFFFFFFFF) == 0
            ? 0x6D2B79F5
            : (baslangicTohumu & 0xFFFFFFFF) {
    // İlk birkaç adımı ısıtarak ardışık bölümler arası benzerliği kır.
    for (var adim = 0; adim < 4; adim++) {
      _sonraki32BitSayi();
    }
  }

  int _mevcutDurum;

  int _sonraki32BitSayi() {
    var sayi = _mevcutDurum & 0xFFFFFFFF;
    sayi ^= (sayi << 13) & 0xFFFFFFFF;
    sayi ^= sayi >>> 17;
    sayi ^= (sayi << 5) & 0xFFFFFFFF;
    _mevcutDurum = sayi & 0xFFFFFFFF;
    return _mevcutDurum;
  }

  /// `0` (dâhil) ile `ustSinir` (hariç) arasında sabit tohumlu tam sayı üretir.
  int sonrakiTamSayi(int ustSinir) {
    if (ustSinir <= 0) {
      throw RangeError.value(ustSinir, 'ustSinir', 'Pozitif olmalıdır.');
    }
    return _sonraki32BitSayi() % ustSinir;
  }

  /// Eşit olasılıklı sabit tohumlu yazı-tura (`true` / `false`) döndürür.
  bool yaziTuraAt() => (_sonraki32BitSayi() & 1) == 1;
}
