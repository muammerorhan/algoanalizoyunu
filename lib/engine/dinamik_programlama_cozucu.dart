import 'dart:typed_data';

import '../models/dp_aciklamasi.dart';
import '../models/zorluk_modu.dart';

/// Bitişik sandık aralıkları için bottom-up Dinamik Programlama çözücüsü.
///
/// `_enIyiPuanFarkiTablosu[solIndeks][sagIndeks]`: `[solIndeks, sagIndeks]` aralığı
/// kaldığında sırası gelen tarafın (her iki tarafın da en iyi hamleyi yapması
/// varsayımıyla) rakibine karşı elde edebileceği en yüksek puan farkını saklar.
class DpSolver {
  DpSolver(List<int> chests)
      : _sandiklar = List<int>.unmodifiable(chests),
        _sandikSayisi = chests.length,
        _enIyiPuanFarkiTablosu = Int32List(chests.length * chests.length) {
    if (_sandikSayisi == 0) {
      throw ArgumentError.value(chests, 'chests', 'En az 1 sandık olmalıdır.');
    }
    _tabloyuDoldur();
  }

  final List<int> _sandiklar;
  final int _sandikSayisi;
  final Int32List _enIyiPuanFarkiTablosu;

  List<int> get chests => _sandiklar;
  int get length => _sandikSayisi;

  int _tabloIndeksi(int solIndeks, int sagIndeks) =>
      solIndeks * _sandikSayisi + sagIndeks;

  void _tabloyuDoldur() {
    // Uzunluk 1 (taban durum): tek sandık varken sıradaki taraf tüm altını alır.
    for (var indeks = 0; indeks < _sandikSayisi; indeks++) {
      _enIyiPuanFarkiTablosu[_tabloIndeksi(indeks, indeks)] =
          _sandiklar[indeks];
    }

    // Kısa aralıkların sonuçlarını daha uzun aralıklar için kullan (bottom-up).
    for (var aralikUzunlugu = 2;
        aralikUzunlugu <= _sandikSayisi;
        aralikUzunlugu++) {
      for (var solIndeks = 0;
          solIndeks <= _sandikSayisi - aralikUzunlugu;
          solIndeks++) {
        final sagIndeks = solIndeks + aralikUzunlugu - 1;

        final solUcuAlincaFark = _sandiklar[solIndeks] -
            _enIyiPuanFarkiTablosu[_tabloIndeksi(solIndeks + 1, sagIndeks)];
        final sagUcuAlincaFark = _sandiklar[sagIndeks] -
            _enIyiPuanFarkiTablosu[_tabloIndeksi(solIndeks, sagIndeks - 1)];

        _enIyiPuanFarkiTablosu[_tabloIndeksi(solIndeks, sagIndeks)] =
            solUcuAlincaFark >= sagUcuAlincaFark
                ? solUcuAlincaFark
                : sagUcuAlincaFark;
      }
    }
  }

  /// `[solIndeks, sagIndeks]` aralığı için sırası gelen tarafın en iyi puan farkı.
  int optimalDiff(int solIndeks, int sagIndeks) {
    _araligiDogrula(solIndeks, sagIndeks);
    return _enIyiPuanFarkiTablosu[_tabloIndeksi(solIndeks, sagIndeks)];
  }

  /// `[solIndeks, sagIndeks]` aralığında sol ve sağ seçimlerin beklenen puan
  /// farklarını ve seçilen ucu döndürür.
  DpExplanation explainMove(
    int solIndeks,
    int sagIndeks, {
    int priorScoreDiff = 0,
  }) {
    _araligiDogrula(solIndeks, sagIndeks);

    final hamleOncesiDizi = List<int>.unmodifiable(
      _sandiklar.sublist(solIndeks, sagIndeks + 1),
    );

    if (solIndeks == sagIndeks) {
      final sonSandikAltini = _sandiklar[solIndeks];
      return DpExplanation(
        chestsBeforeMove: hamleOncesiDizi,
        leftValue: sonSandikAltini,
        rightValue: sonSandikAltini,
        leftScoreDiff: sonSandikAltini,
        rightScoreDiff: sonSandikAltini,
        priorScoreDiff: priorScoreDiff,
        chosenSide: ChestSide.left,
        chosenValue: sonSandikAltini,
      );
    }

    final solUcAltini = _sandiklar[solIndeks];
    final sagUcAltini = _sandiklar[sagIndeks];
    final solSecimPuanFarki = solUcAltini -
        _enIyiPuanFarkiTablosu[_tabloIndeksi(solIndeks + 1, sagIndeks)];
    final sagSecimPuanFarki = sagUcAltini -
        _enIyiPuanFarkiTablosu[_tabloIndeksi(solIndeks, sagIndeks - 1)];

    final secilenUc = solSecimPuanFarki >= sagSecimPuanFarki
        ? ChestSide.left
        : ChestSide.right;
    final secilenAltin =
        secilenUc == ChestSide.left ? solUcAltini : sagUcAltini;

    return DpExplanation(
      chestsBeforeMove: hamleOncesiDizi,
      leftValue: solUcAltini,
      rightValue: sagUcAltini,
      leftScoreDiff: solSecimPuanFarki,
      rightScoreDiff: sagSecimPuanFarki,
      priorScoreDiff: priorScoreDiff,
      chosenSide: secilenUc,
      chosenValue: secilenAltin,
    );
  }

  void _araligiDogrula(int solIndeks, int sagIndeks) {
    if (solIndeks < 0 || sagIndeks >= _sandikSayisi || solIndeks > sagIndeks) {
      throw RangeError(
        'Geçersiz aralık [$solIndeks, $sagIndeks] (uzunluk: $_sandikSayisi).',
      );
    }
  }
}
