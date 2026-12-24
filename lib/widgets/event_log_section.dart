import 'package:material_ui/material_ui.dart';
import '../models/event_log_model.dart';
import '../services/localization_service.dart';

/// Oyundaki son 15 kritik olayı hafta numarasıyla birlikte şık bir
/// zaman tüneli (timeline) biçiminde gösteren İstihbarat Arşivi kartı.
class EventLogSection extends StatelessWidget {
  final List<EventLogModel> events;

  const EventLogSection({
    super.key,
    required this.events,
  });

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  loc.t('log_archive_title'),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${events.length} / 15',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            loc.t('log_archive_desc'),
            style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.35),
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF10131A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF232937)),
              ),
              child: Text(
                loc.t('log_archive_empty'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.white54,
                  height: 1.4,
                ),
              ),
            )
          else
            Column(
              children: List.generate(events.length, (index) {
                return _buildTimelineRow(
                  events[index],
                  isLast: index == events.length - 1,
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(EventLogModel event, {required bool isLast}) {
    final accent = _categoryColor(event.category);
    final icon = _categoryIcon(event.category);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sol zaman tüneli düğümü ve dikey çizgi
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(color: accent, width: 1.2),
                  ),
                  child: Icon(icon, size: 12, color: accent),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: const Color(0xFF262D3D),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Sağ olay detay kartı
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 9),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF10131A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${LocalizationService.instance.t('hud_week_short')} ${event.week} • ${event.category.localizedLabel}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    event.localizedTitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (event.localizedDetail.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      event.localizedDetail,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white60,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _categoryColor(EventLogCategory category) {
    switch (category) {
      case EventLogCategory.property:
        return const Color(0xFF4ADE80);
      case EventLogCategory.upgrade:
        return const Color(0xFF38BDF8);
      case EventLogCategory.silent:
        return const Color(0xFF7DD3FC);
      case EventLogCategory.regionUnlock:
        return const Color(0xFF2DD4BF);
      case EventLogCategory.crisis:
        return const Color(0xFFFF4D4F);
      case EventLogCategory.rival:
        return const Color(0xFFC084FC);
      case EventLogCategory.rankUp:
        return const Color(0xFFD4AF37);
      case EventLogCategory.economy:
        return const Color(0xFF60A5FA);
      case EventLogCategory.lifestyle:
        return const Color(0xFFF472B6);
      case EventLogCategory.story:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _categoryIcon(EventLogCategory category) {
    switch (category) {
      case EventLogCategory.property:
        return Icons.domain_add_rounded;
      case EventLogCategory.upgrade:
        return Icons.trending_up_rounded;
      case EventLogCategory.silent:
        return Icons.visibility_off_rounded;
      case EventLogCategory.regionUnlock:
        return Icons.lock_open_rounded;
      case EventLogCategory.crisis:
        return Icons.gavel_rounded;
      case EventLogCategory.rival:
        return Icons.visibility_rounded;
      case EventLogCategory.rankUp:
        return Icons.workspace_premium_rounded;
      case EventLogCategory.economy:
        return Icons.account_balance_rounded;
      case EventLogCategory.lifestyle:
        return Icons.diamond_rounded;
      case EventLogCategory.story:
        return Icons.auto_stories_rounded;
    }
  }
}
