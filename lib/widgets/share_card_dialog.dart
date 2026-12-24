import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';

/// Siyah-altın temalı, panoya kopyalanabilir "Karanlık Profil / İmparatorluk Başarı Kartı".
class ShareCardDialog extends StatefulWidget {
  final String codename;
  final String rankTitle;
  final String prestigeTitle;
  final int totalPrestige;
  final double totalWealth;
  final int week;
  final int conqueredRegions;
  final int totalRegions;
  final int advisorsCount;
  final String generationLabel;
  final bool isVip;

  const ShareCardDialog({
    super.key,
    required this.codename,
    required this.rankTitle,
    required this.prestigeTitle,
    required this.totalPrestige,
    required this.totalWealth,
    required this.week,
    required this.conqueredRegions,
    required this.totalRegions,
    required this.advisorsCount,
    required this.generationLabel,
    this.isVip = false,
  });

  static Future<void> show(
    BuildContext context, {
    required String codename,
    required String rankTitle,
    required String prestigeTitle,
    required int totalPrestige,
    required double totalWealth,
    required int week,
    required int conqueredRegions,
    required int totalRegions,
    required int advisorsCount,
    required String generationLabel,
    bool isVip = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => ShareCardDialog(
        codename: codename,
        rankTitle: rankTitle,
        prestigeTitle: prestigeTitle,
        totalPrestige: totalPrestige,
        totalWealth: totalWealth,
        week: week,
        conqueredRegions: conqueredRegions,
        totalRegions: totalRegions,
        advisorsCount: advisorsCount,
        generationLabel: generationLabel,
        isVip: isVip,
      ),
    );
  }

  @override
  State<ShareCardDialog> createState() => _ShareCardDialogState();
}

class _ShareCardDialogState extends State<ShareCardDialog> {
  bool _copied = false;

  String _buildShareSummaryText() {
    return '👑 GÖLGE İMPARATORLUK • KARANLIK PROFİL KARTI\n'
        '━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
        '🕶️ Kod Adı: ${widget.codename.toUpperCase()}${widget.isVip ? " [VIP]" : ""}\n'
        '🎖️ Rütbe: ${widget.rankTitle} (${widget.generationLabel})\n'
        '💎 Cemiyet Statüsü: ${widget.prestigeTitle} (${widget.totalPrestige} Prestij)\n'
        '💰 Toplam Servet: ${MoneyFormatter.formatTl(widget.totalWealth)}\n'
        '📅 Süre: Hafta ${widget.week}\n'
        '🗺️ Kontrol Edilen Bölge: ${widget.conqueredRegions} / ${widget.totalRegions}\n'
        '🤝 Gölge Kurmay Ekibi: ${widget.advisorsCount} / 4\n'
        '━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
        '#Gölgeİmparatorluk';
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _buildShareSummaryText()));
    if (!mounted) return;
    setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A0B0F),
                  Color(0xFF19150C),
                  Color(0xFF0D0F16),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFD4AF37),
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.25),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'GÖLGE İMPARATORLUK',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFD4AF37)),
                      ),
                      child: Text(
                        widget.generationLabel.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.codename.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Color(0xFFF3E5AB),
                  ),
                ),
                Text(
                  '${widget.rankTitle} • ${widget.prestigeTitle}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4AF37),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Color(0xFF3A311C), height: 1),
                ),
                _statGridRow(
                  leftLabel: 'TOPLAM SERVET',
                  leftValue: MoneyFormatter.formatTl(widget.totalWealth),
                  leftColor: const Color(0xFF4ADE80),
                  rightLabel: 'HAFTA',
                  rightValue: 'Hafta ${widget.week}',
                  rightColor: Colors.white,
                ),
                const SizedBox(height: 10),
                _statGridRow(
                  leftLabel: 'BÖLGE KONTROLÜ',
                  leftValue: '${widget.conqueredRegions} / ${widget.totalRegions}',
                  leftColor: const Color(0xFF38BDF8),
                  rightLabel: 'KURMAY EKİBİ',
                  rightValue: '${widget.advisorsCount} / 4',
                  rightColor: const Color(0xFFC084FC),
                ),
                const SizedBox(height: 10),
                _statGridRow(
                  leftLabel: 'PRESTİJ PUANI',
                  leftValue: '${widget.totalPrestige} P',
                  leftColor: const Color(0xFFD4AF37),
                  rightLabel: 'ÜYELİK',
                  rightValue: widget.isVip ? 'VIP DESTEKÇİ' : 'GÖLGE ÜYE',
                  rightColor: const Color(0xFFF472B6),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _copied
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _copyToClipboard,
                  icon: Icon(
                    _copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 16,
                  ),
                  label: Text(
                    _copied
                        ? 'PANOYA KOPYALANDI! PAYLAŞABİLİRSİN'
                        : 'PANOYA KOPYALA (ÖZET PAYLAŞ)',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Kapat',
                    style: TextStyle(color: Colors.white60),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statGridRow({
    required String leftLabel,
    required String leftValue,
    required Color leftColor,
    required String rightLabel,
    required String rightValue,
    required Color rightColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFF2D2719)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leftLabel,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    leftValue,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: leftColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFF2D2719)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rightLabel,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    rightValue,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: rightColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
