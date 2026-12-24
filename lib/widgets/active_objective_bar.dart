import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';

/// Üst durum panelinin hemen altında yer alan, oyuncunun mevcut durumuna göre
/// otomatik güncellenen ve tıklandığında ilgili sekmeye yönlendiren tek satırlık hedef çubuğu.
class ActiveObjectiveBar extends StatelessWidget {
  final bool hasUrgentCrisis;
  final String? activeEventChainLabel;
  final bool isAuctionOpen;
  final int ownedPropertiesCount;
  final bool hasCoolingRelationship;
  final int actionPoints;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback? onOpenEventChain;
  final VoidCallback? onOpenAuction;

  const ActiveObjectiveBar({
    super.key,
    required this.hasUrgentCrisis,
    this.activeEventChainLabel,
    this.isAuctionOpen = false,
    required this.ownedPropertiesCount,
    required this.hasCoolingRelationship,
    required this.actionPoints,
    required this.onNavigateTab,
    this.onOpenEventChain,
    this.onOpenAuction,
  });

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final String text;
    final IconData icon;
    final Color accentColor;
    VoidCallback onTapAction;

    if (activeEventChainLabel != null && onOpenEventChain != null) {
      text = loc.tf('obj_event_chain', {'label': activeEventChainLabel!});
      icon = Icons.timeline_rounded;
      accentColor = const Color(0xFFF59E0B);
      onTapAction = onOpenEventChain!;
    } else if (isAuctionOpen && onOpenAuction != null) {
      text = loc.t('obj_auction_open');
      icon = Icons.gavel_rounded;
      accentColor = const Color(0xFFD4AF37);
      onTapAction = onOpenAuction!;
    } else if (hasUrgentCrisis) {
      text = loc.t('obj_urgent_crisis');
      icon = Icons.warning_amber_rounded;
      accentColor = const Color(0xFFFF4D4F);
      onTapAction = () => onNavigateTab(3);
    } else if (ownedPropertiesCount < 3) {
      text = loc.tf('obj_first_steps', {'count': '$ownedPropertiesCount'});
      icon = Icons.flag_rounded;
      accentColor = const Color(0xFFD4AF37);
      onTapAction = () => onNavigateTab(0);
    } else if (hasCoolingRelationship) {
      text = loc.t('obj_cooling_rel');
      icon = Icons.favorite_border_rounded;
      accentColor = const Color(0xFFF472B6);
      onTapAction = () => onNavigateTab(4);
    } else if (actionPoints > 0) {
      text = loc.tf('obj_remaining_ap', {'ap': '$actionPoints'});
      icon = Icons.bolt_rounded;
      accentColor = const Color(0xFF38BDF8);
      onTapAction = () => onNavigateTab(0);
    } else {
      text = loc.t('obj_grow_wealth');
      icon = Icons.trending_up_rounded;
      accentColor = const Color(0xFF4ADE80);
      onTapAction = () => onNavigateTab(0);
    }

    return Material(
      color: const Color(0xFF10131C),
      child: InkWell(
        onTap: onTapAction,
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
