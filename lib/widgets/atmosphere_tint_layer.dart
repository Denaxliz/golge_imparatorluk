import 'package:material_ui/material_ui.dart';
import '../services/economy_cycle_service.dart';

/// Mevcut ekonomik döneme (Altın Çağ / Durgunluk / Sıkı Yönetim) ve
/// gerilim durumuna (Yüksek Radar >= %60 veya Cezaevi) göre ekranın arka plan
/// üst tonunu yumuşak geçişle renklendiren hafif atmosfer katmanı.
class AtmosphereTintLayer extends StatelessWidget {
  final EconomicCycleType cycleType;
  final double radar;
  final bool isInPrison;
  final bool isCrisisTab;
  final Widget child;

  const AtmosphereTintLayer({
    super.key,
    required this.cycleType,
    required this.radar,
    required this.isInPrison,
    required this.isCrisisTab,
    required this.child,
  });

  List<Color> _resolveGradientColors() {
    // 1. Savaş / Kriz / Yüksek Radar (%60+) / Sıkı Yönetim: koyu kırmızı-lacivert gerilim tonu
    if (isInPrison ||
        radar >= 0.60 ||
        isCrisisTab ||
        cycleType == EconomicCycleType.martialLaw) {
      return const [
        Color(0xFF1F1016),
        Color(0xFF12121B),
        Color(0xFF0D0F14),
      ];
    }

    // 2. Durgunluk: soğuk gri-lacivert sakin atmosfer
    if (cycleType == EconomicCycleType.recession) {
      return const [
        Color(0xFF101926),
        Color(0xFF0E131D),
        Color(0xFF0D0F14),
      ];
    }

    // 3. Altın Çağ: çok hafif sıcak altın/kehribar üst parıltı
    if (cycleType == EconomicCycleType.goldenAge) {
      return const [
        Color(0xFF1E190E),
        Color(0xFF121318),
        Color(0xFF0D0F14),
      ];
    }

    return const [
      Color(0xFF121620),
      Color(0xFF0F1219),
      Color(0xFF0D0F14),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _resolveGradientColors(),
          stops: const [0.0, 0.34, 1.0],
        ),
      ),
      child: child,
    );
  }
}
