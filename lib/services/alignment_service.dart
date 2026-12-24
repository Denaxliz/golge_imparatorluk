import 'package:material_ui/material_ui.dart';
import 'localization_service.dart';

/// Kriz ve yüksek riskli operasyonlarda oyuncunun seçebileceği yol türü.
enum MoralPathType {
  neutral,
  darkPath,
  cleanHands,
}

/// Oyuncunun tercihlerine göre Profil ve İmparatorluk Karnesi'nde gösterilen
/// dinamik kimlik / yol unvanı.
class PlayerAlignmentInfo {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final int darkChoices;
  final int cleanChoices;

  const PlayerAlignmentInfo({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.darkChoices = 0,
    this.cleanChoices = 0,
  });
}

/// Oyuncunun Karanlık Yol vs. Temiz Eller / Devletçi Yol tercihlerini,
/// İtibar (philanthropyScore) ve Emniyet ilişkisini analiz ederek dinamik unvan üretir.
class AlignmentService {
  static PlayerAlignmentInfo resolve({
    required int darkChoices,
    required int cleanChoices,
    required int philanthropyScore,
    required int policeRelation,
  }) {
    final loc = LocalizationService.instance;
    if (cleanChoices >= darkChoices + 2 && policeRelation >= 55) {
      return PlayerAlignmentInfo(
        title: loc.t('align_state_hand'),
        subtitle: loc.t('align_state_hand_sub'),
        color: const Color(0xFF38BDF8),
        icon: Icons.shield_rounded,
        darkChoices: darkChoices,
        cleanChoices: cleanChoices,
      );
    }
    if (philanthropyScore >= 55 && cleanChoices >= darkChoices) {
      return PlayerAlignmentInfo(
        title: loc.t('align_philanthropist'),
        subtitle: loc.t('align_philanthropist_sub'),
        color: const Color(0xFF4ADE80),
        icon: Icons.volunteer_activism_rounded,
        darkChoices: darkChoices,
        cleanChoices: cleanChoices,
      );
    }
    if (darkChoices >= cleanChoices + 2 || (darkChoices >= 2 && philanthropyScore < 20)) {
      return PlayerAlignmentInfo(
        title: loc.t('align_shadow_baron'),
        subtitle: loc.t('align_shadow_baron_sub'),
        color: const Color(0xFFFF4D4F),
        icon: Icons.local_fire_department_rounded,
        darkChoices: darkChoices,
        cleanChoices: cleanChoices,
      );
    }
    if (darkChoices > 0 && cleanChoices > 0) {
      return PlayerAlignmentInfo(
        title: loc.t('align_double_agent'),
        subtitle: loc.t('align_double_agent_sub'),
        color: const Color(0xFFD4AF37),
        icon: Icons.balance_rounded,
        darkChoices: darkChoices,
        cleanChoices: cleanChoices,
      );
    }
    if (cleanChoices > 0 || philanthropyScore >= 25) {
      return PlayerAlignmentInfo(
        title: loc.t('align_clean_investor'),
        subtitle: loc.t('align_clean_investor_sub'),
        color: const Color(0xFF2DD4BF),
        icon: Icons.verified_user_rounded,
        darkChoices: darkChoices,
        cleanChoices: cleanChoices,
      );
    }
    if (darkChoices > 0) {
      return PlayerAlignmentInfo(
        title: loc.t('align_dark_trader'),
        subtitle: loc.t('align_dark_trader_sub'),
        color: const Color(0xFFFB923C),
        icon: Icons.masks_rounded,
        darkChoices: darkChoices,
        cleanChoices: cleanChoices,
      );
    }
    return PlayerAlignmentInfo(
      title: loc.t('align_rising_shadow'),
      subtitle: loc.t('align_rising_shadow_sub'),
      color: const Color(0xFFD4AF37),
      icon: Icons.visibility_rounded,
      darkChoices: darkChoices,
      cleanChoices: cleanChoices,
    );
  }
}
