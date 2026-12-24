import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/asset_model.dart';
import '../models/difficulty_model.dart';
import '../models/game_mode_model.dart';
import '../models/rival_move_model.dart';

/// Rakip gölge oluşum ("Kuzgun Ailesi") için haftalık basit yapay zekâ
/// hamleleri üreten ve son hamleyi SharedPreferences ile saklayan servis.
class RivalAiService {
  static const String _storageKey = 'golge_imparatorluk_rival_v1';
  final Random _random = Random();

  Future<RivalMoveModel?> loadLastMove() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return RivalMoveModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastMove(RivalMoveModel move) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(move.toJson()));
  }

  Future<void> clearLastMove() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Yeni hafta geçişi için Kuzgun Ailesi'nin hamlesini üretir.
  RivalMoveModel generateWeeklyMove({
    required int targetWeek,
    required double playerShadowNetwork,
    required double expectedWeeklyIncome,
    required List<AssetModel> assets,
    GameMode gameMode = GameMode.standard,
    GameDifficulty difficulty = GameDifficulty.standard,
    bool isSuppressed = false,
    bool isTruceActive = false,
  }) {
    if (isTruceActive) {
      return RivalMoveModel(
        week: targetWeek,
        type: RivalMoveType.none,
        title: 'Ateşkes Yürürlükte',
        description:
            'Kuzgun Ailesi ile imzalanan geçici ateşkes nedeniyle bu hafta hiçbir rakip hamlesi yapılmadı.',
        tickerHeadline:
            'ATEŞKES YÜRÜRLÜKTE: Kuzgun Ailesi ile yapılan anlaşma gereği bölgede çatışma durdu.',
      );
    }

    // İlk 4 haftada ani erken oyun tıkanmasını önlemek için yumuşak başlangıç rampası
    final earlyRamp = targetWeek <= 4 ? 0.62 : 1.0;

    // Karşı operasyonla bastırılmışsa hamle olasılığı ve şiddeti ciddi oranda düşer.
    final suppressionPenalty = isSuppressed ? -0.35 : 0.0;
    final actionChance = ((0.50 +
                (playerShadowNetwork * 0.25) +
                gameMode.rivalActionChanceBonus +
                difficulty.rivalAggressionBonus +
                suppressionPenalty) *
            earlyRamp)
        .clamp(
          0.12,
          (gameMode == GameMode.hard || difficulty == GameDifficulty.ruthless)
              ? 0.94
              : 0.88,
        );
    if (_random.nextDouble() > actionChance) {
      return RivalMoveModel(
        week: targetWeek,
        type: RivalMoveType.none,
        title: isSuppressed ? 'Savunmaya Çekildi' : 'Sessiz Gözlem',
        description: isSuppressed
            ? 'Karşı operasyonun etkisiyle Kuzgun Ailesi bu hafta hamle yapamadı.'
            : 'Kuzgun Ailesi bu hafta doğrudan bir hamle yapmadı; bölgendeki akışı izliyor.',
        tickerHeadline: isSuppressed
            ? 'Kuzgun Ailesi son sızıntı sonrası savunmaya çekildi; bölgede sakinlik hâkim.'
            : 'Kuzgun Ailesi kulislerde sessizliğini koruyor; piyasa gözlem altında.',
      );
    }

    // Mümkün hamle havuzu (gelir yoksa gelir kesintisi yerine diğer ikisi seçilir)
    final availableTypes = <RivalMoveType>[
      RivalMoveType.marketManipulation,
      RivalMoveType.radarSabotage,
      if (expectedWeeklyIncome >= 1.0) RivalMoveType.incomeSkim,
    ];

    final chosen = availableTypes[_random.nextInt(availableTypes.length)];
    final severity = gameMode.rivalSeverityMultiplier *
        difficulty.crisisPenaltyMultiplier *
        (isSuppressed ? 0.60 : 1.0) *
        (targetWeek <= 4 ? 0.75 : 1.0);

    switch (chosen) {
      case RivalMoveType.radarSabotage:
        // Standart: +%2..%4, Zor modda daha sert (+%4..%8)
        final basePercent = 2 + _random.nextInt(3);
        final maxPct = gameMode == GameMode.hard ? 9 : 6;
        final percent = (basePercent * severity).round().clamp(2, maxPct);
        final delta = percent / 100.0;
        return RivalMoveModel(
          week: targetWeek,
          type: RivalMoveType.radarSabotage,
          title: 'Bürokrasiye Fısıltı',
          description:
              'Kuzgun Ailesi yerel basına ve memurlara isimsiz ihbar sızdırdı. Devlet Radarı +%$percent artacak.',
          tickerHeadline:
              'KUZGUN AİLESİ: Rakip oluşumun isimsiz ihbarı mali denetimi hareketlendirdi (Radar +%$percent).',
          radarDelta: delta,
        );

      case RivalMoveType.incomeSkim:
        // Standart: %10-%16, Zor modda daha agresif kesinti
        final cutRatio = (0.10 + (_random.nextDouble() * 0.06)) * severity;
        final maxPenalty = gameMode == GameMode.hard ? 5500.0 : 3500.0;
        final penalty =
            (expectedWeeklyIncome * cutRatio).clamp(0.50, maxPenalty);
        final formatted = MoneyFormatter.format(penalty);
        return RivalMoveModel(
          week: targetWeek,
          type: RivalMoveType.incomeSkim,
          title: 'Tedarik Hattı Baskısı',
          description:
              'Kuzgun Ailesi yerel dağıtım ağlarına baskı yaparak haftalık gelirinden -$formatted kesinti oluşturdu.',
          tickerHeadline:
              'KUZGUN AİLESİ: Yerel dağıtım hatlarındaki rekabet ticari gelirlere -$formatted darbe vurdu.',
          incomePenalty: penalty,
        );

      case RivalMoveType.marketManipulation:
        if (assets.isEmpty) {
          return RivalMoveModel(
            week: targetWeek,
            type: RivalMoveType.none,
            title: 'Sessiz Gözlem',
            description: 'Kuzgun Ailesi piyasada uygun fırsat bulamadı.',
            tickerHeadline: 'Kuzgun Ailesi piyasalarda beklemede.',
          );
        }
        final targetAsset = assets[_random.nextInt(assets.length)];
        // % -6 ile % +8 arası (en az ±%3) piyasa oynatması
        final isUp = _random.nextBool();
        final magnitude = 0.03 + (_random.nextDouble() * 0.05);
        final deltaPercent = isUp ? magnitude * 100 : -magnitude * 100;
        final multiplier = isUp ? (1.0 + magnitude) : (1.0 - magnitude);
        final sign = isUp ? '+' : '';
        final pctText = '$sign%${deltaPercent.toStringAsFixed(1)}';

        return RivalMoveModel(
          week: targetWeek,
          type: RivalMoveType.marketManipulation,
          title: 'Piyasa Manipülasyonu',
          description:
              'Kuzgun Ailesi yüklü emirlerle ${targetAsset.name} fiyatını $pctText oynattı.',
          tickerHeadline:
              'KUZGUN AİLESİ: Piyasadaki gizli hamle ${targetAsset.name} fiyatını $pctText etkiledi.',
          affectedAssetId: targetAsset.id,
          affectedAssetName: targetAsset.name,
          assetPriceMultiplier: multiplier,
        );

      case RivalMoveType.none:
        return RivalMoveModel(
          week: targetWeek,
          type: RivalMoveType.none,
          title: 'Sessiz Gözlem',
          description: 'Kuzgun Ailesi bu hafta sessiz kaldı.',
          tickerHeadline: 'Kuzgun Ailesi bu hafta sessiz kaldı.',
        );
    }
  }
}
