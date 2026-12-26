import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Haftalık Gelir-Gider (Bilanço) tablosunun kalem kalem veri modeli.
class WeeklyCashflowData {
  final int week;

  // Gelirler (+)
  final double marketSectorIncome; // Mülkler, sinerji, belediye bonusu, ihaleler
  final double lifestyleIncome; // Yaşam Bölgesi varlık getirileri
  final double otherIncome; // Banka faiz/fon tahmini, yalı hissesi, ilişki bonusu

  // Giderler (-)
  final double propertyVehicleUpkeep; // Mülk, lüks & araç/koleksiyon bakım giderleri
  final double securityStaffSalaries; // Güvenlik birimleri + kişisel ekip maaşları
  final double advisorAndContactExpenses; // Kurmay maaşları (indirimli) + ağ payları + burs
  final double loanInstallments; // Aktif banka / miras kredi taksitleri

  final double advisorDiscountPercent;
  final String? warningNote;

  const WeeklyCashflowData({
    required this.week,
    required this.marketSectorIncome,
    required this.lifestyleIncome,
    required this.otherIncome,
    required this.propertyVehicleUpkeep,
    required this.securityStaffSalaries,
    required this.advisorAndContactExpenses,
    required this.loanInstallments,
    this.advisorDiscountPercent = 0.0,
    this.warningNote,
  });

  double get totalIncome => marketSectorIncome + lifestyleIncome + otherIncome;
  double get totalExpense =>
      propertyVehicleUpkeep +
      securityStaffSalaries +
      advisorAndContactExpenses +
      loanInstallments;
  double get netCashflow => totalIncome - totalExpense;
  bool get isNegative => netCashflow < 0;
}

/// Profil veya Banka ekranından açılabilen koyu noir "Haftalık Bilanço" modalı.
class CashflowSheet extends StatelessWidget {
  final WeeklyCashflowData data;

  const CashflowSheet({super.key, required this.data});

