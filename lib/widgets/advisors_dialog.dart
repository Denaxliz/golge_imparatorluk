import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/advisor_model.dart';

/// Kurmay ekibi üzerinde yapılabilecek eylem türleri.
enum AdvisorActionType {
  hire,
  promote,
  giveBonus,
  fire,
}

/// Gölge Kurmaylar Ekibi yönetim penceresi (kiralama, Sv.1-5 terfi, ikramiye ve sadakat takibi).
class AdvisorsDialog extends StatefulWidget {
  final List<AdvisorModel> advisors;
  final double currentBalance;
  final void Function(AdvisorModel advisor, AdvisorActionType action) onAction;

  const AdvisorsDialog({
    super.key,
    required this.advisors,
    required this.currentBalance,
    required this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required List<AdvisorModel> advisors,
    required double currentBalance,
    required void Function(AdvisorModel advisor, AdvisorActionType action)
        onAction,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AdvisorsDialog(
        advisors: advisors,
        currentBalance: currentBalance,
        onAction: onAction,
      ),
    );
  }

  @override
  State<AdvisorsDialog> createState() => _AdvisorsDialogState();
}

class _AdvisorsDialogState extends State<AdvisorsDialog> {
  late double _balance;

  @override
  void initState() {
    super.initState();
    _balance = widget.currentBalance;
  }

  void _trigger(AdvisorModel advisor, AdvisorActionType action) {
    double cost = 0.0;
    if (action == AdvisorActionType.hire) cost = advisor.hireCost;
    if (action == AdvisorActionType.promote) cost = advisor.promoteCost;
    if (action == AdvisorActionType.giveBonus) cost = advisor.bonusCost;
    if (_balance < cost) return;

    widget.onAction(advisor, action);
    setState(() {
      _balance = (_balance - cost).clamp(0.0, double.infinity);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hiredCount = widget.advisors.where((a) => a.isHired).length;
    final totalSalary = widget.advisors.fold<double>(
      0.0,
      (sum, a) => sum + a.weeklySalary,
    );

    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.75),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 650),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF161B28),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.military_tech_rounded,
                    size: 22,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GÖLGE KURMAYLAR EKİBİ',
                          style: TextStyle(
                            fontSize: 13,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          'Aktif: $hiredCount/4 • Maaş: ${MoneyFormatter.formatTl(totalSalary)}/hf • Sadakat <%30 sızıntı riski!',
                          style: const TextStyle(
                            fontSize: 9.8,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (int i = 0; i < widget.advisors.length; i++) ...[
                      _buildAdvisorCard(widget.advisors[i]),
                      if (i < widget.advisors.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF31394D)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kapat'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvisorCard(AdvisorModel adv) {
    final accent = adv.accentColor;
    final loyaltyPct = adv.loyalty.round();
    final loyaltyColor = adv.hasLeakRisk
        ? const Color(0xFFFF4D4F)
        : (adv.loyalty < 60
            ? const Color(0xFFF59E0B)
            : const Color(0xFF4ADE80));

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: adv.hasLeakRisk
            ? const Color(0xFF231319)
            : const Color(0xFF151925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: adv.hasLeakRisk
              ? const Color(0xFFFF4D4F)
              : (adv.isHired
                  ? accent.withValues(alpha: 0.72)
                  : const Color(0xFF273042)),
          width: adv.isHired ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(adv.icon, size: 19, color: accent),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            adv.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
                            adv.isHired
                                ? 'Sv.${adv.level}/${AdvisorModel.maxLevel}'
                                : adv.roleTitle.toUpperCase(),
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${adv.roleTitle} • Maaş: ${MoneyFormatter.formatTl(adv.isHired ? adv.weeklySalary : adv.baseWeeklySalary)}/hf',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            adv.isHired ? adv.currentEffectText : adv.perkTemplate,
            style: TextStyle(
              fontSize: 10.5,
              color: adv.isHired ? accent : Colors.white70,
              fontWeight: adv.isHired ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (adv.isHired) ...[
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sadakat: %$loyaltyPct',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: loyaltyColor,
                  ),
                ),
                if (adv.hasLeakRisk)
                  const Text(
                    'KUZGUN\'A SIZINTI RİSKİ!',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFF4D4F),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (adv.loyalty / 100.0).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: const Color(0xFF232B3A),
                valueColor: AlwaysStoppedAnimation<Color>(loyaltyColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            (adv.canPromote && _balance >= adv.promoteCost)
                                ? accent
                                : const Color(0xFF252C3A),
                        foregroundColor:
                            (adv.canPromote && _balance >= adv.promoteCost)
                                ? Colors.black
                                : Colors.white38,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed:
                          (adv.canPromote && _balance >= adv.promoteCost)
                              ? () => _trigger(adv, AdvisorActionType.promote)
                              : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          adv.canPromote
                              ? 'Terfi • ${MoneyFormatter.formatTl(adv.promoteCost)}'
                              : 'Maks. Sv.5',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4ADE80),
                        side: BorderSide(
                          color: const Color(0xFF4ADE80).withValues(alpha: 0.7),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed: (adv.loyalty < 99 && _balance >= adv.bonusCost)
                          ? () => _trigger(adv, AdvisorActionType.giveBonus)
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'İkramiye • ${MoneyFormatter.formatTl(adv.bonusCost)}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 30,
                  width: 34,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF6B6B),
                      side: BorderSide(
                        color: const Color(0xFFFF4D4F).withValues(alpha: 0.6),
                      ),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: () => _trigger(adv, AdvisorActionType.fire),
                    child: const Icon(Icons.close_rounded, size: 15),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _balance >= adv.hireCost
                      ? accent
                      : const Color(0xFF252C3A),
                  foregroundColor:
                      _balance >= adv.hireCost ? Colors.black : Colors.white38,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _balance >= adv.hireCost
                    ? () => _trigger(adv, AdvisorActionType.hire)
                    : null,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 14),
                label: Text(
                  'Kadroya Al • ${MoneyFormatter.formatTl(adv.hireCost)}',
                  style: const TextStyle(
                    fontSize: 11,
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
}
