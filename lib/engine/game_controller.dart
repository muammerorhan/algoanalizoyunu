import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/difficulty.dart';
import '../models/dp_explanation.dart';
import '../models/game_state.dart';
import '../models/level_config.dart';
import 'ai_opponent.dart';
import 'dp_solver.dart';
import 'level_generator.dart';

/// 200 bölümlük Korsan Hazinesi oyununun durumunu ve hamle akışını yönetir.
class GameController extends ChangeNotifier {
  GameController({
    LevelGenerator? levelGenerator,
    AiOpponent? aiOpponent,
    this.computerThinkDelay = const Duration(milliseconds: 420),
    int initialLevel = 1,
    Difficulty initialDifficulty = Difficulty.hard,
  })  : _levelGenerator = levelGenerator ?? LevelGenerator(),
        _aiOpponent = aiOpponent ?? AiOpponent() {
    _loadLevel(initialLevel, initialDifficulty);
  }

  final LevelGenerator _levelGenerator;
  final AiOpponent _aiOpponent;
  final Duration computerThinkDelay;

  late GameState _state;
  late DpSolver _dpSolver;
  Timer? _computerTimer;
  int _moveEpoch = 0;

  /// Bölüm ve zorluk bazında bu oturumdaki tamamlanan oyun sonuçları.
  final Map<int, Map<Difficulty, GameResult>> _completedResults = {};

  GameState get state => _state;

  /// Belirtilen bölüm ve zorluktaki en son sonucu döndürür.
  GameResult? resultFor(int level, Difficulty difficulty) =>
      _completedResults[level]?[difficulty];

  /// Belirtilen bölümde herhangi bir modda kazanılıp kazanılmadığını döndürür.
  bool isLevelCleared(int level) {
    final results = _completedResults[level];
    if (results == null) return false;
    return results.values.any((r) => r == GameResult.humanWin);
  }

  /// Yeni bir bölüm seçer (mevcut mod korunur).
  void selectLevel(int level) {
    RangeError.checkValueInInterval(
      level,
      LevelGenerator.minLevel,
      LevelGenerator.maxLevel,
      'level',
    );
    _loadLevel(level, _state.difficulty);
  }

  /// Rakip modunu değiştirir; aynı bölümün sandık dizilimi ve ilk oynayan tarafı korunur.
  void selectDifficulty(Difficulty difficulty) {
    if (difficulty == _state.difficulty) return;
    _loadLevel(_state.level, difficulty);
  }

  /// Aynı bölümü ve aynı modu baştan başlatır.
  void restartLevel() {
    _loadLevel(_state.level, _state.difficulty);
  }

  /// Bir sonraki bölüme geçer (200. bölümden sonra aynı kalır).
  void nextLevel() {
    if (_state.level < LevelGenerator.maxLevel) {
      selectLevel(_state.level + 1);
    }
  }

  /// Oyuncunun sol veya sağ uçtan sandık almasını uygular.
  bool humanTakeSide(ChestSide side) {
    if (!_state.canHumanAct) return false;

    _applyMove(turn: PlayerTurn.human, side: side);

    if (!_state.isGameOver) {
      _scheduleComputerMove();
    }
    return true;
  }

  void _loadLevel(int level, Difficulty difficulty) {
    _cancelPendingComputerMove();
    final LevelConfig config = _levelGenerator.generate(level);
    _dpSolver = DpSolver(config.chests);

    _state = GameState(
      level: level,
      difficulty: difficulty,
      initialChests: config.chests,
      firstTurn: config.firstTurn,
      leftIndex: 0,
      rightIndex: config.chests.length - 1,
      humanScore: 0,
      computerScore: 0,
      currentTurn: config.firstTurn,
      isComputerThinking: config.firstTurn == PlayerTurn.computer,
      moveCount: 0,
    );
    notifyListeners();

    if (config.firstTurn == PlayerTurn.computer) {
      _scheduleComputerMove();
    }
  }

  void _scheduleComputerMove() {
    _cancelPendingComputerMove();
    final epoch = _moveEpoch;

    if (!_state.isComputerThinking) {
      _state = _state.copyWith(isComputerThinking: true);
      notifyListeners();
    }

    if (computerThinkDelay == Duration.zero) {
      _executeComputerMove(epoch);
      return;
    }

    _computerTimer = Timer(computerThinkDelay, () {
      _executeComputerMove(epoch);
    });
  }

  void _executeComputerMove(int epoch) {
    if (epoch != _moveEpoch || _state.isGameOver) return;
    if (_state.currentTurn != PlayerTurn.computer) return;

    final decision = _aiOpponent.chooseMove(
      difficulty: _state.difficulty,
      chests: _state.initialChests,
      leftIndex: _state.leftIndex,
      rightIndex: _state.rightIndex,
      dpSolver: _dpSolver,
      priorScoreDiff: _state.computerScore - _state.humanScore,
    );

    _applyMove(
      turn: PlayerTurn.computer,
      side: decision.side,
      dpExplanation: decision.explanation,
    );
  }

  void _applyMove({
    required PlayerTurn turn,
    required ChestSide side,
    DpExplanation? dpExplanation,
  }) {
    final pickedLeft = side == ChestSide.left;
    final pickedIndex = pickedLeft ? _state.leftIndex : _state.rightIndex;
    final value = _state.initialChests[pickedIndex];

    final nextLeft = pickedLeft ? _state.leftIndex + 1 : _state.leftIndex;
    final nextRight = pickedLeft ? _state.rightIndex : _state.rightIndex - 1;

    final nextHumanScore =
        turn == PlayerTurn.human ? _state.humanScore + value : _state.humanScore;
    final nextComputerScore = turn == PlayerTurn.computer
        ? _state.computerScore + value
        : _state.computerScore;

    final nextTurn =
        turn == PlayerTurn.human ? PlayerTurn.computer : PlayerTurn.human;

    _state = _state.copyWith(
      leftIndex: nextLeft,
      rightIndex: nextRight,
      humanScore: nextHumanScore,
      computerScore: nextComputerScore,
      currentTurn: nextTurn,
      isComputerThinking: false,
      moveCount: _state.moveCount + 1,
      lastMove: MoveSummary(turn: turn, side: side, value: value),
      lastDpExplanation: turn == PlayerTurn.computer
          ? dpExplanation
          : _state.lastDpExplanation,
    );

    final gameResult = _state.result;
    if (gameResult != null) {
      final levelMap = _completedResults.putIfAbsent(_state.level, () => {});
      levelMap[_state.difficulty] = gameResult;
    }

    notifyListeners();
  }

  void _cancelPendingComputerMove() {
    _moveEpoch++;
    _computerTimer?.cancel();
    _computerTimer = null;
  }

  @override
  void dispose() {
    _cancelPendingComputerMove();
    super.dispose();
  }
}
