import 'package:material_ui/material_ui.dart';

/// Oyuncunun haftalık maaşla kiralayıp iptal edebileceği güvenlik kadrosu birimi.
class SecurityUnitModel {
  final String id;
  final String name;
  final String roleSubtitle;
  final double weeklySalary;
  final String perkSummary;
  final IconData icon;
  final Color accentColor;
  bool isHired;

  SecurityUnitModel({
    required this.id,
    required this.name,
    required this.roleSubtitle,
    required this.weeklySalary,
    required this.perkSummary,
    required this.icon,
    required this.accentColor,
    this.isHired = false,
  });
}

/// Oyundaki 3 temel güvenlik kadrosu birimini oluşturur.
class SecurityCatalog {
  static const String watchmanId = 'sec_watchman';
  static const String bodyguardId = 'sec_bodyguard';
  static const String cyberIntelId = 'sec_cyber';

  static List<SecurityUnitModel> createInitialUnits() {
    return [
      SecurityUnitModel(
        id: watchmanId,
        name: 'Gece Bekçisi / Gözcü',
        roleSubtitle: 'Mülk & Çevre Güvenliği',
        weeklySalary: 100.0,
        perkSummary: 'Küçük baskın riskini azaltır • Her hafta Radar -%2',
        icon: Icons.flashlight_on_rounded,
        accentColor: const Color(0xFF38BDF8),
      ),
      SecurityUnitModel(
        id: bodyguardId,
        name: 'Yakın Koruma Ekibi',
        roleSubtitle: 'Fiziksel & Operasyonel Kalkan',
        weeklySalary: 350.0,
        perkSummary: 'Kuzgun Ailesi sabotaj ve kesinti etkilerini %50 düşürür',
        icon: Icons.security_rounded,
        accentColor: const Color(0xFFC084FC),
      ),
      SecurityUnitModel(
        id: cyberIntelId,
        name: 'Siber İstihbaratçı',
        roleSubtitle: 'Dijital İz Temizliği & İstihbarat',
        weeklySalary: 600.0,
        perkSummary:
            'Radar artışlarını %25 azaltır • Haftalık %25 şansla +1 Şantaj Dosyası',
        icon: Icons.memory_rounded,
        accentColor: const Color(0xFF2DD4BF),
      ),
    ];
  }
}
