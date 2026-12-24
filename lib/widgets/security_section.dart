import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/security_model.dart';

/// Ağ ekranında gösterilen, oyuncunun haftalık maaşla güvenlik birimleri
/// kiralayıp iptal edebildiği kompakt "GÜVENLİK & KADRO" paneli.
class SecuritySection extends StatefulWidget {
  final List<SecurityUnitModel> units;
  final void Function(SecurityUnitModel unit) onToggleHire;

  const SecuritySection({
    super.key,
    required this.units,
    required this.onToggleHire,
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
