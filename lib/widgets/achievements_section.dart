import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/achievement_model.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Profil ekranında gösterilen, görev ilerlemelerini ve "Ödülü Al"
/// aksiyonlarını yöneten modüler Görevler & Başarımlar bileşeni.
class AchievementsSection extends StatelessWidget {
  final List<AchievementModel> achievements;
  final Set<String>? claimedIds;
  final Set<String>? claimingIds;
  final void Function(AchievementModel achievement) onClaimReward;

  const AchievementsSection({
    super.key,
    required this.achievements,
    this.claimedIds,
    this.claimingIds,
    required this.onClaimReward,
  });

  bool _isItemClaimed(AchievementModel item) =>
      item.isClaimed || (claimedIds?.contains(item.id) ?? false);

  bool _canClaimItem(AchievementModel item) =>
      item.isCompleted &&
      !_isItemClaimed(item) &&
      !(claimingIds?.contains(item.id) ?? false);

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final en = loc.isEnglish;
    final completedCount = achievements.where((a) => a.isCompleted).length;
    final claimableCount = achievements.where(_canClaimItem).length;
    final totalProgress = achievements.isEmpty
        ? 0.0
        : (completedCount / achievements.length).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: claimableCount > 0
              ? const Color(0xFFD4AF37).withValues(alpha: 0.7)
              : const Color(0xFF262C3A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 16,
                      color: Color(0xFFD4AF37),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        en
                            ? 'UNDERGROUND ACHIEVEMENTS (${achievements.length})'
                            : 'YERALTI BAŞARIMLARI (${achievements.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.0,
                          color: Color(0xFFD4AF37),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (claimableCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD4AF37)),
                  ),
                  child: Text(
                    loc.tf('ach_rewards_ready', {'count': '$claimableCount'}),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                )
              else
                Text(
                  '$completedCount / ${achievements.length}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Color(0xFFF3E5AB),
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            loc.t('ach_desc'),
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white54,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: totalProgress,
              minHeight: 6,
              backgroundColor: const Color(0xFF0C1018),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFD4AF37),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < achievements.length; i++) ...[
            _buildAchievementCard(achievements[i]),
            if (i < achievements.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildAchievementCard(AchievementModel item) {
    final loc = LocalizationService.instance;
    final isClaimed = _isItemClaimed(item);
    final canClaim = _canClaimItem(item);
    final titleKey = 'ach_${item.id}_title';
    final descKey = 'ach_${item.id}_desc';
    final localizedTitle = loc.t(titleKey) != titleKey ? loc.t(titleKey) : item.title;
    final localizedDesc = loc.t(descKey) != descKey ? loc.t(descKey) : item.description;
    final statusText = isClaimed
        ? loc.t('ach_claimed')
        : (item.isCompleted ? loc.t('ach_completed') : item.progressText);
    final accent = isClaimed
        ? const Color(0xFF4ADE80)
        : (canClaim ? const Color(0xFFD4AF37) : const Color(0xFF38BDF8));

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: canClaim
              ? const Color(0xFFD4AF37)
              : (isClaimed
                  ? const Color(0xFF4ADE80).withValues(alpha: 0.45)
                  : const Color(0xFF252C3A)),
          width: canClaim ? 1.4 : 1.0,
        ),
        boxShadow: canClaim
            ? [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isClaimed
                    ? Icons.verified_rounded
                    : (canClaim
                        ? Icons.emoji_events_rounded
                        : Icons.flag_outlined),
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  localizedTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            localizedDesc,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white60,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 5,
              backgroundColor: const Color(0xFF232937),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  loc.tf('ach_reward_line', {
                    'money': MoneyFormatter.format(item.rewardMoney),
                    'net': '${(item.rewardNetwork * 100).round()}',
                  }),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFFF3E5AB),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (canClaim)
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      AppHaptics.medium();
                      onClaimReward(item);
                    },
                    child: Text(
                      loc.t('ach_claim_btn'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                )
              else if (isClaimed)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: Color(0xFF4ADE80),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        loc.isEnglish ? 'Claimed' : 'Alındı',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4ADE80),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
