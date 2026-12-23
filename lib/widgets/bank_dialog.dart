import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/loan_model.dart';

/// Gölge Banka penceresinden dönen kullanıcı eylemi.
class BankDialogAction {
  final LoanOffer? selectedOffer;
  final bool earlyPayoff;

  const BankDialogAction._({
    this.selectedOffer,
    this.earlyPayoff = false,
  });

  factory BankDialogAction.takeLoan(LoanOffer offer) =>
      BankDialogAction._(selectedOffer: offer);

  factory BankDialogAction.payOffEarly() =>
      const BankDialogAction._(earlyPayoff: true);
}

/// Üst paneldeki bakiyeden veya Piyasa ekranından açılan "Gölge Banka" penceresi.
class BankDialog extends StatelessWidget {
  final double currentBalance;
  final ActiveLoanModel? activeLoan;

  const BankDialog({
    super.key,
    required this.currentBalance,
    required this.activeLoan,
  });

  static Future<BankDialogAction?> show(
    BuildContext context, {
    required double currentBalance,
    required ActiveLoanModel? activeLoan,
  }) {
    return showDialog<BankDialogAction>(
      context: context,
      builder: (_) => BankDialog(
        currentBalance: currentBalance,
        activeLoan: activeLoan,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loan = activeLoan;

    return Dialog(
      backgroundColor: const Color(0xFF121620),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.7),
          width: 1.3,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.account_balance_rounded,
                      color: Color(0xFFD4AF37),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GÖLGE BANKA • KREDİ HATTI',
                          style: TextStyle(
                            fontSize: 11.5,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          'Güncel Bakiye: ${MoneyFormatter.formatTl(currentBalance)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFF252D3D), height: 1),
              const SizedBox(height: 12),
              if (loan != null)
                _buildActiveLoanCard(context, loan)
              else ...[
                const Text(
                  'Kayıt dışı sermaye hattı. Taksitler her hafta otomatik tahsil edilir; ödenemezse Radar ve Sadakat cezası uygulanır.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white60,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < LoanOffer.offers.length; i++) ...[
                  _buildOfferCard(context, LoanOffer.offers[i]),
                  if (i < LoanOffer.offers.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
              const SizedBox(height: 14),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF333C4F)),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kapat'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveLoanCard(BuildContext context, ActiveLoanModel loan) {
    final canPayOff = currentBalance >= loan.remainingDebt;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171C27),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFF4D4F).withValues(alpha: 0.65),
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                size: 18,
                color: Color(0xFFFF6B6B),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'AKTİF BORÇ: ${loan.title.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFF6B6B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _infoRow(
            'Kalan Toplam Borç',
            MoneyFormatter.formatTl(loan.remainingDebt),
            const Color(0xFFFF4D4F),
          ),
          const SizedBox(height: 6),
          _infoRow(
            'Haftalık Taksit',
            '${MoneyFormatter.formatTl(loan.nextPayment)}/hf',
            const Color(0xFFD4AF37),
          ),
          const SizedBox(height: 6),
          _infoRow(
            'Kalan Süre',
            '${loan.remainingWeeks} Hafta',
            Colors.white,
          ),
          const SizedBox(height: 12),
          const Text(
            'Yeni bir kredi çekebilmek için mevcut borcunu kapatmalısın.',
            style: TextStyle(fontSize: 10.5, color: Colors.white54),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: canPayOff
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFF252C3A),
                foregroundColor: canPayOff ? Colors.black : Colors.white38,
                disabledBackgroundColor: const Color(0xFF252C3A),
                disabledForegroundColor: Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: canPayOff
                  ? () => Navigator.of(context).pop(BankDialogAction.payOffEarly())
                  : null,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  canPayOff
                      ? 'ERKEN KAPAT • ${MoneyFormatter.formatTl(loan.remainingDebt)}'
                      : 'Erken Kapatma İçin Bakiye Yetersiz',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, LoanOffer offer) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171C27),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: offer.accentColor.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(offer.icon, size: 17, color: offer.accentColor),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  offer.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: offer.accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '+${MoneyFormatter.formatTl(offer.principal)}',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: offer.accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            offer.subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white60,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Faiz: %${offer.interestPercent} • ${offer.totalWeeks} Hafta • Taksit: ${MoneyFormatter.formatTl(offer.weeklyInstallment)}/hf',
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFFF3E5AB),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: offer.accentColor,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () =>
                  Navigator.of(context).pop(BankDialogAction.takeLoan(offer)),
              child: Text(
                'KREDİ ÇEK (Toplam Geri Ödeme: ${MoneyFormatter.formatTl(offer.totalRepayment)})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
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

  Widget _infoRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
