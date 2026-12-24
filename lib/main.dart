import 'dart:math';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'core/utils/money_formatter.dart';
import 'data/crisis_data.dart';
import 'data/models/asset_model.dart';
import 'data/models/contact_model.dart';
import 'data/models/crisis_card_model.dart';
import 'data/models/player_profile_model.dart';
import 'data/models/profile_photo_slot_model.dart';
import 'data/models/region_model.dart';
import 'data/seed/crisis_seed.dart';
import 'data/seed/network_seed.dart';
import 'data/seed/region_seed.dart';
import 'data/services/save_service.dart';
import 'logic/economy_engine.dart';
import 'models/achievement_model.dart';
import 'models/coin_package_model.dart';
import 'models/end_game_stats_model.dart';
import 'models/event_log_model.dart';
import 'models/game_mode_model.dart';
import 'models/loan_model.dart';
import 'models/luxury_asset_model.dart';
import 'models/message_model.dart';
import 'models/relationship_model.dart';
import 'models/rival_move_model.dart';
import 'models/security_model.dart';
import 'models/story_chapter_model.dart';
import 'services/achievement_service.dart';
import 'services/contact_action_service.dart';
import 'services/economy_cycle_service.dart';
import 'services/event_log_service.dart';
import 'services/monetization_service.dart';
import 'services/perk_service.dart';
import 'services/rank_service.dart';
import 'services/rival_ai_service.dart';
import 'services/sound_service.dart';
import 'services/story_service.dart';
import 'services/synergy_service.dart';
import 'ui/screens/crisis_screen.dart';
import 'ui/screens/end_game_screen.dart';
import 'ui/screens/map_screen.dart';
import 'ui/screens/market_screen.dart';
import 'ui/screens/network_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'widgets/active_objective_bar.dart';
import 'widgets/animated_balance_text.dart';
import 'widgets/bank_dialog.dart';
import 'widgets/coin_store_dialog.dart';
import 'widgets/danger_vignette_overlay.dart';
import 'widgets/floating_feedback_overlay.dart';
import 'widgets/navigation_menu.dart';
import 'widgets/newspaper_dialog.dart';
import 'widgets/party_event_dialog.dart';
import 'widgets/perk_selection_dialog.dart';
import 'widgets/rival_ops_dialog.dart';
import 'widgets/shadow_chat_dialog.dart';
import 'widgets/story_chapter_dialog.dart';
import 'widgets/vip_store_dialog.dart';
import 'widgets/week_transition_overlay.dart';

void main() {
  runApp(const GolgeImparatorlukApp());
}

class GolgeImparatorlukApp extends StatelessWidget {
  const GolgeImparatorlukApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gölge İmparatorluk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0F14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFC0392B),
          surface: Color(0xFF161A22),
        ),
        useMaterial3: true,
      ),
      home: const MainGameShell(),
    );
  }
}

class MainGameShell extends StatefulWidget {
  const MainGameShell({super.key});

  @override
  State<MainGameShell> createState() => _MainGameShellState();
}

class _MainGameShellState extends State<MainGameShell> {
  static const int _maxActionPoints = 2;

  int _selectedIndex = 0;
  int _week = 1;
  int _crisisIndex = 0;
  int _actionPoints = _maxActionPoints;

  double _balance = 100000.00;
  double _dirtyCash = 0.0;
  double _radar = 0.08;
  double _inflation = 0.12;
  double _shadowNetwork = 0.10;
  double _loyalty = 0.75;
  GameMode _gameMode = GameMode.standard;
  int _resolvedCrisesCount = 0;
  int _highestRankTier = 0;
  double _peakWeeklyIncome = 0.0;
  int _rivalHostileMovesCount = 0;
  int _lastCounterOpWeek = 0;
  int _lastAdApWeek = 0;
  int _rivalSuppressedUntilWeek = 0;
  int _rivalTruceUntilWeek = 0;
  int _intelFiles = 0;
  bool _endlessConquestAnnounced = false;
  bool _isPerkDialogOpen = false;
  bool _isStoryDialogOpen = false;

  final EconomyEngine _economyEngine = EconomyEngine();
  final SaveService _saveService = SaveService();
  final AchievementService _achievementService = AchievementService();
  final RivalAiService _rivalAiService = RivalAiService();
  final SoundService _soundService = SoundService();
  final StoryService _storyService = const StoryService();
  final SynergyService _synergyService = const SynergyService();
  final RankService _rankService = const RankService();
  final EventLogService _eventLogService = EventLogService();
  final MonetizationService _monetizationService = MonetizationService();
  final ContactActionService _contactActionService =
      const ContactActionService();
  final PerkService _perkService = const PerkService();
  final EconomyCycleService _economyCycleService = const EconomyCycleService();
  final Random _lifestyleRandom = Random();
  late List<AssetModel> _assets;
  late List<ContactModel> _contacts;
  late List<RegionModel> _regions;
  late List<LuxuryAssetModel> _luxuryAssets;
  late List<RelationshipModel> _relationships;
  late List<SecurityUnitModel> _securityUnits;
  List<ShadowMessageModel> _shadowMessages = [];
  String? _latestTabloidHeadline;
  int _bonusPrestige = 0;
  int _lastPartyWeek = 0;
  String? _lastPartyTitle;
  String? _lastPartyDetail;
  String? _activeLifestyleCrisisId;
  Set<String> _seenLifestyleCrisisIds = <String>{};
  List<CompletedStoryRecord> _completedStoryRecords = const [];

  AchievementProgressState _achievementState = const AchievementProgressState();
  List<AchievementModel> _achievements = const [];
  RivalMoveModel? _latestRivalMove;
  RivalMoveModel? _pendingRivalMove;
  ActiveLoanModel? _activeLoan;
  RankInfo _currentRank = RankService.citizen;
  double _rankProgress = 0.0;
  Set<PlayerPerk> _activePerks = <PlayerPerk>{};
  List<EventLogModel> _eventLogs = const [];
  List<ResolvedCrisisRecord> _resolvedCrises = const [];
  Set<String> _knownUnlockedRegionIds = {};
  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  bool _isVip = false;
  int _shadowCoins = 0;

  PlayerProfileModel? _profile;
  List<ProfilePhotoSlotModel> _photoSlots =
      ProfilePhotoSlotModel.createEmptySlots();
  Uint8List? _topAvatarPhotoBytes;
  bool _isProfileLoaded = false;

  static const List<NavigationMenuItem> _navItems = [
    NavigationMenuItem(
      label: 'Harita',
      imagePath: 'assets/images/menu_map.png',
      fallbackIcon: Icons.map_rounded,
      neonColor: Color(0xFFD4AF37),
    ),
    NavigationMenuItem(
      label: 'Piyasa',
      imagePath: 'assets/images/menu_market.png',
      fallbackIcon: Icons.candlestick_chart_rounded,
      neonColor: Color(0xFF4ADE80),
    ),
    NavigationMenuItem(
      label: 'Ağ',
      imagePath: 'assets/images/menu_network.png',
      fallbackIcon: Icons.groups_rounded,
      neonColor: Color(0xFFC084FC),
    ),
    NavigationMenuItem(
      label: 'Kriz',
      imagePath: 'assets/images/menu_crisis.png',
      fallbackIcon: Icons.gavel_rounded,
      neonColor: Color(0xFFFF4D4F),
    ),
    NavigationMenuItem(
      label: 'Profil',
      imagePath: 'assets/images/menu_profile.png',
      fallbackIcon: Icons.person_rounded,
      neonColor: Color(0xFF38BDF8),
    ),
  ];

  bool _isGameOver = false;
  bool _isVictory = false;
  String _endTitle = '';
  String _endDescription = '';

  @override
  void initState() {
    super.initState();
    _initGame();
    _loadInitialData();
  }

  @override
  void dispose() {
    _soundService.dispose();
    super.dispose();
  }

  void _initGame({GameMode? mode}) {
    final targetMode = mode ?? _gameMode;
    _gameMode = targetMode;
    _selectedIndex = 0;
    _week = 1;
    _crisisIndex = 0;
    _actionPoints = _maxActionPoints;
    _balance = targetMode.startingBalance;
    _dirtyCash = 0.0;
    _radar = targetMode.startingRadar;
    _inflation = 0.12;
    _shadowNetwork = 0.10;
    _loyalty = 0.75;
    _resolvedCrisesCount = 0;
    _highestRankTier = 0;
    _peakWeeklyIncome = 0.0;
    _rivalHostileMovesCount = 0;
    _lastCounterOpWeek = 0;
    _lastAdApWeek = 0;
    _rivalSuppressedUntilWeek = 0;
    _rivalTruceUntilWeek = 0;
    _intelFiles = 0;
    _endlessConquestAnnounced = false;
    _isGameOver = false;
    _isVictory = false;
    _assets = _economyEngine.createInitialAssets();
    _contacts = createInitialContacts();
    _regions = createInitialRegions();
    _luxuryAssets = LuxuryAssetCatalog.createInitialAssets();
    _relationships = RelationshipCatalog.createInitialRelationships();
    _securityUnits = SecurityCatalog.createInitialUnits();
    _shadowMessages = ShadowMessageGenerator.createInitialMessages();
    _latestTabloidHeadline = null;
    _bonusPrestige = 0;
    _lastPartyWeek = 0;
    _lastPartyTitle = null;
    _lastPartyDetail = null;
    _activeLifestyleCrisisId = null;
    _seenLifestyleCrisisIds = <String>{};
    _completedStoryRecords = const [];
    _achievementState = const AchievementProgressState();
    _latestRivalMove = null;
    _pendingRivalMove = null;
    _activeLoan = null;
    _activePerks = <PlayerPerk>{};
    _eventLogs = const [];
    _resolvedCrises = const [];
    final eval = _achievementService.evaluate(
      state: _achievementState,
      regions: _regions,
      assets: _assets,
      contacts: _contacts,
    );
    _achievements = eval.achievements;
    _achievementState = eval.updatedState;
    _knownUnlockedRegionIds = _regions
        .where((r) => _shadowNetwork >= r.requiredNetwork)
        .map((r) => r.id)
        .toSet();
    _syncRankAndRegions(notifyAndLog: false);
  }

  void _startFreshGame(GameMode mode) {
    _saveService.clearSave();
    _achievementService.clearState();
    _rivalAiService.clearLastMove();
    _eventLogService.clearLogs();
    _perkService.clearPerks();
    _storyService.clearRecords();
    setState(() {
      _initGame(mode: mode);
    });
    _persistState();
    _soundService.playWeekTransition();
    _showToast('Yeni oyun başladı: ${mode.title}');
  }

  Future<void> _loadInitialData() async {
    await _soundService.init();
    await _monetizationService.init();
    final profile = await _saveService.loadProfile();
    final photoSlots = await _saveService.loadPhotoSlots();
    final data = await _saveService.loadGame();
    final savedAchievements = await _achievementService.loadState();
    final savedRivalMove = await _rivalAiService.loadLastMove();
    final savedEventLogs = await _eventLogService.loadLogs();
    final savedPerks = await _perkService.loadPerks();
    final fallbackStoryRecords = await _storyService.loadRecords();
    if (!mounted) return;
    setState(() {
      _sfxEnabled = _soundService.isSfxEnabled;
      _musicEnabled = _soundService.isMusicEnabled;
      _isVip = _monetizationService.isVip;
      _shadowCoins = _monetizationService.shadowCoins;
      _profile = profile;
      _photoSlots = photoSlots;
      _topAvatarPhotoBytes = _extractPrimaryPhotoBytes(photoSlots);
      _achievementState = savedAchievements;
      _latestRivalMove = savedRivalMove;
      _pendingRivalMove = null;
      _eventLogs = savedEventLogs;
      _activePerks = savedPerks;
      _completedStoryRecords = fallbackStoryRecords;
      _isProfileLoaded = true;

      if (data != null) {
        _week = (data['week'] as num?)?.toInt() ?? 1;
        _crisisIndex = (data['crisisIndex'] as num?)?.toInt() ?? 0;
        _balance = (data['balance'] as num?)?.toDouble() ?? 100000.00;
        _dirtyCash = (data['dirtyCash'] as num?)?.toDouble() ?? 0.0;
        _radar = (data['radar'] as num?)?.toDouble() ?? 0.08;
        _inflation = (data['inflation'] as num?)?.toDouble() ?? 0.12;
        _shadowNetwork = (data['shadowNetwork'] as num?)?.toDouble() ?? 0.10;
        _loyalty = (data['loyalty'] as num?)?.toDouble() ?? 0.75;
        // Eski kayıtlarla uyumluluk: mod/istatistik alanları yoksa varsayılan değerler yüklenir.
        _gameMode = GameModeExtension.fromStorageKey(
          data['gameMode'] as String?,
        );
        _resolvedCrisesCount =
            (data['resolvedCrisesCount'] as num?)?.toInt() ?? 0;
        _highestRankTier = (data['highestRankTier'] as num?)?.toInt() ?? 0;
        _peakWeeklyIncome =
            (data['peakWeeklyIncome'] as num?)?.toDouble() ?? 0.0;
        _rivalHostileMovesCount =
            (data['rivalHostileMovesCount'] as num?)?.toInt() ?? 0;
        _lastCounterOpWeek =
            (data['lastCounterOpWeek'] as num?)?.toInt() ?? 0;
        _lastAdApWeek = (data['lastAdApWeek'] as num?)?.toInt() ?? 0;
        _rivalSuppressedUntilWeek =
            (data['rivalSuppressedUntilWeek'] as num?)?.toInt() ?? 0;
        _rivalTruceUntilWeek =
            (data['rivalTruceUntilWeek'] as num?)?.toInt() ?? 0;
        _intelFiles = (data['intelFiles'] as num?)?.toInt() ?? 0;
        final rawActiveLoan = data['activeLoan'];
        if (rawActiveLoan is Map<String, dynamic>) {
          final parsedLoan = ActiveLoanModel.fromJson(rawActiveLoan);
          _activeLoan =
              parsedLoan.remainingDebt > 0.01 ? parsedLoan : null;
        } else {
          _activeLoan = null;
        }
        final rawResolvedCrises = data['resolvedCrises'];
        if (rawResolvedCrises is List) {
          _resolvedCrises = rawResolvedCrises
              .whereType<Map<String, dynamic>>()
              .map(ResolvedCrisisRecord.fromJson)
              .take(5)
              .toList();
        } else {
          _resolvedCrises = const [];
        }
        final savedLuxury = data['luxuryAssets'] as Map<String, dynamic>?;
        final savedOwnedLuxuryIds = Set<String>.from(
          (data['ownedLuxuryAssetIds'] as List<dynamic>?) ?? const [],
        );
        for (final item in _luxuryAssets) {
          final countFromMap = (savedLuxury?[item.id] as num?)?.toInt();
          if (countFromMap != null) {
            item.ownedCount = countFromMap;
          } else {
            item.ownedCount = savedOwnedLuxuryIds.contains(item.id) ? 1 : 0;
          }
        }
        final savedRelationships =
            data['relationships'] as Map<String, dynamic>?;
        final savedRelLevels =
            data['relationshipLevels'] as Map<String, dynamic>?;
        final savedRelStatus =
            data['relationshipStatus'] as Map<String, dynamic>?;
        for (final rel in _relationships) {
          final entry = savedRelationships?[rel.id];
          if (entry is Map<String, dynamic>) {
            rel.applyStateJson(entry);
          }
          if (savedRelLevels != null && savedRelLevels.containsKey(rel.id)) {
            rel.relationshipLevel =
                ((savedRelLevels[rel.id] as num?)?.toInt() ??
                        rel.relationshipLevel)
                    .clamp(0, 100);
          }
          if (savedRelStatus != null && savedRelStatus.containsKey(rel.id)) {
            rel.isDating = (savedRelStatus[rel.id] as bool?) ?? rel.isDating;
          }
        }
        _latestTabloidHeadline = data['latestTabloidHeadline'] as String?;
        _bonusPrestige = (data['bonusPrestige'] as num?)?.toInt() ?? 0;
        _lastPartyWeek = (data['lastPartyWeek'] as num?)?.toInt() ?? 0;
        _lastPartyTitle = data['lastPartyTitle'] as String?;
        _lastPartyDetail = data['lastPartyDetail'] as String?;
        _activeLifestyleCrisisId = data['activeLifestyleCrisisId'] as String?;
        _seenLifestyleCrisisIds = Set<String>.from(
          (data['seenLifestyleCrisisIds'] as List<dynamic>?) ?? const [],
        );
        final rawStoryRecords = data['completedStoryRecords'];
        if (rawStoryRecords is List) {
          _completedStoryRecords = rawStoryRecords
              .whereType<Map<String, dynamic>>()
              .map(CompletedStoryRecord.fromJson)
              .toList();
        }
        final hiredSecurityIds = Set<String>.from(
          (data['hiredSecurityIds'] as List<dynamic>?) ?? const [],
        );
        for (final unit in _securityUnits) {
          unit.isHired = hiredSecurityIds.contains(unit.id);
        }
        final rawMessages = data['shadowMessages'];
        if (rawMessages is List && rawMessages.isNotEmpty) {
          _shadowMessages = rawMessages
              .whereType<Map<String, dynamic>>()
              .map(ShadowMessageModel.fromJson)
              .take(20)
              .toList();
        }
        _actionPoints = _maxActionPoints;

        final ownedProps = List<String>.from(data['ownedProperties'] ?? []);
        final savedLevels = data['propertyLevels'] as Map<String, dynamic>?;
        final silentProps = List<String>.from(data['silentProperties'] ?? []);
        for (final region in _regions) {
          for (final prop in region.properties) {
            prop.isOwned = ownedProps.contains(prop.id);
            if (prop.isOwned) {
              // Eski kayıtlarla uyumluluk: seviye/paravan bilgisi yoksa varsayılan değerler atanır.
              final rawLevel = (savedLevels?[prop.id] as num?)?.toInt() ?? 1;
              prop.level = rawLevel.clamp(1, PropertyModel.maxLevel);
              prop.isSilent = silentProps.contains(prop.id);
            } else {
              prop.level = 1;
              prop.isSilent = false;
            }
          }
        }

        final recruited = List<String>.from(data['recruitedContacts'] ?? []);
        final savedContactLoyalties =
            data['contactLoyalties'] as Map<String, dynamic>?;
        final savedActionWeeks =
            data['contactActionWeeks'] as Map<String, dynamic>?;
        for (final c in _contacts) {
          c.isRecruited = recruited.contains(c.id);
          if (c.isRecruited) {
            // Eski kayıtlarla uyumluluk: kişi sadakati/eylem haftası yoksa varsayılan atanır.
            final rawLoyalty =
                (savedContactLoyalties?[c.id] as num?)?.toDouble() ??
                    ContactModel.defaultLoyalty;
            c.loyalty = rawLoyalty.clamp(0.0, 100.0);
            c.lastActionWeek =
                (savedActionWeeks?[c.id] as num?)?.toInt() ?? 0;
          } else {
            c.loyalty = ContactModel.defaultLoyalty;
            c.lastActionWeek = 0;
          }
        }

        final savedAssets = data['assets'] as Map<String, dynamic>?;
        if (savedAssets != null) {
          for (final a in _assets) {
            final entry = savedAssets[a.id] as Map<String, dynamic>?;
            if (entry != null) {
              a.ownedQuantity = (entry['qty'] as num?)?.toDouble() ?? 0;
              a.currentPrice = (entry['price'] as num?)?.toDouble() ?? a.basePrice;
              a.previousPrice = (entry['prevPrice'] as num?)?.toDouble() ?? a.basePrice;
              a.playerDemandPressure = (entry['pressure'] as num?)?.toDouble() ?? 0;
              // Eski kayıtlarla uyumluluk: ortalama maliyet/geçmiş yoksa mevcut fiyattan başlatılır.
              final savedAvgCost = (entry['avgCost'] as num?)?.toDouble();
              a.averageCost = a.ownedQuantity > 0
                  ? (savedAvgCost != null && savedAvgCost > 0
                      ? savedAvgCost
                      : a.currentPrice)
                  : 0.0;
              final rawHistory = entry['history'];
              if (rawHistory is List && rawHistory.isNotEmpty) {
                final parsed = rawHistory
                    .whereType<num>()
                    .map((n) => n.toDouble())
                    .toList();
                a.priceHistory = parsed.isNotEmpty
                    ? (parsed.length > AssetModel.maxHistoryLength
                        ? parsed.sublist(
                            parsed.length - AssetModel.maxHistoryLength,
                          )
                        : parsed)
                    : <double>[a.currentPrice];
              } else {
                a.priceHistory = <double>[a.currentPrice];
              }
            }
          }
        }
        _checkEndConditions();
      }

      final eval = _achievementService.evaluate(
        state: _achievementState,
        regions: _regions,
        assets: _assets,
        contacts: _contacts,
      );
      _achievements = eval.achievements;
      _achievementState = eval.updatedState;
      _knownUnlockedRegionIds = _regions
          .where((r) => _shadowNetwork >= r.requiredNetwork)
          .map((r) => r.id)
          .toSet();
      _syncRankAndRegions(notifyAndLog: false);
    });
  }

