import 'zorluk_modu.dart';

/// Tek bir bölümün deterministik başlangıç yapılandırması.
class LevelConfig {
  const LevelConfig({
    required this.level,
    required this.chests,
    required this.firstTurn,
  });

  final int level;
  final List<int> chests;
  final PlayerTurn firstTurn;

  int get chestCount => chests.length;
  int get maxGoldValue => chestCount * 2;
}
