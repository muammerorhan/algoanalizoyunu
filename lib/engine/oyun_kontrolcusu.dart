import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/bolum_ayari.dart';
import '../models/dp_aciklamasi.dart';
import '../models/oyun_durumu.dart';
import '../models/zorluk_modu.dart';
import 'bolum_uretici.dart';
import 'dinamik_programlama_cozucu.dart';
import 'rakip_karar_verici.dart';

/// 200 bölümlük Korsan Hazinesi oyununun durumunu ve hamle akışını yönetir.
class GameController extends ChangeNotifier {
  GameController({
    LevelGenerator? levelGenerator,
    AiOpponent? aiOpponent,
    this.computerThinkDelay = const Duration(milliseconds: 420),
    int initialLevel = 1,
    Difficulty initialDifficulty = Difficulty.hard,
  })  : _bolumUretici = levelGenerator ?? LevelGenerator(),
        _rakipKararVerici = aiOpponent ?? AiOpponent() {
    _bolumuYukle(initialLevel, initialDifficulty);
  }

  final LevelGenerator _bolumUretici;
  final AiOpponent _rakipKararVerici;
  final Duration computerThinkDelay;

  late GameState _oyunDurumu;
  late DpSolver _dpCozucu;
  Timer? _bilgisayarZamanlayici;
  int _hamleDonemi = 0;

  /// Bölüm ve zorluk bazında bu oturumdaki tamamlanan oyun sonuçları.
  final Map<int, Map<Difficulty, GameResult>> _tamamlananSonuclar = {};

  GameState get state => _oyunDurumu;

  /// Belirtilen bölüm ve zorluktaki en son sonucu döndürür.
  GameResult? resultFor(int level, Difficulty difficulty) =>
      _tamamlananSonuclar[level]?[difficulty];

  /// Belirtilen bölümde herhangi bir modda kazanılıp kazanılmadığını döndürür.
  bool isLevelCleared(int level) {
    final bolumSonuclari = _tamamlananSonuclar[level];
    if (bolumSonuclari == null) return false;
    return bolumSonuclari.values.any((sonuc) => sonuc == GameResult.humanWin);
  }

  /// Yeni bir bölüm seçer (mevcut mod korunur).
  void selectLevel(int level) {
    RangeError.checkValueInInterval(
      level,
      LevelGenerator.minLevel,
      LevelGenerator.maxLevel,
      'level',
    );
    _bolumuYukle(level, _oyunDurumu.difficulty);
  }

  /// Rakip modunu değiştirir; aynı bölümün sandık dizilimi ve ilk oynayan tarafı korunur.
  void selectDifficulty(Difficulty difficulty) {
    if (difficulty == _oyunDurumu.difficulty) return;
    _bolumuYukle(_oyunDurumu.level, difficulty);
  }

  /// Aynı bölümü ve aynı modu baştan başlatır.
  void restartLevel() {
    _bolumuYukle(_oyunDurumu.level, _oyunDurumu.difficulty);
  }

  /// Bir sonraki bölüme geçer (200. bölümden sonra aynı kalır).
  void nextLevel() {
    if (_oyunDurumu.level < LevelGenerator.maxLevel) {
      selectLevel(_oyunDurumu.level + 1);
    }
  }

  /// Oyuncunun sol veya sağ uçtan sandık almasını uygular.
  bool humanTakeSide(ChestSide side) {
    if (!_oyunDurumu.canHumanAct) return false;

    _hamleyiUygula(hamleYapanTaraf: PlayerTurn.human, secilenUc: side);

    if (!_oyunDurumu.isGameOver) {
      _bilgisayarHamlesiniPlanla();
    }
    return true;
  }

  void _bolumuYukle(int bolumNumarasi, Difficulty zorlukModu) {
    _bekleyenBilgisayarHamlesiniIptalEt();
    final LevelConfig bolumAyari = _bolumUretici.generate(bolumNumarasi);
    _dpCozucu = DpSolver(bolumAyari.chests);

    _oyunDurumu = GameState(
      level: bolumNumarasi,
      difficulty: zorlukModu,
      initialChests: bolumAyari.chests,
      firstTurn: bolumAyari.firstTurn,
      leftIndex: 0,
      rightIndex: bolumAyari.chests.length - 1,
      humanScore: 0,
      computerScore: 0,
      currentTurn: bolumAyari.firstTurn,
      isComputerThinking: bolumAyari.firstTurn == PlayerTurn.computer,
      moveCount: 0,
    );
    notifyListeners();

    if (bolumAyari.firstTurn == PlayerTurn.computer) {
      _bilgisayarHamlesiniPlanla();
    }
  }

