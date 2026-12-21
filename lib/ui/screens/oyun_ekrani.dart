import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/bolum_uretici.dart';
import '../../engine/oyun_kontrolcusu.dart';
import '../../models/oyun_durumu.dart';
import '../../models/zorluk_modu.dart';
import '../../theme/korsan_temasi.dart';
import '../widgets/altin_mini_haritasi.dart';
import '../widgets/bolum_secici.dart';
import '../widgets/sandik_karti.dart';
import 'neden_bu_sandik_ekrani.dart';

/// Korsan Hazinesi oyununun ana mobil ekranı.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.controller,
  });

  final GameController? controller;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const double _itemExtent = 90.0;

  late final GameController _controller;
  late final bool _ownsController;
  final ScrollController _chestScrollController = ScrollController();

  int _lastLevel = -1;
  Difficulty? _lastDifficulty;
  int _lastMoveCount = -1;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GameController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    _chestScrollController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    final s = _controller.state;
    final resetToStart =
        s.level != _lastLevel ||
        s.difficulty != _lastDifficulty ||
        s.moveCount < _lastMoveCount;

    _lastLevel = s.level;
    _lastDifficulty = s.difficulty;
    _lastMoveCount = s.moveCount;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_chestScrollController.hasClients) return;
      final pos = _chestScrollController.position;
      if (resetToStart) {
        _chestScrollController.jumpTo(0.0);
      } else if (pos.pixels > pos.maxScrollExtent) {
        _chestScrollController.jumpTo(pos.maxScrollExtent);
      }
    });
  }

  void _jumpToEdge(ChestSide side) {
    if (!_chestScrollController.hasClients) return;
    final pos = _chestScrollController.position;
    final target = side == ChestSide.left ? 0.0 : pos.maxScrollExtent;
    _chestScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _onTakeSide(ChestSide side) {
    HapticFeedback.selectionClick();
    _controller.humanTakeSide(side);
  }

  void _openLevelPicker(GameState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LevelPickerSheet(
        currentLevel: state.level,
        isLevelCleared: _controller.isLevelCleared,
        onSelectLevel: _controller.selectLevel,
      ),
    );
  }

  void _openWhyScreen(GameState state) {
    final exp = state.lastDpExplanation;
    if (exp == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WhyThisChestScreen(explanation: exp),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  PirateColors.oceanDeep,
                  PirateColors.oceanMid,
                  PirateColors.oceanDeep,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopHeader(state),
                    const SizedBox(height: 8),
                    _buildDifficultySelector(state),
                    const SizedBox(height: 8),
                    _buildScoreboard(state),
                    const SizedBox(height: 8),
                    _buildTurnBanner(state),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _buildArena(state),
                    ),
                    const SizedBox(height: 8),
                    _buildBottomDock(state),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopHeader(GameState state) {
    final firstStarter =
        state.firstTurn == PlayerTurn.human ? 'İlk hamle: Siz' : 'İlk hamle: Bilgisayar';

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: PirateColors.goldBright.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: PirateColors.goldBright.withValues(alpha: 0.55),
            ),
          ),
          child: const Icon(
            Icons.anchor_rounded,
            color: PirateColors.goldBright,
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Korsan Hazinesi',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                  color: PirateColors.textPrimary,
                ),
              ),
              Text(
                '${state.totalChests} sandık • $firstStarter',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: PirateColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openLevelPicker(state),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: PirateColors.cabinSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PirateColors.brassMuted),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bölüm ${state.level}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: PirateColors.goldBright,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: PirateColors.goldBright,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          tooltip: 'Bölümü Yeniden Başlat',
          onPressed: _controller.restartLevel,
          style: IconButton.styleFrom(
            backgroundColor: PirateColors.cabinSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: PirateColors.borderSubtle),
            ),
          ),
          icon: const Icon(
            Icons.refresh_rounded,
            size: 20,
            color: PirateColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySelector(GameState state) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PirateColors.cabinSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PirateColors.borderSubtle),
      ),
      child: Row(
        children: Difficulty.values.map((mode) {
          final selected = state.difficulty == mode;
          final subtitle = switch (mode) {
            Difficulty.easy => 'Rastgele',
            Difficulty.medium => 'Açgözlü',
            Difficulty.hard => 'DP',
          };

          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _controller.selectDifficulty(mode);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                decoration: BoxDecoration(
                  color: selected
                      ? PirateColors.goldBright
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mode.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? PirateColors.oceanDeep
                            : PirateColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? PirateColors.oceanDeep.withValues(alpha: 0.78)
                            : PirateColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildScoreboard(GameState state) {
    final humanActive =
        !state.isGameOver && state.currentTurn == PlayerTurn.human;
    final computerActive =
        !state.isGameOver && state.currentTurn == PlayerTurn.computer;

    final lastHumanText = state.lastMove?.turn == PlayerTurn.human
        ? '+${state.lastMove!.value} (${state.lastMove!.side.label})'
        : null;
    final lastCompText = state.lastMove?.turn == PlayerTurn.computer
        ? '+${state.lastMove!.value} (${state.lastMove!.side.label})'
        : null;

    return Row(
      children: [
        Expanded(
          child: _ScoreTile(
            title: 'Oyuncu',
            score: state.humanScore,
            accentColor: PirateColors.emerald,
            isActive: humanActive,
            lastMoveText: lastHumanText,
            icon: Icons.person_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ScoreTile(
            title: 'Bilgisayar',
            score: state.computerScore,
            accentColor: PirateColors.ruby,
            isActive: computerActive,
            lastMoveText: lastCompText,
            icon: Icons.smart_toy_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildTurnBanner(GameState state) {
    if (state.isGameOver) {
      final res = state.result!;
      final (String headline, Color color, IconData icon) = switch (res) {
        GameResult.humanWin => (
            'Tebrikler, Kazandınız! (${state.humanScore}–${state.computerScore})',
            PirateColors.emerald,
            Icons.emoji_events_rounded,
          ),
        GameResult.computerWin => (
            'Bilgisayar Kazandı (${state.computerScore}–${state.humanScore})',
            PirateColors.ruby,
            Icons.psychology_rounded,
          ),
        GameResult.draw => (
            'Oyun Berabere Bitti! (${state.humanScore}–${state.computerScore})',
            PirateColors.goldBright,
            Icons.handshake_rounded,
          ),
      };

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                headline,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: PirateColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isHuman = state.currentTurn == PlayerTurn.human && !state.isComputerThinking;
    final bannerColor =
        isHuman ? PirateColors.emerald : PirateColors.goldBright;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: PirateColors.cabinSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: bannerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!isHuman) ...[
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: bannerColor,
              ),
            ),
            const SizedBox(width: 8),
          ] else ...[
            Icon(Icons.touch_app_rounded, size: 18, color: bannerColor),
            const SizedBox(width: 8),
          ],
          Text(
            isHuman ? 'Sıra sizde' : 'Bilgisayar hamle yapıyor...',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: bannerColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArena(GameState state) {
    if (state.isGameOver) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PirateColors.cabinSurface.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PirateColors.borderSubtle),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Tüm sandıklar toplandı!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PirateColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Mod: ${state.difficulty.algorithmLabel}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: PirateColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _controller.restartLevel,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Tekrar Oyna'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PirateColors.textPrimary,
                      side: const BorderSide(color: PirateColors.brassMuted),
                    ),
                  ),
                  if (state.level < LevelGenerator.maxLevel)
                    FilledButton.icon(
                      onPressed: _controller.nextLevel,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text('Bölüm ${state.level + 1}'),
                      style: FilledButton.styleFrom(
                        backgroundColor: PirateColors.goldBright,
                        foregroundColor: PirateColors.oceanDeep,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final remaining = state.remainingChests;
    final maxGold = state.totalChests * 2;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GoldMinimap(
          chests: remaining,
          maxGold: maxGold,
          scrollController: _chestScrollController,
          itemExtent: _itemExtent,
          onJumpToLeft: () => _jumpToEdge(ChestSide.left),
          onJumpToRight: () => _jumpToEdge(ChestSide.right),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardHeight = math.min(138.0, constraints.maxHeight);

              if (remaining.length == 1) {
                return Center(
                  child: SizedBox(
                    height: cardHeight,
                    child: ChestCard(
                      value: remaining.first,
                      isLeftEnd: true,
                      isRightEnd: true,
                      isInteractive: state.canHumanAct,
                      onTap: () => _onTakeSide(ChestSide.left),
                    ),
                  ),
                );
              }

              if (remaining.length == 2) {
                return Center(
                  child: SizedBox(
                    height: cardHeight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ChestCard(
                          value: remaining.first,
                          isLeftEnd: true,
                          isRightEnd: false,
                          isInteractive: state.canHumanAct,
                          onTap: () => _onTakeSide(ChestSide.left),
                        ),
                        const SizedBox(width: 12),
                        ChestCard(
                          value: remaining.last,
                          isLeftEnd: false,
                          isRightEnd: true,
                          isInteractive: state.canHumanAct,
                          onTap: () => _onTakeSide(ChestSide.right),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // 3+ sandıkta: sol ve sağ alınabilir sandıklar kenarlarda sabit kalır,
              // sadece ortadaki kilitli sandıklar yatay kaydırılır.
              final interiorChests = remaining.sublist(1, remaining.length - 1);

              return Center(
                child: SizedBox(
                  height: cardHeight,
                  child: Row(
                    children: [
                      ChestCard(
                        value: remaining.first,
                        isLeftEnd: true,
                        isRightEnd: false,
                        isInteractive: state.canHumanAct,
                        onTap: () => _onTakeSide(ChestSide.left),
                      ),
                      Container(
                        width: 1.5,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: PirateColors.emerald.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, middleConstraints) {
                            final totalMiddleWidth =
                                interiorChests.length * _itemExtent - 8.0;
                            final sidePad = math.max(
                              2.0,
                              (middleConstraints.maxWidth - totalMiddleWidth) /
                                  2,
                            );

                            return ListView.builder(
                              controller: _chestScrollController,
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(horizontal: sidePad),
                              itemExtent: _itemExtent,
                              itemCount: interiorChests.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChestCard(
                                    value: interiorChests[index],
                                    isLeftEnd: false,
                                    isRightEnd: false,
                                    isInteractive: false,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      Container(
                        width: 1.5,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color:
                              PirateColors.goldBright.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      ChestCard(
                        value: remaining.last,
                        isLeftEnd: false,
                        isRightEnd: true,
                        isInteractive: state.canHumanAct,
                        onTap: () => _onTakeSide(ChestSide.right),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomDock(GameState state) {
    final leftVal = state.leftChestValue;
    final rightVal = state.rightChestValue;
    final canAct = state.canHumanAct;
    final canExplain = state.canExplainLastMove;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: canAct ? () => _onTakeSide(ChestSide.left) : null,
                icon: const Icon(Icons.chevron_left_rounded),
                label: Text(
                  leftVal != null ? 'Solu al ($leftVal)' : 'Solu al',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: PirateColors.emerald,
                  foregroundColor: PirateColors.oceanDeep,
                  disabledBackgroundColor:
                      PirateColors.cabinSurface.withValues(alpha: 0.7),
                  disabledForegroundColor:
                      PirateColors.textSecondary.withValues(alpha: 0.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: canAct ? () => _onTakeSide(ChestSide.right) : null,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.chevron_right_rounded),
                label: Text(
                  rightVal != null ? 'Sağı al ($rightVal)' : 'Sağı al',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: PirateColors.goldBright,
                  foregroundColor: PirateColors.oceanDeep,
                  disabledBackgroundColor:
                      PirateColors.cabinSurface.withValues(alpha: 0.7),
                  disabledForegroundColor:
                      PirateColors.textSecondary.withValues(alpha: 0.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: canExplain ? () => _openWhyScreen(state) : null,
          icon: Icon(
            Icons.psychology_alt_rounded,
            color: canExplain
                ? PirateColors.compassBlue
                : PirateColors.textSecondary.withValues(alpha: 0.45),
          ),
          label: Text(
            canExplain
                ? 'Neden bu sandık?'
                : state.difficulty == Difficulty.hard
                    ? 'Neden bu sandık? (Bilgisayar hamlesi bekleniyor)'
                    : 'Neden bu sandık? (Yalnızca Zor modda aktif)',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: canExplain
                  ? PirateColors.textPrimary
                  : PirateColors.textSecondary.withValues(alpha: 0.55),
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: canExplain
                ? PirateColors.compassBlue.withValues(alpha: 0.12)
                : PirateColors.cabinSurface.withValues(alpha: 0.45),
            side: BorderSide(
              color: canExplain
                  ? PirateColors.compassBlue.withValues(alpha: 0.75)
                  : PirateColors.borderSubtle.withValues(alpha: 0.5),
              width: canExplain ? 1.4 : 1,
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.title,
    required this.score,
    required this.accentColor,
    required this.isActive,
    required this.icon,
    this.lastMoveText,
  });

  final String title;
  final int score;
  final Color accentColor;
  final bool isActive;
  final IconData icon;
  final String? lastMoveText;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: PirateColors.cabinSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive ? accentColor : PirateColors.borderSubtle,
          width: isActive ? 1.8 : 1,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PirateColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontFeatures: [FontFeature.tabularFigures()],
              color: PirateColors.textPrimary,
            ),
          ),
          SizedBox(
            height: 15,
            child: lastMoveText != null
                ? Text(
                    lastMoveText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
