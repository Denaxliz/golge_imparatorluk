import 'package:material_ui/material_ui.dart';

/// Yeni strateji modüllerinde kullanılan doğrulanmış kapak görseli sabitleri.
class FeatureCoverAssets {
  static const String auction = 'assets/images/feat_auction.jpg';
  static const String politics = 'assets/images/feat_politics.jpg';
  static const String legacy = 'assets/images/feat_legacy.jpg';
  static const String sabotage = 'assets/images/feat_sabotage.jpg';
  static const String eventContainer = 'assets/images/feat_event_container.jpg';
  static const String economyHub = 'assets/images/economy_hub.jpg';
  static const String crisis = 'assets/images/feat_crisis.jpg';
  static const String tenders = 'assets/images/feat_tenders.jpg';
  static const String prison = 'assets/images/feat_prison.jpg';
  static const String blackmarket = 'assets/images/feat_blackmarket.jpg';
  static const String analysis = 'assets/images/feat_analysis.jpg';
  static const String rivalOps = 'assets/images/karsi_operasyonlar.jpg';
  static const String philanthropy = 'assets/images/hayirseverlik_vakif.jpg';
  static const String electionFund = 'assets/images/golge_secim_fonu.jpg';
}

/// Strateji pencereleri ve kartları için sinematik koyu altın degrade geçişli üst kapak görseli.
/// Görsel yüklenemezse koyu altın tonlarında güvenli placeholder (Icon + gradient) gösterir.
class DialogCoverBanner extends StatelessWidget {
  final String imagePath;
  final String badgeText;
  final String title;
  final String subtitle;
  final Color accentColor;
  final IconData fallbackIcon;
  final String? rightBadgeText;
  final double height;
  final BorderRadius borderRadius;

  const DialogCoverBanner({
    super.key,
    required this.imagePath,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.fallbackIcon,
    this.rightBadgeText,
    this.height = 168,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(17)),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _buildGoldPlaceholder(),
            ),
            // Koyu altın tonlu sinematik degrade maske
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF141008).withValues(alpha: 0.56),
                    const Color(0xFF1A1409).withValues(alpha: 0.24),
                    const Color(0xFF10131C).withValues(alpha: 0.96),
                  ],
                  stops: const [0.0, 0.44, 1.0],
                ),
              ),
            ),
            // Alt altın ayırıcı çizgi
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 1.5,
                color: const Color(0xFFD4AF37).withValues(alpha: 0.62),
              ),
            ),
            // Üst Rozetler
            Positioned(
              top: 12,
              left: 14,
              right: 14,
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
                        color: Colors.black.withValues(alpha: 0.74),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.85),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(fallbackIcon, size: 11, color: accentColor),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              badgeText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                letterSpacing: 0.9,
                                fontWeight: FontWeight.w900,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (rightBadgeText != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.74),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        rightBadgeText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFF3E5AB),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Alt Başlık & Alt Başlık
            Positioned(
              left: 14,
              right: 14,
              bottom: 11,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF3E5AB),
                      shadows: [
                        Shadow(color: Colors.black, blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.8,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Görsel eksik veya yüklenemediğinde patlamayı önleyen koyu altın placeholder.
  Widget _buildGoldPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1F1A10),
            accentColor.withValues(alpha: 0.24),
            const Color(0xFF0E121B),
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
              width: 1.4,
            ),
          ),
          child: Icon(
            fallbackIcon,
            size: 30,
            color: const Color(0xFFD4AF37),
          ),
        ),
      ),
    );
  }
}
