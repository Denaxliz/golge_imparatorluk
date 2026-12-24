import 'dart:math';
import '../core/utils/money_formatter.dart';
import '../data/models/region_model.dart';
import '../models/bank_models.dart';
import '../models/municipality_model.dart';
import '../models/police_model.dart';
import '../models/reputation_models.dart';
import '../models/rival_move_model.dart';
import 'alignment_service.dart';
import 'economy_cycle_service.dart';

/// Haftalık banka döngüsü (vadeli mevduat vadesi, fon getirisi/dalgalanması, kredi taksiti) sonucu.
class BankWeeklyTickResult {
  final double maturedDepositsPayout;
  final int maturedDepositsCount;
  final double fundReturnCash;
  final double fundValuationLoss;
  final double bankLoansDue;
  final String? summaryNote;

  const BankWeeklyTickResult({
    this.maturedDepositsPayout = 0.0,
    this.maturedDepositsCount = 0,
    this.fundReturnCash = 0.0,
    this.fundValuationLoss = 0.0,
    this.bankLoansDue = 0.0,
    this.summaryNote,
  });

  double get totalBankCashInflow => maturedDepositsPayout + fundReturnCash;
  bool get hasActivity =>
      maturedDepositsPayout > 0 ||
      fundReturnCash > 0 ||
      fundValuationLoss > 0 ||
      bankLoansDue > 0;
}

/// Kredi taksitlerinin tahsilatı sonrasında kredi notu ve kapanan kredi özeti.
class BankLoanSettlementResult {
  final int creditScoreDelta;
  final int closedLoansCount;
  final bool defaulted;

  const BankLoanSettlementResult({
    this.creditScoreDelta = 0,
    this.closedLoansCount = 0,
    this.defaulted = false,
  });
}

/// Merkezi Haftalık Simülasyon Döngüsü'nün (processWeek / previewWeek)
/// ürettiği yapılandırılmış haftalık özet raporu.
class WeeklySimulationReport {
  final int week;

  // a) Gelir & İmar Avantajı
  final double rawPropertyIncome;
  final double municipalityBonusIncome;
  final int zoningBoostedRegionsCount;

  // b) Hayırseverlik & Vakıf Etkisi
  final double scholarshipExpense;
  final double totalOtherUpkeep;
  final double totalWeeklyIncome;
  final double netCashChange;
  final double loyaltyGain;
  final int reputationGain;
  final double municipalityBoostApplied;
  final double publicWorksRadarDrop;

  // c) Emniyet & Radar Dengesi
  final int policeRelationAfter;
  final int policeWeeklyGain;
  final bool policeRaidShieldActive;
  final double estimatedRadarDelta;
  final bool highRadarWarningTriggered;

  // d) Rakip Aile & İkili Yol Tepkisi
  final String featuredEventTitle;
  final String featuredEventDetail;
  final String? triggeredDualCrisisId;
  final int bonusIntelFiles;

  // e) Dinamik Unvan Güncellemesi
  final PlayerAlignmentInfo previousAlignment;
  final PlayerAlignmentInfo updatedAlignment;

  // f) Banka (Vadeli Mevduat, Fonlar & Kredi) Özeti
  final double bankMaturedPayout;
  final double bankFundReturn;
  final double bankLoanPayment;
  final String? bankSummaryNote;

  const WeeklySimulationReport({
    required this.week,
    required this.rawPropertyIncome,
    required this.municipalityBonusIncome,
    required this.zoningBoostedRegionsCount,
    required this.scholarshipExpense,
    required this.totalOtherUpkeep,
    required this.totalWeeklyIncome,
    required this.netCashChange,
    required this.loyaltyGain,
    required this.reputationGain,
    required this.municipalityBoostApplied,
    required this.publicWorksRadarDrop,
    required this.policeRelationAfter,
    required this.policeWeeklyGain,
    required this.policeRaidShieldActive,
    required this.estimatedRadarDelta,
    required this.highRadarWarningTriggered,
    required this.featuredEventTitle,
    required this.featuredEventDetail,
    this.triggeredDualCrisisId,
    this.bonusIntelFiles = 0,
    required this.previousAlignment,
    required this.updatedAlignment,
    this.bankMaturedPayout = 0.0,
    this.bankFundReturn = 0.0,
    this.bankLoanPayment = 0.0,
    this.bankSummaryNote,
  });

  bool get didAlignmentTitleChange =>
      previousAlignment.title != updatedAlignment.title;
}

