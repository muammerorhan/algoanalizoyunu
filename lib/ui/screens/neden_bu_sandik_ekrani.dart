import 'package:flutter/material.dart';

import '../../models/dp_aciklamasi.dart';
import '../../models/zorluk_modu.dart';
import '../../theme/korsan_temasi.dart';
import '../widgets/sandik_cizimleri.dart';
import '../widgets/sandik_karti.dart';

/// Zor (Dinamik Programlama) modunda bilgisayarın yaptığı son hamlenin
/// karar anı dizisini, sol/sağ puan farklarını ve seçilen ucu gösteren ekran.
class WhyThisChestScreen extends StatefulWidget {
  const WhyThisChestScreen({
    super.key,
    required this.explanation,
  });

  final DpExplanation explanation;

  @override
  State<WhyThisChestScreen> createState() => _WhyThisChestScreenState();
}

class _WhyThisChestScreenState extends State<WhyThisChestScreen> {
  static const double _itemExtent = 90.0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      if (widget.explanation.chosenSide == ChestSide.right &&
          _scrollController.position.maxScrollExtent > 0) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpToEdge(ChestSide side) {
    if (!_scrollController.hasClients) return;
    final target = side == ChestSide.left
        ? 0.0
        : _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final exp = widget.explanation;
    final chests = exp.chestsBeforeMove;
    final choseLeft = exp.chosenSide == ChestSide.left;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Neden bu sandık?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Karar anındaki dizi başlığı ve uzun diziler için uç kısayolları
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Karar anındaki dizi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PirateColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: PirateColors.cabinSurface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: PirateColors.borderSubtle),
                    ),
                    child: Text(
                      '${chests.length} sandık',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PirateColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (chests.length > 4) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextButton.icon(
                        onPressed: () => _jumpToEdge(ChestSide.left),
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: Text(
                          'Sol uç (${exp.leftValue})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: PirateColors.emerald,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: TextButton.icon(
                        onPressed: () => _jumpToEdge(ChestSide.right),
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: Text(
                          'Sağ uç (${exp.rightValue})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: PirateColors.goldBright,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                const SizedBox(height: 10),
              SizedBox(
                height: 126,
                child: ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemExtent: _itemExtent,
                  itemCount: chests.length,
                  itemBuilder: (context, index) {
                    final isLeft = index == 0;
                    final isRight = index == chests.length - 1;
                    final isChosen = (isLeft && choseLeft) ||
                        (isRight && !choseLeft) ||
                        exp.isSingleChest;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChestCard(
                        value: chests[index],
                        isLeftEnd: isLeft,
                        isRightEnd: isRight,
                        isInteractive: false,
                        badgeText: isChosen
                            ? 'SEÇİLEN'
                            : isLeft
                                ? 'SOL'
                                : isRight
                                    ? 'SAĞ'
                                    : null,
                        highlightColor: isChosen
                            ? PirateColors.compassBlue
                            : (isLeft
                                ? PirateColors.emerald
                                : PirateColors.goldBright),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Beklenen puan farkı bölümü
              const Text(
                'Beklenen puan farkı',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PirateColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _ScoreDiffTile(
                title: 'Sol uç (${exp.leftValue})',
                diffText: DpExplanation.formatSigned(exp.leftScoreDiff),
                diffValue: exp.leftScoreDiff,
                isChosen: choseLeft,
              ),
              const SizedBox(height: 8),
              _ScoreDiffTile(
                title: 'Sağ uç (${exp.rightValue})',
                diffText: DpExplanation.formatSigned(exp.rightScoreDiff),
                diffValue: exp.rightScoreDiff,
                isChosen: !choseLeft && !exp.isSingleChest,
              ),
              if (exp.isSingleChest) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PirateColors.cabinSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: PirateColors.borderSubtle),
                  ),
                  child: const Text(
                    'Sırada yalnızca tek sandık kaldığı için sol ve sağ uç aynı sandığı gösterir.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: PirateColors.textSecondary,
                    ),
                  ),
                ),
              ],
              if (exp.priorScoreDiff != 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PirateColors.cabinSurface.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: PirateColors.borderSubtle),
                  ),
                  child: Text(
                    'Yukarıdaki değerler karar anındaki kalan ${chests.length} sandık için en iyi farktır. '
                    'Önceki hamlelerden gelen ${DpExplanation.formatSigned(exp.priorScoreDiff)} fark eklendiğinde '
                    'oyun sonu toplam farkı: Sol ${DpExplanation.formatSigned(exp.totalLeftScoreDiff)}, '
                    'Sağ ${DpExplanation.formatSigned(exp.totalRightScoreDiff)}.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: PirateColors.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Seçim sonucu bandı
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PirateColors.emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: PirateColors.emerald.withValues(alpha: 0.65),
                    width: 1.4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: PirateColors.emerald,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${exp.chosenSide.label} seçildi (${exp.chosenValue} altın).',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: PirateColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      exp.isSingleChest
                          ? 'Kalan son sandıktaki ${exp.chosenValue} altın bilgisayara eklendi.'
                          : 'Bilgisayar, sizin de her turda en iyi yanıtı vereceğinizi varsayarak '
                              'sol uç için ${DpExplanation.formatSigned(exp.leftScoreDiff)}, '
                              'sağ uç için ${DpExplanation.formatSigned(exp.rightScoreDiff)} puan farkı hesapladı '
                              've daha yüksek farkı veren ${exp.chosenSide.label.toLowerCase()}u seçti.',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: PirateColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Center(child: OpenTreasureIllustration(height: 112)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreDiffTile extends StatelessWidget {
  const _ScoreDiffTile({
    required this.title,
    required this.diffText,
    required this.diffValue,
    required this.isChosen,
  });

  final String title;
  final String diffText;
  final int diffValue;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final Color diffColor = diffValue > 0
        ? PirateColors.emerald
        : diffValue < 0
            ? PirateColors.ruby
            : PirateColors.textPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: isChosen
            ? PirateColors.compassBlue.withValues(alpha: 0.14)
            : PirateColors.cabinSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isChosen
              ? PirateColors.compassBlue
              : PirateColors.borderSubtle,
          width: isChosen ? 1.8 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isChosen ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: isChosen
                ? PirateColors.compassBlue
                : PirateColors.textSecondary.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: PirateColors.textPrimary,
              ),
            ),
          ),
          Text(
            diffText,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: diffColor,
            ),
          ),
        ],
      ),
    );
  }
}
