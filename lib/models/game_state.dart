import 'difficulty.dart';
import 'dp_explanation.dart';

/// Tek bir hamle kaydı (oyun içi bilgi ve geri bildirim için).
class MoveSummary {
  const MoveSummary({
    required this.turn,
    required this.side,
    required this.value,
  });

  final PlayerTurn turn;
  final ChestSide side;
  final int value;
}

/// Oyunun anlık durumunu temsil eden değişmez (immutable) model.
class GameState {
  const GameState({
    required this.level,
    required this.difficulty,
    required this.initialChests,
    required this.firstTurn,
    required this.leftIndex,
    required this.rightIndex,
    required this.humanScore,
    required this.computerScore,
    required this.currentTurn,
    required this.isComputerThinking,
    required this.moveCount,
    this.lastMove,
    this.lastDpExplanation,
  });

  final int level;
  final Difficulty difficulty;
  final List<int> initialChests;
  final PlayerTurn firstTurn;
  final int leftIndex;
  final int rightIndex;
  final int humanScore;
  final int computerScore;
  final PlayerTurn currentTurn;
  final bool isComputerThinking;
  final int moveCount;
  final MoveSummary? lastMove;
  final DpExplanation? lastDpExplanation;

  bool get isGameOver => leftIndex > rightIndex;

  int get totalChests => initialChests.length;

  int get remainingCount => isGameOver ? 0 : (rightIndex - leftIndex + 1);

  List<int> get remainingChests =>
      isGameOver ? const [] : initialChests.sublist(leftIndex, rightIndex + 1);

  int? get leftChestValue => isGameOver ? null : initialChests[leftIndex];

  int? get rightChestValue => isGameOver ? null : initialChests[rightIndex];

  bool get isSingleRemainingChest => remainingCount == 1;

  bool get canHumanAct =>
      !isGameOver && !isComputerThinking && currentTurn == PlayerTurn.human;

  bool get canExplainLastMove =>
      difficulty == Difficulty.hard && lastDpExplanation != null;

  GameResult? get result {
    if (!isGameOver) return null;
    if (humanScore > computerScore) return GameResult.humanWin;
    if (computerScore > humanScore) return GameResult.computerWin;
    return GameResult.draw;
  }

  GameState copyWith({
    int? level,
    Difficulty? difficulty,
    List<int>? initialChests,
    PlayerTurn? firstTurn,
    int? leftIndex,
    int? rightIndex,
    int? humanScore,
    int? computerScore,
    PlayerTurn? currentTurn,
    bool? isComputerThinking,
    int? moveCount,
    MoveSummary? lastMove,
    bool clearLastMove = false,
    DpExplanation? lastDpExplanation,
    bool clearLastDpExplanation = false,
  }) {
    return GameState(
      level: level ?? this.level,
      difficulty: difficulty ?? this.difficulty,
      initialChests: initialChests ?? this.initialChests,
      firstTurn: firstTurn ?? this.firstTurn,
      leftIndex: leftIndex ?? this.leftIndex,
      rightIndex: rightIndex ?? this.rightIndex,
      humanScore: humanScore ?? this.humanScore,
      computerScore: computerScore ?? this.computerScore,
      currentTurn: currentTurn ?? this.currentTurn,
      isComputerThinking: isComputerThinking ?? this.isComputerThinking,
      moveCount: moveCount ?? this.moveCount,
      lastMove: clearLastMove ? null : (lastMove ?? this.lastMove),
      lastDpExplanation: clearLastDpExplanation
          ? null
          : (lastDpExplanation ?? this.lastDpExplanation),
    );
  }
}
