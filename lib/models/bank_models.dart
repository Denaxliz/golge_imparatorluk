import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';

/// Vadeli Mevduat hesabı (2, 4 veya 8 haftalık; normal veya offshore).
class DepositAccount {
  final String id;
  final double amount;
  final double weeklyInterestRate; // Örn: 0.03 => haftalık %3
  int remainingWeeks;
  final int totalWeeks;
  final bool isOffshore;

  DepositAccount({
    required this.id,
    required this.amount,
    required this.weeklyInterestRate,
    required this.remainingWeeks,
    required this.totalWeeks,
    this.isOffshore = false,
  });

  /// Vade sonunda kazanılacak toplam faiz tutarı.
  double get expectedTotalInterest => amount * weeklyInterestRate * totalWeeks;

  /// Vade sonunda hesaba yatacak toplam (anapara + faiz) tutar.
  double get maturityTotal => amount + expectedTotalInterest;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'weeklyInterestRate': weeklyInterestRate,
        'remainingWeeks': remainingWeeks,
        'totalWeeks': totalWeeks,
        'isOffshore': isOffshore,
      };

  static DepositAccount? fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final amount = (raw['amount'] as num?)?.toDouble() ?? 0.0;
    if (amount <= 0) return null;
    final total = (raw['totalWeeks'] as num?)?.toInt() ?? 4;
    return DepositAccount(
      id: (raw['id'] as String?) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      amount: amount,
      weeklyInterestRate:
          (raw['weeklyInterestRate'] as num?)?.toDouble() ?? 0.025,
      remainingWeeks: (raw['remainingWeeks'] as num?)?.toInt() ?? total,
      totalWeeks: total,
      isOffshore: (raw['isOffshore'] as bool?) ?? false,
    );
  }
}

/// Banka Yatırım Fonu / Tahvil kalemi.
class BankInvestment {
  final String id;
  final String name;
  final String riskLevel; // 'Düşük', 'Orta', 'Yüksek'
  final String description;
  double investedAmount;
  final double weeklyReturnRate; // Baz haftalık getiri oranı
  final double volatility; // Haftalık dalgalanma genliği
  final Color accentColor;
  final IconData icon;

  BankInvestment({
    required this.id,
    required this.name,
    required this.riskLevel,
    required this.description,
    this.investedAmount = 0.0,
    required this.weeklyReturnRate,
    required this.volatility,
    required this.accentColor,
    required this.icon,
  });

  bool get hasInvestment => investedAmount > 0.01;

  Map<String, dynamic> toStateJson() => {
        'id': id,
        'investedAmount': investedAmount,
      };
}

/// Kredi notu ve opsiyonel mülk teminatı destekli Banka Kredisi.
class BankLoan {
  final String id;
  final String title;
  final double principal;
  double remainingAmount;
  final double weeklyPayment;
  final double interestRate;
  int remainingWeeks;
  final String? collateralPropertyId;
  final String? collateralPropertyTitle;

  BankLoan({
    required this.id,
    required this.title,
    required this.principal,
    required this.remainingAmount,
    required this.weeklyPayment,
    required this.interestRate,
    required this.remainingWeeks,
    this.collateralPropertyId,
    this.collateralPropertyTitle,
  });

  double get nextPayment =>
      remainingAmount < weeklyPayment ? remainingAmount : weeklyPayment;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'principal': principal,
        'remainingAmount': remainingAmount,
        'weeklyPayment': weeklyPayment,
        'interestRate': interestRate,
        'remainingWeeks': remainingWeeks,
        'collateralPropertyId': collateralPropertyId,
        'collateralPropertyTitle': collateralPropertyTitle,
      };

  static BankLoan? fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final remaining = (raw['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    if (remaining <= 0.01) return null;
    return BankLoan(
      id: (raw['id'] as String?) ?? 'bank_loan',
      title: (raw['title'] as String?) ?? 'Ticari Kredi',
      principal: (raw['principal'] as num?)?.toDouble() ?? remaining,
      remainingAmount: remaining,
      weeklyPayment: (raw['weeklyPayment'] as num?)?.toDouble() ?? remaining,
      interestRate: (raw['interestRate'] as num?)?.toDouble() ?? 0.16,
      remainingWeeks: (raw['remainingWeeks'] as num?)?.toInt() ?? 1,
      collateralPropertyId: raw['collateralPropertyId'] as String?,
      collateralPropertyTitle: raw['collateralPropertyTitle'] as String?,
    );
  }
}

/// Vadeli mevduat vade planı (2, 4, 8 hafta).
class DepositTermPlan {
  final int weeks;
  final String label;
  final double baseWeeklyRate;
  final Color color;