/// Mülkler, Piyasa, Hayırseverlik & Vakıf, Belediye, Emniyet/Karakol ve
/// Rakip Aile sistemlerini tek bir sıralı haftalık döngüde birleştiren servis.
class WeeklySimulationService {
  const WeeklySimulationService();

  /// Hafta atlama öncesinde durumu değiştirmeden haftalık simülasyon özetini hesaplar.
  WeeklySimulationReport previewWeek({
    required int targetWeek,
    required List<RegionModel> regions,
    required double currentShadowNetwork,
    required double currentRadar,
    required double totalWeeklyIncome,
    required double totalWeeklyUpkeep,
    required double netCashChange,
    required PhilanthropyStateModel philanthropy,
    required PoliceRelationModel policeRelation,
    required bool hasPoliceChiefRecruited,
    required int darkChoicesCount,
    required int cleanChoicesCount,
    required RivalMoveModel rivalMove,
    required double silentRadarDrop,
    required double passiveModeRadarHeat,
    required bool hasWatchman,
    BankWeeklyTickResult? bankTick,
  }) {
    return _evaluate(
      targetWeek: targetWeek,
      regions: regions,
      currentShadowNetwork: currentShadowNetwork,
      currentRadar: currentRadar,
      totalWeeklyIncome: totalWeeklyIncome,
      totalWeeklyUpkeep: totalWeeklyUpkeep,
      netCashChange: netCashChange,
      philanthropy: philanthropy,
      policeRelation: policeRelation,
      hasPoliceChiefRecruited: hasPoliceChiefRecruited,
      darkChoicesCount: darkChoicesCount,
      cleanChoicesCount: cleanChoicesCount,
      rivalMove: rivalMove,
      silentRadarDrop: silentRadarDrop,
      passiveModeRadarHeat: passiveModeRadarHeat,
      hasWatchman: hasWatchman,
      bankTick: bankTick,
      mutateState: false,
    );
  }

  /// Banka tarafındaki vadeli hesapları, yatırım fonu getirilerini ve vadesi gelen taksitleri
  /// durumu değiştirmeden önizler.
  BankWeeklyTickResult previewBankWeek({
    required BankStateModel bankState,
    required EconomicCycleInfo cycle,
  }) {
    return _evaluateBankWeek(
      bankState: bankState,
      cycle: cycle,
      random: null,
      mutateState: false,
    );
  }

  /// Hafta atlandığında vadeli hesapların kalan haftasını 1 düşürür (0 olunca anapara + faiz ödenir),
  /// fonların ekonomik döngüye duyarlı haftalık getirisini hesaplar.
  BankWeeklyTickResult processBankWeek({
    required BankStateModel bankState,
    required EconomicCycleInfo cycle,
    required Random random,
  }) {
    return _evaluateBankWeek(
      bankState: bankState,
      cycle: cycle,
      random: random,
      mutateState: true,
    );
  }

  /// Haftalık kredi taksitleri (BankLoan ve eski ActiveLoan) ödendiyse veya ödenemediyse
  /// kalan borcu ve kredi notunu (0..1000) günceller.
  BankLoanSettlementResult settleBankLoans({
    required BankStateModel bankState,
    required bool paidOnTime,
    required bool hadAnyLoanDue,
  }) {
    if (!hadAnyLoanDue) {
      return const BankLoanSettlementResult();
    }
    if (!paidOnTime) {
      final before = bankState.creditScore;
      bankState.creditScore = (before - 65).clamp(0, BankStateModel.maxCreditScore);
      return BankLoanSettlementResult(
        creditScoreDelta: bankState.creditScore - before,
        closedLoansCount: 0,
        defaulted: true,
      );
    }

    int closedCount = 0;
    final remainingLoans = <BankLoan>[];
    for (final loan in bankState.loans) {
      final payment = loan.nextPayment;
      loan.remainingAmount =
          (loan.remainingAmount - payment).clamp(0.0, double.infinity);
      loan.remainingWeeks = (loan.remainingWeeks - 1).clamp(0, 999);
      if (loan.remainingAmount <= 0.01 || loan.remainingWeeks <= 0) {
        closedCount++;
      } else {
        remainingLoans.add(loan);
      }
    }
    bankState.loans = remainingLoans;

    final before = bankState.creditScore;
    final boost = 8 + (closedCount * 12);
    bankState.creditScore =
        (before + boost).clamp(0, BankStateModel.maxCreditScore);
    return BankLoanSettlementResult(
      creditScoreDelta: bankState.creditScore - before,
      closedLoansCount: closedCount,
      defaulted: false,
    );
  }

