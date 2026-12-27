import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/reputation_models.dart';
import '../services/localization_service.dart';
import 'confirm_dialog.dart';
import 'dialog_cover_banner.dart';
import 'tactile_card.dart';

/// Koyu / altın temalı, taşma korumalı "Hayırseverlik & Vakıf (Temiz Yüz)" penceresi.
/// - Okul / Kütüphane / Cami yaptırma
/// - Haftalık Öğrenci Bursu yönetimi
/// - Yardım Vakfı kurma (yasal gelir aklama limit artışı)
class PhilanthropyDialog extends StatefulWidget {
  final PhilanthropyStateModel state;
  final double Function() getCurrentBalance;
  final bool Function(PublicWorkModel work) onBuildPublicWork;
  final bool Function() onFoundFoundation;
  final void Function(int newScholarshipCount) onUpdateScholarships;

  const PhilanthropyDialog({
    super.key,
    required this.state,
    required this.getCurrentBalance,
    required this.onBuildPublicWork,
    required this.onFoundFoundation,
    required this.onUpdateScholarships,
  });

  static Future<void> show(
    BuildContext context, {
    required PhilanthropyStateModel state,
    required double Function() getCurrentBalance,
    required bool Function(PublicWorkModel work) onBuildPublicWork,
    required bool Function() onFoundFoundation,
    required void Function(int newScholarshipCount) onUpdateScholarships,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PhilanthropyDialog(
        state: state,
        getCurrentBalance: getCurrentBalance,
        onBuildPublicWork: onBuildPublicWork,
        onFoundFoundation: onFoundFoundation,
        onUpdateScholarships: onUpdateScholarships,
      ),
    );
  }

  @override
  State<PhilanthropyDialog> createState() => _PhilanthropyDialogState();
}

class _PhilanthropyDialogState extends State<PhilanthropyDialog> {
  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final model = widget.state;
    final balance = widget.getCurrentBalance();
    final canAffordFoundation =
        !model.hasFoundation && balance >= PhilanthropyStateModel.foundationCost;