  const DepositTermPlan({
    required this.weeks,
    required this.label,
    required this.baseWeeklyRate,
    required this.color,
  });

  String get localizedLabel =>
      LocalizationService.instance.t('bank_term_$weeks');

  static const List<DepositTermPlan> plans = [
    DepositTermPlan(
      weeks: 2,
      label: '2 Hafta (Kısa Vade)',
      baseWeeklyRate: 0.014,
      color: Color(0xFF38BDF8),
    ),
    DepositTermPlan(
      weeks: 4,
      label: '4 Hafta (Standart)',
      baseWeeklyRate: 0.020,
      color: Color(0xFF4ADE80),
    ),
    DepositTermPlan(
      weeks: 8,
      label: '8 Hafta (Yüksek Faiz)',
      baseWeeklyRate: 0.028,
      color: Color(0xFFD4AF37),
    ),
  ];
}

/// Banka yatırım fonları kataloğu.
class BankInvestmentCatalog {
  static List<BankInvestment> createInitialInvestments() {
    return [
      BankInvestment(
        id: 'fund_gov_bond',
        name: 'Devlet Tahvili',
        riskLevel: 'Düşük',
        description:
            'Resmi ve temiz sabit getiri. Durgunluk dönemlerinde güvenli liman.',
        weeklyReturnRate: 0.013,
        volatility: 0.004,
        accentColor: const Color(0xFF38BDF8),
        icon: Icons.verified_user_rounded,
      ),
      BankInvestment(
        id: 'fund_real_estate',
        name: 'Gayrimenkul Fonu',
        riskLevel: 'Orta',
        description:
            'Büyük şehir projelerine ortaklık. Altın Çağ\'da yüksek kira temettüsü.',
        weeklyReturnRate: 0.022,
        volatility: 0.018,
        accentColor: const Color(0xFF4ADE80),
        icon: Icons.apartment_rounded,
      ),
      BankInvestment(
        id: 'fund_venture',
        name: 'Yüksek Riskli Girişim Fonu',
        riskLevel: 'Yüksek',
        description:
            'Teknoloji ve enerji girişimleri. Çok yüksek getiri potansiyeli ama düşüş riski var.',
        weeklyReturnRate: 0.038,
        volatility: 0.055,
        accentColor: const Color(0xFFFF6B6B),
        icon: Icons.rocket_launch_rounded,
      ),
    ];
  }
}

/// Oyuncunun tüm Banka varlıklarını, kredilerini ve kredi notunu (0..1000) yöneten durum.
class BankStateModel {
  static const int defaultCreditScore = 620;
  static const int maxCreditScore = 1000;
  static const int maxDepositsPerWeek = 2;

  int creditScore;
  int lastLoanWeek;
  int lastDepositWeek;
  int depositsOpenedThisWeek;
  List<DepositAccount> deposits;
  List<BankInvestment> investments;
  List<BankLoan> loans;

  BankStateModel({
    int creditScore = defaultCreditScore,
    this.lastLoanWeek = 0,
    this.lastDepositWeek = 0,
    this.depositsOpenedThisWeek = 0,
    List<DepositAccount>? deposits,
    List<BankInvestment>? investments,
    List<BankLoan>? loans,
  })  : creditScore = creditScore.clamp(0, maxCreditScore),
        deposits = List<DepositAccount>.from(deposits ?? const []),
        investments = investments != null
            ? List<BankInvestment>.from(investments)
            : BankInvestmentCatalog.createInitialInvestments(),
        loans = List<BankLoan>.from(loans ?? const []);

  double get totalDepositedAmount =>
      deposits.fold<double>(0.0, (sum, d) => sum + d.amount);

  double get totalInvestedAmount =>
      investments.fold<double>(0.0, (sum, f) => sum + f.investedAmount);

  double get totalBankLoansDebt =>
      loans.fold<double>(0.0, (sum, l) => sum + l.remainingAmount);

  double get totalWeeklyBankLoanPayment =>
      loans.fold<double>(0.0, (sum, l) => sum + l.nextPayment);

  /// Kredi notu ve sahip olunan mülklere göre çekilebilir toplam kredi limiti.
  double maxCreditLimit({
    required int ownedPropertiesCount,
    required double totalPropertyValue,
  }) {
    final scoreFactor = (creditScore / 600.0).clamp(0.35, 1.85);
    final baseLimit = 25000.0 * scoreFactor;
    final collateralBonus =
        (ownedPropertiesCount * 6000.0) + (totalPropertyValue * 0.35);
    return (baseLimit + collateralBonus).clamp(10000.0, 250000.0);
  }

