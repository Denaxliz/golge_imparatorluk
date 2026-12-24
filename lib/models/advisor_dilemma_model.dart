import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/advisor_dilemmas_seed.dart';
import '../services/content_pool_service.dart';
import 'advisor_model.dart';

/// Bir kurmay ikilemindeki oyuncu karar seçeneği.
class AdvisorDilemmaOption {
  final String id;
  final String label;
  final String effectSummary;
  final String outcomeNote;
  final Color accentColor;
  final double balanceDelta;
  final double loyaltyDelta;
  final double radarDelta;
  final double networkDelta;
  final int intelFilesDelta;

  const AdvisorDilemmaOption({
    required this.id,
    required this.label,
    required this.effectSummary,
    required this.outcomeNote,
    required this.accentColor,
    this.balanceDelta = 0.0,
    this.loyaltyDelta = 0.0,
    this.radarDelta = 0.0,
    this.networkDelta = 0.0,
    this.intelFilesDelta = 0,
  });
}

/// 4 Gölge Kurmayı için hafta atlamada tetiklenebilen kişisel ihanet / sadakat olayı.
class AdvisorDilemmaEvent {
  final String id;
  final String advisorId;
  final String advisorName;
  final String advisorRoleTitle;
  final String imagePath;
  final Color accentColor;
  final IconData fallbackIcon;
  final String headline;
  final String description;
  final List<AdvisorDilemmaOption> options;

  const AdvisorDilemmaEvent({
    required this.id,
    required this.advisorId,
    required this.advisorName,
    required this.advisorRoleTitle,
    required this.imagePath,
    required this.accentColor,
    required this.fallbackIcon,
    required this.headline,
    required this.description,
    required this.options,
  });
}

/// 4 çekirdek kurmay için tekrar önleyici (10 hafta cooldown / shuffle bag)
/// kişisel ikilem seçici.
class AdvisorDilemmaCatalog {
  static AdvisorDilemmaEvent? pickWeeklyDilemma({
    required List<AdvisorModel> advisors,
    required int week,
    required Random random,
    required double triggerChance,
    ContentPoolService? contentPool,
  }) {
    final hired = advisors.where((a) => a.isHired).toList();
    if (hired.isEmpty || week < 3) return null;

    // Düşük sadakatli kurmay varsa tetiklenme ihtimali artar.
    final lowLoyaltyAdvisors = hired.where((a) => a.loyalty < 55).toList();
    final effectiveChance = lowLoyaltyAdvisors.isNotEmpty
        ? (triggerChance + 0.25).clamp(0.0, 0.85)
        : triggerChance;
    if (random.nextDouble() > effectiveChance) return null;

    // Öncelik düşük sadakatli kurmayların olay havuzu, yoksa tüm işe alınanlar
    final targetAdvisors =
        lowLoyaltyAdvisors.isNotEmpty ? lowLoyaltyAdvisors : hired;
    final eventPool = <AdvisorDilemmaEvent>[
      for (final adv in targetAdvisors)
        ...AdvisorDilemmasSeed.eventsForAdvisor(adv),
    ];
    if (eventPool.isEmpty) return null;

    if (contentPool != null) {
      return contentPool.pickFresh(
        pool: eventPool,
        idOf: (e) => e.id,
        currentWeek: week,
        random: random,
        cooldownWeeks: 10,
      );
    }

    return eventPool[random.nextInt(eventPool.length)];
  }
}
