import '../data/models/region_model.dart';

/// Belirli bir bölgedeki mülk kombinasyonu aynı anda aktif tutulduğunda
/// açılan bölgesel sinerji (set bonusu) tanımı.
class RegionalSynergyModel {
  final String id;
  final String regionId;
  final String title;
  final String description;
  final List<String> requiredPropertyIds;
  final double incomeBonusRate; // Örn: 0.15 => +%15 Haftalık Gelir

  const RegionalSynergyModel({
    required this.id,
    required this.regionId,
    required this.title,
    required this.description,
    required this.requiredPropertyIds,
    required this.incomeBonusRate,
  });

  int get bonusPercent => (incomeBonusRate * 100).round();
}

/// Aktif hâle gelmiş bir bölgesel sinerjinin hesaplanmış haftalık gelir bonusu.
class ActiveSynergyResult {
  final RegionalSynergyModel synergy;
  final double bonusIncome;

  const ActiveSynergyResult({
    required this.synergy,
    required this.bonusIncome,
  });
}

/// Bölgesel sinerji (set bonusu) kurallarını ve hesaplamalarını yöneten servis.
class SynergyService {
  static const List<RegionalSynergyModel> allSynergies = [
    RegionalSynergyModel(
      id: 'marmara_underground_logistics',
      regionId: 'marmara',
      title: 'Yeraltı Lojistik Hattı',
      description: 'Otomotiv Galeri + Eski Atölye & Depo aynı anda aktif',
      requiredPropertyIds: ['gallery', 'warehouse'],
      incomeBonusRate: 0.15,
    ),
    RegionalSynergyModel(
      id: 'ege_coastal_cartel',
      regionId: 'ege',
      title: 'Kıyı Medya & Turizm Karteli',
      description: 'Yerel TV & Gazete + Kıyı Otel & Marina aynı anda aktif',
      requiredPropertyIds: ['local_tv', 'tourism_hotel'],
      incomeBonusRate: 0.15,
    ),
    RegionalSynergyModel(
      id: 'ic_anadolu_supply_corridor',
      regionId: 'ic_anadolu',
      title: 'Anadolu Tedarik Koridoru',
      description: 'Büyük Tekstil Fabrikası + Lojistik & İhale Üssü aktif',
      requiredPropertyIds: ['factory', 'logistics_hub'],
      incomeBonusRate: 0.15,
    ),
    RegionalSynergyModel(
      id: 'akdeniz_export_monopoly',
      regionId: 'akdeniz',
      title: 'Akdeniz İhracat Tekeli',
      description: 'Ticari Liman & Gümrük + Soğuk Hava & Tarım Ağı aktif',
      requiredPropertyIds: ['port', 'cold_storage'],
      incomeBonusRate: 0.18,
    ),
    RegionalSynergyModel(
      id: 'karadeniz_energy_sea_net',
      regionId: 'karadeniz',
      title: 'Kuzey Enerji & Deniz Ağı',
      description: 'Enerji Santrali + Deniz Taşımacılığı Filosu aktif',
      requiredPropertyIds: ['power_plant', 'shipping_fleet'],
      incomeBonusRate: 0.18,
    ),
    RegionalSynergyModel(
      id: 'guneydogu_border_bridge',
      regionId: 'guneydogu',
      title: 'Sınır İhracat Köprüsü',
      description: 'Sınır Ticaret Merkezi + İplik & İhracat Üssü aktif',
      requiredPropertyIds: ['border_trade', 'yarn_export'],
      incomeBonusRate: 0.20,
    ),
    RegionalSynergyModel(
      id: 'dogu_shadow_state',
      regionId: 'dogu_anadolu',
      title: 'Gölge Devlet Tekeli',
      description: 'Ulusal Medya Holding + Merkez Bankası Kontrolü aktif',
      requiredPropertyIds: ['media_holding', 'central_bank_link'],
      incomeBonusRate: 0.25,
    ),
  ];

  const SynergyService();

  /// Belirli bir bölge için aktif sinerji varsa bonus geliriyle birlikte döner.
  ActiveSynergyResult? activeSynergyForRegion(RegionModel region) {
    RegionalSynergyModel? rule;
    for (final item in allSynergies) {
      if (item.regionId == region.id) {
        rule = item;
        break;
      }
    }
    if (rule == null) return null;

    // Gerekli mülklerin tamamı sahip olunmuş ve paravan (sessiz) modda olmamalıdır.
    final activeIds = region.properties
        .where((p) => p.isOwned && !p.isSilent)
        .map((p) => p.id)
        .toSet();

    final isActive =
        rule.requiredPropertyIds.every((reqId) => activeIds.contains(reqId));
    if (!isActive) return null;

    double regionActiveIncome = 0.0;
    for (final p in region.properties) {
      regionActiveIncome += p.effectiveWeeklyIncome;
    }

    return ActiveSynergyResult(
      synergy: rule,
      bonusIncome: regionActiveIncome * rule.incomeBonusRate,
    );
  }

  /// Tüm bölgelerdeki aktif sinerji listesini döner.
  List<ActiveSynergyResult> evaluateActiveSynergies(List<RegionModel> regions) {
    final results = <ActiveSynergyResult>[];
    for (final region in regions) {
      final active = activeSynergyForRegion(region);
      if (active != null) {
        results.add(active);
      }
    }
    return results;
  }

  /// Tüm aktif sinerjilerden gelen toplam haftalık ek geliri döner.
  double totalSynergyBonusIncome(List<RegionModel> regions) {
    double total = 0.0;
    for (final item in evaluateActiveSynergies(regions)) {
      total += item.bonusIncome;
    }
    return total;
  }
}