  /// Kredi notuna göre yeni kredideki faiz çarpanı (yüksek not = daha düşük faiz).
  double get interestRateModifier {
    if (creditScore >= 800) return 0.80;
    if (creditScore >= 650) return 0.92;
    if (creditScore >= 450) return 1.05;
    return 1.28;
  }

  /// Mali Müşavir seviyesi ve Yardım Vakfı'na göre offshore aktarım komisyonu.
  static double offshoreCommissionRate({
    required int accountantLevel,
    required bool hasFoundation,
  }) {
    final raw = 0.14 - (accountantLevel * 0.015) - (hasFoundation ? 0.03 : 0.0);
    return raw.clamp(0.035, 0.14);
  }

  String get creditGradeLabel {
    final loc = LocalizationService.instance;
    if (creditScore >= 820) return loc.t('bank_grade_aaa');
    if (creditScore >= 680) return loc.t('bank_grade_ap');
    if (creditScore >= 520) return loc.t('bank_grade_b');
    if (creditScore >= 360) return loc.t('bank_grade_c');
    return loc.t('bank_grade_d');
  }

  Color get creditGradeColor {
    if (creditScore >= 820) return const Color(0xFF4ADE80);
    if (creditScore >= 680) return const Color(0xFF38BDF8);
    if (creditScore >= 520) return const Color(0xFFD4AF37);
    if (creditScore >= 360) return const Color(0xFFF59E0B);
    return const Color(0xFFFF4D4F);
  }

  int depositsUsedAtWeek(int week) =>
      lastDepositWeek == week ? depositsOpenedThisWeek : 0;

  int remainingDepositsAtWeek(int week) =>
      (maxDepositsPerWeek - depositsUsedAtWeek(week))
          .clamp(0, maxDepositsPerWeek);

  /// Yüksek veya aynı hafta ardışık vadeli nakit girişinin Radar artışını hesaplar.
  double previewDepositRadarPenalty({
    required double amount,
    required int week,
  }) {
    double penalty = 0.0;
    if (amount >= 50000.0) {
      penalty += 0.06;
    } else if (amount >= 25000.0) {
      penalty += 0.03;
    }
    if (depositsUsedAtWeek(week) >= 1) {
      penalty += 0.04;
    }
    return penalty;
  }

  Map<String, dynamic> toJson() => {
        'creditScore': creditScore,
        'lastLoanWeek': lastLoanWeek,
        'lastDepositWeek': lastDepositWeek,
        'depositsOpenedThisWeek': depositsOpenedThisWeek,
        'deposits': deposits.map((d) => d.toJson()).toList(),
        'investments': investments.map((f) => f.toStateJson()).toList(),
        'loans': loans.map((l) => l.toJson()).toList(),
      };

  factory BankStateModel.fromJson(dynamic raw) {
    final freshInvestments = BankInvestmentCatalog.createInitialInvestments();
    if (raw is! Map<String, dynamic>) {
      return BankStateModel(investments: freshInvestments);
    }

    final rawDeposits = raw['deposits'];
    final deposits = rawDeposits is List
        ? rawDeposits
            .map(DepositAccount.fromJson)
            .whereType<DepositAccount>()
            .toList()
        : <DepositAccount>[];

    final rawInvestments = raw['investments'];
    if (rawInvestments is List) {
      for (final item in rawInvestments) {
        if (item is Map<String, dynamic>) {
          final id = item['id'] as String?;
          final invested =
              (item['investedAmount'] as num?)?.toDouble() ?? 0.0;
          for (final fund in freshInvestments) {
            if (fund.id == id) {
              fund.investedAmount = invested.clamp(0.0, double.infinity);
              break;
            }
          }
        }
      }
    }

    final rawLoans = raw['loans'];
    final loans = rawLoans is List
        ? rawLoans.map(BankLoan.fromJson).whereType<BankLoan>().toList()
        : <BankLoan>[];

    return BankStateModel(
      creditScore:
          (raw['creditScore'] as num?)?.toInt() ?? defaultCreditScore,
      lastLoanWeek: (raw['lastLoanWeek'] as num?)?.toInt() ?? 0,
      lastDepositWeek: (raw['lastDepositWeek'] as num?)?.toInt() ?? 0,
      depositsOpenedThisWeek:
          (raw['depositsOpenedThisWeek'] as num?)?.toInt() ?? 0,
      deposits: deposits,
      investments: freshInvestments,
      loans: loans,
    );
  }
}