  static Future<void> show(BuildContext context, WeeklyCashflowData data) {
    AppHaptics.light();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CashflowSheet(data: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    final netPositive = !data.isNegative;
    final netColor =
        netPositive ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F);
    final maxH = MediaQuery.sizeOf(context).height * 0.86;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxH, maxWidth: 520),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1118),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(
            top: BorderSide(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.78),
              width: 1.4,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Tutamaç ve Başlık
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFD4AF37).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.65),
                          ),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          size: 19,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              en
                                  ? 'WEEKLY BALANCE SHEET'
                                  : 'HAFTALIK BİLANÇO',
                              style: const TextStyle(
                                fontSize: 13.2,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                            Text(
                              en
                                  ? 'Week ${data.week} • Estimated cash flow projection'
                                  : 'Hafta ${data.week} • Kalem kalem nakit akışı özeti',
                              style: const TextStyle(
                                fontSize: 10.4,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        tooltip: en ? 'Close' : 'Kapat',
                        onPressed: () {
                          AppHaptics.light();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF232B3A), height: 1),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. GELİRLER (+)
                    _sectionCard(
                      title: en ? 'INCOME (+)' : 'GELİRLER (+)',
                      totalText: '+${MoneyFormatter.formatTl(data.totalIncome)}',
                      accentColor: const Color(0xFF4ADE80),
                      icon: Icons.trending_up_rounded,
                      rows: [
                        _CashflowRowItem(
                          label: en
                              ? 'Market & Property Sector Income'
                              : 'Piyasa & Sektör Gelirleri',
                          amount: data.marketSectorIncome,
                          isIncome: true,
                        ),
                        _CashflowRowItem(
                          label: en
                              ? 'Lifestyle Asset Returns'
                              : 'Varlık Getirileri (Yaşam)',
                          amount: data.lifestyleIncome,
                          isIncome: true,
                        ),
                        _CashflowRowItem(
                          label: en
                              ? 'Other Income (Bank / Shares / Ties)'
                              : 'Diğer Gelirler (Banka / Hisse / Bağ)',
                          amount: data.otherIncome,
                          isIncome: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),

                    // 2. GİDERLER (-)
                    _sectionCard(
                      title: en ? 'EXPENSES (-)' : 'GİDERLER (-)',
                      totalText:
                          '-${MoneyFormatter.formatTl(data.totalExpense)}',
                      accentColor: const Color(0xFFFF6B6B),
                      icon: Icons.trending_down_rounded,
                      rows: [
                        _CashflowRowItem(
                          label: en
                              ? 'Property & Vehicle Maintenance'
                              : 'Mülk / Araç Bakım Maliyetleri',
                          amount: data.propertyVehicleUpkeep,
                          isIncome: false,
                        ),
                        _CashflowRowItem(
                          label: en
                              ? 'Security & Personal Staff Salaries'
                              : 'Koruma / Ekip Maaşları',
                          amount: data.securityStaffSalaries,
                          isIncome: false,
                        ),
                        _CashflowRowItem(
                          label: data.advisorDiscountPercent > 0
                              ? (en
                                  ? 'Advisor & Network Costs (-${data.advisorDiscountPercent.round()}% off)'
                                  : 'Kurmay & Ağ Giderleri (-%${data.advisorDiscountPercent.round()} indirim)')
                              : (en
                                  ? 'Advisor, Network & Scholarships'
                                  : 'Kurmay Giderleri & Ağ Payları'),
                          amount: data.advisorAndContactExpenses,
                          isIncome: false,
                        ),
                        if (data.loanInstallments > 0.01)
                          _CashflowRowItem(
                            label: en
                                ? 'Active Loan Installments'
                                : 'Aktif Kredi Taksitleri',
                            amount: data.loanInstallments,
                            isIncome: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: 13),

                    // 3. NET HAFTALIK AKIŞ
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            netColor.withValues(alpha: 0.18),
                            const Color(0xFF131722),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: netColor.withValues(alpha: 0.8),
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      netPositive
                                          ? Icons.check_circle_outline_rounded
                                          : Icons.warning_amber_rounded,
                                      size: 19,
                                      color: netColor,
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        en
                                            ? 'NET WEEKLY FLOW'
                                            : 'NET HAFTALIK AKIŞ',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          letterSpacing: 0.9,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    '${netPositive ? "+" : "-"}${MoneyFormatter.formatTl(data.netCashflow.abs())}',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: netColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (data.isNegative) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF4D4F)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFFF4D4F)
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              child: Text(
                                data.warningNote ??
                                    (en
                                        ? 'Warning: Negative weekly cash flow! Consider selling upkeep-heavy assets or buying income sources.'
                                        : 'Uyarı: Haftalık akış negatif! Nakit erimesini durdurmak için bazı bakım giderli varlıkları satabilir veya gelir artırabilirsin.'),
                                style: const TextStyle(
                                  fontSize: 10.4,
                                  color: Color(0xFFFFA8A8),
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 40,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF3E5AB),
                          side: BorderSide(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.6),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          AppHaptics.light();
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          en ? 'Close' : 'Kapat',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String totalText,
    required Color accentColor,
    required IconData icon,
    required List<_CashflowRowItem> rows,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF141822),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: accentColor.withValues(alpha: 0.42)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 10.6,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w900,
                    color: accentColor,
                  ),
                ),
              ),
              Text(
                totalText,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.2,
                  fontWeight: FontWeight.w900,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Color(0xFF232B3A), height: 1),
          ),
          for (int i = 0; i < rows.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.4,
                      color: Colors.white70,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  rows[i].amount <= 0.01
                      ? '0 TL'
                      : '${rows[i].isIncome ? "+" : "-"}${MoneyFormatter.formatTl(rows[i].amount)}',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: rows[i].amount <= 0.01
                        ? Colors.white38
                        : (rows[i].isIncome
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFFFCA5A5)),
                  ),
                ),
              ],
            ),
            if (i < rows.length - 1) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _CashflowRowItem {
  final String label;
  final double amount;
  final bool isIncome;

  const _CashflowRowItem({
    required this.label,
    required this.amount,
    required this.isIncome,
  });
}
