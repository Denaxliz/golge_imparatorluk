import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';

/// Oyunun seçilebilir zorluk ve oyun modları.
enum GameMode {
  standard,
  hard,
  endless,
  sandbox,
}

/// Hesap geneli kalıcı mod açılım ilerlemesi (SharedPreferences üzerinde saklanır).
/// Eski kayıtlarla tam uyumludur; eksik alanlarda 0 varsayılanıyla başlar.
class ModeUnlockProgress {
  final int victories;
  final int hardModeMaxWeek;
  final int unlockedAchievementsCount;

  const ModeUnlockProgress({
    this.victories = 0,
    this.hardModeMaxWeek = 0,
    this.unlockedAchievementsCount = 0,
  });

  /// Belirtilen oyun modunun oyuncu için açık olup olmadığını döner.
  bool isModeUnlocked(GameMode mode, {required bool isVip}) {
    switch (mode) {
      case GameMode.standard:
        return true;
      case GameMode.hard:
        return isVip || victories >= 1;
      case GameMode.endless:
        return isVip ||
            unlockedAchievementsCount >= 3 ||
            hardModeMaxWeek >= 12;
      case GameMode.sandbox:
        return isVip;
    }
  }

  /// Kilitli mod kartının üstünde gösterilen kısa TR/EN şart etiketi.
  String lockBadgeLabel(GameMode mode) {
    final loc = LocalizationService.instance;
    switch (mode) {
      case GameMode.standard:
        return '';
      case GameMode.hard:
        return loc.t('mode_lock_hard');
      case GameMode.endless:
        return loc.t('mode_lock_endless');
      case GameMode.sandbox:
        return loc.t('mode_lock_sandbox');
    }
  }

  /// Kilitli moda tıklandığında açılan uyarı penceresi için detaylı TR/EN açıklama.
  String lockDetailMessage(GameMode mode) {
    final loc = LocalizationService.instance;
    switch (mode) {
      case GameMode.standard:
        return '';
      case GameMode.hard:
        return loc.tf('mode_lock_hard_detail', {'wins': '$victories'});
      case GameMode.endless:
        return loc.tf('mode_lock_endless_detail', {
          'ach': '$unlockedAchievementsCount',
          'wk': '$hardModeMaxWeek',
        });
      case GameMode.sandbox:
        return loc.t('mode_lock_sandbox_detail');
    }
  }

  ModeUnlockProgress copyWith({
    int? victories,
    int? hardModeMaxWeek,
    int? unlockedAchievementsCount,
  }) {
    return ModeUnlockProgress(
      victories: victories ?? this.victories,
      hardModeMaxWeek: hardModeMaxWeek ?? this.hardModeMaxWeek,
      unlockedAchievementsCount:
          unlockedAchievementsCount ?? this.unlockedAchievementsCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'victories': victories,
        'hardModeMaxWeek': hardModeMaxWeek,
        'unlockedAchievementsCount': unlockedAchievementsCount,
      };

  factory ModeUnlockProgress.fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return const ModeUnlockProgress();
    return ModeUnlockProgress(
      victories: (raw['victories'] as num?)?.toInt() ?? 0,
      hardModeMaxWeek: (raw['hardModeMaxWeek'] as num?)?.toInt() ?? 0,
      unlockedAchievementsCount:
          (raw['unlockedAchievementsCount'] as num?)?.toInt() ?? 0,
    );
  }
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
      case GameMode.sandbox:
        return 'sandbox';
    }
  }

  static GameMode fromStorageKey(String? key) {
    switch (key) {
      case 'hard':
        return GameMode.hard;
      case 'endless':
        return GameMode.endless;
      case 'sandbox':
        return GameMode.sandbox;
      default:
        return GameMode.standard;
    }
  }

  String get title =>
      LocalizationService.instance.t('mode_${storageKey}_title');

  String get shortTag =>
      LocalizationService.instance.t('mode_${storageKey}_short');

  String get description =>
      LocalizationService.instance.t('mode_${storageKey}_desc');

  Color get accentColor {
    switch (this) {
      case GameMode.standard:
        return const Color(0xFFD4AF37);
      case GameMode.hard:
        return const Color(0xFFFF4D4F);
      case GameMode.endless:
        return const Color(0xFF38BDF8);
      case GameMode.sandbox:
        return const Color(0xFFC084FC);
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
      case GameMode.sandbox:
        return Icons.auto_awesome_rounded;
    }
  }

  /// Başlangıç bakiyesi (Oyun TL).
  double get startingBalance {
    switch (this) {
      case GameMode.hard:
        return 75000.0;
      case GameMode.sandbox:
        return 10000000.0;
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
      case GameMode.sandbox:
        return 0.0;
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
      case GameMode.sandbox:
        return 0.30;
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
      case GameMode.sandbox:
        return 0.0;
    }
  }

  /// Kriz kartlarındaki maliyet/ceza çarpanı.
  double get crisisPenaltyMultiplier {
    switch (this) {
      case GameMode.hard:
        return 1.45;
      case GameMode.sandbox:
        return 0.50;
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
      case GameMode.sandbox:
        return -0.10;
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
      case GameMode.sandbox:
        return -0.10;
      case GameMode.standard:
        return 0.0;
    }
  }

  /// Rakip hamlelerinin (radar sabotajı / gelir kesintisi) şiddet çarpanı.
  double get rivalSeverityMultiplier {
    switch (this) {
      case GameMode.hard:
        return 1.55;
      case GameMode.sandbox:
        return 0.50;
      case GameMode.standard:
      case GameMode.endless:
        return 1.0;
    }
  }

  /// Tüm bölgeler fethedildiğinde klasik zafer ekranına geçilip geçilmeyeceği.
  bool get allowsClassicVictory =>
      this != GameMode.endless && this != GameMode.sandbox;
}
