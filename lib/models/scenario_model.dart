import 'package:material_ui/material_ui.dart';

/// Yeni Oyun başlatırken seçilebilen 3 farklı başlangıç senaryosu.
enum StartingScenario {
  classic,
  formerBureaucrat,
  bankruptHeir,
}

extension StartingScenarioExtension on StartingScenario {
  String get storageKey {
    switch (this) {
      case StartingScenario.classic:
        return 'classic';
      case StartingScenario.formerBureaucrat:
        return 'former_bureaucrat';
      case StartingScenario.bankruptHeir:
        return 'bankrupt_heir';
    }
  }

  String get title {
    switch (this) {
      case StartingScenario.classic:
        return 'Sıfırdan Gelen (Klasik)';
      case StartingScenario.formerBureaucrat:
        return 'Eski Bürokrat';
      case StartingScenario.bankruptHeir:
        return 'Batık Mirasçı';
    }
  }

  String get summary {
    switch (this) {
      case StartingScenario.classic:
        return '100.000 TL nakit, düşük Ağ (%10) ve dengeli Radar (%8).';
      case StartingScenario.formerBureaucrat:
        return '50.000 TL nakit, güçlü başlangıç Ağı (+%20) ve %0 Radar.';
      case StartingScenario.bankruptHeir:
        return '25.000 TL + Zırhlı Sedan & Yalı, 40.000 TL borç ve yüksek Kuzgun gerilimi.';
    }
  }

  double get startingBalance {
    switch (this) {
      case StartingScenario.classic:
        return 100000.0;
      case StartingScenario.formerBureaucrat:
        return 50000.0;
      case StartingScenario.bankruptHeir:
        return 25000.0;
    }
  }

  double get startingNetwork {
    switch (this) {
      case StartingScenario.classic:
        return 0.10;
      case StartingScenario.formerBureaucrat:
        return 0.30; // +%20 ekstra başlangıç Ağı
      case StartingScenario.bankruptHeir:
        return 0.14;
    }
  }

  double get startingRadar {
    switch (this) {
      case StartingScenario.classic:
        return 0.08;
      case StartingScenario.formerBureaucrat:
        return 0.0;
      case StartingScenario.bankruptHeir:
        return 0.18;
    }
  }

  Color get color {
    switch (this) {
      case StartingScenario.classic:
        return const Color(0xFFD4AF37);
      case StartingScenario.formerBureaucrat:
        return const Color(0xFF38BDF8);
      case StartingScenario.bankruptHeir:
        return const Color(0xFFFF4D4F);
    }
  }

  IconData get icon {
    switch (this) {
      case StartingScenario.classic:
        return Icons.rocket_launch_rounded;
      case StartingScenario.formerBureaucrat:
        return Icons.account_balance_rounded;
      case StartingScenario.bankruptHeir:
        return Icons.warning_amber_rounded;
    }
  }

  String get coverImagePath {
    switch (this) {
      case StartingScenario.classic:
        return 'assets/images/scenario_classic.jpg';
      case StartingScenario.formerBureaucrat:
        return 'assets/images/scenario_bureaucrat.jpg';
      case StartingScenario.bankruptHeir:
        return 'assets/images/scenario_heir.jpg';
    }
  }

  static StartingScenario fromStorageKey(String? key) {
    switch (key) {
      case 'former_bureaucrat':
        return StartingScenario.formerBureaucrat;
      case 'bankrupt_heir':
        return StartingScenario.bankruptHeir;
      default:
        return StartingScenario.classic;
    }
  }
}
