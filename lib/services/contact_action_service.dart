import 'package:material_ui/material_ui.dart';
import '../data/models/contact_model.dart';

/// Bağlı kişilerin haftada 1 kez kullanılabilen özel eylem türleri.
enum ContactSpecialActionType {
  reduceRadar,
  marketTip,
  intelGain,
}

/// Bir kişiye özel haftalık eylem bilgisini tanımlar.
class ContactSpecialActionInfo {
  final ContactSpecialActionType type;
  final String label;
  final String effectHint;
  final double radarReduction;
  final double networkBonus;
  final double marketDiscountRate;
  final IconData icon;
  final Color accentColor;

  const ContactSpecialActionInfo({
    required this.type,
    required this.label,
    required this.effectHint,
    this.radarReduction = 0.0,
    this.networkBonus = 0.0,
    this.marketDiscountRate = 0.0,
    required this.icon,
    required this.accentColor,
  });
}

/// Ağdaki kişilerin rolüne göre haftalık 1 AP karşılığında kullanılabilen
/// özel görev / eylem tanımlarını üreten modüler servis.
class ContactActionService {
  const ContactActionService();

  ContactSpecialActionInfo actionForContact(ContactModel contact) {
    switch (contact.id) {
      case 'bank_clerk':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.marketTip,
          label: 'Piyasa Tüyosu',
          effectHint: '1 AP • Emtia fırsat indirimi',
          marketDiscountRate: 0.05,
          icon: Icons.candlestick_chart_rounded,
          accentColor: Color(0xFF4ADE80),
        );

      case 'tax_inspector':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.reduceRadar,
          label: 'Radar Düşür',
          effectHint: '1 AP • Radar -%4',
          radarReduction: 0.04,
          icon: Icons.shield_outlined,
          accentColor: Color(0xFF38BDF8),
        );

      case 'municipality_chief':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.reduceRadar,
          label: 'Radar Düşür',
          effectHint: '1 AP • Radar -%5',
          radarReduction: 0.05,
          icon: Icons.shield_outlined,
          accentColor: Color(0xFF38BDF8),
        );

      case 'police_chief':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.reduceRadar,
          label: 'Radar Düşür',
          effectHint: '1 AP • Radar -%7',
          radarReduction: 0.07,
          icon: Icons.local_police_outlined,
          accentColor: Color(0xFF38BDF8),
        );

      case 'hacker_mert':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.reduceRadar,
          label: 'İzleri Sil',
          effectHint: '1 AP • Radar -%6',
          radarReduction: 0.06,
          icon: Icons.memory_rounded,
          accentColor: Color(0xFF38BDF8),
        );

      case 'customs_broker':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.marketTip,
          label: 'Piyasa Tüyosu',
          effectHint: '1 AP • Gümrük fiyat avantajı',
          marketDiscountRate: 0.07,
          icon: Icons.candlestick_chart_rounded,
          accentColor: Color(0xFF4ADE80),
        );

      case 'street_boss':
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.intelGain,
          label: 'İstihbarat Al',
          effectHint: '1 AP • Ağ +%3 • +1 Şantaj Dosyası',
          networkBonus: 0.03,
          icon: Icons.travel_explore_rounded,
          accentColor: Color(0xFFC084FC),
        );

      default:
        // Kodomanlar (Salih Ağa, Turgut Bey, Büyük Patron)
        if (contact.layer == ContactLayer.boss) {
          return const ContactSpecialActionInfo(
            type: ContactSpecialActionType.intelGain,
            label: 'İstihbarat Al',
            effectHint: '1 AP • Ağ +%4 • Radar -%3 • +1 Şantaj Dosyası',
            networkBonus: 0.04,
            radarReduction: 0.03,
            icon: Icons.psychology_alt_rounded,
            accentColor: Color(0xFFD4AF37),
          );
        }
        return const ContactSpecialActionInfo(
          type: ContactSpecialActionType.intelGain,
          label: 'İstihbarat Al',
          effectHint: '1 AP • Ağ +%2 • +1 Şantaj Dosyası',
          networkBonus: 0.02,
          icon: Icons.travel_explore_rounded,
          accentColor: Color(0xFFC084FC),
        );
    }
  }
}
