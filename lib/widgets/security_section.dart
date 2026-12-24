import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/police_model.dart';
import '../models/security_model.dart';

/// Ağ ekranında gösterilen, oyuncunun haftalık maaşla güvenlik birimleri
/// kiralayıp iptal edebildiği kompakt "GÜVENLİK & KADRO + KARAKOL / EMNİYET" paneli.
class SecuritySection extends StatefulWidget {
  final List<SecurityUnitModel> units;
  final PoliceRelationModel? policeRelation;
  final int currentWeek;
  final bool hasPoliceChiefRecruited;
  final void Function(SecurityUnitModel unit) onToggleHire;
  final VoidCallback? onDonatePolice;
  final VoidCallback? onTipOffRival;

  const SecuritySection({
    super.key,
    required this.units,
    this.policeRelation,
    this.currentWeek = 1,
    this.hasPoliceChiefRecruited = false,
    required this.onToggleHire,
    this.onDonatePolice,
    this.onTipOffRival,
  });

  @override
  State<SecuritySection> createState() => _SecuritySectionState();
}

class _SecuritySectionState extends State<SecuritySection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final hiredUnits = widget.units.where((u) => u.isHired).toList();
    final totalSalary = hiredUnits.fold<double>(
      0.0,
      (sum, u) => sum + u.weeklySalary,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF131822),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Row(
                children: [
                  const Icon(
                    Icons.shield_rounded,
                    size: 15,
                    color: Color(0xFF2DD4BF),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'GÜVENLİK & KADRO',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2DD4BF),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${hiredUnits.length}/${widget.units.length} • ${MoneyFormatter.formatTl(totalSalary)}/hf',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2DD4BF),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: Colors.white54,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            if (widget.policeRelation != null) ...[
              const SizedBox(height: 9),
              _buildPoliceSubPanel(widget.policeRelation!),
            ],
            const SizedBox(height: 9),
            for (int i = 0; i < widget.units.length; i++) ...[
              _buildUnitRow(widget.units[i]),
              if (i < widget.units.length - 1) const SizedBox(height: 7),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildPoliceSubPanel(PoliceRelationModel police) {
    final color = police.statusColor;
    final tipOffUnlocked = police.canUseRivalTipOff;
    final tipOffReady = police.isTipOffReady(widget.currentWeek);
    final donationReady = police.isDonationReady(widget.currentWeek);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1420),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.local_police_rounded, size: 15, color: color),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'BÖLGE EMNİYET / ASAYİŞ İLİŞKİSİ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '${police.relation} / 100',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: police.fraction,
              minHeight: 5.5,
              backgroundColor: const Color(0xFF1A2233),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  police.statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.2,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              if (widget.hasPoliceChiefRecruited)
                const Text(
                  'Müdür Rıfat (+4/hf)',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4ADE80),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (widget.onDonatePolice != null)
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        disabledForegroundColor: Colors.white30,
                        side: BorderSide(
                          color: donationReady
                              ? const Color(0xFF38BDF8).withValues(alpha: 0.7)
                              : const Color(0xFF293245),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: donationReady ? widget.onDonatePolice : null,
                      icon: const Icon(Icons.volunteer_activism_rounded, size: 13),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          donationReady
                              ? 'Bağış (${MoneyFormatter.formatTl(PoliceRelationModel.donationCost)})'
                              : 'Bağış Yapıldı ✓',
                          style: const TextStyle(
                            fontSize: 9.8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (widget.onDonatePolice != null && widget.onTipOffRival != null)
                const SizedBox(width: 7),
              if (widget.onTipOffRival != null)
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tipOffReady
                            ? const Color(0xFFFF4D4F)
                            : const Color(0xFF202736),
                        foregroundColor:
                            tipOffReady ? Colors.white : Colors.white38,
                        disabledBackgroundColor: const Color(0xFF202736),
                        disabledForegroundColor: Colors.white38,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: tipOffReady ? widget.onTipOffRival : null,
                      icon: Icon(
                        tipOffUnlocked
                            ? Icons.campaign_rounded
                            : Icons.lock_outline_rounded,
                        size: 13,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          !tipOffUnlocked
                              ? 'Şafak İhbar (%60+)'
                              : (tipOffReady
                                  ? 'Rakibe İhbar Et (Şafak Op)'
                                  : 'Şafak Op Kullanıldı ✓'),
                          style: const TextStyle(
                            fontSize: 9.6,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUnitRow(SecurityUnitModel unit) {
    final accent = unit.accentColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: unit.isHired ? const Color(0xFF17212B) : const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: unit.isHired
              ? accent.withValues(alpha: 0.72)
              : const Color(0xFF252D3D),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.25),
                  const Color(0xFF0E121B),
                ],
              ),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: accent.withValues(alpha: unit.isHired ? 0.85 : 0.45),
                width: 1.1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: unit.imagePath != null
                ? Image.asset(
                    unit.imagePath!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Icon(unit.icon, size: 20, color: accent),
                  )
                : Icon(unit.icon, size: 20, color: accent),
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
                        unit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${MoneyFormatter.formatTl(unit.weeklySalary)}/hf',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF8A8A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  unit.perkSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white60,
                    height: 1.28,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 30,
            child: unit.isHired
                ? OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF6B6B),
                      side: BorderSide(
                        color: const Color(0xFFFF4D4F).withValues(alpha: 0.65),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: () => widget.onToggleHire(unit),
                    child: const Text(
                      'İptal Et',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: () => widget.onToggleHire(unit),
                    child: const Text(
                      'Kirala',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
