import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/story_chapters_seed.dart';
import '../models/story_chapter_model.dart';

/// İnteraktif hikâye bölümlerini sinematik koyu tema, altın/kırmızı vurgu,
/// karakter portresi ve etki rozetli 2 karar seçeneğiyle gösteren pencere.
class StoryChapterDialog extends StatelessWidget {
  final StoryChapterModel chapter;
  final double currentBalance;
  final double radarGainMultiplier;
  final CompletedStoryRecord? completedRecord;

  const StoryChapterDialog({
    super.key,
    required this.chapter,
    required this.currentBalance,
    this.radarGainMultiplier = 1.0,
    this.completedRecord,
  });

  /// Oyuncunun karar vermesi gereken canlı hikâye bölümünü açar.
  static Future<StoryChoice?> show(
    BuildContext context, {
    required StoryChapterModel chapter,
    required double currentBalance,
    double radarGainMultiplier = 1.0,
  }) {
    return showDialog<StoryChoice>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StoryChapterDialog(
        chapter: chapter,
        currentBalance: currentBalance,
        radarGainMultiplier: radarGainMultiplier,
      ),
    );
  }

  /// Tamamlanmış bir bölümün hikâyesini ve verilen kararı tekrar okumak için açar.
  static Future<void> showSummary(
    BuildContext context, {
    required StoryChapterModel chapter,
    required CompletedStoryRecord record,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => StoryChapterDialog(
        chapter: chapter,
        currentBalance: 0,
        completedRecord: record,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReadOnly = completedRecord != null;
    final totalChapters = StoryChaptersSeed.allChapters.length;

    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.78),
          width: 1.5,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF161925),
                Color(0xFF1A1116),
              ],
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Sinematik Üst Kapak Görseli + Bölüm Rozetleri + Başlık
                _buildTopCoverBanner(
                  totalChapters: totalChapters,
                  isReadOnly: isReadOnly,
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hikâye Metni Kutusu
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E121B).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF2B3242),
                          ),
                        ),
                        child: Text(
                          chapter.narrativeText,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.55,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      if (isReadOnly) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF14221B),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: const Color(0xFF4ADE80)
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 14,
                                    color: Color(0xFF4ADE80),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'VERİLEN KARAR: ${completedRecord!.chosenStamp}',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                      color: Color(0xFF4ADE80),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                completedRecord!.outcomeSummary,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'KAPAT',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ] else ...[
                        const Text(
                          'KARARINI SEÇ:',
                          style: TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.bold,
                            color: Colors.white54,
                          ),
                        ),
                        const SizedBox(height: 9),
                        _buildChoiceCard(
                          context,
                          choice: chapter.choiceA,
                          accentColor: const Color(0xFFD4AF37),
                        ),
                        const SizedBox(height: 10),
                        _buildChoiceCard(
                          context,
                          choice: chapter.choiceB,
                          accentColor: const Color(0xFFFF4D4F),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopCoverBanner({
    required int totalChapters,
    required bool isReadOnly,
  }) {
    final path = chapter.imagePath;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
      child: SizedBox(
        height: 174,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (path != null)
              Image.asset(
                path,
                fit: BoxFit.cover,
                alignment: chapter.id == 'story_ch1'
                    ? Alignment.topCenter
                    : Alignment.center,
                errorBuilder: (_, _, _) => _coverFallback(),
              )
            else
              _coverFallback(),

            // Sinematik koyu degrade katmanı
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.58),
                    Colors.black.withValues(alpha: 0.25),
                    const Color(0xFF14151E).withValues(alpha: 0.94),
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),

            // Alt altın ayırıcı çizgi
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 1.4,
                color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
              ),
            ),

            // Üst Bölüm ve Senaryo Rozetleri
            Positioned(
              top: 12,
              left: 14,
              right: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A0D10).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFFFF4D4F).withValues(alpha: 0.85),
                      ),
                    ),
                    child: Text(
                      'BÖLÜM ${chapter.chapterNumber} / $totalChapters',
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFF6B6B),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15130D).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.78),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_stories_rounded,
                          size: 11,
                          color: Color(0xFFD4AF37),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isReadOnly
                              ? 'HF ${completedRecord!.completedWeek} ARŞİVİ'
                              : 'SENARYO OLAYI',
                          style: const TextStyle(
                            fontSize: 9,
                            letterSpacing: 0.9,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Alt Başlık, Alt Başlık & Konuşmacı Bilgisi
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    chapter.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF3E5AB),
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chapter.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      '${chapter.speakerName} • ${chapter.speakerRole}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverFallback() {
    return Container(
      color: const Color(0xFF1A1E2B),
      child: const Center(
        child: Icon(
          Icons.auto_stories_rounded,
          size: 44,
          color: Color(0xFFD4AF37),
        ),
      ),
    );
  }

  Widget _buildChoiceCard(
    BuildContext context, {
    required StoryChoice choice,
    required Color accentColor,
  }) {
    final cost = choice.balanceDelta < 0 ? -choice.balanceDelta : 0.0;
    final canAfford = currentBalance >= cost;
    final badges = _buildImpactBadges(choice);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: canAfford ? () => Navigator.of(context).pop(choice) : null,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: canAfford
                ? const Color(0xFF141824)
                : const Color(0xFF12151E).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: canAfford
                  ? accentColor.withValues(alpha: 0.72)
                  : const Color(0xFF2B3140),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      choice.label,
                      style: TextStyle(
                        fontSize: 12.2,
                        height: 1.38,
                        color: canAfford ? Colors.white : Colors.white38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: (canAfford ? accentColor : Colors.white24)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: canAfford ? accentColor : Colors.white24,
                        width: 1.3,
                      ),
                    ),
                    child: Text(
                      canAfford ? choice.stampText : 'YETERSİZ',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: canAfford ? accentColor : Colors.white38,
                      ),
                    ),
                  ),
                ],
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: badges,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildImpactBadges(StoryChoice choice) {
    final items = <Widget>[];

    if (choice.balanceDelta != 0) {
      final isGain = choice.balanceDelta > 0;
      items.add(
        _badge(
          'Bakiye ${isGain ? '+' : '-'}${MoneyFormatter.formatTl(choice.balanceDelta.abs())}',
          isGain ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B),
        ),
      );
    }
    if (choice.radarDelta != 0) {
      final eff = choice.radarDelta > 0
          ? choice.radarDelta * radarGainMultiplier
          : choice.radarDelta;
      final pct = (eff * 100).round();
      items.add(
        _badge(
          'Radar ${pct > 0 ? '+' : ''}%$pct',
          eff < 0 ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B),
        ),
      );
    }
    if (choice.networkDelta != 0) {
      final pct = (choice.networkDelta * 100).round();
      items.add(
        _badge(
          'Ağ ${pct > 0 ? '+' : ''}%$pct',
          choice.networkDelta > 0
              ? const Color(0xFF38BDF8)
              : const Color(0xFFFF6B6B),
        ),
      );
    }
    if (choice.prestigeDelta != 0) {
      items.add(
        _badge(
          'Prestij ${choice.prestigeDelta > 0 ? '+' : ''}${choice.prestigeDelta} P',
          const Color(0xFFD4AF37),
        ),
      );
    }
    if (choice.intelFilesDelta != 0) {
      items.add(
        _badge(
          '+${choice.intelFilesDelta} Şantaj Dosyası',
          const Color(0xFFC084FC),
        ),
      );
    }

    return items;
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.48)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.2,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
