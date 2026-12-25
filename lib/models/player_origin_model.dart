import 'package:material_ui/material_ui.dart';

/// Intro akışının 4. slaytında oyuncunun seçtiği başlangıç kökeni.
enum PlayerOrigin {
  finance,
  street,
  bureaucrat,
}

extension PlayerOriginExtension on PlayerOrigin {
  String get storageKey {
    switch (this) {
      case PlayerOrigin.finance:
        return 'finance';
      case PlayerOrigin.street:
        return 'street';
      case PlayerOrigin.bureaucrat:
        return 'bureaucrat';
    }
  }

  static PlayerOrigin? fromStorageKey(String? key) {
    switch (key) {
      case 'finance':
        return PlayerOrigin.finance;
      case 'street':
        return PlayerOrigin.street;
      case 'bureaucrat':
        return PlayerOrigin.bureaucrat;
      default:
        return null;
    }
  }

  String get title {
    switch (this) {
      case PlayerOrigin.finance:
        return 'Finans Kökenli';
      case PlayerOrigin.street:
        return 'Sokak Kökenli';
      case PlayerOrigin.bureaucrat:
        return 'Bürokrat Kökenli';
    }
  }

  String get subtitle {
    switch (this) {
      case PlayerOrigin.finance:
        return 'Eski fon yöneticisi • Masayı sayılar ve nakit akışıyla yönetir.';
      case PlayerOrigin.street:
        return 'Arka sokakların güvendiği isim • Bilgi ve sokak gücüyle büyür.';
      case PlayerOrigin.bureaucrat:
        return 'Devlet koridorlarının eski dostu • İz bırakmadan kapı açar.';
    }
  }

  String get shortBonusBadge {
    switch (this) {
      case PlayerOrigin.finance:
        return '+15.000 TL • İlk 4 Hf Mülk +%5';
      case PlayerOrigin.street:
        return '+%10 Ağ • Kuzgun Radar Kalkanı';
      case PlayerOrigin.bureaucrat:
        return '-%15 Radar • +%15 Belediye';
    }
  }

  List<String> get bonusLines {
    switch (this) {
      case PlayerOrigin.finance:
        return const [
          '+15.000 TL başlangıç nakdi',
          'İlk 4 hafta tüm mülk gelirlerinde +%5 bonus',
        ];
      case PlayerOrigin.street:
        return const [
          '+%10 başlangıç Gölge Ağı',
          'Kuzgun Ailesi kriz ve hamlelerinde daha düşük radar artışı (-%30)',
        ];
      case PlayerOrigin.bureaucrat:
        return const [
          '-%15 daha düşük başlangıç Devlet Radarı',
          'Tüm bölgelerde +%15 Belediye İlişkisi',
        ];
    }
  }

  Color get accentColor {
    switch (this) {
      case PlayerOrigin.finance:
        return const Color(0xFFD4AF37);
      case PlayerOrigin.street:
        return const Color(0xFF2DD4BF);
      case PlayerOrigin.bureaucrat:
        return const Color(0xFF38BDF8);
    }
  }

  IconData get icon {
    switch (this) {
      case PlayerOrigin.finance:
        return Icons.account_balance_wallet_rounded;
      case PlayerOrigin.street:
        return Icons.hub_rounded;
      case PlayerOrigin.bureaucrat:
        return Icons.account_balance_rounded;
    }
  }

  // Sayısal bonus değerleri
  double get startingCashBonus =>
      this == PlayerOrigin.finance ? 15000.0 : 0.0;

  double earlyPropertyIncomeMultiplierAt(int week) =>
      (this == PlayerOrigin.finance && week <= 4) ? 1.05 : 1.0;

  double get startingNetworkBonus =>
      this == PlayerOrigin.street ? 0.10 : 0.0;

  double get kuzgunRadarMultiplier =>
      this == PlayerOrigin.street ? 0.70 : 1.0;

  double get startingRadarReduction =>
      this == PlayerOrigin.bureaucrat ? 0.15 : 0.0;

  double get startingMunicipalityBonus =>
      this == PlayerOrigin.bureaucrat ? 0.15 : 0.0;
}
