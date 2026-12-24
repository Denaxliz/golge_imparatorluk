import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/event_chain_model.dart';
import 'dialog_cover_banner.dart';

/// 3 haftaya yayılan mini görev / olay zincirinin mevcut aşamasını gösteren pencere.
class EventChainDialog extends StatelessWidget {
  final EventChainModel chain;
  final EventChainStage stage;
  final double currentBalance;

  const EventChainDialog({
    super.key,
    required this.chain,
    required this.stage,
    required this.currentBalance,
  });

  static Future<EventChainChoice?> show(
    BuildContext context, {
    required EventChainModel chain,
    required EventChainStage stage,
    required double currentBalance,
  }) {
    return showDialog<EventChainChoice>(
      context: context,
      barrierDismissible: true,
      builder: (_) => EventChainDialog(
        chain: chain,
        stage: stage,
        currentBalance: currentBalance,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.8),
          width: 1.5,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DialogCoverBanner(
                imagePath: chain.coverImagePath,
                badgeText: chain.badgeLabel,
                rightBadgeText:
                    'AŞAMA ${stage.stageNumber} / ${chain.stages.length}',
                title: chain.title,
                subtitle: stage.stageTitle,
                accentColor: const Color(0xFFF59E0B),
                fallbackIcon: Icons.timeline_rounded,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151925),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: const Color(0xFF293245)),
                      ),
                      child: Text(
                        stage.description,
                        style: const TextStyle(
                          fontSize: 12.8,
                          height: 1.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildChoiceTile(
                      context,
                      choice: stage.choiceA,
                      accentColor: const Color(0xFFD4AF37),
                    ),
                    const SizedBox(height: 10),
                    _buildChoiceTile(
                      context,
                      choice: stage.choiceB,
                      accentColor: const Color(0xFF38BDF8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceTile(
    BuildContext context, {
    required EventChainChoice choice,
    required Color accentColor,
  }) {
    final cost = choice.cleanCashDelta < 0 ? -choice.cleanCashDelta : 0.0;
    final canAfford = currentBalance >= cost;
    final badges = _buildBadges(choice);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: canAfford ? () => Navigator.of(context).pop(choice) : null,
        borderRadius: BorderRadius.circular(11),
        child: Ink(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: const Color(0xFF141824),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: canAfford
                  ? accentColor.withValues(alpha: 0.72)
                  : const Color(0xFF283042),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      choice.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: canAfford ? Colors.white : Colors.white38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (canAfford ? accentColor : Colors.white24)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: canAfford ? accentColor : Colors.white24,
                      ),
                    ),
                    child: Text(
                      canAfford ? choice.stampText : 'YETERSİZ',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: canAfford ? accentColor : Colors.white38,
                      ),
                    ),
                  ),
                ],
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 7),
                Wrap(spacing: 6, runSpacing: 4, children: badges),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBadges(EventChainChoice c) {
    final list = <Widget>[];
    if (c.cleanCashDelta != 0) {
      final isGain = c.cleanCashDelta > 0;
      list.add(
        _pill(
          '${isGain ? '+' : '-'}${MoneyFormatter.formatTl(c.cleanCashDelta.abs())}',
          isGain ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B),
        ),
      );
    }
    if (c.dirtyCashDelta > 0) {
      list.add(
        _pill(
          '+${MoneyFormatter.formatTl(c.dirtyCashDelta)} İzli',
          const Color(0xFFFB923C),
        ),
      );
    }
    if (c.radarDelta != 0) {
      final pct = (c.radarDelta * 100).round();
      list.add(
        _pill(
          'Radar ${pct > 0 ? '+' : ''}%$pct',
          c.radarDelta < 0 ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B),
        ),
      );
    }
    if (c.networkDelta != 0) {
      final pct = (c.networkDelta * 100).round();
      list.add(_pill('Ağ +%$pct', const Color(0xFF38BDF8)));
    }
    if (c.prestigeDelta > 0) {
      list.add(_pill('Prestij +${c.prestigeDelta} P', const Color(0xFFD4AF37)));
    }
    if (c.intelFilesDelta > 0) {
      list.add(
        _pill('+${c.intelFilesDelta} Şantaj Dosyası', const Color(0xFFC084FC)),
      );
    }
    return list;
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
