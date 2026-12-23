import 'package:material_ui/material_ui.dart';

/// Gölge Banka'nın sunduğu bir kredi paketini tanımlar.
class LoanOffer {
  final String id;
  final String title;
  final String subtitle;
  final double principal; // Çekilen nakit (TL)
  final double interestRate; // Toplam faiz oranı (örn. 0.14 => %14)
  final int totalWeeks; // Taksit süresi (hafta)
  final Color accentColor;
  final IconData icon;

  const LoanOffer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.principal,
    required this.interestRate,
    required this.totalWeeks,
    required this.accentColor,
    required this.icon,
  });

  double get totalRepayment => principal * (1.0 + interestRate);

  double get weeklyInstallment => totalRepayment / totalWeeks;

  int get interestPercent => (interestRate * 100).round();

  static const List<LoanOffer> offers = [
    LoanOffer(
      id: 'small_cash',
      title: 'Küçük Nakit',
      subtitle: 'Hızlı fırsatlar ve kısa vadeli nakit ihtiyacı için düşük faizli hat.',
      principal: 5000.0,
      interestRate: 0.14,
      totalWeeks: 6,
      accentColor: Color(0xFF4ADE80),
      icon: Icons.payments_outlined,
    ),
    LoanOffer(
      id: 'growth_fund',
      title: 'Büyüme Fonu',
      subtitle: 'Yeni mülk alımı ve bölge genişlemesi için orta vadeli sermaye.',
      principal: 20000.0,
      interestRate: 0.20,
      totalWeeks: 8,
      accentColor: Color(0xFFD4AF37),
      icon: Icons.account_balance_rounded,
    ),
    LoanOffer(
      id: 'emergency_rescue',
      title: 'Acil Kurtarma',
      subtitle: 'Büyük kriz ve dev yatırımlar için yüksek limitli acil gölge kredisi.',
      principal: 50000.0,
      interestRate: 0.28,
      totalWeeks: 10,
      accentColor: Color(0xFFFF4D4F),
      icon: Icons.local_fire_department_rounded,
    ),
  ];
}

/// Oyuncunun aktif geri ödeme sürecindeki kredi borcunu temsil eder.
class ActiveLoanModel {
  final String offerId;
  final String title;
  double remainingDebt;
  final double weeklyInstallment;
  int remainingWeeks;

  ActiveLoanModel({
    required this.offerId,
    required this.title,
    required this.remainingDebt,
    required this.weeklyInstallment,
    required this.remainingWeeks,
  });

  factory ActiveLoanModel.fromOffer(LoanOffer offer) {
    return ActiveLoanModel(
      offerId: offer.id,
      title: offer.title,
      remainingDebt: offer.totalRepayment,
      weeklyInstallment: offer.weeklyInstallment,
      remainingWeeks: offer.totalWeeks,
    );
  }

  /// Önümüzdeki hafta ödenecek taksit tutarı.
  double get nextPayment =>
      remainingDebt < weeklyInstallment ? remainingDebt : weeklyInstallment;

  Map<String, dynamic> toJson() => {
        'offerId': offerId,
        'title': title,
        'remainingDebt': remainingDebt,
        'weeklyInstallment': weeklyInstallment,
        'remainingWeeks': remainingWeeks,
      };

  factory ActiveLoanModel.fromJson(Map<String, dynamic> json) {
    return ActiveLoanModel(
      offerId: (json['offerId'] as String?) ?? 'small_cash',
      title: (json['title'] as String?) ?? 'Gölge Kredisi',
      remainingDebt: (json['remainingDebt'] as num?)?.toDouble() ?? 0.0,
      weeklyInstallment: (json['weeklyInstallment'] as num?)?.toDouble() ?? 0.0,
      remainingWeeks: (json['remainingWeeks'] as num?)?.toInt() ?? 1,
    );
  }
}
