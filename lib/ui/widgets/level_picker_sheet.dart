import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/level_generator.dart';
import '../../theme/pirate_theme.dart';

/// 200 bölümden herhangi birine hızlıca geçiş yapmayı sağlayan alt pencere.
class LevelPickerSheet extends StatefulWidget {
  const LevelPickerSheet({
    super.key,
    required this.currentLevel,
    required this.isLevelCleared,
    required this.onSelectLevel,
  });

  final int currentLevel;
  final bool Function(int level) isLevelCleared;
  final ValueChanged<int> onSelectLevel;

  @override
  State<LevelPickerSheet> createState() => _LevelPickerSheetState();
}

class _LevelPickerSheetState extends State<LevelPickerSheet> {
  static const List<(String, int, int)> _ranges = [
    ('Tümü', 1, 200),
    ('1–50', 1, 50),
    ('51–100', 51, 100),
    ('101–150', 101, 150),
    ('151–200', 151, 200),
  ];

  int _selectedRangeIndex = 0;
  final TextEditingController _jumpController = TextEditingController();
  String? _jumpError;

  @override
  void initState() {
    super.initState();
    if (widget.currentLevel <= 50) {
      _selectedRangeIndex = 1;
    } else if (widget.currentLevel <= 100) {
      _selectedRangeIndex = 2;
    } else if (widget.currentLevel <= 150) {
      _selectedRangeIndex = 3;
    } else {
      _selectedRangeIndex = 4;
    }
  }

  @override
  void dispose() {
    _jumpController.dispose();
    super.dispose();
  }

  void _jumpToTypedLevel() {
    final parsed = int.tryParse(_jumpController.text.trim());
    if (parsed == null || parsed < 1 || parsed > 200) {
      setState(() => _jumpError = '1 ile 200 arasında bir bölüm numarası girin.');
      return;
    }
    Navigator.of(context).pop();
    widget.onSelectLevel(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final (_, startLevel, endLevel) = _ranges[_selectedRangeIndex];
    final count = endLevel - startLevel + 1;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: PirateColors.oceanMid,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: PirateColors.brassMuted, width: 1.4),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: PirateColors.textSecondary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.explore_outlined,
                      color: PirateColors.goldBright,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Bölüm Seç (1–200)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: PirateColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _jumpController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onSubmitted: (_) => _jumpToTypedLevel(),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Bölüm no yazın (ör. 97, 200)',
                          errorText: _jumpError,
                          filled: true,
                          fillColor: PirateColors.oceanDeep,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: PirateColors.borderSubtle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _jumpToTypedLevel,
                      style: FilledButton.styleFrom(
                        backgroundColor: PirateColors.goldBright,
                        foregroundColor: PirateColors.oceanDeep,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Git',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: _ranges.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final selected = index == _selectedRangeIndex;
                    return ChoiceChip(
                      label: Text(_ranges[index].$1),
                      selected: selected,
                      selectedColor: PirateColors.goldBright,
                      backgroundColor: PirateColors.cabinSurface,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: selected
                            ? PirateColors.oceanDeep
                            : PirateColors.textPrimary,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedRangeIndex = index);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 105,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.32,
                  ),
                  itemCount: count,
                  itemBuilder: (context, index) {
                    final level = startLevel + index;
                    final chests = LevelGenerator.chestCountForLevel(level);
                    final isCurrent = level == widget.currentLevel;
                    final cleared = widget.isLevelCleared(level);

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onSelectLevel(level);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? PirateColors.goldBright.withValues(alpha: 0.18)
                              : PirateColors.cabinSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrent
                                ? PirateColors.goldBright
                                : cleared
                                    ? PirateColors.emerald.withValues(alpha: 0.6)
                                    : PirateColors.borderSubtle,
                            width: isCurrent ? 1.8 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$level',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: isCurrent
                                        ? PirateColors.goldBright
                                        : PirateColors.textPrimary,
                                  ),
                                ),
                                if (cleared) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: PirateColors.emerald,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$chests sandık',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: PirateColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
