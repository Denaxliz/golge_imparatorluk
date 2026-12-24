import 'package:material_ui/material_ui.dart';

/// Üst durum panelinin hemen altında yer alan, oyuncunun mevcut durumuna göre
/// otomatik güncellenen ve tıklandığında ilgili sekmeye yönlendiren tek satırlık hedef çubuğu.
class ActiveObjectiveBar extends StatelessWidget {
  final bool hasUrgentCrisis;
  final int ownedPropertiesCount;
  final bool hasCoolingRelationship;
  final int actionPoints;
  final ValueChanged<int> onNavigateTab;

  const ActiveObjectiveBar({
    super.key,
    required this.hasUrgentCrisis,
    required this.ownedPropertiesCount,
    required this.hasCoolingRelationship,
    required this.actionPoints,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final String text;
    final IconData icon;
    final Color accentColor;
    final int targetTab;

    if (hasUrgentCrisis) {
      text = 'DİKKAT: Açık kriz dosyası var — Kriz Masasına git';
      icon = Icons.warning_amber_rounded;
      accentColor = const Color(0xFFFF4D4F);
      targetTab = 3; // Kriz
    } else if (ownedPropertiesCount < 3) {
      text =
          'Hedef: İlk imparatorluk adımını at (Mülk: $ownedPropertiesCount/3)';
      icon = Icons.flag_rounded;
      accentColor = const Color(0xFFD4AF37);
      targetTab = 0; // Harita
    } else if (hasCoolingRelationship) {
      text = 'Uyarı: Cemiyetteki ilişkin soğuyor — Yaşam sekmesine bak';
      icon = Icons.favorite_border_rounded;
      accentColor = const Color(0xFFF472B6);
      targetTab = 4; // Profil -> Yaşam & İlişkiler
    } else if (actionPoints > 0) {
      text = 'Bu hafta kalan $actionPoints Aksiyon Puanını değerlendir';
      icon = Icons.bolt_rounded;
      accentColor = const Color(0xFF38BDF8);
      targetTab = 0; // Harita
    } else {
      text =
          'Hedef: Bir sonraki rütbe veya yeni bölge kilidi için servetini büyüt';
      icon = Icons.trending_up_rounded;
      accentColor = const Color(0xFF4ADE80);
      targetTab = 0; // Harita
    }

    return Material(
      color: const Color(0xFF10131C),
      child: InkWell(
        onTap: () => onNavigateTab(targetTab),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                accentColor.withValues(alpha: 0.14),
                const Color(0xFF10131C),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: accentColor.withValues(alpha: 0.42),
                width: 0.9,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 13, color: accentColor),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.8,
                    fontWeight: FontWeight.w700,
                    color: hasUrgentCrisis
                        ? const Color(0xFFFFB4B4)
                        : Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: accentColor.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
