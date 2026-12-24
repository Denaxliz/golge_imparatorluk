import 'package:material_ui/material_ui.dart';
import '../data/story_chapters_seed.dart';
import '../models/story_chapter_model.dart';
import 'story_chapter_dialog.dart';

/// Profil ekranındaki "Kimlik & Arşiv" sekmesinde gösterilen
/// "HİKÂYE İLERLEMESİ (X / 5)" kartı ve tamamlanan bölüm günlüğü.
class StoryProgressSection extends StatelessWidget {
  final List<CompletedStoryRecord> completedRecords;

  const StoryProgressSection({
    super.key,
    required this.completedRecords,
  });

  CompletedStoryRecord? _recordFor(String chapterId) {
    for (final rec in completedRecords) {
      if (rec.chapterId == chapterId) return rec;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final total = StoryChaptersSeed.allChapters.length;
    final doneCount = completedRecords.length.clamp(0, total);
    final progress = total > 0 ? doneCount / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    size: 15,
                    color: Color(0xFFD4AF37),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'HİKÂYE İLERLEMESİ',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.1,
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                  ),
                ),
                child: Text(
                  '$doneCount / $total',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFD4AF37),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: const Color(0xFF252D3D),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFD4AF37),
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < StoryChaptersSeed.allChapters.length; i++) ...[
            _buildChapterRow(
              context,
              StoryChaptersSeed.allChapters[i],
              _recordFor(StoryChaptersSeed.allChapters[i].id),
            ),
            if (i < StoryChaptersSeed.allChapters.length - 1)
              const SizedBox(height: 7),
          ],
        ],
      ),
    );
  }

  Widget _buildChapterRow(
    BuildContext context,
    StoryChapterModel chapter,
    CompletedStoryRecord? record,
  ) {
    final isDone = record != null;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: isDone
            ? () => StoryChapterDialog.showSummary(
                  context,
                  chapter: chapter,
                  record: record,
                )
            : null,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: isDone
                ? const Color(0xFF171D29)
                : const Color(0xFF10131A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDone
                  ? const Color(0xFFD4AF37).withValues(alpha: 0.55)
                  : const Color(0xFF232A38),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: (isDone
                          ? const Color(0xFFD4AF37)
                          : Colors.white24)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isDone
                      ? Icons.check_circle_rounded
                      : Icons.lock_outline_rounded,
                  size: 15,
                  color: isDone ? const Color(0xFFD4AF37) : Colors.white38,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bölüm ${chapter.chapterNumber}: ${chapter.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDone ? Colors.white : Colors.white54,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDone
                          ? '[${record.chosenStamp}] ${record.outcomeSummary}'
                          : 'Kilit Şartı: ${chapter.triggerHint}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: isDone ? Colors.white70 : Colors.white38,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDone) ...[
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'HF ${record.completedWeek}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 9,
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Colors.white54,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
