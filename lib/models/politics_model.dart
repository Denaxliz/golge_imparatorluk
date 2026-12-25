import 'package:material_ui/material_ui.dart';

/// Siyaset Masası'nda desteklenebilecek 2 aday profili.
enum PoliticalCandidateType {
  tradeFriendly,
  securityFriendly,
}

extension PoliticalCandidateExtension on PoliticalCandidateType {
  String get storageKey {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return 'trade_friendly';
      case PoliticalCandidateType.securityFriendly:
        return 'security_friendly';
    }
  }

  String get candidateName {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return 'Kemal Soylu';
      case PoliticalCandidateType.securityFriendly:
        return 'Hakan Kaya';
    }
  }

  String get archetypeTitle {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return 'Ticaret Dostu Aday';
      case PoliticalCandidateType.securityFriendly:
        return 'Güvenlik & Bürokrasi Dostu';
    }
  }

  String get winBonusSummary {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return '8 Hafta: Tüm Mülk Gelirleri +%15';
      case PoliticalCandidateType.securityFriendly:
        return '8 Hafta: Radar Artışı -%20 & Düşük Kriz Kalkanı';
    }
  }

  String get lossPenaltySummary {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return '4 Hafta: Mali Baskı (Mülk Geliri -%8)';
      case PoliticalCandidateType.securityFriendly:
        return '4 Hafta: Bürokratik Baskı (Radar +%2/hf)';
    }
  }

  Color get color {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return const Color(0xFF4ADE80);
      case PoliticalCandidateType.securityFriendly:
        return const Color(0xFF38BDF8);
    }
  }

  IconData get icon {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return Icons.store_mall_directory_rounded;
      case PoliticalCandidateType.securityFriendly:
        return Icons.account_balance_rounded;
    }
  }

  String get imagePath {
    switch (this) {
      case PoliticalCandidateType.tradeFriendly:
        return 'assets/images/kemal_soylu.png';
      case PoliticalCandidateType.securityFriendly:
        return 'assets/images/hakan_kaya.png';
    }
  }

  static PoliticalCandidateType? fromStorageKey(String? key) {
    switch (key) {
      case 'trade_friendly':
        return PoliticalCandidateType.tradeFriendly;
      case 'security_friendly':
        return PoliticalCandidateType.securityFriendly;
      default:
        return null;
    }
  }
}

/// Oyuncunun seçim fonlaması ve 8 haftalık seçim sonuç durumunu taşır.
class PoliticsStateModel {
  static const double fundingCashCost = 2500.0;
  static const double fundingNetworkCost = 0.03; // %3 Ağ puanı
  static const int electionPeriodWeeks = 8;

  PoliticalCandidateType? fundedCandidate;
  int fundingCount;
  PoliticalCandidateType? activeResultCandidate;
  bool didWinActiveTerm;
  int activeTermUntilWeek;
  int lastElectionWeek;

  PoliticsStateModel({
    this.fundedCandidate,
    this.fundingCount = 0,
    this.activeResultCandidate,
    this.didWinActiveTerm = false,
    this.activeTermUntilWeek = 0,
    this.lastElectionWeek = 0,
  });

  /// Mevcut fonlama sayısına göre desteklenen adayın kazanma ihtimali (%45..%92).
  double get estimatedWinChance {
    if (fundedCandidate == null || fundingCount <= 0) return 0.0;
    return (0.45 + (fundingCount * 0.16)).clamp(0.45, 0.92);
  }

  bool hasActiveTermAt(int week) =>
      activeResultCandidate != null && week <= activeTermUntilWeek;

  bool isTradeBonusActiveAt(int week) =>
      hasActiveTermAt(week) &&
      didWinActiveTerm &&
      activeResultCandidate == PoliticalCandidateType.tradeFriendly;

  bool isSecurityBonusActiveAt(int week) =>
      hasActiveTermAt(week) &&
      didWinActiveTerm &&
      activeResultCandidate == PoliticalCandidateType.securityFriendly;

  bool isTradePenaltyActiveAt(int week) =>
      hasActiveTermAt(week) &&
      !didWinActiveTerm &&
      activeResultCandidate == PoliticalCandidateType.tradeFriendly;

  bool isSecurityPenaltyActiveAt(int week) =>
      hasActiveTermAt(week) &&
      !didWinActiveTerm &&
      activeResultCandidate == PoliticalCandidateType.securityFriendly;

  int weeksUntilNextElection(int currentWeek) {
    final rem = currentWeek % electionPeriodWeeks;
    return rem == 0 ? electionPeriodWeeks : (electionPeriodWeeks - rem);
  }

  Map<String, dynamic> toJson() => {
        'fundedCandidate': fundedCandidate?.storageKey,
        'fundingCount': fundingCount,
        'activeResultCandidate': activeResultCandidate?.storageKey,
        'didWinActiveTerm': didWinActiveTerm,
        'activeTermUntilWeek': activeTermUntilWeek,
        'lastElectionWeek': lastElectionWeek,
      };

  factory PoliticsStateModel.fromJson(Map<String, dynamic> json) {
    return PoliticsStateModel(
      fundedCandidate: PoliticalCandidateExtension.fromStorageKey(
        json['fundedCandidate'] as String?,
      ),
      fundingCount: (json['fundingCount'] as num?)?.toInt() ?? 0,
      activeResultCandidate: PoliticalCandidateExtension.fromStorageKey(
        json['activeResultCandidate'] as String?,
      ),
      didWinActiveTerm: (json['didWinActiveTerm'] as bool?) ?? false,
      activeTermUntilWeek: (json['activeTermUntilWeek'] as num?)?.toInt() ?? 0,
      lastElectionWeek: (json['lastElectionWeek'] as num?)?.toInt() ?? 0,
    );
  }
}