  void _bilgisayarHamlesiniPlanla() {
    _bekleyenBilgisayarHamlesiniIptalEt();
    final gecerliDonem = _hamleDonemi;

    if (!_oyunDurumu.isComputerThinking) {
      _oyunDurumu = _oyunDurumu.copyWith(isComputerThinking: true);
      notifyListeners();
    }

    if (computerThinkDelay == Duration.zero) {
      _bilgisayarHamlesiniCalistir(gecerliDonem);
      return;
    }

    _bilgisayarZamanlayici = Timer(computerThinkDelay, () {
      _bilgisayarHamlesiniCalistir(gecerliDonem);
    });
  }

  void _bilgisayarHamlesiniCalistir(int gecerliDonem) {
    if (gecerliDonem != _hamleDonemi || _oyunDurumu.isGameOver) return;
    if (_oyunDurumu.currentTurn != PlayerTurn.computer) return;

    final karar = _rakipKararVerici.chooseMove(
      difficulty: _oyunDurumu.difficulty,
      chests: _oyunDurumu.initialChests,
      leftIndex: _oyunDurumu.leftIndex,
      rightIndex: _oyunDurumu.rightIndex,
      dpSolver: _dpCozucu,
      priorScoreDiff: _oyunDurumu.computerScore - _oyunDurumu.humanScore,
    );

    _hamleyiUygula(
      hamleYapanTaraf: PlayerTurn.computer,
      secilenUc: karar.side,
      dpAciklamasi: karar.explanation,
    );
  }

  void _hamleyiUygula({
    required PlayerTurn hamleYapanTaraf,
    required ChestSide secilenUc,
    DpExplanation? dpAciklamasi,
  }) {
    final solUcMuAlindi = secilenUc == ChestSide.left;
    final alinanIndeks =
        solUcMuAlindi ? _oyunDurumu.leftIndex : _oyunDurumu.rightIndex;
    final alinanAltin = _oyunDurumu.initialChests[alinanIndeks];

    final yeniSolIndeks =
        solUcMuAlindi ? _oyunDurumu.leftIndex + 1 : _oyunDurumu.leftIndex;
    final yeniSagIndeks =
        solUcMuAlindi ? _oyunDurumu.rightIndex : _oyunDurumu.rightIndex - 1;

    final yeniOyuncuPuani = hamleYapanTaraf == PlayerTurn.human
        ? _oyunDurumu.humanScore + alinanAltin
        : _oyunDurumu.humanScore;
    final yeniBilgisayarPuani = hamleYapanTaraf == PlayerTurn.computer
        ? _oyunDurumu.computerScore + alinanAltin
        : _oyunDurumu.computerScore;

    final siradakiTaraf = hamleYapanTaraf == PlayerTurn.human
        ? PlayerTurn.computer
        : PlayerTurn.human;

    _oyunDurumu = _oyunDurumu.copyWith(
      leftIndex: yeniSolIndeks,
      rightIndex: yeniSagIndeks,
      humanScore: yeniOyuncuPuani,
      computerScore: yeniBilgisayarPuani,
      currentTurn: siradakiTaraf,
      isComputerThinking: false,
      moveCount: _oyunDurumu.moveCount + 1,
      lastMove: MoveSummary(
        turn: hamleYapanTaraf,
        side: secilenUc,
        value: alinanAltin,
      ),
      lastDpExplanation: hamleYapanTaraf == PlayerTurn.computer
          ? dpAciklamasi
          : _oyunDurumu.lastDpExplanation,
    );

    final oyunSonucu = _oyunDurumu.result;
    if (oyunSonucu != null) {
      final bolumHaritasi =
          _tamamlananSonuclar.putIfAbsent(_oyunDurumu.level, () => {});
      bolumHaritasi[_oyunDurumu.difficulty] = oyunSonucu;
    }

    notifyListeners();
  }

  void _bekleyenBilgisayarHamlesiniIptalEt() {
    _hamleDonemi++;
    _bilgisayarZamanlayici?.cancel();
    _bilgisayarZamanlayici = null;
  }

  @override
  void dispose() {
    _bekleyenBilgisayarHamlesiniIptalEt();
    super.dispose();
  }
}
