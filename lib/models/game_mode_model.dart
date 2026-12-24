import 'package:material_ui/material_ui.dart';

/// Oyunun seçilebilir zorluk ve oyun modları.
enum GameMode {
  standard,
  hard,
  endless,
}

extension GameModeExtension on GameMode {
  String get storageKey {
    switch (this) {
      case GameMode.standard:
        return 'standard';
      case GameMode.hard:
        return 'hard';
      case GameMode.endless:
        return 'endless';
    }
  }

  static GameMode fromStorageKey(String? key) {
    switch (key) {
      case 'hard':
        return GameMode.hard;
      case 'endless':
        return GameMode.endless;
      default:
        return GameMode.standard;
    }
  }

  String get title {
    switch (this) {
      case GameMode.standard:
        return 'Standart';
      case GameMode.hard:
        return 'Karanlık / Zor';
      case GameMode.endless:
        return 'Sonsuz Mod';
    }
  }

  String get shortTag {
    switch (this) {
      case GameMode.standard:
        return 'STANDART';
      case GameMode.hard:
        return 'ZOR';
      case GameMode.endless:
        return 'SONSUZ';
    }
  }

  String get description {
    switch (this) {
      case GameMode.standard:
        return 'Dengeli başlangıç, standart radar artışı ve klasik zafer hedefi.';
      case GameMode.hard:
        return 'Daha hızlı radar artışı, daha sert krizler ve agresif Kuzgun Ailesi.';
      case GameMode.endless:
        return 'Klasik zafer bitişi olmadan rekor kırmaya odaklı hayatta kalma.';
    }
  }

  Color get accentColor {
    switch (this) {
      case GameMode.standard:
        return const Color(0xFFD4AF37);
      case GameMode.hard:
        return const Color(0xFFFF4D4F);
      case GameMode.endless:
        return const Color(0xFF38BDF8);
    }
  }

  IconData get icon {
    switch (this) {
      case GameMode.standard:
        return Icons.balance_rounded;
      case GameMode.hard:
        return Icons.local_fire_department_rounded;
      case GameMode.endless:
        return Icons.all_inclusive_rounded;
    }
  }

  /// Başlangıç bakiyesi (Oyun TL).
  double get startingBalance {
    switch (this) {
      case GameMode.hard:
        return 75000.0;
      case GameMode.standard:
      case GameMode.endless:
        return 100000.0;
    }
  }

  /// Başlangıç Devlet Radarı (0.0 - 1.0).
  double get startingRadar {
    switch (this) {
      case GameMode.hard:
        return 0.18;
      case GameMode.standard:
      case GameMode.endless:
        return 0.08;
    }
  }

  /// Pozitif radar artışlarının zorluk çarpanı.
  double get radarGainMultiplier {
    switch (this) {
      case GameMode.hard:
        return 1.50;
      case GameMode.standard:
      case GameMode.endless:
        return 1.0;
    }
  }

  /// Zor modda her hafta ek pasif radar baskısı.
  double get weeklyPassiveRadarHeat {
    switch (this) {
      case GameMode.hard:
        return 0.02;
      case GameMode.standard:
      case GameMode.endless:
        return 0.0;
    }
  }

  /// Kriz kartlarındaki maliyet/ceza çarpanı.
  double get crisisPenaltyMultiplier {
    switch (this) {
      case GameMode.hard:
        return 1.45;
      case GameMode.standard:
      case GameMode.endless:
        return 1.0;
    }
  }

  /// Zor modda magazin/hikâye krizi tetiklenme sıklığı bonusu.
  double get crisisFrequencyBonus {
    switch (this) {
      case GameMode.hard:
        return 0.22;
      case GameMode.endless:
        return 0.06;
      case GameMode.standard:
        return 0.0;
    }
  }

  /// Rakip ailenin (Kuzgun Ailesi) haftalık hamle olasılığına ek bonus.
  double get rivalActionChanceBonus {
    switch (this) {
      case GameMode.hard:
        return 0.26;
      case GameMode.endless:
        return 0.08;
      case GameMode.standard:
        return 0.0;
    }
  }

  /// Rakip hamlelerinin (radar sabotajı / gelir kesintisi) şiddet çarpanı.
  double get rivalSeverityMultiplier {
    switch (this) {
      case GameMode.hard:
        return 1.55;
      case GameMode.standard:
      case GameMode.endless:
        return 1.0;
    }
  }

  /// Tüm bölgeler fethedildiğinde klasik zafer ekranına geçilip geçilmeyeceği.
  bool get allowsClassicVictory => this != GameMode.endless;
}
