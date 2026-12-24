import 'package:material_ui/material_ui.dart';
import '../data/models/region_model.dart';
import '../services/localization_service.dart';

/// Belediye & Yerel Yönetim ilişki eşikleri ve oyun içi stratejik avantaj kuralları.
/// - %50+ Belediye İlişkisi: İmar & Ruhsat Avantajı (+%15, %75+'ta +%20 mülk geliri)
/// - %75+ Belediye İlişkisi (Denetim Kalkanı): Küçük/orta kriz cezaları -%25,
///   Kamu İhalelerinde ek -%10 yerel yönetim indirimi.
class MunicipalityHelper {
  static const double defaultRelation = 0.15;
  static const double zoningThreshold = 0.50;
  static const double auditShieldThreshold = 0.75;

  /// Bölgedeki mülk gelirlerine uygulanan İmar & Ruhsat Avantajı çarpanı.
  static double incomeMultiplier(double relation) {
    if (relation >= auditShieldThreshold) return 1.20; // +%20
    if (relation >= zoningThreshold) return 1.15; // +%15
    return 1.0;
  }

  static int incomeBonusPercent(double relation) {
    if (relation >= auditShieldThreshold) return 20;
    if (relation >= zoningThreshold) return 15;
    return 0;
  }

  static bool hasZoningAdvantage(double relation) =>
      relation >= zoningThreshold;

  static bool hasAuditShield(double relation) =>
      relation >= auditShieldThreshold;

  static Color statusColor(double relation) {
    if (relation >= auditShieldThreshold) return const Color(0xFF2DD4BF);
    if (relation >= zoningThreshold) return const Color(0xFF4ADE80);
    if (relation >= 0.30) return const Color(0xFFD4AF37);
    return Colors.white60;
  }

  static String statusLabel(double relation) {
    final loc = LocalizationService.instance;
    if (relation >= auditShieldThreshold) {
      return loc.t('muni_status_shield');
    }
    if (relation >= zoningThreshold) {
      return loc.t('muni_status_zoning');
    }
    return loc.t('muni_status_standard');
  }

  /// Herhangi bir bölgede %75+ Denetim Kalkanı aktifse true döner.
  static bool hasAnyAuditShield(List<RegionModel> regions) {
    return regions.any((r) => r.municipalityRelation >= auditShieldThreshold);
  }

  /// %75+ Denetim Kalkanı olan bölge sayısını döner.
  static int auditShieldRegionCount(List<RegionModel> regions) {
    return regions
        .where((r) => r.municipalityRelation >= auditShieldThreshold)
        .length;
  }

  /// Denetim Kalkanı aktifse Kamu İhalelerinde ek %10 indirim çarpanı (0.90).
  static double tenderCostMultiplier(List<RegionModel> regions) {
    return hasAnyAuditShield(regions) ? 0.90 : 1.0;
  }

  /// Denetim Kalkanı aktifse Zabıta/müfettiş ve kriz cezalarında %25 indirim (0.75).
  static double crisisPenaltyMultiplier(List<RegionModel> regions) {
    return hasAnyAuditShield(regions) ? 0.75 : 1.0;
  }
}