  BankWeeklyTickResult _evaluateBankWeek({
    required BankStateModel bankState,
    required EconomicCycleInfo cycle,
    required Random? random,
    required bool mutateState,
  }) {
    double maturedPayout = 0.0;
    int maturedCount = 0;
    final activeDeposits = <DepositAccount>[];

    for (final dep in bankState.deposits) {
      final nextRem = dep.remainingWeeks - 1;
      if (nextRem <= 0) {
        maturedPayout += dep.maturityTotal;
        maturedCount++;
      } else {
        if (mutateState) {
          dep.remainingWeeks = nextRem;
        }
        activeDeposits.add(dep);
      }
    }
    if (mutateState) {
      bankState.deposits = activeDeposits;
    }

    double fundCashGain = 0.0;
    double fundLoss = 0.0;

    for (final fund in bankState.investments) {
      if (!fund.hasInvestment) continue;
      final bias = _cycleBiasForFund(fund.id, cycle.type);
      double effectiveRate = fund.weeklyReturnRate + bias;
      if (mutateState && random != null) {
        final swing = ((random.nextDouble() * 2.0) - 1.0) * fund.volatility * 0.75;
        effectiveRate += swing;
      }
      if (effectiveRate >= 0) {
        fundCashGain += fund.investedAmount * effectiveRate;
      } else {
        final loss = (fund.investedAmount * (-effectiveRate))
            .clamp(0.0, fund.investedAmount);
        fundLoss += loss;
        if (mutateState) {
          fund.investedAmount =
              (fund.investedAmount - loss).clamp(0.0, double.infinity);
        }
      }
    }

    final bankLoansDue = bankState.totalWeeklyBankLoanPayment;
    final parts = <String>[];
    if (maturedPayout > 0) {
      parts.add('Vadeli ($maturedCount): +${MoneyFormatter.formatTl(maturedPayout)}');
    }
    if (fundCashGain > 0.01) {
      parts.add('Fon Getirisi: +${MoneyFormatter.formatTl(fundCashGain)}');
    }
    if (fundLoss > 0.01) {
      parts.add('Fon Dalgalanması: -${MoneyFormatter.formatTl(fundLoss)}');
    }
    if (bankLoansDue > 0.01) {
      parts.add('Banka Kredisi: -${MoneyFormatter.formatTl(bankLoansDue)}');
    }

    return BankWeeklyTickResult(
      maturedDepositsPayout: maturedPayout,
      maturedDepositsCount: maturedCount,
      fundReturnCash: fundCashGain,
      fundValuationLoss: fundLoss,
      bankLoansDue: bankLoansDue,
      summaryNote: parts.isEmpty ? null : parts.join(' • '),
    );
  }

  double _cycleBiasForFund(String fundId, EconomicCycleType cycleType) {
    switch (cycleType) {
      case EconomicCycleType.goldenAge:
        if (fundId == 'fund_gov_bond') return 0.002;
        if (fundId == 'fund_real_estate') return 0.014;
        return 0.025;
      case EconomicCycleType.recession:
        if (fundId == 'fund_gov_bond') return 0.005;
        if (fundId == 'fund_real_estate') return -0.012;
        return -0.032;
      case EconomicCycleType.martialLaw:
        if (fundId == 'fund_gov_bond') return 0.001;
        if (fundId == 'fund_real_estate') return -0.004;
        return -0.010;
    }
  }

  /// Hafta atlandığında 5 aşamalı simülasyon döngüsünü sırasıyla yürütür:
  /// a) Gelir & İmar Avantajı
  /// b) Hayırseverlik & Vakıf Etkisi
  /// c) Emniyet & Radar Dengesi (%80+ uyarı/kriz)
  /// d) Rakip Aile & İkili Yol Tepkisi
  /// e) Dinamik Unvan Güncellemesi
  WeeklySimulationReport processWeek({
    required int targetWeek,
    required List<RegionModel> regions,
    required double currentShadowNetwork,
    required double currentRadar,
    required double totalWeeklyIncome,
    required double totalWeeklyUpkeep,
    required double netCashChange,
    required PhilanthropyStateModel philanthropy,
    required PoliceRelationModel policeRelation,
    required bool hasPoliceChiefRecruited,
    required int darkChoicesCount,
    required int cleanChoicesCount,
    required RivalMoveModel rivalMove,
    required double silentRadarDrop,
    required double passiveModeRadarHeat,
    required bool hasWatchman,
    BankWeeklyTickResult? bankTick,
  }) {
    return _evaluate(
      targetWeek: targetWeek,
      regions: regions,
      currentShadowNetwork: currentShadowNetwork,
      currentRadar: currentRadar,
      totalWeeklyIncome: totalWeeklyIncome,
      totalWeeklyUpkeep: totalWeeklyUpkeep,
      netCashChange: netCashChange,
      philanthropy: philanthropy,
      policeRelation: policeRelation,
      hasPoliceChiefRecruited: hasPoliceChiefRecruited,
      darkChoicesCount: darkChoicesCount,
      cleanChoicesCount: cleanChoicesCount,
      rivalMove: rivalMove,
      silentRadarDrop: silentRadarDrop,
      passiveModeRadarHeat: passiveModeRadarHeat,
      hasWatchman: hasWatchman,
      bankTick: bankTick,
      mutateState: true,
    );
  }

