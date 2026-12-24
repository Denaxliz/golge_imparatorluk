import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// "GÖLGE HAVADİS" özel baskı gazete verisi.
class NewsFlashData {
  final int week;
  final String mainHeadline;
  final String economyBullet;
  final String politicsBullet;
  final String undergroundBullet;
  final String editionTag;

  const NewsFlashData({
    required this.week,
    required this.mainHeadline,
    required this.economyBullet,
    required this.politicsBullet,
    required this.undergroundBullet,
    required this.editionTag,
  });
}

/// Her 4-5 haftada bir veya büyük kriz/olaylarda açılan "GÖLGE HAVADİS"
/// tam görsel arka planlı (`assets/images/gazete_manset.jpg`) özel gazete penceresi.
class NewsFlashDialog extends StatelessWidget {
  static const String _bgImage = 'assets/images/gazete_manset.jpg';
  final NewsFlashData data;

  const NewsFlashDialog({super.key, required this.data});

  static Future<void> show(BuildContext context, NewsFlashData data) {
    AppHaptics.medium();
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => NewsFlashDialog(data: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    final maxH = MediaQuery.sizeOf(context).height * 0.86;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 450, maxHeight: maxH),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.85),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.65),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(
              children: [
                // Arka Plan Gazete Görseli
                Positioned.fill(
                  child: Image.asset(
                    _bgImage,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1D1812),
                            Color(0xFF12151E),
                            Color(0xFF0A0D13),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Yüksek okunabilirlik için koyu gazete karartma maskesi
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF0D0F14).withValues(alpha: 0.78),
                          const Color(0xFF0E1119).withValues(alpha: 0.88),
                          const Color(0xFF0A0C12).withValues(alpha: 0.96),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
                // İçerik
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Üst Künye
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF4D4F)
                                  .withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFFF4D4F)
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                            child: Text(
                              data.editionTag.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 9,
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFF8585),
                              ),
                            ),
                          ),
                          Text(
                            en
                                ? 'WEEK ${data.week} • SPECIAL'
                                : 'HAFTA ${data.week} • ÖZEL BASKI',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Gazete Adı
                      const Divider(color: Color(0xFFD4AF37), height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          en ? 'SHADOW DISPATCH' : 'GÖLGE HAVADİS',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            letterSpacing: 3.2,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFF3E5AB),
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 8),
                            ],
                          ),
                        ),
                      ),
                      const Divider(color: Color(0xFFD4AF37), height: 1),
                      const SizedBox(height: 12),

                      // Ana Manşet
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.48),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          data.mainHeadline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.3,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3 Dinamik Gelişme Kutusu
                      _buildBullet(
                        icon: Icons.trending_up_rounded,
                        color: const Color(0xFF4ADE80),
                        tag: en ? 'ECONOMY & MARKET' : 'EKONOMİ & PİYASA',
                        text: data.economyBullet,
                      ),
                      const SizedBox(height: 8),
                      _buildBullet(
                        icon: Icons.account_balance_rounded,
                        color: const Color(0xFFD4AF37),
                        tag: en ? 'POLITICS & CITY' : 'SİYASET & BELEDİYE',
                        text: data.politicsBullet,
                      ),
                      const SizedBox(height: 8),
                      _buildBullet(
                        icon: Icons.visibility_rounded,
                        color: const Color(0xFFFF6B6B),
                        tag: en ? 'UNDERGROUND & CRISIS' : 'YERALTI & KRİZ',
                        text: data.undergroundBullet,
                      ),
                      const SizedBox(height: 16),

                      // Devam Et Butonu
                      SizedBox(
                        height: 42,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            AppHaptics.light();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.newspaper_rounded, size: 17),
                          label: Text(
                            en ? 'Continue' : 'Devam Et',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBullet({
    required IconData icon,
    required Color color,
    required String tag,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF121621).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 1),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag,
                  style: TextStyle(
                    fontSize: 8.8,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 11.2,
                    color: Colors.white70,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