  void _recordEvent({
    required EventLogCategory category,
    required String title,
    required String detail,
  }) {
    _eventLogs = _eventLogService.prependEvent(
      _eventLogs,
      week: _week,
      category: category,
      title: title,
      detail: detail,
    );
    _eventLogService.saveLogs(_eventLogs);
  }

  void _syncRankAndRegions({bool notifyAndLog = true}) {
    final weeklyIncome = _calculateWeeklyIncome();
    final conqueredCount = _regions.where((r) => r.isConquered).length;
    final newRank = _rankService.evaluateRank(
      weeklyIncome: weeklyIncome,
      conqueredRegionsCount: conqueredCount,
    );
    final newProgress = _rankService.progressToNextRank(
      weeklyIncome: weeklyIncome,
      conqueredRegionsCount: conqueredCount,
    );

    final didRankUp = notifyAndLog && newRank.tier > _currentRank.tier;
    _currentRank = newRank;
    _rankProgress = newProgress;
    if (newRank.tier > _highestRankTier) {
      _highestRankTier = newRank.tier;
    }
    if (weeklyIncome > _peakWeeklyIncome) {
      _peakWeeklyIncome = weeklyIncome;
    }

    if (didRankUp) {
      _recordEvent(
        category: EventLogCategory.rankUp,
        title: 'Yeni Rütbe: ${newRank.title}',
        detail:
            'Haftalık gelir (${MoneyFormatter.format(weeklyIncome)}) ve bölge kontrolünle ${newRank.title} unvanına yükseldin.',
      );
      _soundService.playReward();
      if (mounted) {
        FloatingFeedbackOverlay.show(
          context,
          text: 'YENİ RÜTBE: ${newRank.title.toUpperCase()}!',
          color: newRank.color,
          icon: newRank.icon,
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _promptPerkChoiceIfAvailable(newRank);
        });
      }
    }

    if (notifyAndLog) {
      _scheduleStoryChapterCheck();
    }