  WeeklySimulationReport _evaluate({
    required int targetWeek,
    required List<RegionModel> regions,
    required double currentShadowNetwork,
    required double currentRadar,
    required double totalWeeklyIncome,
    required double totalWeeklyUpkeep,
    required double netCashChange,
    required PhilanthropyStateModel philanthropy,
    required PoliceRelationModel policeRelation,
    required bool hasPoliceChiefRecruited,
    required int darkChoicesCount,
    required int cleanChoicesCount,
    required RivalMoveModel rivalMove,
    required double silentRadarDrop,
    required double passiveModeRadarHeat,
    required bool hasWatchman,
    BankWeeklyTickResult? bankTick,
    required bool mutateState,
  }) {
    final prevAlignment = AlignmentService.resolve(
      darkChoices: darkChoicesCount,
      cleanChoices: cleanChoicesCount,
      philanthropyScore: philanthropy.philanthropyScore,
      policeRelation: policeRelation.relation,
    );

    // ── AŞAMA A: Gelir & İmar Avantajı ──
    double rawPropIncome = 0.0;
    double muniBonusIncome = 0.0;
    int zoningCount = 0;
    for (final r in regions) {
      double regionBase = 0.0;
      for (final p in r.properties) {
        regionBase += p.effectiveWeeklyIncome;
      }
      rawPropIncome += regionBase;
      final mult = MunicipalityHelper.incomeMultiplier(r.municipalityRelation);
      if (mult > 1.0) {
        zoningCount++;
        muniBonusIncome += regionBase * (mult - 1.0);
      }
    }

    // ── AŞAMA B: Hayırseverlik & Vakıf Etkisi ──
    final scholarshipCost = philanthropy.totalWeeklyScholarshipCost;
    final otherUpkeep =
        (totalWeeklyUpkeep - scholarshipCost).clamp(0.0, double.infinity);
    final loyaltyGain = philanthropy.weeklyLoyaltyBonus;
    final repGain = philanthropy.weeklyReputationGain;
    final worksRadarDrop = philanthropy.weeklyPassiveRadarDrop;
    final muniBoost = philanthropy.activeScholarshipCount > 0
        ? (philanthropy.activeScholarshipCount * 0.005).clamp(0.01, 0.04)
        : 0.0;

    final nextPhilanthropyScore =
        (philanthropy.philanthropyScore + repGain).clamp(0, 100);

    if (mutateState) {
      if (repGain > 0) {
        philanthropy.philanthropyScore = nextPhilanthropyScore;
      }
      if (muniBoost > 0) {
        for (final r in regions) {
          if (currentShadowNetwork >= r.requiredNetwork) {
            r.municipalityRelation =
                (r.municipalityRelation + muniBoost).clamp(0.0, 1.0);
          }
        }
      }
    }

    // ── AŞAMA C: Emniyet & Radar Dengesi ──
    final policeGain = hasPoliceChiefRecruited ? 4 : 0;
    final nextPoliceRel = (policeRelation.relation + policeGain).clamp(0, 100);
    if (mutateState && policeGain > 0) {
      policeRelation.relation = nextPoliceRel;
    }

    final policeShieldActive =
        nextPoliceRel >= PoliceRelationModel.raidShieldThreshold;
    final watchmanDrop = hasWatchman ? 0.02 : 0.0;
    final estimatedRadarDelta = (rivalMove.radarDelta *
            policeRelation.radarGainMultiplier) +
        passiveModeRadarHeat -
        silentRadarDrop -
        watchmanDrop -
        worksRadarDrop;
    final projectedRadar =
        (currentRadar + estimatedRadarDelta).clamp(0.0, 1.0);
    final highRadarTriggered = projectedRadar >= 0.80;

    // ── AŞAMA D: Rakip Aile & İkili Yol Tepkisi ──
    String eventTitle;
    String eventDetail;
    String? dualCrisisId;
    int bonusIntel = 0;

    if (highRadarTriggered) {
      eventTitle = 'YÜKSEK RADAR ALARMI (%${(projectedRadar * 100).round()})!';
      eventDetail = policeShieldActive
          ? 'Savcılık ve Mali Şube taraması yoğunlaştı; Emniyet kalkanın şafak baskını riskini frenliyor. Kriz Masasını kontrol et!'
          : 'Radar %80 sınırını aştı! Acil önlem almazsan şafak operasyonu ve cezaevi riski kapıda.';
    } else if (rivalMove.isHostileAction) {
      eventTitle = '${rivalMove.familyName}: ${rivalMove.title}';
      eventDetail = rivalMove.description;
    } else if (darkChoicesCount > cleanChoicesCount &&
        targetWeek % 3 == 0) {
      eventTitle = 'Karanlık Kanal Fırsatı: Kaçak Sevkiyat Sinyali';
      eventDetail =
          'Karanlık tercihlerin yeraltında duyuldu! Kriz Masasında yüksek kârlı kaçak sevkiyat dosyası açılmaya hazır.';
      dualCrisisId = 'c_dual_smuggling';
    } else if ((cleanChoicesCount > darkChoicesCount ||
            nextPhilanthropyScore >= 35 ||
            nextPoliceRel >= 60) &&
        targetWeek % 4 == 0) {
      eventTitle = 'Temiz Eller & Devlet Kulisinde Güven';
      eventDetail = projectedRadar < 0.30
          ? 'Temiz sicilin ve düşük Radarın sayesinde Savunma & Stratejik Lojistik İhalesi için güvenlik onayından geçiyorsun (+1 Dosya)!'
          : 'Emniyet ve Vakıf kanallarından Kuzgun Ailesi hakkında sıcak bir ihbar dosyası ulaştı (+1 Şantaj Dosyası).';
      bonusIntel = 1;
    } else if (zoningCount > 0) {
      eventTitle = 'Belediye İmar & Ruhsat Avantajı Devrede';
      eventDetail =
          '$zoningCount bölgede %50+ Belediye İlişkisi sayesinde mülk gelirlerin imar bonusuyla güçlendi.';
    } else {
      eventTitle = 'Şehirde Dengeler Sakin Seyrediyor';
      eventDetail =
          'Piyasalar güncellendi; yeni hamlelerinle hem kasayı hem yerel yönetim ilişkilerini büyütebilirsin.';
    }

    // ── AŞAMA E: Dinamik Unvan Güncellemesi ──
    final updatedAlignment = AlignmentService.resolve(
      darkChoices: darkChoicesCount,
      cleanChoices: cleanChoicesCount,
      philanthropyScore: nextPhilanthropyScore,
      policeRelation: nextPoliceRel,
    );

    return WeeklySimulationReport(
      week: targetWeek,
      rawPropertyIncome: rawPropIncome,
      municipalityBonusIncome: muniBonusIncome,
      zoningBoostedRegionsCount: zoningCount,
      scholarshipExpense: scholarshipCost,
      totalOtherUpkeep: otherUpkeep,
      totalWeeklyIncome: totalWeeklyIncome,
      netCashChange: netCashChange,
      loyaltyGain: loyaltyGain,
      reputationGain: repGain,
      municipalityBoostApplied: muniBoost,
      publicWorksRadarDrop: worksRadarDrop,
      policeRelationAfter: nextPoliceRel,
      policeWeeklyGain: policeGain,
      policeRaidShieldActive: policeShieldActive,
      estimatedRadarDelta: estimatedRadarDelta,
      highRadarWarningTriggered: highRadarTriggered,
      featuredEventTitle: eventTitle,
      featuredEventDetail: eventDetail,
      triggeredDualCrisisId: dualCrisisId,
      bonusIntelFiles: bonusIntel,
      previousAlignment: prevAlignment,
      updatedAlignment: updatedAlignment,
      bankMaturedPayout: bankTick?.maturedDepositsPayout ?? 0.0,
      bankFundReturn: bankTick?.fundReturnCash ?? 0.0,
      bankLoanPayment: bankTick?.bankLoansDue ?? 0.0,
      bankSummaryNote: bankTick?.summaryNote,
    );
  }
}