    return Dialog(
      backgroundColor: const Color(0xFF10141D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFD4AF37), width: 1.3),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Ambiyans Banner
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(17),
              ),
              child: SizedBox(
                height: 130,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      FeatureCoverAssets.philanthropy,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF1A221E),
                              Color(0xFF131823),
                              Color(0xFF201A10),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4ADE80)
                                  .withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                            child: const Icon(
                              Icons.volunteer_activism_rounded,
                              size: 28,
                              color: Color(0xFF4ADE80),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Alttan üste koyu okunabilirlik maskesi
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            const Color(0xFF10141D).withValues(alpha: 0.96),
                            const Color(0xFF10141D).withValues(alpha: 0.50),
                            Colors.black.withValues(alpha: 0.25),
                          ],
                          stops: const [0.0, 0.58, 1.0],
                        ),
                      ),
                    ),
                    // Üst satır: rozet ve kapatma butonu
                    Positioned(
                      top: 8,
                      left: 12,
                      right: 8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFF4ADE80)
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.volunteer_activism_rounded,
                                    size: 11,
                                    color: Color(0xFF4ADE80),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      model.publicTitle.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        letterSpacing: 0.7,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF4ADE80),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.black.withValues(alpha: 0.58),
                            shape: const CircleBorder(),
                            child: IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Colors.white70,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Alt başlık & bakiye bilgisi
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            loc.t('phil_title'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              letterSpacing: 0.9,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFF3E5AB),
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 8),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${model.publicTitle} • ${loc.tf('phil_balance', {'balance': MoneyFormatter.formatTl(balance)})}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // İtibar Çubuğu & Özet Rozetleri
            Container(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
              decoration: BoxDecoration(
                color: const Color(0xFF141925),
                border: Border(
                  top: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                  ),
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.t('phil_score_label'),
                        style: const TextStyle(
                          fontSize: 9,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white54,
                        ),
                      ),
                      Text(
                        '${model.philanthropyScore} / 100',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF4ADE80),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (model.philanthropyScore / 100.0).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: const Color(0xFF0C1018),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF4ADE80),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      _statPill(
                        loc.tf('phil_weekly_radar', {
                          'val':
                              (model.weeklyPassiveRadarDrop * 100).toStringAsFixed(1),
                        }),
                        const Color(0xFF38BDF8),
                      ),
                      _statPill(
                        loc.tf('phil_scholarship_pill', {
                          'count': '${model.activeScholarshipCount}',
                          'cost': MoneyFormatter.formatTl(
                            model.totalWeeklyScholarshipCost,
                          ),
                        }),
                        const Color(0xFFFBBF24),
                      ),
                      _statPill(
                        model.hasFoundation
                            ? loc.t('phil_foundation_active_pill')
                            : loc.t('phil_foundation_none_pill'),
                        model.hasFoundation
                            ? const Color(0xFF4ADE80)
                            : Colors.white54,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Kaydırılabilir İçerik
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. YARDIM VAKFI KUR
                    _buildFoundationCard(
                      model: model,
                      canAfford: canAffordFoundation,
                    ),
                    const SizedBox(height: 12),

                    // 2. ÖĞRENCİ BURSU VER
                    _buildScholarshipCard(model),
                    const SizedBox(height: 14),

                    // 3. KALICI KAMU ESERLERİ (KÜTÜPHANE / CAMİ / OKUL)
                    Text(
                      loc.t('phil_works_header'),
                      style: const TextStyle(
                        fontSize: 9.8,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (int i = 0;
                        i < PublicWorkCatalog.allWorks.length;
                        i++) ...[
                      _buildPublicWorkCard(
                        PublicWorkCatalog.allWorks[i],
                        model: model,
                        balance: balance,
                      ),
                      if (i < PublicWorkCatalog.allWorks.length - 1)
                        const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ),

            // Alt Kapat Butonu
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF31394D)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(loc.t('close')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoundationCard({
    required PhilanthropyStateModel model,
    required bool canAfford,
  }) {
    final loc = LocalizationService.instance;
    final active = model.hasFoundation;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF13221B) : const Color(0xFF161B26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active
              ? const Color(0xFF4ADE80).withValues(alpha: 0.75)
              : const Color(0xFFD4AF37).withValues(alpha: 0.65),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_rounded,
                size: 19,
                color: active
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFFD4AF37),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  loc.t('phil_foundation_title'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              if (active)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    loc.t('phil_active_badge'),
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4ADE80),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            loc.t('phil_foundation_desc'),
            style: const TextStyle(fontSize: 10.5, color: Colors.white70, height: 1.35),
          ),
          if (!active) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAfford
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF232A38),
                  foregroundColor: canAfford ? Colors.black : Colors.white38,
                  disabledBackgroundColor: const Color(0xFF232A38),
                  disabledForegroundColor: Colors.white38,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: canAfford
                    ? () {
                        AppHaptics.medium();
                        if (widget.onFoundFoundation()) {
                          setState(() {});
                        }
                      }
                    : null,
                icon: const Icon(Icons.foundation_rounded, size: 16),
                label: Text(
                  loc.tf('phil_foundation_btn', {
                    'cost': MoneyFormatter.formatTl(
                      PhilanthropyStateModel.foundationCost,
                    ),
                  }),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScholarshipCard(PhilanthropyStateModel model) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF151A25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: Color(0xFF38BDF8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  loc.t('phil_scholarship_title'),
                  style: const TextStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '${model.activeScholarshipCount} / ${PhilanthropyStateModel.maxScholarships}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF38BDF8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            loc.tf('phil_scholarship_desc', {
              'each': MoneyFormatter.formatTl(
                PhilanthropyStateModel.scholarshipWeeklyCostEach,
              ),
              'loyalty': (model.weeklyLoyaltyBonus * 100).toStringAsFixed(1),
              'rep': '${model.weeklyReputationGain}',
            }),
            style: const TextStyle(
              fontSize: 10.3,
              color: Colors.white60,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    disabledForegroundColor: Colors.white24,
                    side: const BorderSide(color: Color(0xFF344055)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: model.activeScholarshipCount > 0
                      ? () {
                          widget.onUpdateScholarships(
                            model.activeScholarshipCount - 1,
                          );
                          setState(() {});
                        }
                      : null,
                  icon: const Icon(Icons.remove_rounded, size: 16),
                  label: Text(
                    loc.t('phil_scholarship_dec'),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: const Color(0xFF222A38),
                    disabledForegroundColor: Colors.white30,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: model.activeScholarshipCount <
                          PhilanthropyStateModel.maxScholarships
                      ? () {
                          widget.onUpdateScholarships(
                            model.activeScholarshipCount + 1,
                          );
                          setState(() {});
                        }
                      : null,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    loc.t('phil_scholarship_inc'),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPublicWorkCard(
    PublicWorkModel work, {
    required PhilanthropyStateModel model,
    required double balance,
  }) {
    final loc = LocalizationService.instance;
    final isBuilt = model.hasBuiltWork(work.id);
    final canAfford = !isBuilt && balance >= work.buildCost;
    final accent = work.accentColor;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isBuilt ? const Color(0xFF12211B) : const Color(0xFF151925),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isBuilt
              ? const Color(0xFF4ADE80).withValues(alpha: 0.7)
              : accent.withValues(alpha: 0.45),
        ),
      ),
      child: Stack(
        children: [
          if (work.imagePath != null)
            Positioned.fill(
              child: Image.asset(
                work.imagePath!,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (work.imagePath != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: isBuilt
                        ? const [
                            Color.fromRGBO(10, 24, 18, 0.92),
                            Color.fromRGBO(10, 20, 16, 0.62),
                          ]
                        : const [
                            Color.fromRGBO(10, 15, 22, 0.90),
                            Color.fromRGBO(10, 15, 22, 0.55),
                          ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(work.icon, size: 18, color: accent),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            work.localizedTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            work.localizedSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.8,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _statPill(
                      loc.tf('phil_rep_pill', {'val': '${work.reputationBonus}'}),
                      const Color(0xFF4ADE80),
                    ),
                    _statPill(
                      loc.tf('phil_radar_red_pill', {
                        'val': '${(work.radarGainReduction * 100).round()}',
                      }),
                      const Color(0xFF38BDF8),
                    ),
                    _statPill(
                      loc.tf('phil_radar_drop_pill', {
                        'val': (work.weeklyRadarDrop * 100).toStringAsFixed(1),
                      }),
                      const Color(0xFFD4AF37),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                if (isBuilt)
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Color(0xFF4ADE80),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          loc.t('phil_work_built'),
                          style: const TextStyle(
                            fontSize: 10.2,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4ADE80),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 33,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            canAfford ? accent : const Color(0xFF232A38),
                        foregroundColor:
                            canAfford ? Colors.black : Colors.white38,
                        disabledBackgroundColor: const Color(0xFF232A38),
                        disabledForegroundColor: Colors.white38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: canAfford
                          ? () async {
                              final ok = await showActionConfirmDialog(
                                context,
                                title: work.localizedTitle,
                                description:
                                    'Bu hayır eseri yaptırılıp Vakıf/İtibar bonusu aktifleştirilsin mi?',
                                costTl: work.buildCost,
                                effectSummary:
                                    'İtibar +${work.reputationBonus} • Radar artışı -%${(work.radarGainReduction * 100).round()} • Haftalık Radar -%${(work.weeklyRadarDrop * 100).toStringAsFixed(1)}',
                                confirmLabel: 'Yaptır',
                              );
                              if (ok && mounted) {
                                AppHaptics.medium();
                                if (widget.onBuildPublicWork(work)) {
                                  setState(() {});
                                }
                              }
                            }
                          : null,
                      child: Text(
                        loc.tf('phil_work_build_btn', {
                          'cost': MoneyFormatter.formatTl(work.buildCost),
                        }),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