    // Yeni kilidi açılan bölgeleri İstihbarat Arşivi'ne kaydet
    for (final region in _regions) {
      final isUnlocked = _shadowNetwork >= region.requiredNetwork;
      if (isUnlocked && !_knownUnlockedRegionIds.contains(region.id)) {
        _knownUnlockedRegionIds.add(region.id);
        if (notifyAndLog) {
          _recordEvent(
            category: EventLogCategory.regionUnlock,
            title: '${region.name} Kilidi Açıldı',
            detail:
                'Gölge Ağın %${(_shadowNetwork * 100).round()} seviyesine ulaştı; ${region.name} artık operasyonlara açık.',
          );
        }
      } else if (!isUnlocked) {
        _knownUnlockedRegionIds.remove(region.id);
      }
    }
  }

  void _scheduleStoryChapterCheck() {
    if (!mounted ||
        _isGameOver ||
        _profile == null ||
        _isStoryDialogOpen ||
        _isPerkDialogOpen) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowStoryChapter();
    });
  }

  Future<void> _checkAndShowStoryChapter() async {
    if (!mounted ||
        _isGameOver ||
        _profile == null ||
        _isStoryDialogOpen ||
        _isPerkDialogOpen) {
      return;
    }

    int ownedPropsCount = 0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) ownedPropsCount++;
      }
    }
    final ownedLuxuryCount =
        _luxuryAssets.fold<int>(0, (sum, a) => sum + a.ownedCount);
    final recruitedCount = _contacts.where((c) => c.isRecruited).length;
    final conqueredCount = _regions.where((r) => r.isConquered).length;

    final nextChapter = _storyService.findNextEligibleChapter(
      completedRecords: _completedStoryRecords,
      rankTier: _currentRank.tier,
      ownedPropertiesCount: ownedPropsCount,
      ownedLuxuryCount: ownedLuxuryCount,
      totalPrestige: _calculateTotalPrestige(),
      week: _week,
      recruitedContactsCount: recruitedCount,
      conqueredRegionsCount: conqueredCount,
    );
    if (nextChapter == null) return;

    _isStoryDialogOpen = true;
    _soundService.playAlert();
    final choice = await StoryChapterDialog.show(
      context,
      chapter: nextChapter,
      currentBalance: _balance,
      radarGainMultiplier:
          _gameMode.radarGainMultiplier * _currentCycle.radarGainMultiplier,
    );
    _isStoryDialogOpen = false;
    if (choice == null || !mounted) return;

    final effectiveRadar = _scaledRadarDelta(choice.radarDelta);

    setState(() {
      _balance = (_balance + choice.balanceDelta).clamp(0.0, double.infinity);
      _radar = (_radar + effectiveRadar).clamp(0.0, 1.0);
      _shadowNetwork =
          (_shadowNetwork + choice.networkDelta).clamp(0.0, 1.0);
      _bonusPrestige += choice.prestigeDelta;
      _intelFiles += choice.intelFilesDelta;

      final record = CompletedStoryRecord(
        chapterId: nextChapter.id,
        chapterNumber: nextChapter.chapterNumber,
        chapterTitle: nextChapter.title,
        chosenChoiceId: choice.id,
        chosenStamp: choice.stampText,
        chosenLabel: choice.label,
        outcomeSummary: choice.outcomeSummary,
        completedWeek: _week,
      );
      _completedStoryRecords = [..._completedStoryRecords, record];
      _latestTabloidHeadline = choice.tickerHeadline;

      _recordEvent(
        category: EventLogCategory.story,
        title: 'Bölüm ${nextChapter.chapterNumber}: ${nextChapter.title}',
        detail: '[${choice.stampText}] ${choice.outcomeSummary}',
      );
      _refreshAchievements();
      _syncRankAndRegions(notifyAndLog: false);
      _checkEndConditions();
    });

    await _storyService.saveRecords(_completedStoryRecords);
    _persistState();
    _soundService.playReward();
    if (!mounted) return;

    FloatingFeedbackOverlay.show(
      context,
      text: 'BÖLÜM ${nextChapter.chapterNumber}: ${choice.stampText}',
      color: const Color(0xFFD4AF37),
      icon: Icons.auto_stories_rounded,
    );
    if (choice.balanceDelta != 0) {
      final isGain = choice.balanceDelta > 0;
      FloatingFeedbackOverlay.show(
        context,
        text:
            '${isGain ? '+' : '-'}${MoneyFormatter.formatTl(choice.balanceDelta.abs())}',
        color: isGain ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F),
        icon: Icons.payments_outlined,
      );
    }
    if (choice.prestigeDelta > 0) {
      FloatingFeedbackOverlay.show(
        context,
        text: '+${choice.prestigeDelta} PRESTİJ',
        color: const Color(0xFFF472B6),
        icon: Icons.workspace_premium_rounded,
      );
    }
    if (choice.intelFilesDelta > 0) {
      FloatingFeedbackOverlay.show(
        context,
        text: '+${choice.intelFilesDelta} ŞANTAJ DOSYASI',
        color: const Color(0xFFC084FC),
        icon: Icons.folder_special_rounded,
      );
    }
    _showToast(
      'Bölüm ${nextChapter.chapterNumber} tamamlandı: ${choice.outcomeSummary}',
    );
  }

  Future<void> _promptPerkChoiceIfAvailable(RankInfo newRank) async {
    if (!mounted || _isGameOver || _isPerkDialogOpen) return;
    final choices = _perkService.nextChoices(_activePerks);
    if (choices.isEmpty) return;

    _isPerkDialogOpen = true;
    final picked = await PerkSelectionDialog.show(
      context,
      newRank: newRank,
      choices: choices,
    );
    _isPerkDialogOpen = false;
    if (picked == null || !mounted) return;

    final info = PerkService.infoFor(picked);
    setState(() {
      _activePerks = {..._activePerks, picked};
      _recordEvent(
        category: EventLogCategory.rankUp,
        title: 'Yetenek Kazanıldı: ${info.title}',
        detail: '${info.shortEffect} — ${info.description}',
      );
    });
    await _perkService.savePerks(_activePerks);
    _soundService.playReward();
    if (!mounted) return;
    FloatingFeedbackOverlay.show(
      context,
      text: 'YETENEK: ${info.title} (${info.shortEffect})',
      color: info.color,
      icon: info.icon,
    );
    _showToast('${info.title} yeteneği aktif edildi (${info.shortEffect})!');
  }

  int get _truceWeeksRemaining => (_rivalTruceUntilWeek - _week).clamp(0, 99);

  Future<void> _openRivalCounterOps() async {
    final usedThisWeek = _lastCounterOpWeek >= _week;
    final suppressedRemaining =
        (_rivalSuppressedUntilWeek - _week).clamp(0, 99);

    final selectedOp = await RivalOpsDialog.show(
      context,
      currentWeek: _week,
      actionPoints: _actionPoints,
      currentBalance: _balance,
      usedThisWeek: usedThisWeek,
      suppressedWeeksRemaining: suppressedRemaining,
      truceWeeksRemaining: _truceWeeksRemaining,
    );
    if (selectedOp == null || !mounted) return;
    _executeRivalCounterOp(selectedOp);
  }

  void _executeRivalCounterOp(RivalCounterOpSpec spec) {
    if (_lastCounterOpWeek >= _week) {
      _showToast('Bu hafta karşı operasyon hakkını zaten kullandın.');
      return;
    }
    if (spec.type == RivalCounterOpType.signTruce && _truceWeeksRemaining > 0) {
      _showToast('Kuzgun Ailesi ile ateşkes zaten yürürlükte.');
      return;
    }
    if (_balance < spec.cost) {
      _showToast('Operasyon için yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;

    String headline = '';
    String logDetail = '';
    String floatText = '';

    setState(() {
      _balance -= spec.cost;
      _lastCounterOpWeek = _week;
      _pendingRivalMove = null;

      switch (spec.type) {
        case RivalCounterOpType.mediaLeak:
          _rivalSuppressedUntilWeek = _week + 2;
          _intelFiles++;
          _shadowNetwork = (_shadowNetwork + 0.02).clamp(0.0, 1.0);
          _radar = (_radar + _scaledRadarDelta(0.01)).clamp(0.0, 1.0);
          headline =
              'KARŞI OPERASYON: Kuzgun Ailesi\'ne ait belgeler sızdı; rakip örgüt 2 hafta savunmaya çekildi.';
          logDetail =
              'Maliyet: -${MoneyFormatter.formatTl(spec.cost)} • Rakip 2 hafta bastırıldı, +1 Şantaj Dosyası, Ağ +%2.';
          floatText = 'KUZGUN BASTIRILDI • +1 ŞANTAJ DOSYASI';
          break;

        case RivalCounterOpType.marketCounter:
          const gain = 1650.0;
          _balance += gain;
          _shadowNetwork = (_shadowNetwork + 0.03).clamp(0.0, 1.0);
          _radar = (_radar + _scaledRadarDelta(0.04)).clamp(0.0, 1.0);
          final targetAsset = _assets[_week % _assets.length];
          targetAsset.currentPrice = (targetAsset.currentPrice * 0.92)
              .clamp(targetAsset.basePrice * 0.4, targetAsset.basePrice * 2.5);
          targetAsset.syncLatestPricePoint(targetAsset.currentPrice);
          headline =
              'KARŞI OPERASYON: Piyasada Kuzgun Ailesi ters köşe edildi; ${targetAsset.name} %8 geriledi.';
          logDetail =
              'Net +750,00 TL kazanç • ${targetAsset.name} -%8 fırsat indirimi • Radar +%4.';
          floatText = '+${MoneyFormatter.formatTl(gain - spec.cost)} NET KÂR!';
          break;

        case RivalCounterOpType.poachAgent:
          const reward = 3800.0;
          _dirtyCash += reward;
          _intelFiles++;
          _rivalSuppressedUntilWeek = _week + 2;
          _shadowNetwork = (_shadowNetwork + 0.08).clamp(0.0, 1.0);
          _radar = (_radar + _scaledRadarDelta(0.10)).clamp(0.0, 1.0);
          _loyalty = (_loyalty - 0.03).clamp(0.0, 1.0);
          headline =
              'SON DAKİKA: Kuzgun Ailesi\'nin kilit ismi taraf değiştirdi; yeraltında güç dengesi değişti!';
          logDetail =
              '+3.800,00 TL İzli Para • +1 Şantaj Dosyası • Ağ +%8 • Rakip 2 hafta bastırıldı • Radar +%10.';
          floatText = '+3.800 TL İZLİ PARA • +1 ŞANTAJ DOSYASI';
          break;

        case RivalCounterOpType.signTruce:
          _rivalTruceUntilWeek = _week + 5;
          headline =
              'ATEŞKES İMZALANDI: Kuzgun Ailesi ile 5 haftalık geçici ateşkes yürürlüğe girdi.';
          logDetail =
              'Maliyet: -${MoneyFormatter.formatTl(spec.cost)} • 5 hafta boyunca rakip aile hamle yapmayacak.';
          floatText = '5 HAFTALIK ATEŞKES İMZALANDI!';
          break;
      }

      _latestRivalMove = RivalMoveModel(
        week: _week,
        type: RivalMoveType.none,
        title: 'Karşı Operasyon: ${spec.title}',
        description: logDetail,
        tickerHeadline: headline,
      );

      _recordEvent(
        category: EventLogCategory.rival,
        title: 'Karşı Operasyon: ${spec.title}',
        detail: logDetail,
      );
      _refreshAchievements();
      _syncRankAndRegions();
      _checkEndConditions();
    });

    if (_latestRivalMove != null) {
      _rivalAiService.saveLastMove(_latestRivalMove!);
    }
    _persistState();
    if (spec.type == RivalCounterOpType.poachAgent) {
      _soundService.playAlert();
    } else {
      _soundService.playReward();
    }
    FloatingFeedbackOverlay.show(
      context,
      text: floatText,
      color: spec.riskColor,
      icon: spec.icon,
    );
    _showToast('${spec.title} tamamlandı! $logDetail');
  }

  void _refreshAchievements({
    bool persist = true,
    bool notifyNewCompletion = true,
  }) {
    final previousCompleted = Set<String>.from(_achievementState.completedIds);
    final eval = _achievementService.evaluate(
      state: _achievementState,
      regions: _regions,
      assets: _assets,
      contacts: _contacts,
    );
    _achievements = eval.achievements;
    _achievementState = eval.updatedState;

    if (persist) {
      _achievementService.saveState(_achievementState);
    }

    if (notifyNewCompletion && mounted) {
      final newlyDone = eval.achievements.where(
        (a) => a.isCompleted && !previousCompleted.contains(a.id),
      );
      for (final item in newlyDone) {
        FloatingFeedbackOverlay.show(
          context,
          text: 'GÖREV TAMAMLANDI: ${item.title}!',
          color: const Color(0xFFD4AF37),
          icon: Icons.emoji_events_rounded,
        );
      }
    }
  }

  Future<void> _handleSfxChanged(bool enabled) async {
    setState(() => _sfxEnabled = enabled);
    await _soundService.setSfxEnabled(enabled);
  }

  Future<void> _handleMusicChanged(bool enabled) async {
    setState(() => _musicEnabled = enabled);
    await _soundService.setMusicEnabled(enabled);
  }

  void _claimAchievementReward(AchievementModel achievement) {
    if (!achievement.canClaim) return;

    setState(() {
      _balance += achievement.rewardMoney;
      _shadowNetwork =
          (_shadowNetwork + achievement.rewardNetwork).clamp(0.0, 1.0);
      _achievementState = _achievementState.copyWith(
        claimedIds: {..._achievementState.claimedIds, achievement.id},
      );
      _refreshAchievements(persist: true, notifyNewCompletion: false);
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _persistState();
    _soundService.playReward();

    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.format(achievement.rewardMoney)}',
      color: const Color(0xFF4ADE80),
      icon: Icons.emoji_events_rounded,
    );
    if (achievement.rewardNetwork > 0) {
      FloatingFeedbackOverlay.show(
        context,
        text: '+Ağ %${(achievement.rewardNetwork * 100).round()}',
        color: const Color(0xFFD4AF37),
        icon: Icons.hub_rounded,
      );
    }
    _showToast(
      '${achievement.title} ödülü alındı: +${MoneyFormatter.format(achievement.rewardMoney)}',
    );
  }

  Uint8List? _extractPrimaryPhotoBytes(List<ProfilePhotoSlotModel> slots) {
    for (final slot in slots) {
      if (slot.hasPhoto) {
        final bytes = slot.decodeBytes();
        if (bytes != null) return bytes;
      }
    }
    return null;
  }

  void _handlePhotoSlotsChanged(List<ProfilePhotoSlotModel> updatedSlots) {
    setState(() {
      _photoSlots = updatedSlots;
      _topAvatarPhotoBytes = _extractPrimaryPhotoBytes(updatedSlots);
    });
  }

  Future<void> _saveProfile(PlayerProfileModel profile) async {
    await _saveService.saveProfile(profile);
    if (!mounted) return;
    setState(() {
      _profile = profile;
    });
  }

  void _openEditProfile() {
    setState(() {
      _selectedIndex = 4;
    });
  }

  void _persistState() {
    if (_isGameOver) {
      _saveService.clearSave();
      return;
    }
    _saveService.saveGame(
      week: _week,
      crisisIndex: _crisisIndex,
      balance: _balance,
      dirtyCash: _dirtyCash,
      radar: _radar,
      inflation: _inflation,
      shadowNetwork: _shadowNetwork,
      loyalty: _loyalty,
      gameMode: _gameMode,
      resolvedCrisesCount: _resolvedCrisesCount,
      highestRankTier: _highestRankTier,
      peakWeeklyIncome: _peakWeeklyIncome,
      rivalHostileMovesCount: _rivalHostileMovesCount,
      lastCounterOpWeek: _lastCounterOpWeek,
      lastAdApWeek: _lastAdApWeek,
      rivalSuppressedUntilWeek: _rivalSuppressedUntilWeek,
      rivalTruceUntilWeek: _rivalTruceUntilWeek,
      intelFiles: _intelFiles,
      activeLoan: _activeLoan,
      resolvedCrises: _resolvedCrises,
      luxuryAssets: _luxuryAssets,
      relationships: _relationships,
      totalPrestige: _calculateTotalPrestige(),
      latestTabloidHeadline: _latestTabloidHeadline,
      bonusPrestige: _bonusPrestige,
      lastPartyWeek: _lastPartyWeek,
      lastPartyTitle: _lastPartyTitle,
      lastPartyDetail: _lastPartyDetail,
      activeLifestyleCrisisId: _activeLifestyleCrisisId,
      seenLifestyleCrisisIds: _seenLifestyleCrisisIds,
      completedStoryRecords: _completedStoryRecords,
      securityUnits: _securityUnits,
      shadowMessages: _shadowMessages,
      assets: _assets,
      contacts: _contacts,
      regions: _regions,
    );
  }

  EconomicCycleInfo get _currentCycle =>
      _economyCycleService.cycleForWeek(_week);

  int _calculateTotalPrestige() {
    int total = _bonusPrestige;
    for (final a in _luxuryAssets) {
      total += a.totalPrestige;
    }
    for (final r in _relationships) {
      if (r.isDating) {
        total += r.prestigeBonus;
      }
    }
    return total;
  }

  bool get _ownsAnyHouse => _luxuryAssets
      .any((a) => a.categoryType == LuxuryCategory.house && a.isOwned);

  bool get _ownsAnyYacht => _luxuryAssets
      .any((a) => a.categoryType == LuxuryCategory.yacht && a.isOwned);

  bool get _canHostParty => _ownsAnyHouse || _ownsAnyYacht;

  bool get _partyUsedThisWeek => _lastPartyWeek >= _week;

  CrisisCardModel get _currentCrisisCard =>
      CrisisData.findById(_activeLifestyleCrisisId) ??
      initialCrisisDeck[_crisisIndex];

  int get _ownedJewelryCount => _luxuryAssets
      .where((a) => a.categoryType == LuxuryCategory.jewelry)
      .fold<int>(0, (sum, a) => sum + a.ownedCount);

  /// Aktif (paravan olmayan) mülklerin ve cemiyet iş bağlantılarının haftalık kârı
  double _calculateBasePropertyIncome() {
    double income = 0.0;
    for (final r in _regions) {
      for (final p in r.properties) {
        income += p.effectiveWeeklyIncome;
      }
    }
    // Victoria Demir (Yabancı İş Kadını) yüksek ilişki avantajı: +650 TL/hf
    for (final rel in _relationships) {
      if (rel.id == 'rel_businesswoman' && rel.isPerkActive) {
        income += 650.0;
      }
    }
    return income * _currentCycle.propertyIncomeMultiplier;
  }

  /// Aktif bölgesel sinerjilerden gelen toplam ek haftalık geliri hesaplar
  double _calculateSynergyBonusIncome() {
    return _synergyService.totalSynergyBonusIncome(_regions) *
        _currentCycle.propertyIncomeMultiplier;
  }

  /// Sinerji bonusu dahil toplam haftalık pasif geliri hesaplar
  double _calculateWeeklyIncome() {
    return _calculateBasePropertyIncome() + _calculateSynergyBonusIncome();
  }

  /// Paravan (sessiz) moddaki mülklerin haftalık toplam radar düşüşünü hesaplar
  double _calculateSilentRadarReduction() {
    double reduction = 0.0;
    for (final r in _regions) {
      for (final p in r.properties) {
        reduction += p.weeklySilentRadarReduction;
      }
    }
    return reduction;
  }

  int _countSilentProperties() {
    int count = 0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned && p.isSilent) count++;
      }
    }
    return count;
  }

  bool _isSecurityHired(String id) {
    for (final unit in _securityUnits) {
      if (unit.id == id) return unit.isHired;
    }
    return false;
  }

  double _calculateSecuritySalaries() {
    double total = 0.0;
    for (final unit in _securityUnits) {
      if (unit.isHired) total += unit.weeklySalary;
    }
    return total;
  }

  /// Sahip olunan aktif (paravan olmayan) mülklerin haftalık para aklama kapasitesi.
  double _calculateWeeklyLaunderingCapacity() {
    double capacity = 0.0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned && !p.isSilent) {
          capacity += p.level * (250.0 + p.weeklyIncome * 1.5);
        }
      }
    }
    return capacity;
  }

  /// Hafta sonunda otomatik aklanacak tutar, %10 komisyon ve temiz net aktarımı hesaplar.
  ({double gross, double commission, double net}) _previewWeeklyLaundering() {
    if (_dirtyCash <= 0.01) {
      return (gross: 0.0, commission: 0.0, net: 0.0);
    }
    final capacity = _calculateWeeklyLaunderingCapacity();
    if (capacity <= 0.0) {
      return (gross: 0.0, commission: 0.0, net: 0.0);
    }
    final gross = _dirtyCash < capacity ? _dirtyCash : capacity;
    final commission = gross * 0.10;
    final net = gross - commission;
    return (gross: gross, commission: commission, net: net);
  }

  /// Güvenlik maaşları hariç haftalık bakım, lüks ve sus payı giderleri.
  double _calculateUpkeepExcludingSecurity() {
    double upkeep = 0.0;
    for (final c in _contacts) {
      if (c.isRecruited) {
        upkeep += c.upkeep;
      }
    }
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) {
          upkeep += p.weeklyUpkeep;
        }
      }
    }
    for (final a in _luxuryAssets) {
      upkeep += a.totalWeeklyUpkeep;
    }
    for (final rel in _relationships) {
      if (rel.isDating) {
        upkeep += rel.upkeepCost;
      }
    }
    return upkeep;
  }

  /// Güvenlik maaşları dahil toplam haftalık gideri hesaplar.
  double _calculateWeeklyUpkeep() {
    return _calculateUpkeepExcludingSecurity() + _calculateSecuritySalaries();
  }

  bool _consumeActionPoint() {
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return false;
    }
    _actionPoints--;
    return true;
  }

  /// Pozitif radar artışlarını zorluk modu, ekonomik döngü ve Siber İstihbaratçıya göre ölçekler.
  double _scaledRadarDelta(double rawDelta) {
    if (rawDelta > 0) {
      final cyberMult =
          _isSecurityHired(SecurityCatalog.cyberIntelId) ? 0.75 : 1.0;
      return rawDelta *
          _gameMode.radarGainMultiplier *
          _currentCycle.radarGainMultiplier *
          cyberMult;
    }
    return rawDelta;
  }

  int get _unreadMessagesCount =>
      _shadowMessages.where((m) => !m.isRead).length;

  Future<void> _openShadowChat() async {
    _soundService.playClick();
    if (_unreadMessagesCount > 0) {
      setState(() {
        for (final msg in _shadowMessages) {
          msg.isRead = true;
        }
      });
      _persistState();
    }
    await ShadowChatDialog.show(
      context,
      messages: _shadowMessages,
      onQuickReply: _handleMessageQuickReply,
    );
  }

  void _handleMessageQuickReply(
    ShadowMessageModel msg,
    MessageQuickReply reply,
  ) {
    if (msg.chosenReplyId != null) return;
    if (reply.balanceDelta < 0 && _balance < (-reply.balanceDelta)) {
      _showToast('Bu yanıt için yetersiz bakiye!');
      return;
    }

    setState(() {
      msg.chosenReplyId = reply.id;
      msg.chosenReplyFeedback = reply.replyFeedback;
      msg.isRead = true;

      _balance = (_balance + reply.balanceDelta).clamp(0.0, double.infinity);
      _radar = (_radar + _scaledRadarDelta(reply.radarDelta)).clamp(0.0, 1.0);
      _shadowNetwork =
          (_shadowNetwork + reply.networkDelta).clamp(0.0, 1.0);

      if (reply.relationshipId != null && reply.relationshipDelta != 0) {
        for (final rel in _relationships) {
          if (rel.id == reply.relationshipId) {
            rel.relationshipLevel =
                (rel.relationshipLevel + reply.relationshipDelta).clamp(0, 100);
            if (reply.relationshipDelta > 0) {
              rel.weeksNeglected = 0;
              rel.lastInteractionWeek = _week;
            }
            break;
          }
        }
      }

      _recordEvent(
        category: EventLogCategory.silent,
        title: 'Gölge Hat Yanıtı (${msg.senderName})',
        detail: reply.replyFeedback,
      );
      _syncRankAndRegions();
      _checkEndConditions();
    });

    _persistState();
    _soundService.playQuickReply();
    FloatingFeedbackOverlay.show(
      context,
      text: reply.effectHint.isNotEmpty ? reply.effectHint : 'YANIT İLETİLDİ',
      color: msg.category.color,
      icon: Icons.reply_rounded,
    );
    _showToast(reply.replyFeedback);
  }

  Future<void> _openCoinStore() async {
    await CoinStoreDialog.show(
      context,
      initialCoins: _shadowCoins,
      onBuyPackage: _handleBuyCoinPackage,
      onExchangeOffer: _handleExchangeCoinOffer,
    );
  }

  Future<int> _handleBuyCoinPackage(CoinPackageModel pkg) async {
    final updatedCoins = await _monetizationService.buyCoinPackage(
      pkg.coinAmount,
    );
    if (!mounted) return updatedCoins;

    setState(() {
      _shadowCoins = updatedCoins;
      _recordEvent(
        category: EventLogCategory.economy,
        title: 'Gölge Coin Alındı: ${pkg.title}',
        detail:
            '+${CoinStoreCatalog.formatCoins(pkg.coinAmount)} Coin (${pkg.priceLabelTr} • Test Modu)',
      );
    });
    _soundService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${CoinStoreCatalog.formatCoins(pkg.coinAmount)} COİN! 💎',
      color: pkg.accentColor,
      icon: Icons.diamond_rounded,
    );
    _showToast(
      '${pkg.title} eklendi: +${CoinStoreCatalog.formatCoins(pkg.coinAmount)} Coin!',
    );
    return updatedCoins;
  }

  Future<int?> _handleExchangeCoinOffer(CoinExchangeOffer offer) async {
    bool ok = false;
    if (offer.type == CoinExchangeType.cleanCash) {
      ok = await _monetizationService.spendCoinsForCash(
        offer.coinCost,
        offer.cashReward,
      );
    } else {
      ok = await _monetizationService.spendCoins(offer.coinCost);
    }

    if (!ok || !mounted) {
      if (mounted) _showToast('Yetersiz Gölge Coin!');
      return null;
    }

    final updatedCoins = _monetizationService.shadowCoins;
    String floatText = '';
    String toastMsg = '';

    setState(() {
      _shadowCoins = updatedCoins;
      switch (offer.type) {
        case CoinExchangeType.cleanCash:
          _balance += offer.cashReward;
          floatText = '+${MoneyFormatter.formatTl(offer.cashReward)}';
          toastMsg =
              '${CoinStoreCatalog.formatCoins(offer.coinCost)} Coin bozduruldu: +${MoneyFormatter.formatTl(offer.cashReward)} temiz bakiye!';
          _recordEvent(
            category: EventLogCategory.economy,
            title: 'Coin Bozdurma: ${offer.title}',
            detail:
                '-${CoinStoreCatalog.formatCoins(offer.coinCost)} Coin → +${MoneyFormatter.formatTl(offer.cashReward)}',
          );
          break;
        case CoinExchangeType.actionPoint:
          _actionPoints += offer.intReward;
          floatText = '+${offer.intReward} AP EKLENDİ!';
          toastMsg =
              '${CoinStoreCatalog.formatCoins(offer.coinCost)} Coin ile +${offer.intReward} AP alındı!';
          _recordEvent(
            category: EventLogCategory.economy,
            title: 'Gölge Coin Takası: +${offer.intReward} AP',
            detail:
                '-${CoinStoreCatalog.formatCoins(offer.coinCost)} Coin ile bu haftaya +${offer.intReward} hamle eklendi.',
          );
          break;
        case CoinExchangeType.intelFile:
          _intelFiles += offer.intReward;
          floatText = '+${offer.intReward} ŞANTAJ DOSYASI!';
          toastMsg =
              '${CoinStoreCatalog.formatCoins(offer.coinCost)} Coin ile +${offer.intReward} Şantaj Dosyası alındı!';
          _recordEvent(
            category: EventLogCategory.economy,
            title: 'Gölge Coin Takası: +${offer.intReward} Şantaj Dosyası',
            detail:
                '-${CoinStoreCatalog.formatCoins(offer.coinCost)} Coin ile acil kriz dosyası edinildi.',
          );
          break;
      }
    });

    _persistState();
    if (offer.type == CoinExchangeType.cleanCash) {
      _soundService.playPurchaseOrCash();
    } else {
      _soundService.playReward();
    }
    FloatingFeedbackOverlay.show(
      context,
      text: floatText,
      color: offer.accentColor,
      icon: offer.icon,
    );
    _showToast(toastMsg);
    return updatedCoins;
  }

  Future<void> _openVipStore() async {
    final result = await VipStoreDialog.show(
      context,
      isVip: _isVip,
      dailyAdRewardCount: _monetizationService.dailyAdRewardCount,
    );
    if (result == null || !mounted) return;

    await _monetizationService.setVip(result);
    if (!mounted) return;

    setState(() {
      _isVip = result;
      _recordEvent(
        category: EventLogCategory.rankUp,
        title: result
            ? 'VIP / Destekçi Üyelik Aktif Edildi'
            : 'VIP Üyelik Sıfırlandı (Test)',
        detail: result
            ? 'Anlık reklamsız ödüller, VIP rozeti ve altın tema vurgusu tüm slotlarda açıldı.'
            : 'Standart reklam simülasyonu moduna dönüldü.',
      );
    });

    if (result) {
      _soundService.playReward();
      FloatingFeedbackOverlay.show(
        context,
        text: 'VIP ÜYELİK AKTİF! ★',
        color: const Color(0xFFD4AF37),
        icon: Icons.workspace_premium_rounded,
      );
      _showToast('VIP / Destekçi paketi aktif edildi!');
    } else {
      _soundService.playClick();
      _showToast('VIP durumu sıfırlandı (Test Modu).');
    }
  }

  Future<void> _claimRewardedActionPoint() async {
    if (_actionPoints > 0) return;
    if (_lastAdApWeek >= _week) {
      _showToast('Bu hafta ek AP ödülünü zaten kullandın.');
      return;
    }

    await _monetizationService.showRewardedAd(
      context: context,
      rewardTitle: '+1 Aksiyon Puanı (Bu Hafta)',
      onReward: () {
        if (!mounted) return;
        setState(() {
          _actionPoints++;
          _lastAdApWeek = _week;
          _recordEvent(
            category: EventLogCategory.economy,
            title: _isVip
                ? 'VIP Anlık Ödül: +1 AP'
                : 'Sponsorlu Video Ödülü: +1 AP',
            detail: 'Hafta $_week için +1 ek hamle hakkı eklendi.',
          );
        });
        _persistState();
        _soundService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: '+1 AP KAZANILDI!',
          color: const Color(0xFF38BDF8),
          icon: Icons.bolt_rounded,
        );
        _showToast(
          _isVip
              ? 'VIP avantajıyla anında +1 AP eklendi!'
              : 'Ödüllü video tamamlandı: +1 AP eklendi!',
        );
      },
    );
  }

  Future<void> _useEmergencyCrisisShield() async {
    final activeCard = _currentCrisisCard;
    final wasLifestyleCrisis = CrisisData.isLifestyleCrisis(activeCard.id);

    await _monetizationService.showRewardedAd(
      context: context,
      rewardTitle: 'Acil Kalkan ("${activeCard.title}" Ücretsiz Kapanış)',
      onReward: () {
        if (!mounted) return;
        setState(() {
          _resolvedCrisesCount++;
          _resolvedCrises = [
            ResolvedCrisisRecord(
              week: _week,
              title: activeCard.title,
              source: activeCard.source,
              stampText: _isVip ? 'VIP KALKAN' : 'ACİL KALKAN',
              outcomeLabel: 'ACİL KALKANLA KAPATILDI',
              resultMessage:
                  'Acil Kalkan devreye girdi; para ve radar cezası olmadan dosya kapandı.',
              isCleanClosure: true,
            ),
            ..._resolvedCrises,
          ].take(5).toList();

          if (wasLifestyleCrisis) {
            _seenLifestyleCrisisIds = {
              ..._seenLifestyleCrisisIds,
              activeCard.id,
            };
            _activeLifestyleCrisisId = null;
            _latestTabloidHeadline =
                'SON DAKİKA: "${activeCard.title}" dosyası Acil Kalkan ile anında kapatıldı.';
          } else {
            _crisisIndex = (_crisisIndex + 1) % initialCrisisDeck.length;
          }

          _recordEvent(
            category: EventLogCategory.crisis,
            title: '[ACİL KALKAN] ${activeCard.title}',
            detail: _isVip
                ? 'VIP Acil Kalkanı ile para ve radar cezası olmadan dosya kapatıldı.'
                : 'Sponsorlu video ödülüyle kriz ücretsiz ve hasarsız kapatıldı.',
          );
          _syncRankAndRegions();
          _checkEndConditions();
        });

        _soundService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'ACİL KALKAN: KRİZ KAPATILDI!',
          color: const Color(0xFF2DD4BF),
          icon: Icons.shield_rounded,
        );
        if (!_isGameOver) {
          _nextTurn();
        } else {
          _persistState();
        }
        _showToast('Acil Kalkan aktif: "${activeCard.title}" ücretsiz kapatıldı!');
      },
    );
  }

  Future<void> _openShadowBank() async {
    final action = await BankDialog.show(
      context,
      currentBalance: _balance,
      activeLoan: _activeLoan,
    );
    if (action == null || !mounted) return;

    if (action.earlyPayoff && _activeLoan != null) {
      final payoff = _activeLoan!.remainingDebt;
      if (_balance < payoff) {
        _showToast('Erken kapatma için yetersiz bakiye!');
        return;
      }
      final title = _activeLoan!.title;
      setState(() {
        _balance -= payoff;
        _activeLoan = null;
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Kredi Erken Kapatıldı ($title)',
          detail:
              '${MoneyFormatter.formatTl(payoff)} ödenerek Gölge Banka borcu tamamen kapatıldı.',
        );
      });
      _persistState();
      _soundService.playReward();
      FloatingFeedbackOverlay.show(
        context,
        text: 'BORÇ KAPATILDI!',
        color: const Color(0xFF4ADE80),
        icon: Icons.check_circle_outline_rounded,
      );
      FloatingFeedbackOverlay.show(
        context,
        text: '-${MoneyFormatter.formatTl(payoff)}',
        color: const Color(0xFFFF4D4F),
        icon: Icons.account_balance_rounded,
      );
      _showToast('Gölge Banka borcun erken kapatıldı!');
      return;
    }

    final offer = action.selectedOffer;
    if (offer != null) {
      if (_activeLoan != null) {
        _showToast('Önce mevcut kredi borcunu kapatmalısın!');
        return;
      }
      setState(() {
        _balance += offer.principal;
        _activeLoan = ActiveLoanModel.fromOffer(offer);
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Kredi Çekildi: ${offer.title}',
          detail:
              '+${MoneyFormatter.formatTl(offer.principal)} nakit • Taksit: ${MoneyFormatter.formatTl(offer.weeklyInstallment)}/hf (${offer.totalWeeks} hafta)',
        );
      });
      _persistState();
      _soundService.playPurchaseOrCash();
      FloatingFeedbackOverlay.show(
        context,
        text: '+${MoneyFormatter.formatTl(offer.principal)}',
        color: const Color(0xFF4ADE80),
        icon: Icons.account_balance_rounded,
      );
      _showToast(
        '${offer.title} onaylandı: +${MoneyFormatter.formatTl(offer.principal)} (${MoneyFormatter.formatTl(offer.weeklyInstallment)}/hf).',
      );
    }
  }

  EndGameStatsModel _buildEndGameStats() {
    int ownedProps = 0;
    int totalProps = 0;
    int totalUpgrades = 0;
    for (final r in _regions) {
      for (final p in r.properties) {
        totalProps++;
        if (p.isOwned) {
          ownedProps++;
          totalUpgrades += (p.level - 1).clamp(0, PropertyModel.maxLevel - 1);
        }
      }
    }
    final recruitedCount = _contacts.where((c) => c.isRecruited).length;
    final conqueredCount = _regions.where((r) => r.isConquered).length;
    final highestRankTier = _highestRankTier > _currentRank.tier
        ? _highestRankTier
        : _currentRank.tier;
    final currentIncome = _calculateWeeklyIncome();
    final peakIncome = currentIncome > _peakWeeklyIncome
        ? currentIncome
        : _peakWeeklyIncome;

    return EndGameStatsModel(
      weeksSurvived: _week,
      finalBalance: _balance,
      highestRank: _rankService.rankByTier(highestRankTier),
      peakWeeklyIncome: peakIncome,
      ownedPropertiesCount: ownedProps,
      totalPropertiesCount: totalProps,
      totalUpgradesCount: totalUpgrades,
      recruitedContactsCount: recruitedCount,
      totalContactsCount: _contacts.length,
      resolvedCrisesCount: _resolvedCrisesCount,
      conqueredRegionsCount: conqueredCount,
      totalRegionsCount: _regions.length,
      rivalHostileMovesCount: _rivalHostileMovesCount,
      gameMode: _gameMode,
    );
  }

  void _checkEndConditions() {
    if (_radar >= 1.0) {
      _isGameOver = true;
      _isVictory = false;
      _endTitle = 'Şafak Operasyonu!';
      _endDescription =
          'Devlet Radarı %100 oldu. Hesabındaki sistemsel hata tespit edildi ve tüm varlıkların donduruldu.';
    } else if (_inflation >= 1.0) {
      _isGameOver = true;
      _isVictory = false;
      _endTitle = 'Ekonomik Çöküş!';
      _endDescription =
          'Çok hızlı alım yaptığın için piyasa kilitlendi. Hükümet olağanüstü hal ilan edip para birimini tekrar sıfırladı.';
    } else if (_loyalty <= 0.0) {
      _isGameOver = true;
      _isVictory = false;
      _endTitle = 'İçeriden İhanet!';
      _endDescription =
          'Sadakat sıfıra düştü. Güvendiğin kuklalardan biri seni savcılığa ihbar etti.';
    } else if (_regions.every((r) => r.isConquered)) {
      if (_gameMode.allowsClassicVictory) {
        _isGameOver = true;
        _isVictory = true;
        _endTitle = 'Gölge İmparator!';
        _endDescription =
            'Mahalleden ülkeye kadar tüm ekonomiyi ve hükümeti sessizce ele geçirdin. Artık yeni kuralları sen yazıyorsun.';
      } else if (!_endlessConquestAnnounced) {
        _endlessConquestAnnounced = true;
        _recordEvent(
          category: EventLogCategory.rankUp,
          title: 'Sonsuz Mod: Tam Hâkimiyet!',
          detail:
              'Tüm 7 bölge kontrol altında! Sonsuz Modda hayatta kalma ve servet rekoru sürmeye devam ediyor.',
        );
        if (mounted) {
          FloatingFeedbackOverlay.show(
            context,
            text: 'SONSUZ MOD: TÜM BÖLGELER SENİN! REKORA DEVAM!',
            color: const Color(0xFF38BDF8),
            icon: Icons.all_inclusive_rounded,
          );
        }
      }
    }
  }

  void _nextTurn({RivalMoveModel? preRolledRivalMove}) {
    final prevCycle = _currentCycle;
    final nextWeek = _week + 1;
    final newCycle = _economyCycleService.cycleForWeek(nextWeek);
    final didCycleChange = newCycle.type != prevCycle.type;
    final income = _calculateWeeklyIncome();
    final upkeep = _calculateWeeklyUpkeep();
    final loanPayment = _activeLoan?.nextPayment ?? 0.0;
    final silentRadarDrop = _calculateSilentRadarReduction();
    final laundering = _previewWeeklyLaundering();
    final hasWatchman = _isSecurityHired(SecurityCatalog.watchmanId);
    final hasBodyguard = _isSecurityHired(SecurityCatalog.bodyguardId);
    final hasCyberIntel = _isSecurityHired(SecurityCatalog.cyberIntelId);
    final rivalMove = preRolledRivalMove ??
        _rivalAiService.generateWeeklyMove(
          targetWeek: nextWeek,
          playerShadowNetwork: _shadowNetwork,
          expectedWeeklyIncome: income,
          assets: _assets,
          gameMode: _gameMode,
          isSuppressed: nextWeek <= _rivalSuppressedUntilWeek,
          isTruceActive: nextWeek <= _rivalTruceUntilWeek,
        );
    final effectiveRivalPenalty = hasBodyguard
        ? rivalMove.incomePenalty * 0.5
        : rivalMove.incomePenalty;
    final effectiveRivalRadarDelta = hasBodyguard
        ? rivalMove.radarDelta * 0.5
        : rivalMove.radarDelta;
    final net = income +
        laundering.net -
        upkeep -
        loanPayment -
        effectiveRivalPenalty;
    String extraMessage = '';

    setState(() {
      _week = nextWeek;
      _actionPoints = _maxActionPoints;
      _pendingRivalMove = null;
      _latestRivalMove = rivalMove;
      _economyEngine.tickPrices(_assets, cycle: newCycle);

      // İzli para (dirtyCash) aktif mülkler üzerinden otomatik aklanır (%10 komisyon)
      if (laundering.gross > 0) {
        _dirtyCash =
            (_dirtyCash - laundering.gross).clamp(0.0, double.infinity);
        extraMessage +=
            ' Aklanan: +${MoneyFormatter.formatTl(laundering.net)} (-%10 fire).';
      }

      if (didCycleChange) {
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Yeni Ekonomik Dönem: ${newCycle.title}',
          detail: newCycle.effectSummary,
        );
        extraMessage += ' [DÖNGÜ: ${newCycle.title}]';
      }

      // Paravan modundaki mülkler, Gece Bekçisi ve Bürokrasi Dostu yeteneği ek radar düşüşü sağlar
      if (silentRadarDrop > 0) {
        _radar = (_radar - silentRadarDrop).clamp(0.0, 1.0);
        extraMessage +=
            ' Paravan (-%${(silentRadarDrop * 100).round()} Radar).';
      }
      if (hasWatchman) {
        _radar = (_radar - 0.02).clamp(0.0, 1.0);
        extraMessage += ' Gece Bekçisi (-%2 Radar).';
      }
      if (hasCyberIntel && _lifestyleRandom.nextDouble() < 0.25) {
        _intelFiles++;
        extraMessage += ' [Siber İstihbaratçı: +1 Şantaj Dosyası]';
      }
      final perkRadarDrop =
          _perkService.extraWeeklyRadarReduction(_activePerks);
      if (perkRadarDrop > 0) {
        _radar = (_radar - perkRadarDrop).clamp(0.0, 1.0);
        extraMessage += ' Bürokrasi Dostu (-%2 Radar).';
      }

      // Rakip Gölge Aile (Kuzgun Ailesi) hamlesini uygula
      if (rivalMove.type == RivalMoveType.marketManipulation &&
          rivalMove.affectedAssetId != null) {
        for (final asset in _assets) {
          if (asset.id == rivalMove.affectedAssetId) {
            asset.currentPrice = (asset.currentPrice *
                    rivalMove.assetPriceMultiplier)
                .clamp(asset.basePrice * 0.4, asset.basePrice * 2.5);
            asset.syncLatestPricePoint(asset.currentPrice);
            break;
          }
        }
        extraMessage += ' [${rivalMove.familyName}] ${rivalMove.title}.';
      } else if (effectiveRivalRadarDelta != 0) {
        _radar = (_radar + effectiveRivalRadarDelta).clamp(0.0, 1.0);
        extraMessage +=
            ' [${rivalMove.familyName}] Radar +%${(effectiveRivalRadarDelta * 100).round()}${hasBodyguard ? " (Koruma %50)" : ""}.';
      } else if (effectiveRivalPenalty > 0) {
        extraMessage +=
            ' [${rivalMove.familyName}] -${MoneyFormatter.formatTl(effectiveRivalPenalty)} kesinti${hasBodyguard ? " (Koruma %50)" : ""}.';
      }

      // Haftalık net kâr / gider / kredi taksiti hesabı
      bool upkeepPaid = true;
      if (net >= 0) {
        _balance += net;
        extraMessage += ' Haftalık net kâr: +${MoneyFormatter.format(net)}.';
      } else {
        final loss = -net;
        if (_balance >= loss) {
          _balance -= loss;
          extraMessage += ' Haftalık net gider: -${MoneyFormatter.format(loss)}.';
        } else {
          upkeepPaid = false;
          _balance = 0;
          _loyalty = (_loyalty - 0.12).clamp(0.0, 1.0);
          if (loanPayment > 0) {
            final defaultRadar = _scaledRadarDelta(0.08);
            _radar = (_radar + defaultRadar).clamp(0.0, 1.0);
            _recordEvent(
              category: EventLogCategory.economy,
              title: 'Kredi Taksiti Ödenemedi!',
              detail:
                  'Bakiye yetersiz kaldı; Radar +%${(defaultRadar * 100).round()} ve Sadakat -%12 cezası uygulandı.',
            );
            extraMessage += ' Kredi taksiti ödenemedi! Radar & Sadakat cezası.';
          } else {
            extraMessage += ' Paylar ödenemedi! Sadakat -%12.';
          }
        }
      }

      if (upkeepPaid && _activeLoan != null && loanPayment > 0) {
        _activeLoan!.remainingDebt =
            (_activeLoan!.remainingDebt - loanPayment).clamp(0.0, double.infinity);
        _activeLoan!.remainingWeeks =
            (_activeLoan!.remainingWeeks - 1).clamp(0, 999);
        if (_activeLoan!.remainingDebt <= 0.01 ||
            _activeLoan!.remainingWeeks <= 0) {
          final closedTitle = _activeLoan!.title;
          _activeLoan = null;
          _recordEvent(
            category: EventLogCategory.economy,
            title: 'Kredi Borcu Tamamlandı ($closedTitle)',
            detail: 'Tüm haftalık taksitler eksiksiz ödendi.',
          );
          extraMessage += ' Gölge Banka borcun kapandı!';
        }
      }

      // Bağlı kişilerin haftalık sadakat değişimi (Demir Disiplin yeteneği kaybı yarıya indirir)
      final decayMultiplier =
          _perkService.contactLoyaltyDecayMultiplier(_activePerks);
      int criticalContacts = 0;
      for (final c in _contacts) {
        if (!c.isRecruited) continue;
        if (!upkeepPaid) {
          c.loyalty =
              (c.loyalty - (18.0 * decayMultiplier)).clamp(0.0, 100.0);
        } else {
          final weeklyDecay = (_radar >= 0.60 ? 7.0 : 4.0) * decayMultiplier;
          c.loyalty = (c.loyalty - weeklyDecay).clamp(0.0, 100.0);
        }
        if (c.isCriticalLoyalty) {
          criticalContacts++;
        }
      }
      if (criticalContacts > 0) {
        _radar = (_radar + (0.02 * criticalContacts)).clamp(0.0, 1.0);
        _loyalty = (_loyalty - (0.02 * criticalContacts)).clamp(0.0, 1.0);
        extraMessage +=
            ' [AĞ] $criticalContacts kişinin sadakati kritik (Radar +%${criticalContacts * 2}).';
      }

      // Radar baskısı: %50 üstündeyse kartopu etkisiyle artar, altındaysa hafif soğur
      if (_radar >= 0.50) {
        final heatDelta = _scaledRadarDelta(0.03);
        _radar = (_radar + heatDelta).clamp(0.0, 1.0);
        extraMessage += ' Yüksek şüphe (+%${(heatDelta * 100).round()} Radar).';
      } else {
        _radar = (_radar - 0.01).clamp(0.0, 1.0);
      }

      // Her 4 haftada bir Merkez Bankası Denetimi
      if (_week % 4 == 0) {
        final requiredNetwork = (_week / 40.0).clamp(0.15, 0.75);
        if (_shadowNetwork < requiredNetwork) {
          final auditRadarDelta = _scaledRadarDelta(0.08);
          _radar = (_radar + auditRadarDelta).clamp(0.0, 1.0);
          _loyalty = (_loyalty - 0.05).clamp(0.0, 1.0);
          extraMessage +=
              ' [DENETİM] Ağ yetersiz! Radar +%${(auditRadarDelta * 100).round()}.';
        } else {
          _radar = (_radar - 0.02).clamp(0.0, 1.0);
          extraMessage += ' [DENETİM] Dosyan sümen altı edildi.';
        }
      }

      // İlişki avantajları ve ihmal kaynaklı seviye düşüşü (haftada -3) / magazin krizleri
      for (final rel in _relationships) {
        if (!rel.isDating) continue;

        // Yüksek ilgi (%70+) özel avantajları
        if (rel.isPerkActive) {
          if (rel.id == 'rel_model') {
            _shadowNetwork = (_shadowNetwork + 0.01).clamp(0.0, 1.0);
          } else if (rel.id == 'rel_journalist') {
            _radar = (_radar - 0.03).clamp(0.0, 1.0);
            if (_week % 4 == 0) {
              _intelFiles++;
              extraMessage += ' [Ece Yılmaz: +1 Şantaj Dosyası]';
            }
          } else if (rel.id == 'rel_lawyer') {
            _radar = (_radar - 0.02).clamp(0.0, 1.0);
            _loyalty = (_loyalty + 0.02).clamp(0.0, 1.0);
          }
        }

        // Bu hafta etkileşim yapılmadıysa ilişki seviyesi haftada -3 düşer ve ihmal sayacı artar
        if (rel.lastInteractionWeek < _week - 1) {
          rel.relationshipLevel = (rel.relationshipLevel - 3).clamp(0, 100);
          rel.weeksNeglected++;

          if (rel.weeksNeglected >= 3 &&
              _lifestyleRandom.nextDouble() < rel.tabloidRisk) {
            final scandalRadar = _scaledRadarDelta(0.04);
            _radar = (_radar + scandalRadar).clamp(0.0, 1.0);
            _loyalty = (_loyalty - 0.03).clamp(0.0, 1.0);
            rel.relationshipLevel = (rel.relationshipLevel - 5).clamp(0, 100);
            rel.weeksNeglected = 0;
            _latestTabloidHeadline =
                'MAGAZİN SKANDALI: ${rel.name} hakkında sızan dedikodular gündemi sarstı (Radar +%${(scandalRadar * 100).round()})!';
            _recordEvent(
              category: EventLogCategory.lifestyle,
              title: 'Magazin Krizi: ${rel.name}',
              detail:
                  'Uzun süre ihmal edilen ilişki basına sızdı: Radar +%${(scandalRadar * 100).round()}, Sadakat -%3.',
            );
            extraMessage += ' [MAGAZİN: ${rel.name}]';
          }
        }
      }

      // Görünmez El görevi için %20 altı radar haftası sayacı
      if (_radar < 0.20) {
        _achievementState = _achievementState.copyWith(
          lowRadarWeeks: _achievementState.lowRadarWeeks + 1,
        );
      }

      // Lüks varlıklar, prestij ve ilişkilere bağlı Magazin/Cemiyet Hikâye Krizi tetiklemesi
      if (_activeLifestyleCrisisId == null) {
        final triggeredLifestyle = CrisisData.pickTriggeredCrisis(
          luxuryAssets: _luxuryAssets,
          relationships: _relationships,
          totalPrestige: _calculateTotalPrestige(),
          seenIds: _seenLifestyleCrisisIds,
          random: _lifestyleRandom,
        );
        if (triggeredLifestyle != null) {
          _activeLifestyleCrisisId = triggeredLifestyle.id;
          _latestTabloidHeadline =
              'SON DAKİKA MAGAZİN: "${triggeredLifestyle.title}" dosyası Kriz Masasına düştü!';
          _recordEvent(
            category: EventLogCategory.lifestyle,
            title: 'Cemiyet Krizi: ${triggeredLifestyle.title}',
            detail:
                'Kriz ekranında yeni bir magazin/cemiyet dosyası acil karar bekliyor.',
          );
          extraMessage += ' [CEMİYET KRİZİ: ${triggeredLifestyle.title}]';
        }
      }

      if (rivalMove.isHostileAction) {
        _rivalHostileMovesCount++;
        _recordEvent(
          category: EventLogCategory.rival,
          title: '${rivalMove.familyName}: ${rivalMove.title}',
          detail: rivalMove.description,
        );
      }
      // Gölge Hat şifreli mesaj kutusuna bu hafta için 1-2 atmosferik mesaj düşür
      final incomingMessages = ShadowMessageGenerator.generateForWeek(
        week: nextWeek,
        random: _lifestyleRandom,
        isRivalHostile: rivalMove.isHostileAction,
        hasActiveRelationships: _relationships.any((r) => r.isDating),
      );
      if (incomingMessages.isNotEmpty) {
        _shadowMessages = [...incomingMessages, ..._shadowMessages]
            .take(20)
            .toList();
      }

      _refreshAchievements();
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _rivalAiService.saveLastMove(rivalMove);
    _persistState();
    if (net > 0) {
      FloatingFeedbackOverlay.show(
        context,
        text: '+${MoneyFormatter.format(net)}',
        color: const Color(0xFF4ADE80),
        icon: Icons.trending_up_rounded,
      );
    } else if (net < 0) {
      FloatingFeedbackOverlay.show(
        context,
        text: '-${MoneyFormatter.format(-net)}',
        color: const Color(0xFFFF4D4F),
        icon: Icons.trending_down_rounded,
      );
    }
    if (didCycleChange) {
      FloatingFeedbackOverlay.show(
        context,
        text: 'YENİ DÖNEM: ${newCycle.shortTag}!',
        color: newCycle.color,
        icon: newCycle.icon,
      );
    }
    if (rivalMove.isHostileAction) {
      _soundService.playAlert();
      FloatingFeedbackOverlay.show(
        context,
        text: '${rivalMove.familyName.toUpperCase()}: ${rivalMove.title}',
        color: const Color(0xFFC084FC),
        icon: Icons.visibility_rounded,
      );
    } else {
      _soundService.playMessageReceived();
    }
    _showToast('Hafta $_week.$extraMessage');
  }

  Future<void> _requestNextTurnWithReport() async {
    final nextWeek = _week + 1;
    final baseIncome = _calculateBasePropertyIncome();
    final activeSynergies = _synergyService.evaluateActiveSynergies(_regions);
    final synergyBonus = activeSynergies.fold<double>(
      0.0,
      (sum, item) => sum + item.bonusIncome,
    );
    final totalIncome = baseIncome + synergyBonus;
    final upkeepExcludingSecurity = _calculateUpkeepExcludingSecurity();
    final securitySalaries = _calculateSecuritySalaries();
    final hiredSecurityCount = _securityUnits.where((u) => u.isHired).length;
    final hasBodyguard = _isSecurityHired(SecurityCatalog.bodyguardId);
    final laundering = _previewWeeklyLaundering();
    final silentCount = _countSilentProperties();
    final silentRadarDrop = _calculateSilentRadarReduction();
    final activeCrisis = _currentCrisisCard;

    // Aynı hafta için pencere kapatılıp tekrar açılsa da rakip hamlesi sabit kalır.
    if (_pendingRivalMove == null || _pendingRivalMove!.week != nextWeek) {
      _pendingRivalMove = _rivalAiService.generateWeeklyMove(
        targetWeek: nextWeek,
        playerShadowNetwork: _shadowNetwork,
        expectedWeeklyIncome: totalIncome,
        assets: _assets,
        gameMode: _gameMode,
        isSuppressed: nextWeek <= _rivalSuppressedUntilWeek,
        isTruceActive: nextWeek <= _rivalTruceUntilWeek,
      );
    }

    int ownedPropsCount = 0;
    int upgradedPropsCount = 0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) {
          ownedPropsCount++;
          if (p.level > 1) upgradedPropsCount++;
        }
      }
    }

    AssetModel topAsset = _assets.first;
    AssetModel bottomAsset = _assets.first;
    double portfolioValue = 0.0;
    for (final a in _assets) {
      portfolioValue += a.ownedQuantity * a.currentPrice;
      if (a.changePercent > topAsset.changePercent) topAsset = a;
      if (a.changePercent < bottomAsset.changePercent) bottomAsset = a;
    }

    final latestEventHeadline =
        _eventLogs.isNotEmpty && _eventLogs.first.week == _week
            ? _eventLogs.first.title
            : null;

    final newspaperData = NewspaperReportData(
      currentWeek: _week,
      nextWeek: nextWeek,
      expectedIncome: baseIncome,
      synergyBonusIncome: synergyBonus,
      activeSynergies: activeSynergies,
      expectedUpkeepExcludingSecurity: upkeepExcludingSecurity,
      securitySalaries: securitySalaries,
      hiredSecurityCount: hiredSecurityCount,
      hasBodyguardProtection: hasBodyguard,
      expectedLoanInstallment: _activeLoan?.nextPayment ?? 0.0,
      activeLoanTitle: _activeLoan?.title,
      dirtyCashBeforeLaunder: _dirtyCash,
      launderedGross: laundering.gross,
      launderedNet: laundering.net,
      launderingCommission: laundering.commission,
      economicCycle: _currentCycle,
      silentPropertiesCount: silentCount,
      silentRadarReduction: silentRadarDrop,
      currentBalance: _balance,
      currentRadar: _radar,
      currentShadowNetwork: _shadowNetwork,
      ownedPropertiesCount: ownedPropsCount,
      upgradedPropertiesCount: upgradedPropsCount,
      activeCrisisSource: activeCrisis.source,
      activeCrisisTitle: activeCrisis.title,
      isAuditNextWeek: nextWeek % 4 == 0,
      auditRequiredNetwork: (nextWeek / 40.0).clamp(0.15, 0.75),
      topAssetName: topAsset.name,
      topAssetChangePercent: topAsset.changePercent,
      bottomAssetName: bottomAsset.name,
      bottomAssetChangePercent: bottomAsset.changePercent,
      totalPortfolioValue: portfolioValue,
      rivalMove: _pendingRivalMove!,
      latestTabloidHeadline: _latestTabloidHeadline,
      partyReportTitle: _lastPartyWeek == _week ? _lastPartyTitle : null,
      partyReportDetail: _lastPartyWeek == _week ? _lastPartyDetail : null,
      latestStoryOrEventHeadline: latestEventHeadline,
    );

    _soundService.playWeekTransition();
    await WeekTransitionOverlay.play(
      context,
      nextWeek: nextWeek,
      hasRivalActivity: _pendingRivalMove!.isHostileAction,
    );
    if (!mounted) return;

    final confirmed = await NewspaperDialog.show(context, newspaperData);
    if (confirmed && mounted) {
      _nextTurn(preRolledRivalMove: _pendingRivalMove);
    }
  }

  void _buyProperty(RegionModel region, PropertyModel prop) {
    if (prop.isOwned) return;
    if (_balance < prop.price) {
      _showToast('Yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;
    final hadSynergyBefore =
        _synergyService.activeSynergyForRegion(region) != null;
    setState(() {
      _balance -= prop.price;
      prop.isOwned = true;
      prop.level = 1;
      prop.isSilent = false;
      _radar = (_radar + _scaledRadarDelta(prop.radarImpact)).clamp(0.0, 1.0);
      _shadowNetwork = (_shadowNetwork + prop.networkGain).clamp(0.0, 1.0);
      _inflation = (_inflation + prop.inflationImpact).clamp(0.0, 1.0);
      _recordEvent(
        category: EventLogCategory.property,
        title: '${prop.title} Satın Alındı',
        detail: '${region.name} • -${MoneyFormatter.format(prop.price)}',
      );
      _refreshAchievements();
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _persistState();
    final activatedSynergy = _synergyService.activeSynergyForRegion(region);
    if (!hadSynergyBefore && activatedSynergy != null) {
      _soundService.playReward();
      FloatingFeedbackOverlay.show(
        context,
        text:
            'SİNERJİ: ${activatedSynergy.synergy.title} (+%${activatedSynergy.synergy.bonusPercent})',
        color: const Color(0xFFD4AF37),
        icon: Icons.auto_awesome_rounded,
      );
    } else {
      _soundService.playPurchaseOrCash();
    }
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.format(prop.price)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.domain_add_rounded,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '+Ağ %${(prop.networkGain * 100).round()}',
      color: const Color(0xFFD4AF37),
      icon: Icons.hub_rounded,
    );
    _showToast('${prop.title} satın alındı: -${MoneyFormatter.format(prop.price)}');
  }

  void _togglePropertySilent(RegionModel region, PropertyModel prop) {
    if (!prop.isOwned) return;
    final hadSynergyBefore =
        _synergyService.activeSynergyForRegion(region) != null;

    setState(() {
      prop.isSilent = !prop.isSilent;
      _recordEvent(
        category: EventLogCategory.silent,
        title: prop.isSilent
            ? '${prop.title} Paravan Modunda'
            : '${prop.title} Aktifleştirildi',
        detail: prop.isSilent
            ? 'Gelir %0 • Haftalık Radar -%3'
            : 'Haftalık gelir akışı (+${MoneyFormatter.format(prop.weeklyIncome)}/hf) yeniden başladı.',
      );
      _syncRankAndRegions();
    });
    _persistState();

    if (prop.isSilent) {
      _soundService.playClick();
      FloatingFeedbackOverlay.show(
        context,
        text: 'PARAVAN MODU: Radar -%3/hf',
        color: const Color(0xFF7DD3FC),
        icon: Icons.visibility_off_rounded,
      );
      _showToast(
        '${prop.title} paravan moduna alındı (Gelir %0, Radar -%3/hf).',
      );
    } else {
      final activatedSynergy = _synergyService.activeSynergyForRegion(region);
      if (!hadSynergyBefore && activatedSynergy != null) {
        _soundService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text:
              'SİNERJİ AKTİF: ${activatedSynergy.synergy.title} (+%${activatedSynergy.synergy.bonusPercent})',
          color: const Color(0xFFD4AF37),
          icon: Icons.auto_awesome_rounded,
        );
      } else {
        _soundService.playClick();
      }
      FloatingFeedbackOverlay.show(
        context,
        text: 'AKTİF: +${MoneyFormatter.format(prop.weeklyIncome)}/hf',
        color: const Color(0xFF4ADE80),
        icon: Icons.play_arrow_rounded,
      );
      _showToast('${prop.title} tekrar aktifleştirildi.');
    }
  }

  void _upgradeProperty(RegionModel region, PropertyModel prop) {
    if (!prop.canUpgrade) return;
    final cost = prop.upgradeCost *
        _perkService.propertyUpgradeCostMultiplier(_activePerks);
    if (_balance < cost) {
      _showToast('Yükseltme için yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;

    final networkBonus = prop.upgradeNetworkGain;
    final radarDelta = prop.upgradeRadarImpact;
    final inflationDelta = prop.upgradeInflationImpact;

    setState(() {
      _balance -= cost;
      prop.level = (prop.level + 1).clamp(1, PropertyModel.maxLevel);
      _shadowNetwork = (_shadowNetwork + networkBonus).clamp(0.0, 1.0);
      _radar = (_radar + _scaledRadarDelta(radarDelta)).clamp(0.0, 1.0);
      _inflation = (_inflation + inflationDelta).clamp(0.0, 1.0);
      _recordEvent(
        category: EventLogCategory.upgrade,
        title: '${prop.title} Sv.${prop.level} Oldu',
        detail:
            'Maliyet: -${MoneyFormatter.format(cost)} • Yeni gelir: +${MoneyFormatter.format(prop.weeklyIncome)}/hf',
      );
      _refreshAchievements();
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _persistState();
    _soundService.playUpgrade();
    FloatingFeedbackOverlay.show(
      context,
      text: 'Sv.${prop.level}! (+${MoneyFormatter.format(prop.weeklyIncome)}/hf)',
      color: prop.isMaxLevel
          ? const Color(0xFF4ADE80)
          : const Color(0xFF38BDF8),
      icon: Icons.auto_awesome_rounded,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.format(cost)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.arrow_circle_up_rounded,
    );
    _showToast(
      '${prop.title} Sv.${prop.level} oldu! Yeni gelir: +${MoneyFormatter.format(prop.weeklyIncome)}/hf',
    );
  }

  void _buyAsset(AssetModel asset, int qty, bool isBlackMarket) {
    final unitPrice = isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final totalCost = unitPrice * qty;
    if (_balance < totalCost) {
      _showToast('Yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;
    setState(() {
      _balance -= totalCost;
      asset.recordPurchase(qty, unitPrice);
      _economyEngine.applyBuyPressure(asset, isBlackMarket ? 0.02 * qty : 0.015 * qty);
      if (!isBlackMarket) {
        _radar = (_radar + _scaledRadarDelta(0.012 * qty)).clamp(0.0, 1.0);
      } else {
        _shadowNetwork = (_shadowNetwork + 0.004 * qty).clamp(0.0, 1.0);
      }
      _inflation = (_inflation + 0.004 * qty).clamp(0.0, 1.0);
      if (asset.id == 'gold_kg' || asset.id == 'gold_gr') {
        _achievementState = _achievementState.copyWith(hasBoughtGold: true);
      }
      _refreshAchievements();
      _checkEndConditions();
    });
    _persistState();
    _soundService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.formatTl(totalCost)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.shopping_bag_outlined,
    );
    _showToast(
      '$qty ${asset.unit} ${asset.name} alındı (${isBlackMarket ? "Kara Borsa" : "Resmi"}): -${MoneyFormatter.formatTl(totalCost)}',
    );
  }

  void _sellAsset(AssetModel asset, int qty, bool isBlackMarket) {
    if (qty <= 0 || asset.ownedQuantity < qty) return;
    if (!_consumeActionPoint()) return;
    final unitPrice = isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final perkSellMult = _perkService.marketSellMultiplier(_activePerks);
    final cycleBlackMarketMult =
        isBlackMarket ? _currentCycle.blackMarketSellMultiplier : 1.0;
    final totalGain = unitPrice * qty * perkSellMult * cycleBlackMarketMult;
    final hasBonus = (perkSellMult * cycleBlackMarketMult) > 1.0;
    setState(() {
      if (isBlackMarket) {
        _dirtyCash += totalGain;
      } else {
        _balance += totalGain;
      }
      asset.recordSale(qty);
    });
    _persistState();
    _soundService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: isBlackMarket
          ? '+${MoneyFormatter.formatTl(totalGain)} (İzli)'
          : (hasBonus
              ? '+${MoneyFormatter.formatTl(totalGain)} (+%5)'
              : '+${MoneyFormatter.formatTl(totalGain)}'),
      color: isBlackMarket ? const Color(0xFFFB923C) : const Color(0xFF4ADE80),
      icon: isBlackMarket
          ? Icons.local_fire_department_rounded
          : Icons.monetization_on_outlined,
    );
    _showToast(
      isBlackMarket
          ? '$qty ${asset.unit} ${asset.name} Kara Borsa\'da satıldı: +${MoneyFormatter.formatTl(totalGain)} İzli Para (Aktif mülklerinle otomatik aklanır).'
          : '$qty ${asset.unit} ${asset.name} satıldı: +${MoneyFormatter.formatTl(totalGain)}${hasBonus ? " (Karanlık Tüccar +%5)" : ""}',
    );
  }

  void _handleCrisisChoice(
    CrisisChoice choice, {
    ContactModel? helperContact,
    bool usedIntelFile = false,
  }) {
    if (usedIntelFile && _intelFiles <= 0) {
      _showToast('Elde Şantaj Dosyası bulunmuyor!');
      return;
    }

    final penaltyMult = _gameMode.crisisPenaltyMultiplier;
    final effectiveBalanceDelta = usedIntelFile
        ? 0.0
        : (choice.balanceDelta < 0
            ? choice.balanceDelta * penaltyMult
            : choice.balanceDelta);
    if (_balance + effectiveBalanceDelta < 0) {
      _showToast('Bu hamle için yetersiz bakiye!');
      return;
    }
    final effectiveRadarDelta =
        usedIntelFile ? 0.0 : _scaledRadarDelta(choice.radarDelta);
    final effectiveLoyaltyDelta = usedIntelFile
        ? 0.0
        : (choice.loyaltyDelta < 0
            ? choice.loyaltyDelta * penaltyMult
            : choice.loyaltyDelta);

    final activeCard = _currentCrisisCard;
    final wasLifestyleCrisis = CrisisData.isLifestyleCrisis(activeCard.id);
    final isCleanClosure = usedIntelFile ||
        helperContact != null ||
        (effectiveRadarDelta <= 0 && effectiveLoyaltyDelta >= 0);
    final outcomeLabel = usedIntelFile
        ? 'ŞANTAJLA KAPATILDI'
        : (helperContact != null
            ? 'BAĞLANTI ÇÖZDÜ'
            : (isCleanClosure ? 'DOSYA KAPATILDI' : 'HASAR ALINDI'));

    setState(() {
      if (usedIntelFile) {
        _intelFiles = (_intelFiles - 1).clamp(0, 999);
      } else {
        _balance += effectiveBalanceDelta;
        _radar = (_radar + effectiveRadarDelta).clamp(0.0, 1.0);
        _inflation = (_inflation + choice.inflationDelta).clamp(0.0, 1.0);
        _shadowNetwork = (_shadowNetwork + choice.networkDelta).clamp(0.0, 1.0);
        _loyalty = (_loyalty + effectiveLoyaltyDelta).clamp(0.0, 1.0);
        if (helperContact != null) {
          helperContact.loyalty =
              (helperContact.loyalty - 10.0).clamp(0.0, 100.0);
        }
      }
      _resolvedCrisesCount++;
      _resolvedCrises = [
        ResolvedCrisisRecord(
          week: _week,
          title: activeCard.title,
          source: activeCard.source,
          stampText: choice.stampText,
          outcomeLabel: outcomeLabel,
          resultMessage: choice.resultMessage,
          isCleanClosure: isCleanClosure,
        ),
        ..._resolvedCrises,
      ].take(5).toList();
      if (wasLifestyleCrisis) {
        _seenLifestyleCrisisIds = {
          ..._seenLifestyleCrisisIds,
          activeCard.id,
        };
        _activeLifestyleCrisisId = null;
        _latestTabloidHeadline =
            'MAGAZİN GELİŞMESİ: "${activeCard.title}" dosyası $outcomeLabel ile sonuçlandı.';
      } else {
        _crisisIndex = (_crisisIndex + 1) % initialCrisisDeck.length;
      }
      _recordEvent(
        category: wasLifestyleCrisis
            ? EventLogCategory.lifestyle
            : EventLogCategory.crisis,
        title: '[${choice.stampText}] ${activeCard.title}',
        detail: usedIntelFile
            ? 'Şantaj Dosyası kullanıldı — Para ve Radar cezası olmadan dosya kapatıldı.'
            : '$outcomeLabel • ${choice.resultMessage}',
      );
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _soundService.playCrisisClosed(isCleanClosure: isCleanClosure);
    FloatingFeedbackOverlay.show(
      context,
      text: usedIntelFile ? 'ŞANTAJLA KAPATILDI (-1 Dosya)' : outcomeLabel,
      color: usedIntelFile
          ? const Color(0xFFD4AF37)
          : (helperContact != null
              ? const Color(0xFF38BDF8)
              : (isCleanClosure
                  ? const Color(0xFF4ADE80)
                  : const Color(0xFFFF4D4F))),
      icon: usedIntelFile
          ? Icons.folder_special_rounded
          : (isCleanClosure
              ? Icons.verified_rounded
              : Icons.warning_amber_rounded),
    );
    if (effectiveBalanceDelta != 0) {
      final isGain = effectiveBalanceDelta > 0;
      FloatingFeedbackOverlay.show(
        context,
        text:
            '${isGain ? '+' : '-'}${MoneyFormatter.format(effectiveBalanceDelta.abs())}',
        color: isGain ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F),
        icon: Icons.gavel_rounded,
      );
    }
    if (!_isGameOver) {
      _nextTurn();
    } else {
      _persistState();
    }
    _showToast('[${choice.stampText}] ${choice.resultMessage}');
  }

  void _recruitContact(ContactModel contact) {
    if (contact.isRecruited) return;
    if (_balance < contact.bribeCost) {
      _showToast('Yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;
    setState(() {
      _balance -= contact.bribeCost;
      contact.isRecruited = true;
      contact.loyalty = ContactModel.defaultLoyalty;
      _radar = (_radar + contact.radarImpact).clamp(0.0, 1.0);
      _shadowNetwork = (_shadowNetwork + contact.networkGain).clamp(0.0, 1.0);
      _refreshAchievements();
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _persistState();
    _soundService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.format(contact.bribeCost)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.handshake_outlined,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '+Ağ %${(contact.networkGain * 100).round()}',
      color: const Color(0xFFD4AF37),
      icon: Icons.groups_rounded,
    );
    final actionText = contact.layer == ContactLayer.boss ? 'devralındı' : 'ağa bağlandı';
    _showToast('${contact.name} $actionText!');
  }

  void _payContactHushMoney(ContactModel contact) {
    if (!contact.isRecruited || contact.loyalty >= 99.5) return;
    final cost = contact.hushMoneyCost;
    if (_balance < cost) {
      _showToast('Sus payı için yetersiz bakiye!');
      return;
    }

    setState(() {
      _balance -= cost;
      contact.loyalty = (contact.loyalty + 28.0).clamp(0.0, 100.0);
      _loyalty = (_loyalty + 0.02).clamp(0.0, 1.0);
    });
    _persistState();
    _soundService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.format(cost)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.payments_outlined,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '${contact.name}: Sadakat %${contact.loyalty.round()}',
      color: const Color(0xFF4ADE80),
      icon: Icons.verified_user_outlined,
    );
    _showToast(
      '${contact.name} sus payını aldı (Sadakat: %${contact.loyalty.round()}).',
    );
  }

  void _useContactSpecialAction(ContactModel contact) {
    if (!contact.isRecruited) return;
    if (!contact.canUseWeeklyAction(_week)) {
      _showToast('${contact.name} bu hafta özel eylemini zaten kullandı.');
      return;
    }
    if (!_consumeActionPoint()) return;

    final action = _contactActionService.actionForContact(contact);
    String floatingText = '';
    String toastMessage = '';

    setState(() {
      contact.lastActionWeek = _week;

      switch (action.type) {
        case ContactSpecialActionType.reduceRadar:
          _radar = (_radar - action.radarReduction).clamp(0.0, 1.0);
          final pct = (action.radarReduction * 100).round();
          floatingText = '${contact.name}: Radar -%$pct';
          toastMessage =
              '${contact.name} dosyaları temizledi: Devlet Radarı -%$pct.';
          break;

        case ContactSpecialActionType.marketTip:
          final targetAsset = _assets[(_week + contact.id.length) % _assets.length];
          final discountPct = (action.marketDiscountRate * 100).round();
          targetAsset.currentPrice = (targetAsset.currentPrice *
                  (1.0 - action.marketDiscountRate))
              .clamp(targetAsset.basePrice * 0.4, targetAsset.basePrice * 2.5);
          targetAsset.syncLatestPricePoint(targetAsset.currentPrice);
          floatingText = 'TÜYO: ${targetAsset.name} -%$discountPct';
          toastMessage =
              '${contact.name} tüyosu: ${targetAsset.name} fiyatı %$discountPct düştü (${MoneyFormatter.formatTl(targetAsset.currentPrice)}).';
          break;

        case ContactSpecialActionType.intelGain:
          _intelFiles++;
          _shadowNetwork =
              (_shadowNetwork + action.networkBonus).clamp(0.0, 1.0);
          if (action.radarReduction > 0) {
            _radar = (_radar - action.radarReduction).clamp(0.0, 1.0);
          }
          final netPct = (action.networkBonus * 100).round();
          final radPct = (action.radarReduction * 100).round();
          floatingText = radPct > 0
              ? '+1 Şantaj Dosyası • +Ağ %$netPct'
              : '+1 Şantaj Dosyası • +Ağ %$netPct';
          toastMessage = radPct > 0
              ? '${contact.name} brifingi: +1 Şantaj Dosyası, Ağ +%$netPct, Radar -%$radPct.'
              : '${contact.name} gizli dosya getirdi: +1 Şantaj Dosyası, Ağ +%$netPct.';
          break;
      }

      _refreshAchievements();
      _syncRankAndRegions();
      _checkEndConditions();
    });

    _persistState();
    _soundService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: floatingText,
      color: action.accentColor,
      icon: action.icon,
    );
    _showToast(toastMessage);
  }

  void _toggleSecurityUnit(SecurityUnitModel unit) {
    final willHire = !unit.isHired;
    setState(() {
      unit.isHired = willHire;
      _recordEvent(
        category: EventLogCategory.silent,
        title: willHire
            ? 'Güvenlik Kiralandı: ${unit.name}'
            : 'Güvenlik İptal Edildi: ${unit.name}',
        detail: willHire
            ? 'Haftalık maaş: ${MoneyFormatter.formatTl(unit.weeklySalary)}/hf • ${unit.perkSummary}'
            : 'Haftalık maaş giderinden düşüldü.',
      );
    });
    _persistState();
    if (willHire) {
      _soundService.playReward();
    } else {
      _soundService.playClick();
    }
    FloatingFeedbackOverlay.show(
      context,
      text: willHire
          ? 'GÜVENLİK AKTİF: ${unit.name}'
          : 'İPTAL EDİLDİ: ${unit.name}',
      color: willHire ? unit.accentColor : Colors.white70,
      icon: unit.icon,
    );
    _showToast(
      willHire
          ? '${unit.name} kiralandı (${MoneyFormatter.formatTl(unit.weeklySalary)}/hf).'
          : '${unit.name} sözleşmesi iptal edildi.',
    );
  }

  void _runSecurityScan(ContactModel contact) {
    if (!contact.isRecruited || !contact.isLowLoyalty) return;
    final cost = contact.securityScanCost;
    if (_balance < cost) {
      _showToast('Güvenlik taraması için yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;

    setState(() {
      _balance -= cost;
      contact.loyalty = 85.0;
      _loyalty = (_loyalty + 0.03).clamp(0.0, 1.0);
      _radar = (_radar - 0.02).clamp(0.0, 1.0);
      _recordEvent(
        category: EventLogCategory.silent,
        title: 'Güvenlik Taraması: ${contact.name}',
        detail:
            'Köstebek riski temizlendi; sadakat %85 seviyesine çıktı ve Radar -%2 düştü.',
      );
    });
    _persistState();
    _soundService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: 'TARAMA TEMİZ: ${contact.name} (%85)',
      color: const Color(0xFF2DD4BF),
      icon: Icons.radar_rounded,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.formatTl(cost)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.payments_outlined,
    );
    _showToast(
      '${contact.name} güvenlik taramasından geçti: İhanet riski sıfırlandı (%85).',
    );
  }

  Future<void> _openPartyDialog() async {
    if (!_canHostParty) {
      _showToast('Özel davet vermek için en az 1 Lüks Ev veya Yat almalısın!');
      return;
    }
    if (_partyUsedThisWeek) {
      _showToast('Bu hafta özel davet / parti hakkını zaten kullandın.');
      return;
    }

    final recruitedCount = _contacts.where((c) => c.isRecruited).length;
    final activeRelCount = _relationships.where((r) => r.isDating).length;
    final selectedSpec = await PartyEventDialog.show(
      context,
      currentBalance: _balance,
      actionPoints: _actionPoints,
      ownsHouse: _ownsAnyHouse,
      ownsYacht: _ownsAnyYacht,
      recruitedContactsCount: recruitedCount,
      activeRelationshipsCount: activeRelCount,
      radarGainMultiplier:
          _gameMode.radarGainMultiplier * _currentCycle.radarGainMultiplier,
    );
    if (selectedSpec == null || !mounted) return;
    _hostParty(selectedSpec);
  }

  void _hostParty(PartyEventSpec spec) {
    if (!_canHostParty || _partyUsedThisWeek) return;
    if (_balance < spec.cost) {
      _showToast('Davet masrafı için yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;

    final radarDelta = _scaledRadarDelta(spec.radarRisk);
    final radarPct = (radarDelta * 100).round();
    final detail =
        'Maliyet: 1 AP & -${MoneyFormatter.formatTl(spec.cost)} • Prestij +${spec.prestigeGain} P • Ağ Sadakati +%${spec.contactLoyaltyGain.round()} • İlişki İlgisi +%${spec.relationshipAffectionGain.round()} • Radar +%$radarPct';
    String? triggeredCrisisTitle;

    setState(() {
      _balance -= spec.cost;
      _lastPartyWeek = _week;
      _bonusPrestige += spec.prestigeGain;
      _loyalty = (_loyalty + spec.globalLoyaltyGain).clamp(0.0, 1.0);
      _radar = (_radar + radarDelta).clamp(0.0, 1.0);

      for (final c in _contacts) {
        if (c.isRecruited) {
          c.loyalty =
              (c.loyalty + spec.contactLoyaltyGain).clamp(0.0, 100.0);
        }
      }
      for (final r in _relationships) {
        if (r.isDating) {
          r.relationshipLevel =
              (r.relationshipLevel + spec.relationshipAffectionGain.round())
                  .clamp(0, 100);
          r.weeksNeglected = 0;
          r.lastInteractionWeek = _week;
        }
      }

      _lastPartyTitle = spec.title;
      _lastPartyDetail = detail;
      _latestTabloidHeadline = spec.tabloidHeadline;
      _recordEvent(
        category: EventLogCategory.lifestyle,
        title: spec.title,
        detail: detail,
      );

      // Görkemli partiler düşük ihtimalle anında bir magazin/cemiyet krizini tetikleyebilir
      if (_activeLifestyleCrisisId == null) {
        final triggered = CrisisData.pickTriggeredCrisis(
          luxuryAssets: _luxuryAssets,
          relationships: _relationships,
          totalPrestige: _calculateTotalPrestige(),
          seenIds: _seenLifestyleCrisisIds,
          random: _lifestyleRandom,
          triggerChance: 0.32,
        );
        if (triggered != null) {
          _activeLifestyleCrisisId = triggered.id;
          triggeredCrisisTitle = triggered.title;
          _recordEvent(
            category: EventLogCategory.lifestyle,
            title: 'Davet Sonrası Kriz: ${triggered.title}',
            detail: 'Kriz Masasında yeni bir cemiyet dosyası açıldı.',
          );
        }
      }
      _checkEndConditions();
    });

    _persistState();
    _soundService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${spec.prestigeGain} PRESTİJ • ${spec.title.toUpperCase()}!',
      color: const Color(0xFFF472B6),
      icon: Icons.celebration_rounded,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.formatTl(spec.cost)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.payments_outlined,
    );
    _showToast(
      triggeredCrisisTitle != null
          ? '${spec.title} düzenlendi! DİKKAT: Kriz Masasına "$triggeredCrisisTitle" düştü.'
          : '${spec.title} düzenlendi! +${spec.prestigeGain} Prestij, Ağ Sadakati ve İlişkiler yükseldi.',
    );
    _scheduleStoryChapterCheck();
  }

  void _buyLuxuryAsset(LuxuryAssetModel asset) {
    if (!asset.canBuyMore) return;
    if (_balance < asset.buyPrice) {
      _showToast('Bu lüks varlık için yetersiz bakiye!');
      return;
    }

    final radarDelta = _scaledRadarDelta(asset.radarImpact);
    setState(() {
      _balance -= asset.buyPrice;
      asset.ownedCount++;
      _radar = (_radar + radarDelta).clamp(0.0, 1.0);
      _latestTabloidHeadline =
          'CEMİYET GÜNDEMİ: Gizemli iş insanı "${asset.name}" satın aldı (+${asset.prestigePoints} Prestij)!';
      _recordEvent(
        category: EventLogCategory.lifestyle,
        title: 'Lüks Alım: ${asset.name}',
        detail:
            '-${MoneyFormatter.formatTl(asset.buyPrice)} • +${asset.prestigePoints} Prestij • Radar +%${(radarDelta * 100).round()}',
      );
      _checkEndConditions();
    });
    _persistState();
    _soundService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${asset.prestigeBonus} PRESTİJ!',
      color: const Color(0xFFD4AF37),
      icon: asset.categoryType.icon,
    );
    FloatingFeedbackOverlay.show(
      context,
      text: '-${MoneyFormatter.formatTl(asset.buyPrice)}',
      color: const Color(0xFFFF4D4F),
      icon: Icons.payments_outlined,
    );
    _showToast('${asset.name} satın alındı (+${asset.prestigePoints} Prestij)!');
    _scheduleStoryChapterCheck();
  }

  void _sellLuxuryAsset(LuxuryAssetModel asset) {
    if (!asset.isOwned) return;

    setState(() {
      asset.ownedCount = (asset.ownedCount - 1).clamp(0, 999);
      _balance += asset.sellPrice;
      _recordEvent(
        category: EventLogCategory.lifestyle,
        title: 'Lüks Satış: ${asset.name}',
        detail:
            '+${MoneyFormatter.formatTl(asset.sellPrice)} nakde çevrildi.',
      );
    });
    _persistState();
    _soundService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.formatTl(asset.sellPrice)}',
      color: const Color(0xFF4ADE80),
      icon: Icons.monetization_on_outlined,
    );
    _showToast('${asset.name} satıldı: +${MoneyFormatter.formatTl(asset.sellPrice)}');
  }

  void _startDating(RelationshipModel person) {
    if (person.isDating) return;
    const cost = RelationshipModel.startDatingCost;
    if (_balance < cost) {
      _showToast('Tanışma daveti için yetersiz bakiye!');
      return;
    }

    setState(() {
      _balance -= cost;
      person.isDating = true;
      person.affection = 45.0;
      person.weeksNeglected = 0;
      person.lastInteractionWeek = _week;
      _latestTabloidHeadline =
          'CEMİYET KULİSİ: ${person.name} (${person.profession}) ile sürpriz bir yakınlaşma konuşuluyor!';
      _recordEvent(
        category: EventLogCategory.lifestyle,
        title: 'Yeni İlişki: ${person.name}',
        detail:
            '${person.profession} • Cemiyet dünyasında yeni bir hikâye başladı.',
      );
    });
    _persistState();
    _soundService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: 'İLİŞKİ BAŞLADI: ${person.name}',
      color: person.accentColor,
      icon: Icons.favorite_rounded,
    );
    _showToast('${person.name} ile ilişki başladı!');
  }

  void _interactRelationship(
    RelationshipModel person,
    RelationshipInteractionType type,
  ) {
    if (!person.isDating) return;

    switch (type) {
      case RelationshipInteractionType.dinner:
        const cost = RelationshipModel.dinnerCost;
        if (_balance < cost) {
          _showToast('Akşam yemeği için yetersiz bakiye!');
          return;
        }
        setState(() {
          _balance -= cost;
          person.relationshipLevel = (person.relationshipLevel + 14).clamp(0, 100);
          person.weeksNeglected = 0;
          person.lastInteractionWeek = _week;
          _latestTabloidHeadline =
              'MAGAZİN: ${person.name} ile Boğaz\'da baş başa akşam yemeği görüntülendi.';
        });
        _persistState();
        _soundService.playClick();
        FloatingFeedbackOverlay.show(
          context,
          text: '${person.name}: İlgi +14',
          color: const Color(0xFFF472B6),
          icon: Icons.restaurant_rounded,
        );
        _showToast('${person.name} ile akşam yemeği (Seviye: %${person.relationshipLevel}).');
        break;

      case RelationshipInteractionType.spendTimeAp:
        if (!_consumeActionPoint()) return;
        setState(() {
          person.relationshipLevel = (person.relationshipLevel + 18).clamp(0, 100);
          person.weeksNeglected = 0;
          person.lastInteractionWeek = _week;
          _latestTabloidHeadline =
              'CEMİYET KULİSİ: ${person.name} ile özel bir sanat sergisinde baş başa görüldün.';
        });
        _persistState();
        _soundService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: '${person.name}: İlgi +18 (1 AP)',
          color: const Color(0xFF38BDF8),
          icon: Icons.bolt_rounded,
        );
        _showToast('${person.name} ile vakit geçirdin (Seviye: %${person.relationshipLevel}).');
        break;

      case RelationshipInteractionType.yachtTrip:
        if (!_ownsAnyYacht) {
          _showToast('Yatta tatil için önce bir Yat satın almalısın!');
          return;
        }
        const cost = RelationshipModel.yachtTripCost;
        if (_balance < cost) {
          _showToast('Yatta tatil için yetersiz bakiye!');
          return;
        }
        setState(() {
          _balance -= cost;
          person.relationshipLevel = (person.relationshipLevel + 28).clamp(0, 100);
          person.weeksNeglected = 0;
          person.lastInteractionWeek = _week;
          _latestTabloidHeadline =
              'MAGAZİN MANŞETİ: ${person.name} ile Göcek koylarında lüks yat tatili!';
          _recordEvent(
            category: EventLogCategory.lifestyle,
            title: 'Yatta Tatil: ${person.name}',
            detail:
                'İlgi +28 arttı (Güncel: %${person.relationshipLevel}).',
          );
        });
        _persistState();
        _soundService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'YATTA TATİL: ${person.name} +28',
          color: const Color(0xFF2DD4BF),
          icon: Icons.sailing_rounded,
        );
        _showToast('${person.name} yatta tatile bayıldı (Seviye: %${person.relationshipLevel})!');
        break;

      case RelationshipInteractionType.giftJewelry:
        LuxuryAssetModel? jewelry;
        for (final item in _luxuryAssets) {
          if (item.categoryType == LuxuryCategory.jewelry && item.isOwned) {
            jewelry = item;
            break;
          }
        }
        if (jewelry == null) {
          _showToast('Hediye etmek için önce bir Mücevher satın almalısın!');
          return;
        }
        final giftedName = jewelry.name;
        setState(() {
          jewelry!.ownedCount = (jewelry.ownedCount - 1).clamp(0, 999);
          person.relationshipLevel = (person.relationshipLevel + 32).clamp(0, 100);
          person.weeksNeglected = 0;
          person.lastInteractionWeek = _week;
          _latestTabloidHeadline =
              'CEMİYET: ${person.name}, hediye edilen "$giftedName" ile davette göz kamaştırdı!';
          _recordEvent(
            category: EventLogCategory.lifestyle,
            title: 'Mücevher Hediyesi: ${person.name}',
            detail:
                '$giftedName hediye edildi • İlgi +32 (Güncel: %${person.relationshipLevel}).',
          );
        });
        _persistState();
        _soundService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'HEDİYE: ${person.name} +32!',
          color: const Color(0xFFD4AF37),
          icon: Icons.diamond_rounded,
        );
        _showToast('${person.name} hediyeni çok beğendi ($giftedName • Seviye: %${person.relationshipLevel})!');
        break;
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1F2430),
        duration: const Duration(seconds: 2),
        content: Text(msg, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isProfileLoaded) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0F14),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
        ),
      );
    }

    if (_profile == null) {
      return ProfileScreen(
        initialPhotoSlots: _photoSlots,
        selectedGameMode: _gameMode,
        onGameModeChanged: (mode) {
          setState(() => _initGame(mode: mode));
        },
        onPhotoSlotsChanged: _handlePhotoSlotsChanged,
        onSave: (profile) async {
          await _saveProfile(profile);
          _persistState();
        },
      );
    }

    if (_isGameOver) {
      return EndGameScreen(
        isVictory: _isVictory,
        title: _endTitle,
        description: _endDescription,
        stats: _buildEndGameStats(),
        onRestart: _startFreshGame,
      );
    }

    final counterOpReady = _lastCounterOpWeek < _week;
    final upgradeCostMult =
        _perkService.propertyUpgradeCostMultiplier(_activePerks);

    final screens = [
      MapScreen(
        regions: _regions,
        week: _week,
        radar: _radar,
        inflation: _inflation,
        currentNetwork: _shadowNetwork,
        upgradeCostMultiplier: upgradeCostMult,
        counterOpReady: counterOpReady,
        truceWeeksRemaining: _truceWeeksRemaining,
        latestRivalMove: _latestRivalMove,
        economicCycle: _currentCycle,
        latestTabloidHeadline: _latestTabloidHeadline,
        onBuyProperty: _buyProperty,
        onUpgradeProperty: _upgradeProperty,
        onTogglePropertySilent: _togglePropertySilent,
        onOpenRivalOps: _openRivalCounterOps,
      ),
      MarketScreen(
        assets: _assets,
        economicCycle: _currentCycle,
        cycleWeeksRemaining: _economyCycleService.weeksRemainingInCycle(_week),
        hasActiveLoan: _activeLoan != null,
        onBuy: _buyAsset,
        onSell: _sellAsset,
        onNextTurn: _requestNextTurnWithReport,
        onOpenBank: _openShadowBank,
      ),
      NetworkScreen(
        contacts: _contacts,
        securityUnits: _securityUnits,
        currentNetwork: _shadowNetwork,
        currentWeek: _week,
        intelFiles: _intelFiles,
        truceWeeksRemaining: _truceWeeksRemaining,
        counterOpReady: counterOpReady,
        onRecruit: _recruitContact,
        onPayHushMoney: _payContactHushMoney,
        onUseSpecialAction: _useContactSpecialAction,
        onSecurityScan: _runSecurityScan,
        onToggleSecurityUnit: _toggleSecurityUnit,
        onOpenRivalOps: _openRivalCounterOps,
      ),
      CrisisScreen(
        currentCard: _currentCrisisCard,
        cardNumber: _crisisIndex + 1,
        totalCards: initialCrisisDeck.length,
        gameMode: _gameMode,
        contacts: _contacts,
        resolvedCrises: _resolvedCrises,
        intelFiles: _intelFiles,
        isVip: _isVip,
        onEmergencyShield: _useEmergencyCrisisShield,
        onChoose: _handleCrisisChoice,
      ),
      ProfileScreen(
        initialProfile: _profile,
        initialPhotoSlots: _photoSlots,
        achievements: _achievements,
        currentRank: _currentRank,
        rankProgress: _rankProgress,
        activePerks: _activePerks,
        eventLogs: _eventLogs,
        completedStoryRecords: _completedStoryRecords,
        showEventLog: true,
        selectedGameMode: _gameMode,
        onStartNewGameWithMode: _startFreshGame,
        currentBalance: _balance,
        actionPoints: _actionPoints,
        totalPrestige: _calculateTotalPrestige(),
        luxuryAssets: _luxuryAssets,
        relationships: _relationships,
        ownsAnyYacht: _ownsAnyYacht,
        ownedJewelryCount: _ownedJewelryCount,
        canHostParty: _canHostParty,
        partyUsedThisWeek: _partyUsedThisWeek,
        onOpenPartyDialog: _openPartyDialog,
        onBuyLuxury: _buyLuxuryAsset,
        onSellLuxury: _sellLuxuryAsset,
        onStartDating: _startDating,
        onInteractRelationship: _interactRelationship,
        sfxEnabled: _sfxEnabled,
        musicEnabled: _musicEnabled,
        isVip: _isVip,
        onOpenVipStore: _openVipStore,
        isEditing: true,
        isEmbedded: true,
        onPhotoSlotsChanged: _handlePhotoSlotsChanged,
        onClaimAchievement: _claimAchievementReward,
        onSfxChanged: _handleSfxChanged,
        onMusicChanged: _handleMusicChanged,
        onSave: (updated) async {
          await _saveProfile(updated);
          _showToast('Profil güncellendi: ${updated.codename}');
        },
      ),
    ];

    int ownedPropertiesCount = 0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) ownedPropertiesCount++;
      }
    }
    final hasCoolingRelationship = _relationships.any(
      (r) => r.isDating && r.relationshipLevel < 30,
    );
    final hasUrgentCrisis = _activeLifestyleCrisisId != null || _radar >= 0.65;

    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _buildTopStatusPanel(),
                ActiveObjectiveBar(
                  hasUrgentCrisis: hasUrgentCrisis,
                  ownedPropertiesCount: ownedPropertiesCount,
                  hasCoolingRelationship: hasCoolingRelationship,
                  actionPoints: _actionPoints,
                  onNavigateTab: (tabIndex) {
                    if (tabIndex != _selectedIndex) {
                      _soundService.playClick();
                      setState(() => _selectedIndex = tabIndex);
                    }
                  },
                ),
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: screens[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: NavigationMenu(
            items: _navItems,
            selectedIndex: _selectedIndex,
            onItemSelected: (index) {
              if (index != _selectedIndex) {
                if (index == 3) {
                  _soundService.playAlert();
                } else {
                  _soundService.playClick();
                }
              }
              setState(() => _selectedIndex = index);
            },
          ),
        ),
        DangerVignetteOverlay(
          isHighRadar: _radar >= 0.70,
          isCrisisActive: _selectedIndex == 3,
        ),
      ],
    );
  }

  Widget _buildTopStatusPanel() {
    final income = _calculateWeeklyIncome();
    final upkeep = _calculateWeeklyUpkeep();
    final net = income - upkeep;
    final avatarIndex = (_profile?.avatarIndex ?? 0)
        .clamp(0, ProfileScreen.avatarIcons.length - 1);
    final avatarIcon = ProfileScreen.avatarIcons[avatarIndex];
    final avatarColor = ProfileScreen.avatarColors[avatarIndex];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: _isVip ? const Color(0xFF17161B) : const Color(0xFF141820),
        border: Border(
          bottom: BorderSide(
            color: _isVip
                ? const Color(0xFFD4AF37).withValues(alpha: 0.85)
                : const Color(0xFF262C3A),
            width: _isVip ? 1.5 : 1.0,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: _openEditProfile,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: avatarColor.withValues(alpha: 0.2),
                          backgroundImage: _topAvatarPhotoBytes != null
                              ? MemoryImage(_topAvatarPhotoBytes!)
                              : null,
                          child: _topAvatarPhotoBytes == null
                              ? Icon(avatarIcon, size: 14, color: avatarColor)
                              : null,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            (_profile?.codename ?? 'GÖLGE').toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 0.9,
                              color: avatarColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _currentRank.color.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _currentRank.color.withValues(alpha: 0.6),
                              width: 0.9,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _currentRank.icon,
                                size: 10,
                                color: _currentRank.color,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                _currentRank.title,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: _currentRank.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• HF $_week • AP $_actionPoints/$_maxActionPoints',
                          style: const TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 0.6,
                            color: Colors.white60,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_gameMode != GameMode.standard) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: _gameMode.accentColor
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _gameMode.accentColor
                                    .withValues(alpha: 0.6),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              _gameMode.shortTag,
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                color: _gameMode.accentColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Gölge Hat (Şifreli Mesaj Kutusu) İkonu + Okunmamış Kırmızı Rozet
                  InkWell(
                    onTap: _openShadowChat,
                    borderRadius: BorderRadius.circular(6),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E2326),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF2DD4BF).withValues(
                                alpha: _unreadMessagesCount > 0 ? 0.95 : 0.5,
                              ),
                              width: 0.9,
                            ),
                          ),
                          child: const Icon(
                            Icons.phone_locked_rounded,
                            size: 12,
                            color: Color(0xFF2DD4BF),
                          ),
                        ),
                        if (_unreadMessagesCount > 0)
                          Positioned(
                            top: -5,
                            right: -5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF4D4F),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF141820),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '$_unreadMessagesCount',
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: _openVipStore,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: _isVip
                            ? const LinearGradient(
                                colors: [Color(0xFFD4AF37), Color(0xFFF59E0B)],
                              )
                            : null,
                        color: _isVip
                            ? null
                            : const Color(0xFFD4AF37).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(
                            alpha: _isVip ? 1.0 : 0.65,
                          ),
                          width: 0.9,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.workspace_premium_rounded,
                            size: 10,
                            color: _isVip
                                ? Colors.black
                                : const Color(0xFFD4AF37),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'VIP',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: _isVip
                                  ? Colors.black
                                  : const Color(0xFFD4AF37),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_actionPoints == 0 && _lastAdApWeek < _week) ...[
                    const SizedBox(width: 5),
                    InkWell(
                      onTap: _claimRewardedActionPoint,
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E293B),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: const Color(0xFF38BDF8),
                            width: 0.9,
                          ),
                        ),
                        child: Text(
                          _isVip ? '+1 AP (VIP)' : '+1 AP (Video)',
                          style: const TextStyle(
                            fontSize: 8.5,
                            color: Color(0xFF7DD3FC),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: _requestNextTurnWithReport,
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _actionPoints == 0
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF1D3B2A),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'HAFTA ATLA >>',
                        style: TextStyle(
                          fontSize: 9,
                          color: _actionPoints == 0
                              ? Colors.black
                              : const Color(0xFF4ADE80),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    InkWell(
                      onTap: _openShadowBank,
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AnimatedBalanceText(
                            balance: _balance,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4ADE80),
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: (_activeLoan != null
                                      ? const Color(0xFFFF4D4F)
                                      : const Color(0xFFD4AF37))
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: (_activeLoan != null
                                        ? const Color(0xFFFF4D4F)
                                        : const Color(0xFFD4AF37))
                                    .withValues(alpha: 0.65),
                                width: 0.9,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.account_balance_rounded,
                                  size: 10,
                                  color: _activeLoan != null
                                      ? const Color(0xFFFF6B6B)
                                      : const Color(0xFFD4AF37),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  _activeLoan != null ? 'BORÇ' : 'BANKA',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                    color: _activeLoan != null
                                        ? const Color(0xFFFF6B6B)
                                        : const Color(0xFFD4AF37),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Tıklanabilir Gölge Coin Rozeti (💎 X Coin)
                    InkWell(
                      onTap: _openCoinStore,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E2133),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFF38BDF8)
                                .withValues(alpha: 0.78),
                            width: 0.9,
                          ),
                        ),
                        child: Text(
                          '💎 ${CoinStoreCatalog.formatCoins(_shadowCoins)} Coin',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 8.8,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF7DD3FC),
                          ),
                        ),
                      ),
                    ),
                    if (_dirtyCash > 0.01)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFB923C)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFFFB923C)
                                .withValues(alpha: 0.72),
                            width: 0.9,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              size: 10,
                              color: Color(0xFFFB923C),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'İzli: ${MoneyFormatter.formatTl(_dirtyCash)}',
                              style: const TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFDBA74),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: _currentCycle.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _currentCycle.color.withValues(alpha: 0.55),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _currentCycle.icon,
                          size: 10,
                          color: _currentCycle.color,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _currentCycle.shortTag,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: _currentCycle.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (income > 0 || upkeep > 0 || _activeLoan != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${(net - (_activeLoan?.nextPayment ?? 0.0)) >= 0 ? '+' : ''}${MoneyFormatter.formatTl(net - (_activeLoan?.nextPayment ?? 0.0))}/hf',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: (net - (_activeLoan?.nextPayment ?? 0.0)) >= 0
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFE74C3C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildMiniBar('RADAR', _radar, const Color(0xFFE74C3C))),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniBar('PİYASA', _inflation, const Color(0xFFF39C12))),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniBar('AĞ', _shadowNetwork, const Color(0xFFD4AF37))),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniBar('SADAKAT', _loyalty, const Color(0xFF3498DB))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, color: Colors.white60)),
            Text(
              '%${(value * 100).round()}',
              style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 5,
            backgroundColor: const Color(0xFF262C3A),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}