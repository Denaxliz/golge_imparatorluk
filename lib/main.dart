import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'core/services/ad_service.dart';
import 'core/utils/money_formatter.dart';
import 'data/crisis_data.dart';
import 'data/event_chains_seed.dart';
import 'data/news_flash_pool_seed.dart';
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
import 'models/advisor_dilemma_model.dart';
import 'models/advisor_model.dart';
import 'models/auction_item_model.dart';
import 'models/bank_models.dart';
import 'models/coin_package_model.dart';
import 'models/difficulty_model.dart';
import 'models/end_game_stats_model.dart';
import 'models/event_chain_model.dart';
import 'models/event_log_model.dart';
import 'models/game_mode_model.dart';
import 'models/legacy_model.dart';
import 'models/loan_model.dart';
import 'models/luxury_asset_model.dart';
import 'models/market_asset_model.dart';
import 'models/message_model.dart';
import 'models/municipality_model.dart';
import 'models/phone_contact_model.dart';
import 'models/player_origin_model.dart';
import 'models/police_model.dart';
import 'models/politics_model.dart';
import 'models/relationship_model.dart';
import 'models/reputation_models.dart';
import 'models/rival_move_model.dart';
import 'models/scenario_model.dart';
import 'models/security_model.dart';
import 'models/story_chapter_model.dart';
import 'models/tender_model.dart';
import 'services/achievement_service.dart';
import 'services/alignment_service.dart';
import 'services/audio_service.dart';
import 'services/auction_service.dart';
import 'services/contact_action_service.dart';
import 'services/content_pool_service.dart';
import 'services/economy_cycle_service.dart';
import 'services/event_log_service.dart';
import 'services/legacy_service.dart';
import 'services/localization_service.dart';
import 'services/monetization_service.dart';
import 'services/perk_service.dart';
import 'services/rank_service.dart';
import 'services/rival_ai_service.dart';
import 'services/save_backup_service.dart';
import 'services/story_service.dart';
import 'services/synergy_service.dart';
import 'services/weekly_simulation_service.dart';
import 'ui/screens/crisis_screen.dart';
import 'ui/screens/end_game_screen.dart';
import 'ui/screens/intro_story_screen.dart';
import 'ui/screens/map_screen.dart';
import 'ui/screens/market_screen.dart';
import 'ui/screens/network_screen.dart';
import 'ui/screens/lifestyle_tab_screen.dart';
import 'ui/screens/player_profile_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'widgets/active_objective_bar.dart';
import 'widgets/advisors_dialog.dart';
import 'widgets/animated_balance_text.dart';
import 'widgets/auction_dialog.dart';
import 'widgets/bank_dialog.dart';
import 'widgets/coin_store_dialog.dart';
import 'widgets/danger_vignette_overlay.dart';
import 'widgets/economy_charts_dialog.dart';
import 'data/cyprus_expansion_data.dart';
import 'data/lifestyle_items.dart';
import 'widgets/cashflow_sheet.dart';
import 'widgets/confirm_action_dialog.dart';
import 'widgets/confirm_dialog.dart';
import 'widgets/cyprus_expansion_dialog.dart';
import 'widgets/event_chain_dialog.dart';
import 'widgets/floating_feedback_overlay.dart';
import 'widgets/legacy_dialog.dart';
import 'widgets/market_ticker_bar.dart';
import 'widgets/navigation_menu.dart';
import 'widgets/newspaper_dialog.dart';
import 'widgets/onboarding_banner.dart';
import 'widgets/party_event_dialog.dart';
import 'widgets/perk_selection_dialog.dart';
import 'widgets/philanthropy_dialog.dart';
import 'widgets/politics_dialog.dart';
import 'widgets/prison_overlay.dart';
import 'widgets/rival_ops_dialog.dart';
import 'widgets/sabotage_dialog.dart';
import 'widgets/screen_impact_overlay.dart';
import 'widgets/shadow_phone_dialog.dart';
import 'widgets/share_card_dialog.dart';
import 'widgets/story_chapter_dialog.dart';
import 'widgets/advisor_dilemma_dialog.dart';
import 'widgets/atmosphere_tint_layer.dart';
import 'widgets/news_flash_dialog.dart';
import 'widgets/settings_bottom_sheet.dart';
import 'widgets/tactile_card.dart';
import 'widgets/tenders_dialog.dart';
import 'widgets/vip_store_dialog.dart';
import 'widgets/week_transition_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GolgeImparatorlukApp());
  unawaited(_initAdsSafely());
}

Future<void> _initAdsSafely() async {
  try {
    await AdService.instance.initialize();
  } catch (e) {
    debugPrint('AdService init error: $e');
  }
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
  ModeUnlockProgress _modeUnlockProgress = const ModeUnlockProgress();
  int _resolvedCrisesCount = 0;
  int _highestRankTier = 0;
  double _peakWeeklyIncome = 0.0;
  int _rivalHostileMovesCount = 0;
  int _lastCounterOpWeek = 0;
  int _counterOpsCount = 0;
  int _lastAdApWeek = 0;
  int _lastAdvisorDilemmaWeek = 0;
  bool _hapticsEnabled = true;
  bool _isProcessingTurn = false;
  bool _hasSeenIntro = true;
  PlayerOrigin? _selectedOrigin;
  bool _recordedRunLegacyBonus = false;
  GameDifficulty _difficulty = GameDifficulty.standard;
  int _rivalSuppressedUntilWeek = 0;
  int _rivalTruceUntilWeek = 0;
  int _intelFiles = 0;
  bool _endlessConquestAnnounced = false;
  bool _isPerkDialogOpen = false;
  bool _isStoryDialogOpen = false;

  final EconomyEngine _economyEngine = EconomyEngine();
  final SaveService _saveService = SaveService();
  final DifficultyService _difficultyService = DifficultyService();
  final SaveBackupService _saveBackupService = SaveBackupService();
  final ContentPoolService _contentPool = ContentPoolService();
  final AchievementService _achievementService = AchievementService();
  final AuctionService _auctionService = const AuctionService();
  final LegacyService _legacyService = const LegacyService();
  final RivalAiService _rivalAiService = RivalAiService();
  final AudioService _audioService = AudioService();
  final StoryService _storyService = const StoryService();
  final SynergyService _synergyService = const SynergyService();
  final WeeklySimulationService _weeklySimulationService =
      const WeeklySimulationService();
  final RankService _rankService = const RankService();
  final EventLogService _eventLogService = EventLogService();
  final MonetizationService _monetizationService = MonetizationService();
  final ContactActionService _contactActionService =
      const ContactActionService();
  final PerkService _perkService = const PerkService();
  final EconomyCycleService _economyCycleService = const EconomyCycleService();
  final ScreenImpactController _impactController = ScreenImpactController();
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
  LegacyModel _legacy = const LegacyModel();
  Set<String> _ownedAuctionItemIds = <String>{};
  Set<String> _ownedLifestyleItemIds = <String>{};
  Map<String, int> _cyprusFacilityLevels = <String, int>{};
  Set<String> _unlockedPhoneContactIds = <String>{};
  int _lastCompletedAuctionWeek = 0;
  PoliticsStateModel _politicsState = PoliticsStateModel();
  String? _manipulatedAssetId;
  int _manipulatedAssetRecoverWeek = 0;
  int _lastManipulationWeek = 0;
  ActiveEventChainState? _activeEventChain;
  Set<String> _completedEventChainIds = <String>{};
  late List<AdvisorModel> _advisors;
  bool _isInPrison = false;
  int _prisonWeeksLeft = 0;
  int _prisonActionUsedWeek = 0;
  Set<String> _wonTenderIds = <String>{};
  StartingScenario _startingScenario = StartingScenario.classic;
  bool _hasSeenOnboarding = false;
  List<EconomySnapshot> _economyHistory = [];
  PhilanthropyStateModel _philanthropy = PhilanthropyStateModel();
  PoliceRelationModel _policeRelation = PoliceRelationModel();
  int _darkChoicesCount = 0;
  int _cleanChoicesCount = 0;
  final Set<String> _usedCallContactIdsThisWeek = <String>{};
  final List<PhoneCallLogEntry> _phoneCallLogs = <PhoneCallLogEntry>[];
  String? _pendingIncomingCallerId;

  AchievementProgressState _achievementState = const AchievementProgressState();
  List<AchievementModel> _achievements = const [];
  RivalMoveModel? _latestRivalMove;
  RivalMoveModel? _pendingRivalMove;
  ActiveLoanModel? _activeLoan;
  BankStateModel _bankState = BankStateModel();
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

  List<NavigationMenuItem> _buildNavItems() {
    final loc = LocalizationService.instance;
    return [
      NavigationMenuItem(
        label: loc.t('nav_map'),
        imagePath: 'assets/images/menu_map.png',
        fallbackIcon: Icons.map_rounded,
        neonColor: const Color(0xFFD4AF37),
      ),
      NavigationMenuItem(
        label: loc.t('nav_market'),
        imagePath: 'assets/images/menu_market.png',
        fallbackIcon: Icons.candlestick_chart_rounded,
        neonColor: const Color(0xFF4ADE80),
      ),
      NavigationMenuItem(
        label: loc.t('nav_network'),
        imagePath: 'assets/images/menu_network.png',
        fallbackIcon: Icons.groups_rounded,
        neonColor: const Color(0xFFC084FC),
      ),
      NavigationMenuItem(
        label: loc.t('nav_crisis'),
        imagePath: 'assets/images/menu_crisis.png',
        fallbackIcon: Icons.gavel_rounded,
        neonColor: const Color(0xFFFF4D4F),
      ),
      NavigationMenuItem(
        label: loc.isEnglish ? 'Life' : 'Yaşam',
        imagePath: '',
        fallbackIcon: Icons.diamond_outlined,
        neonColor: const Color(0xFFD4AF37),
      ),
    ];
  }

  bool _isGameOver = false;
  bool _isVictory = false;
  String _endTitle = '';
  String _endDescription = '';

  @override
  void initState() {
    super.initState();
    LocalizationService.instance.addListener(_onLocaleChanged);
    _initGame();
    _loadInitialData();
  }

  void _onLocaleChanged() {
    if (mounted) {
      setState(() {
        _refreshAchievements(persist: false, notifyNewCompletion: false);
      });
    }
  }

  @override
  void dispose() {
    LocalizationService.instance.removeListener(_onLocaleChanged);
    _impactController.dispose();
    _audioService.dispose();
    super.dispose();
  }

  void _syncBaseBgm() {
    if (_isGameOver && _isVictory) {
      _audioService.setBgmTrack(BgmTrack.triumph);
    } else if (_isInPrison ||
        _selectedIndex == 3 ||
        _radar >= 0.60 ||
        (_currentCycle.type == EconomicCycleType.martialLaw &&
            _radar >= 0.45)) {
      _audioService.setBgmTrack(BgmTrack.crisis);
    } else if (_currentCycle.type == EconomicCycleType.goldenAge &&
        _politicsState.hasActiveTermAt(_week) &&
        _politicsState.didWinActiveTerm) {
      _audioService.setBgmTrack(BgmTrack.triumph);
    } else {
      _audioService.setBgmTrack(BgmTrack.main);
    }
  }

  Future<T?> _withModalBgm<T>(
    BgmTrack track,
    Future<T?> Function() openModal,
  ) async {
    _audioService.setBgmTrack(track);
    try {
      return await openModal();
    } finally {
      if (mounted) {
        _syncBaseBgm();
      }
    }
  }

  void _initGame({GameMode? mode, StartingScenario? scenario}) {
    final targetMode = mode ?? _gameMode;
    final targetScenario = scenario ?? _startingScenario;
    _gameMode = targetMode;
    _startingScenario = targetScenario;
    _selectedIndex = 0;
    _audioService.setBgmTrack(BgmTrack.main);
    _week = 1;
    _crisisIndex = 0;
    _actionPoints = _effectiveMaxActionPoints + _legacy.legacyStartApBonus;

    final baseBal = targetMode == GameMode.sandbox
        ? GameMode.sandbox.startingBalance
        : (targetScenario == StartingScenario.classic
            ? targetMode.startingBalance
            : targetScenario.startingBalance);
    _balance = baseBal +
        _legacy.legacyCashBonus +
        (_selectedOrigin?.startingCashBonus ?? 0.0);
    _dirtyCash = 0.0;
    final baseRadar = targetMode == GameMode.sandbox
        ? GameMode.sandbox.startingRadar
        : (targetScenario == StartingScenario.classic
            ? targetMode.startingRadar
            : targetScenario.startingRadar);
    _radar = (baseRadar - (_selectedOrigin?.startingRadarReduction ?? 0.0))
        .clamp(0.0, 1.0);
    _inflation = 0.12;
    _shadowNetwork = (targetScenario.startingNetwork +
            _legacy.legacyNetworkBonus +
            (_selectedOrigin?.startingNetworkBonus ?? 0.0))
        .clamp(0.0, 1.0);
    _loyalty = (0.75 + _legacy.legacyLoyaltyBonus).clamp(0.0, 1.0);
    _recordedRunLegacyBonus = false;
    _lastAdvisorDilemmaWeek = 0;
    _contentPool.clear();
    _resolvedCrisesCount = 0;
    _highestRankTier = 0;
    _peakWeeklyIncome = 0.0;
    _rivalHostileMovesCount =
        targetScenario == StartingScenario.bankruptHeir ? 2 : 0;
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
    final originMuniBonus = _selectedOrigin?.startingMunicipalityBonus ?? 0.0;
    if (originMuniBonus > 0) {
      for (final r in _regions) {
        r.municipalityRelation =
            (r.municipalityRelation + originMuniBonus).clamp(0.0, 1.0);
      }
    }
    _luxuryAssets = LuxuryAssetCatalog.createInitialAssets();
    _relationships = RelationshipCatalog.createInitialRelationships();
    _securityUnits = SecurityCatalog.createInitialUnits();
    _advisors = AdvisorCatalog.createInitialAdvisors();
    _shadowMessages = [];
    _unlockedPhoneContactIds = <String>{};
    _latestTabloidHeadline = null;
    _bonusPrestige = 0;
    _lastPartyWeek = 0;
    _lastPartyTitle = null;
    _lastPartyDetail = null;
    _activeLifestyleCrisisId = null;
    _seenLifestyleCrisisIds = <String>{};
    _completedStoryRecords = const [];
    _ownedAuctionItemIds = <String>{};
    _ownedLifestyleItemIds = <String>{};
    _cyprusFacilityLevels = <String, int>{};
    _lastCompletedAuctionWeek = 0;
    _politicsState = PoliticsStateModel();
    _manipulatedAssetId = null;
    _manipulatedAssetRecoverWeek = 0;
    _lastManipulationWeek = 0;
    _activeEventChain = null;
    _completedEventChainIds = <String>{};
    _isInPrison = false;
    _prisonWeeksLeft = 0;
    _prisonActionUsedWeek = 0;
    _wonTenderIds = <String>{};
    _hasSeenOnboarding = false;
    _economyHistory = [];
    _philanthropy = PhilanthropyStateModel();
    _policeRelation = PoliceRelationModel();
    _darkChoicesCount = 0;
    _cleanChoicesCount = 0;
    _usedCallContactIdsThisWeek.clear();
    _phoneCallLogs.clear();
    _pendingIncomingCallerId = null;
    _achievementState = const AchievementProgressState();
    _latestRivalMove = null;
    _pendingRivalMove = null;
    _activeLoan = null;
    _bankState = BankStateModel();

    // Batık Mirasçı senaryosu: 1 lüks araç & yalı + 40.000 TL miras borcu
    if (targetScenario == StartingScenario.bankruptHeir) {
      for (final item in _luxuryAssets) {
        if (item.id == 'luxury_sedan' || item.id == 'luxury_mansion') {
          item.ownedCount = 1;
        }
      }
      _activeLoan = ActiveLoanModel(
        offerId: 'heir_debt',
        title: 'Miras Kalan Banka Borcu',
        remainingDebt: 40000.0,
        weeklyInstallment: 2000.0,
        remainingWeeks: 20,
      );
    }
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
    _recordEconomySnapshot();
  }

  void _startFreshGame(GameMode mode, {StartingScenario? scenario}) {
    final effectiveMode =
        _modeUnlockProgress.isModeUnlocked(mode, isVip: _isVip)
            ? mode
            : GameMode.standard;
    _saveService.clearSave();
    _achievementService.clearState();
    _rivalAiService.clearLastMove();
    _eventLogService.clearLogs();
    _perkService.clearPerks();
    _storyService.clearRecords();
    setState(() {
      _initGame(mode: effectiveMode, scenario: scenario);
    });
    _persistState();
    _audioService.playWeekTransition();
    _showToast(
      'Yeni oyun başladı: ${effectiveMode.title} • ${_startingScenario.title}',
    );
  }

  Future<void> _loadInitialData() async {
    await LocalizationService.instance.init();
    await AppHaptics.init();
    await _audioService.init();
    await _monetizationService.init();
    final profile = await _saveService.loadProfile();
    final photoSlots = await _saveService.loadPhotoSlots();
    final data = await _saveService.loadGame();
    final savedAchievements = await _achievementService.loadState();
    final savedRivalMove = await _rivalAiService.loadLastMove();
    final savedEventLogs = await _eventLogService.loadLogs();
    final savedPerks = await _perkService.loadPerks();
    final fallbackStoryRecords = await _storyService.loadRecords();
    final savedLegacy = await _legacyService.loadLegacy();
    final savedModeUnlocks = await _saveService.loadModeUnlockProgress();
    final savedDifficulty = await _difficultyService.loadDifficulty();
    final hasSeenIntro = await _saveService.loadHasSeenIntro();
    final savedOriginKey = await _saveService.loadSelectedOriginKey();
    if (!mounted) return;
    setState(() {
      _hasSeenIntro = hasSeenIntro;
      _selectedOrigin = PlayerOriginExtension.fromStorageKey(
        (data?['playerOrigin'] as String?) ?? savedOriginKey,
      );
      _difficulty = savedDifficulty;
      _hapticsEnabled = AppHaptics.enabled;
      _sfxEnabled = _audioService.isSfxEnabled;
      _musicEnabled = _audioService.isMusicEnabled;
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
      _legacy = savedLegacy;
      _modeUnlockProgress = savedModeUnlocks.copyWith(
        victories: max(
          savedModeUnlocks.victories,
          savedLegacy.hasConqueredHardMode ? 1 : 0,
        ),
        unlockedAchievementsCount: max(
          savedModeUnlocks.unlockedAchievementsCount,
          savedAchievements.completedIds.length,
        ),
      );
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
        if (data['difficulty'] is String) {
          _difficulty = GameDifficultyExtension.fromStorageKey(
            data['difficulty'] as String?,
          );
        }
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
        if (data['bankState'] is Map<String, dynamic>) {
          _bankState = BankStateModel.fromJson(data['bankState']);
        } else {
          _bankState = BankStateModel(
            creditScore: (data['creditScore'] as num?)?.toInt() ??
                BankStateModel.defaultCreditScore,
          );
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
        _ownedAuctionItemIds = Set<String>.from(
          (data['ownedAuctionItemIds'] as List<dynamic>?) ?? const [],
        );
        _ownedLifestyleItemIds = Set<String>.from(
          (data['ownedLifestyleItemIds'] as List<dynamic>?) ?? const [],
        );
        final rawCyprus = data['cyprusFacilityLevels'];
        if (rawCyprus is Map) {
          _cyprusFacilityLevels = rawCyprus.map(
            (k, v) => MapEntry(
              k.toString(),
              ((v as num?)?.toInt() ?? 0).clamp(0, CyprusFacilityModel.maxLevel),
            ),
          )..removeWhere((_, v) => v <= 0);
        } else {
          _cyprusFacilityLevels = <String, int>{};
        }
        if (data.containsKey('unlockedPhoneContactIds')) {
          _unlockedPhoneContactIds = Set<String>.from(
            (data['unlockedPhoneContactIds'] as List<dynamic>?) ?? const [],
          );
        } else {
          // Eski kayıtlarla geriye dönük uyumluluk: zaten tanışılmış kişiler
          // ilişkiler, tamamlanan hikaye bölümleri ve kurmaylardan türetilir.
          final derived = <String>{};
          for (final rel in _relationships) {
            if (rel.isDating) {
              derived.addAll(_phoneContactIdsForRelationship(rel.id));
            }
          }
          if (_completedStoryRecords.any((r) => r.chapterId == 'story_ch1')) {
            derived.add('defne_karaca');
          }
          for (final adv in _advisors) {
            if (adv.isHired) derived.add('adv_${adv.id}');
          }
          _unlockedPhoneContactIds = derived;
        }
        _lastCompletedAuctionWeek =
            (data['lastCompletedAuctionWeek'] as num?)?.toInt() ?? 0;
        final rawPolitics = data['politicsState'];
        if (rawPolitics is Map<String, dynamic>) {
          _politicsState = PoliticsStateModel.fromJson(rawPolitics);
        } else {
          _politicsState = PoliticsStateModel();
        }
        _manipulatedAssetId = data['manipulatedAssetId'] as String?;
        _manipulatedAssetRecoverWeek =
            (data['manipulatedAssetRecoverWeek'] as num?)?.toInt() ?? 0;
        _lastManipulationWeek =
            (data['lastManipulationWeek'] as num?)?.toInt() ?? 0;
        final rawChain = data['activeEventChain'];
        if (rawChain is Map<String, dynamic>) {
          final parsed = ActiveEventChainState.fromJson(rawChain);
          _activeEventChain = parsed.chainId.isNotEmpty ? parsed : null;
        } else {
          _activeEventChain = null;
        }
        _completedEventChainIds = Set<String>.from(
          (data['completedEventChainIds'] as List<dynamic>?) ?? const [],
        );
        final savedAdvisors = data['advisors'] as Map<String, dynamic>?;
        for (final adv in _advisors) {
          final entry = savedAdvisors?[adv.id];
          if (entry is Map<String, dynamic>) {
            adv.applyStateJson(entry);
          }
        }
        _isInPrison = (data['isInPrison'] as bool?) ?? false;
        _prisonWeeksLeft = (data['prisonWeeksLeft'] as num?)?.toInt() ?? 0;
        _prisonActionUsedWeek =
            (data['prisonActionUsedWeek'] as num?)?.toInt() ?? 0;
        _wonTenderIds = Set<String>.from(
          (data['wonTenderIds'] as List<dynamic>?) ?? const [],
        );
        _startingScenario = StartingScenarioExtension.fromStorageKey(
          data['startingScenario'] as String?,
        );
        // Eski kayıtlarda hafta > 1 ise onboarding otomatik gösterilmez.
        _hasSeenOnboarding =
            (data['hasSeenOnboarding'] as bool?) ?? (_week > 1);
        final rawEconomyHistory = data['economyHistory'];
        if (rawEconomyHistory is List) {
          _economyHistory = rawEconomyHistory
              .map(EconomySnapshot.fromJson)
              .whereType<EconomySnapshot>()
              .toList();
          if (_economyHistory.length > EconomySnapshot.maxSnapshots) {
            _economyHistory = _economyHistory.sublist(
              _economyHistory.length - EconomySnapshot.maxSnapshots,
            );
          }
        } else {
          _economyHistory = [];
        }
        // Eski kayıtlarla uyumlu Hayırseverlik & Vakıf yüklemesi
        if (data['philanthropyState'] is Map<String, dynamic>) {
          _philanthropy =
              PhilanthropyStateModel.fromJson(data['philanthropyState']);
        } else {
          _philanthropy = PhilanthropyStateModel(
            philanthropyScore:
                (data['philanthropyScore'] as num?)?.toInt() ?? 0,
            hasFoundation: (data['hasFoundation'] as bool?) ?? false,
            activeScholarshipCount:
                (data['activeScholarshipCount'] as num?)?.toInt() ?? 0,
            builtPublicWorks: List<String>.from(
              (data['builtPublicWorks'] as List<dynamic>?) ?? const [],
            ),
          );
        }
        _policeRelation = PoliceRelationModel.fromJson(data['policeRelation']);
        _darkChoicesCount = (data['darkChoicesCount'] as num?)?.toInt() ?? 0;
        _cleanChoicesCount = (data['cleanChoicesCount'] as num?)?.toInt() ?? 0;
        _contentPool.loadFromJson(data['recentEventIds']);
        _actionPoints = _effectiveMaxActionPoints;

        final ownedProps = List<String>.from(data['ownedProperties'] ?? []);
        final savedLevels = data['propertyLevels'] as Map<String, dynamic>?;
        final silentProps = List<String>.from(data['silentProperties'] ?? []);
        final savedMuniRelations =
            data['regionMunicipalityRelations'] as Map<String, dynamic>?;
        for (final region in _regions) {
          region.municipalityRelation =
              ((savedMuniRelations?[region.id] as num?)?.toDouble() ??
                      RegionModel.defaultMunicipalityRelation)
                  .clamp(0.0, 1.0);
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
              final savedQty = (entry['qty'] as num?)?.toDouble() ?? 0;
              final savedPrice =
                  (entry['price'] as num?)?.toDouble() ?? a.basePrice;
              // Eski mikro (Pul) ölçekli kayıtlarda elde adet yoksa yeni TL ölçeğine geçiş yapılır.
              final isLegacyMicroScale =
                  savedQty <= 0.001 && savedPrice < a.basePrice * 0.10;
              if (!isLegacyMicroScale) {
                a.ownedQuantity = savedQty;
                a.currentPrice = savedPrice;
                a.previousPrice =
                    (entry['prevPrice'] as num?)?.toDouble() ?? savedPrice;
                a.playerDemandPressure =
                    (entry['pressure'] as num?)?.toDouble() ?? 0;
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
        }
        if (_economyHistory.isEmpty) {
          _recordEconomySnapshot();
        }
        _checkEndConditions();
      }

      final eval = _achievementService.evaluate(
        state: _achievementState,
        regions: _regions,
        assets: _assets,
        contacts: _contacts,
        balance: _balance,
        advisors: _advisors,
        philanthropy: _philanthropy,
        politicsState: _politicsState,
        resolvedCrisesCount: _resolvedCrisesCount,
        counterOpsCount: _counterOpsCount,
        loyalty: _loyalty,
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
    String? title,
    String? detail,
    String? titleKey,
    Map<String, String>? titleParams,
    String? detailKey,
    Map<String, String>? detailParams,
  }) {
    final loc = LocalizationService.instance;
    final resolvedTitle = titleKey != null
        ? loc.tf(titleKey, titleParams ?? const {})
        : (title ?? '');
    final resolvedDetail = detailKey != null
        ? loc.tf(detailKey, detailParams ?? const {})
        : (detail ?? '');
    _eventLogs = _eventLogService.prependEvent(
      _eventLogs,
      week: _week,
      category: category,
      title: resolvedTitle,
      detail: resolvedDetail,
      titleKey: titleKey,
      titleParams: titleParams,
      detailKey: detailKey,
      detailParams: detailParams,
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
        titleKey: 'ev_rank_up_title',
        titleParams: {'rank': newRank.localizedTitle},
        detailKey: 'ev_rank_up_detail',
        detailParams: {
          'income': MoneyFormatter.format(weeklyIncome),
          'rank': newRank.localizedTitle,
        },
      );
      _audioService.playReward();
      _impactController.triggerTriumph(color: newRank.color);
      if (mounted) {
        FloatingFeedbackOverlay.show(
          context,
          text:
              '${LocalizationService.instance.isEnglish ? 'NEW RANK' : 'YENİ RÜTBE'}: ${newRank.localizedTitle.toUpperCase()}!',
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
            titleKey: 'ev_region_unlock_title',
            titleParams: {'region': region.name},
            detailKey: 'ev_region_unlock_detail',
            detailParams: {
              'net': '${(_shadowNetwork * 100).round()}',
              'region': region.name,
            },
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
    _audioService.playAlert();
    final choice = await _withModalBgm(
      BgmTrack.ambient,
      () => StoryChapterDialog.show(
        context,
        chapter: nextChapter,
        currentBalance: _balance,
        radarGainMultiplier:
            _gameMode.radarGainMultiplier * _currentCycle.radarGainMultiplier,
      ),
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
      if (nextChapter.id == 'story_ch1') {
        _unlockedPhoneContactIds = {
          ..._unlockedPhoneContactIds,
          'defne_karaca',
        };
      }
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
    _audioService.playReward();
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
    _audioService.playReward();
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

    final selectedOp = await _withModalBgm(
      BgmTrack.crisis,
      () => RivalOpsDialog.show(
        context,
        currentWeek: _week,
        actionPoints: _actionPoints,
        currentBalance: _balance,
        usedThisWeek: usedThisWeek,
        suppressedWeeksRemaining: suppressedRemaining,
        truceWeeksRemaining: _truceWeeksRemaining,
      ),
    );
    if (selectedOp == null || !mounted) return;
    final opConfirmed = await showActionConfirmDialog(
      context,
      title: selectedOp.title,
      description: 'Kuzgun Ailesi\'ne karşı bu gizli hamleyi onaylıyor musun?',
      costTl: selectedOp.cost,
      costAp: 1,
      effectSummary: selectedOp.effectBadges,
      isDanger: true,
      confirmLabel: 'Operasyonu Başlat',
    );
    if (!opConfirmed || !mounted) return;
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
      _counterOpsCount++;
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
      _recordEconomySnapshot();
      _checkEndConditions();
    });

    if (_latestRivalMove != null) {
      _rivalAiService.saveLastMove(_latestRivalMove!);
    }
    _persistState();
    if (spec.type == RivalCounterOpType.poachAgent) {
      _audioService.playAlert();
    } else if (spec.type == RivalCounterOpType.signTruce) {
      _audioService.playTenderWin();
    } else {
      _audioService.playReward();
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
      balance: _balance,
      advisors: _advisors,
      philanthropy: _philanthropy,
      politicsState: _politicsState,
      resolvedCrisesCount: _resolvedCrisesCount,
      counterOpsCount: _counterOpsCount,
      loyalty: _loyalty,
    );
    _achievements = eval.achievements;
    _achievementState = eval.updatedState;

    if (persist) {
      _achievementService.saveState(_achievementState);
    }
    final completedTotal = _achievementState.completedIds.length;
    if (completedTotal > _modeUnlockProgress.unlockedAchievementsCount) {
      _modeUnlockProgress = _modeUnlockProgress.copyWith(
        unlockedAchievementsCount: completedTotal,
      );
      _saveService.saveModeUnlockProgress(_modeUnlockProgress);
    }

    if (notifyNewCompletion && mounted) {
      final newlyDone = eval.achievements.where(
        (a) => a.isCompleted && !previousCompleted.contains(a.id),
      ).toList();
      if (newlyDone.isNotEmpty) {
        _audioService.playTriumphMoment(duration: const Duration(seconds: 9));
      }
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
    await _audioService.setSfxEnabled(enabled);
  }

  Future<void> _handleMusicChanged(bool enabled) async {
    setState(() => _musicEnabled = enabled);
    await _audioService.setMusicEnabled(enabled);
  }

  Future<void> _handleHapticsChanged(bool enabled) async {
    setState(() => _hapticsEnabled = enabled);
    await AppHaptics.setEnabled(enabled);
  }

  Future<void> _openSettingsBottomSheet() async {
    await SettingsBottomSheet.show(
      context,
      sfxEnabled: _sfxEnabled,
      musicEnabled: _musicEnabled,
      hapticsEnabled: _hapticsEnabled,
      difficulty: _difficulty,
      language: LocalizationService.instance.language,
      onSfxChanged: _handleSfxChanged,
      onMusicChanged: _handleMusicChanged,
      onHapticsChanged: _handleHapticsChanged,
      onDifficultyChanged: _handleDifficultyChanged,
      onLanguageChanged: (lang) async {
        await LocalizationService.instance.setLanguage(lang);
      },
      onReplayIntro: _openIntroReplay,
      onExportBackupCode: _handleExportBackupCode,
      onImportBackupCode: _handleImportBackupCode,
    );
  }

  Future<void> _completeIntroWithOrigin(PlayerOrigin origin) async {
    await _saveService.saveHasSeenIntro(true);
    await _saveService.saveSelectedOriginKey(origin.storageKey);
    if (!mounted) return;

    setState(() {
      _hasSeenIntro = true;
      _selectedOrigin = origin;
      _balance += origin.startingCashBonus;
      _shadowNetwork =
          (_shadowNetwork + origin.startingNetworkBonus).clamp(0.0, 1.0);
      _radar = (_radar - origin.startingRadarReduction).clamp(0.0, 1.0);
      if (origin.startingMunicipalityBonus > 0) {
        for (final r in _regions) {
          r.municipalityRelation = (r.municipalityRelation +
                  origin.startingMunicipalityBonus)
              .clamp(0.0, 1.0);
        }
      }
      _syncRankAndRegions(notifyAndLog: false);
    });
    _persistState();
    _audioService.playTenderWin();
    _showToast('${origin.title} avantajları uygulandı: ${origin.shortBonusBadge}');
  }

  void _openIntroReplay() {
    _audioService.playClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => IntroStoryScreen(
          isReplay: true,
          onCloseReplay: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  Future<void> _handleDifficultyChanged(GameDifficulty difficulty) async {
    setState(() => _difficulty = difficulty);
    await _difficultyService.saveDifficulty(difficulty);
    _persistState();
    _showToast(
      LocalizationService.instance.isEnglish
          ? 'Difficulty set to ${difficulty.label}'
          : 'Oyun zorluğu: ${difficulty.label}',
    );
  }

  Future<String?> _handleExportBackupCode() async {
    _persistState();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _saveBackupService.exportActiveSaveCode();
  }

  Future<String?> _handleImportBackupCode(String rawCode) async {
    try {
      final decoded = _saveBackupService.decodeBackupCode(rawCode);
      await _saveBackupService.writeRestoredSave(decoded);
      _initGame();
      await _loadInitialData();
      _syncBaseBgm();
      return null;
    } on FormatException catch (e) {
      return e.message;
    } catch (e) {
      return LocalizationService.instance.isEnglish
          ? 'Failed to restore backup: $e'
          : 'Kayıt geri yüklenemedi: $e';
    }
  }

  final Set<String> _claimingAchievementIds = <String>{};

  void _claimAchievementReward(AchievementModel achievement) {
    final id = achievement.id;
    final isClaimed =
        achievement.isClaimed || _achievementState.claimedIds.contains(id);
    if (!achievement.isCompleted || isClaimed) return;
    if (_claimingAchievementIds.contains(id)) return;

    _claimingAchievementIds.add(id);
    try {
      setState(() {
        _balance += achievement.rewardMoney;
        _shadowNetwork =
            (_shadowNetwork + achievement.rewardNetwork).clamp(0.0, 1.0);
        _achievementState = _achievementState.copyWith(
          claimedIds: {..._achievementState.claimedIds, id},
        );
        _refreshAchievements(persist: true, notifyNewCompletion: false);
        _syncRankAndRegions();
        _checkEndConditions();
      });
      _persistState();
      AppHaptics.heavy();
      _audioService.playReward();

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
    } finally {
      _claimingAchievementIds.remove(id);
    }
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerProfileScreen(
          initialProfile: _profile,
          initialPhotoSlots: _photoSlots,
          achievements: _achievements,
          currentRank: _currentRank,
          rankProgress: _rankProgress,
          activePerks: _activePerks,
          eventLogs: _eventLogs,
          completedStoryRecords: _completedStoryRecords,
          selectedGameMode: _gameMode,
          selectedDifficulty: _difficulty,
          modeUnlockProgress: _modeUnlockProgress,
          selectedScenario: _startingScenario,
          onDifficultyChanged: _handleDifficultyChanged,
          onExportBackupCode: _handleExportBackupCode,
          onImportBackupCode: _handleImportBackupCode,
          onStartNewGameWithMode: (mode, scenario) {
            Navigator.of(context).pop();
            _startFreshGame(mode, scenario: scenario);
          },
          onOpenShareCard: _openShareCard,
          onOpenEconomyCharts: _openEconomyCharts,
          onOpenCashflow: _openCashflowSheet,
          onOpenPhilanthropy: _openPhilanthropyDialog,
          onReplayIntro: _openIntroReplay,
          philanthropyScore: _philanthropy.philanthropyScore,
          alignmentInfo: _currentAlignment,
          currentBalance: _balance,
          actionPoints: _actionPoints,
          totalPrestige: _calculateTotalPrestige(),
          sfxEnabled: _sfxEnabled,
          musicEnabled: _musicEnabled,
          isVip: _isVip,
          onOpenVipStore: _openVipStore,
          shadowCoins: _shadowCoins,
          getShadowCoins: () => _shadowCoins,
          onOpenCoinStore: _openCoinStore,
          onSpendCoins: (cost) async {
            final ok = await _monetizationService.spendCoins(cost);
            if (ok && mounted) {
              setState(() => _shadowCoins = _monetizationService.shadowCoins);
            }
            return ok;
          },
          remainingFreeNameChanges:
              _monetizationService.remainingFreeIdentityChanges,
          maxFreeNameChanges:
              _monetizationService.maxFreeIdentityChangesPerMonth,
          getRemainingFreeNameChanges: () =>
              _monetizationService.remainingFreeIdentityChanges,
          onConsumeFreeNameChange: () async {
            await _monetizationService.consumeFreeIdentityChange();
          },
          legacy: _legacy,
          ownedAuctionItemIds: _ownedAuctionItemIds,
          onAscendNewGeneration: _ascendNewGeneration,
          onPhotoSlotsChanged: _handlePhotoSlotsChanged,
          onClaimAchievement: _claimAchievementReward,
          onSfxChanged: _handleSfxChanged,
          onMusicChanged: _handleMusicChanged,
          currentLanguage: LocalizationService.instance.language,
          onLanguageChanged: (lang) =>
              LocalizationService.instance.setLanguage(lang),
          onSave: (updated) async {
            await _saveProfile(updated);
            _showToast('Profil güncellendi: ${updated.codename}');
          },
        ),
      ),
    );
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
      difficulty: _difficulty,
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
      bankState: _bankState,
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
      ownedAuctionItemIds: _ownedAuctionItemIds,
      ownedLifestyleItemIds: _ownedLifestyleItemIds.toList(),
      unlockedPhoneContactIds: _unlockedPhoneContactIds.toList(),
      cyprusFacilityLevels: _cyprusFacilityLevels,
      lastCompletedAuctionWeek: _lastCompletedAuctionWeek,
      politicsState: _politicsState,
      manipulatedAssetId: _manipulatedAssetId,
      manipulatedAssetRecoverWeek: _manipulatedAssetRecoverWeek,
      lastManipulationWeek: _lastManipulationWeek,
      activeEventChain: _activeEventChain,
      completedEventChainIds: _completedEventChainIds,
      advisors: _advisors,
      isInPrison: _isInPrison,
      prisonWeeksLeft: _prisonWeeksLeft,
      prisonActionUsedWeek: _prisonActionUsedWeek,
      wonTenderIds: _wonTenderIds,
      startingScenario: _startingScenario,
      hasSeenOnboarding: _hasSeenOnboarding,
      economyHistory: _economyHistory,
      philanthropyState: _philanthropy,
      policeRelation: _policeRelation,
      darkChoicesCount: _darkChoicesCount,
      cleanChoicesCount: _cleanChoicesCount,
      playerOriginKey: _selectedOrigin?.storageKey,
      recentEventHistory: _contentPool.toJson(),
      assets: _assets,
      contacts: _contacts,
      regions: _regions,
    );
  }

  EconomicCycleInfo get _currentCycle =>
      _economyCycleService.cycleForWeek(_week);

  List<LifestyleItem> get _ownedLifestyleItems {
    final items = <LifestyleItem>[];
    for (final id in _ownedLifestyleItemIds) {
      final item = LifestyleItemsCatalog.findById(id);
      if (item != null) items.add(item);
    }
    return items;
  }

  double get _lifestyleWeeklyIncome => _ownedLifestyleItems.fold<double>(
        0.0,
        (sum, item) => sum + item.weeklyIncome,
      );

  double get _lifestyleMaintenanceUpkeep => _ownedLifestyleItems
      .where((i) => i.category != LifestyleCategory.staff)
      .fold<double>(0.0, (sum, item) => sum + item.weeklyUpkeep);

  double get _lifestyleStaffSalaries => _ownedLifestyleItems
      .where((i) => i.category == LifestyleCategory.staff)
      .fold<double>(0.0, (sum, item) => sum + item.weeklyUpkeep);

  double get _lifestyleAdvisorDiscount => _ownedLifestyleItems
      .fold<double>(0.0, (sum, item) => sum + item.advisorSalaryDiscount)
      .clamp(0.0, 0.35);

  int get _lifestyleExtraAp => _ownedLifestyleItems
      .fold<int>(0, (sum, item) => sum + item.extraActionPoints)
      .clamp(0, 2);

  int get _effectiveMaxActionPoints => _maxActionPoints + _lifestyleExtraAp;

  double get _lifestyleWeeklyRadarDrop => _ownedLifestyleItems.fold<double>(
        0.0,
        (sum, item) => sum + item.radarReductionPerWeek,
      );

  double get _lifestyleWeeklyLoyaltyGain => _ownedLifestyleItems.fold<double>(
        0.0,
        (sum, item) => sum + item.loyaltyBonusPerWeek,
      );

  int get _lifestylePrestigeBonus => _ownedLifestyleItems.fold<int>(
        0,
        (sum, item) => sum + item.prestigeBonus,
      );

  int _calculateTotalPrestige() {
    int total = _bonusPrestige +
        _lifestylePrestigeBonus +
        CyprusExpansionCatalog.calculateTotalPrestige(_cyprusFacilityLevels);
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

  int _advisorLevel(AdvisorRole role) {
    for (final adv in _advisors) {
      if (adv.role == role && adv.isHired) return adv.level;
    }
    return 0;
  }

  /// Aktif (paravan olmayan) mülklerin, kamu ihalelerinin ve cemiyet bağlantılarının haftalık kârı
  double _calculateBasePropertyIncome() {
    double income = 0.0;
    for (final r in _regions) {
      double regionPropIncome = 0.0;
      for (final p in r.properties) {
        regionPropIncome += p.effectiveWeeklyIncome;
      }
      // %50+ Belediye İlişkisi: +%15, %75+: +%20 İmar & Ruhsat Avantajı
      income += regionPropIncome * r.municipalityIncomeMultiplier;
    }
    // Lojistik Şefi kurmayı mülk gelirlerini seviye başına +%4 artırır (maks +%20)
    final logisticsLevel = _advisorLevel(AdvisorRole.logisticsChief);
    if (logisticsLevel > 0) {
      income *= (1.0 + logisticsLevel * 0.04);
    }
    // Kazanılan Büyük Kamu İhaleleri yüksek pasif gelir ekler
    for (final tenderId in _wonTenderIds) {
      final tender = TenderCatalog.findById(tenderId);
      if (tender != null) income += tender.weeklyPassiveIncome;
    }
    // Victoria Demir (Yabancı İş Kadını) yüksek ilişki avantajı: +650 TL/hf
    for (final rel in _relationships) {
      if (rel.id == 'rel_businesswoman' && rel.isPerkActive) {
        income += 650.0;
      }
    }
    // Gölge Müzayede: Yalı Hissesi kalıcı pasif gelir (+450 TL/hf)
    if (_ownedAuctionItemIds.contains(AuctionCatalog.mansionShareId)) {
      income += 450.0;
    }
    // Gazimağusa Özel Liman anakara sinerji çarpanı
    income *= CyprusExpansionCatalog.mainlandPortSynergyMultiplier(
      _cyprusFacilityLevels,
    );
    // Genişletilmiş Yaşam Bölgesi & Kıbrıs tesis getirileri
    income += _lifestyleWeeklyIncome +
        CyprusExpansionCatalog.calculateTotalWeeklyIncome(
          _cyprusFacilityLevels,
        );
    // Siyaset Masası iktidar bonusu (+%15) veya seçim kaybı baskısı (-%8)
    double politicsIncomeMult = 1.0;
    if (_politicsState.isTradeBonusActiveAt(_week)) {
      politicsIncomeMult = 1.15;
    } else if (_politicsState.isTradePenaltyActiveAt(_week)) {
      politicsIncomeMult = 0.92;
    }
    // Cezaevindeyken dışarıdaki işler kurmaylar sayesinde %50 verimle sürer
    final prisonMult = _isInPrison ? 0.50 : 1.0;
    // Finans Kökenli: İlk 4 hafta tüm mülk gelirlerinde +%5 bonus
    final originIncomeMult =
        _selectedOrigin?.earlyPropertyIncomeMultiplierAt(_week) ?? 1.0;
    return income *
        _currentCycle.propertyIncomeMultiplier *
        politicsIncomeMult *
        prisonMult *
        originIncomeMult;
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
    final accountantLevel = _advisorLevel(AdvisorRole.accountant);
    if (accountantLevel > 0) {
      capacity *= (1.0 + accountantLevel * 0.18);
    }
    // Yardım Vakfı yasal aklama kapasitesini +%45 büyütür
    capacity *= _philanthropy.launderingCapacityMultiplier;
    return capacity;
  }

  /// Hafta sonunda otomatik aklanacak tutar, komisyon (Mali Müşavir & Vakıf indirimi dahil) ve temiz net aktarımı hesaplar.
  ({double gross, double commission, double net}) _previewWeeklyLaundering() {
    if (_dirtyCash <= 0.01) {
      return (gross: 0.0, commission: 0.0, net: 0.0);
    }
    final capacity = _calculateWeeklyLaunderingCapacity();
    if (capacity <= 0.0) {
      return (gross: 0.0, commission: 0.0, net: 0.0);
    }
    final accountantLevel = _advisorLevel(AdvisorRole.accountant);
    final feeRate = (0.10 -
            (accountantLevel * 0.01) -
            _philanthropy.launderingFeeDiscount)
        .clamp(0.035, 0.10);
    final gross = _dirtyCash < capacity ? _dirtyCash : capacity;
    final commission = gross * feeRate;
    final net = gross - commission;
    return (gross: gross, commission: commission, net: net);
  }

  /// Güvenlik maaşları hariç haftalık bakım, kurmay maaşları, ihale bakımı, lüks ve kademeli operasyon vergisi.
  double _calculateUpkeepExcludingSecurity() {
    double upkeep = 0.0;
    for (final c in _contacts) {
      if (c.isRecruited) {
        upkeep += c.upkeep;
      }
    }
    final advisorMult = 1.0 - _lifestyleAdvisorDiscount;
    for (final adv in _advisors) {
      upkeep += adv.weeklySalary * advisorMult;
    }
    for (final tenderId in _wonTenderIds) {
      final tender = TenderCatalog.findById(tenderId);
      if (tender != null) upkeep += tender.weeklyMaintenance;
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
    // Genişletilmiş Yaşam Bölgesi ve Kıbrıs bakım/ekip giderleri
    upkeep += _lifestyleMaintenanceUpkeep +
        _lifestyleStaffSalaries +
        CyprusExpansionCatalog.calculateTotalWeeklyUpkeep(
          _cyprusFacilityLevels,
        );
    for (final rel in _relationships) {
      if (rel.isDating) {
        upkeep += rel.upkeepCost;
      }
    }
    // Aktif öğrenci bursu haftalık sabit gideri
    upkeep += _philanthropy.totalWeeklyScholarshipCost;
    // Üst seviye imparatorluk denge gideri: 6.000 TL/hf üzerindeki pasif gelirde %12 işletme/vergi kesintisi
    final grossIncome = _calculateWeeklyIncome();
    if (grossIncome > 6000.0) {
      upkeep += (grossIncome - 6000.0) * 0.12;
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

  /// Pozitif radar artışlarını dengeli tavanla (en az %48 etki korunur) ölçekler.
  /// Sokak Kökenli: Kuzgun Ailesi kriz ve hamlelerinde daha düşük radar artışı (-%30).
  double _scaledRadarDelta(double rawDelta, {bool isKuzgunCrisis = false}) {
    if (rawDelta > 0) {
      final cyberMult =
          _isSecurityHired(SecurityCatalog.cyberIntelId) ? 0.80 : 1.0;
      final politicsRadarMult =
          _politicsState.isSecurityBonusActiveAt(_week) ? 0.85 : 1.0;
      final mediaLevel = _advisorLevel(AdvisorRole.mediaMogul);
      final mediaMult = (1.0 - (mediaLevel * 0.03)).clamp(0.85, 1.0);
      final philanthropyMult = _philanthropy.permanentRadarGainMultiplier;
      final policeMult = _policeRelation.radarGainMultiplier;
      final cyprusOffshoreMult = CyprusExpansionCatalog.offshoreRadarMultiplier(
        _cyprusFacilityLevels,
      );
      final originKuzgunMult = isKuzgunCrisis
          ? (_selectedOrigin?.kuzgunRadarMultiplier ?? 1.0)
          : 1.0;
      final defensiveMult = (cyberMult *
              politicsRadarMult *
              mediaMult *
              philanthropyMult *
              policeMult *
              cyprusOffshoreMult)
          .clamp(0.48, 1.0);
      return rawDelta *
          _gameMode.radarGainMultiplier *
          _currentCycle.radarGainMultiplier *
          defensiveMult *
          originKuzgunMult;
    }
    return rawDelta;
  }

  void _boostMunicipalityRelations(
    double delta, {
    bool onlyUnlocked = true,
  }) {
    for (final r in _regions) {
      if (onlyUnlocked && _shadowNetwork < r.requiredNetwork) continue;
      r.municipalityRelation = (r.municipalityRelation + delta).clamp(0.0, 1.0);
    }
  }

  Future<void> _openPhilanthropyDialog() async {
    _audioService.playClick();
    await _withModalBgm(
      BgmTrack.ambient,
      () => PhilanthropyDialog.show(
        context,
        state: _philanthropy,
        getCurrentBalance: () => _balance,
        onBuildPublicWork: _handleBuildPublicWork,
        onFoundFoundation: _handleFoundFoundation,
        onUpdateScholarships: _handleUpdateScholarships,
      ),
    );
  }

  bool _handleBuildPublicWork(PublicWorkModel work) {
    if (_philanthropy.hasBuiltWork(work.id)) return false;
    if (_balance < work.buildCost) {
      _showToast('Bu eser için yetersiz bakiye!');
      return false;
    }

    setState(() {
      _balance -= work.buildCost;
      _philanthropy.builtPublicWorks = [
        ..._philanthropy.builtPublicWorks,
        work.id,
      ];
      _philanthropy.philanthropyScore =
          (_philanthropy.philanthropyScore + work.reputationBonus)
              .clamp(0, 100);
      _boostMunicipalityRelations(0.18, onlyUnlocked: false);
      _policeRelation.relation = (_policeRelation.relation + 10).clamp(0, 100);
      _radar = (_radar - 0.04).clamp(0.0, 1.0);
      _bonusPrestige += work.reputationBonus;
      _latestTabloidHeadline =
          'HAYIRSEVERLİK: "${work.title}" açılışı büyük alkış aldı! Kamuoyu itibarı +${work.reputationBonus}.';
      _recordEvent(
        category: EventLogCategory.rankUp,
        titleKey: 'ev_public_work_title',
        titleParams: {'work': work.localizedTitle},
        detail:
            '-${MoneyFormatter.formatTl(work.buildCost)} • +${work.reputationBonus} Rep',
      );
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: 'İTİBAR +${work.reputationBonus} • RADAR KALKANI!',
      color: const Color(0xFF4ADE80),
      icon: work.icon,
    );
    _showToast('${work.title} açıldı! Kalıcı Radar koruması aktif.');
    return true;
  }

  bool _handleFoundFoundation() {
    if (_philanthropy.hasFoundation) return false;
    if (_balance < PhilanthropyStateModel.foundationCost) {
      _showToast('Yardım Vakfı kurmak için yetersiz bakiye!');
      return false;
    }

    setState(() {
      _balance -= PhilanthropyStateModel.foundationCost;
      _philanthropy.hasFoundation = true;
      _philanthropy.philanthropyScore = (_philanthropy.philanthropyScore +
              PhilanthropyStateModel.foundationReputationBonus)
          .clamp(0, 100);
      _boostMunicipalityRelations(0.22, onlyUnlocked: false);
      _policeRelation.relation = (_policeRelation.relation + 12).clamp(0, 100);
      _bonusPrestige += 25;
      _radar = (_radar - 0.05).clamp(0.0, 1.0);
      _latestTabloidHeadline =
          'TEMİZ YÜZ: Yeni kurulan Yardım Vakfı şehirde takdir topladı (+%45 yasal aklama limiti)!';
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_foundation_title',
        detail:
            '-${MoneyFormatter.formatTl(PhilanthropyStateModel.foundationCost)} • +45% • +20 Rep',
      );
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playTenderWin();
    FloatingFeedbackOverlay.show(
      context,
      text: 'VAKIF KURULDU! +%45 AKLAMA LİMİTİ',
      color: const Color(0xFFD4AF37),
      icon: Icons.account_balance_rounded,
    );
    _showToast('Yardım Vakfı aktif! Yasal aklama kapasiten +%45 büyüdü.');
    return true;
  }

  void _handleUpdateScholarships(int newCount) {
    final clamped = newCount.clamp(0, PhilanthropyStateModel.maxScholarships);
    if (clamped == _philanthropy.activeScholarshipCount) return;
    setState(() {
      _philanthropy.activeScholarshipCount = clamped;
    });
    _persistState();
    _audioService.playClick();
    _showToast(
      clamped == 0
          ? 'Öğrenci bursları durduruldu.'
          : 'Aktif burs sayısı: $clamped (${MoneyFormatter.formatTl(_philanthropy.totalWeeklyScholarshipCost)}/hf).',
    );
  }

  bool get _hasPoliceChiefRecruited =>
      _contacts.any((c) => c.id == 'police_chief' && c.isRecruited);

  void _handleDonatePolice() {
    if (!_policeRelation.isDonationReady(_week)) {
      _showToast('Bu hafta Emniyet bağışı zaten yapıldı!');
      return;
    }
    const cost = PoliceRelationModel.donationCost;
    if (_balance < cost) {
      _showToast('Emniyet bağışı için yetersiz bakiye!');
      return;
    }
    final gain = _hasPoliceChiefRecruited ? 22 : 15;
    setState(() {
      _balance -= cost;
      _policeRelation.relation = (_policeRelation.relation + gain).clamp(0, 100);
      _policeRelation.lastDonationWeek = _week;
      _radar = (_radar - 0.03).clamp(0.0, 1.0);
      _recordEvent(
        category: EventLogCategory.economy,
        title: 'Emniyet / Asayiş Bağışı (+$gain)',
        detail:
            '-${MoneyFormatter.formatTl(cost)} • Emniyet İlişkisi: ${_policeRelation.relation}/100 • Radar -%3',
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: 'EMNİYET +$gain • RADAR -%3',
      color: const Color(0xFF38BDF8),
      icon: Icons.local_police_rounded,
    );
    _showToast(
      'Emniyet bağışı iletildi! Bölge Emniyet İlişkisi: ${_policeRelation.relation}/100.',
    );
  }

  void _handleTipOffRivalDawnRaid() {
    if (!_policeRelation.canUseRivalTipOff) {
      _showToast('Şafak Operasyonu için Emniyet İlişkisi en az %60 olmalı!');
      return;
    }
    if (!_policeRelation.isTipOffReady(_week)) {
      _showToast('Bu hafta Rakibe İhbar (Şafak Operasyonu) zaten kullanıldı!');
      return;
    }
    const cost = PoliceRelationModel.tipOffCost;
    if (_balance < cost) {
      _showToast('Şafak operasyonu masrafı için yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;

    setState(() {
      _balance -= cost;
      _policeRelation.lastRivalTipOffWeek = _week;
      _policeRelation.relation = (_policeRelation.relation - 5).clamp(0, 100);
      _rivalSuppressedUntilWeek = max(_rivalSuppressedUntilWeek, _week + 4);
      if (_rivalHostileMovesCount > 0) {
        _rivalHostileMovesCount = (_rivalHostileMovesCount - 1).clamp(0, 999);
      }
      _intelFiles += 1;
      _shadowNetwork = (_shadowNetwork + 0.03).clamp(0.0, 1.0);
      _latestTabloidHeadline =
          'ŞAFAK OPERASYONU: Kuzgun Ailesi depolarına eş zamanlı baskın! Rakip 4 hafta boyunca sarsıldı.';
      _recordEvent(
        category: EventLogCategory.rival,
        title: 'Rakibe İhbar: Kuzgunlara Şafak Operasyonu!',
        detail:
            'Kuzgun Ailesi 4 hafta boyunca bastırıldı • +1 Şantaj Dosyası • +Ağ %3',
      );
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playTenderWin();
    _impactController.triggerTriumph(color: const Color(0xFF38BDF8));
    FloatingFeedbackOverlay.show(
      context,
      text: 'KUZGUNLARA ŞAFAK OPERASYONU! (4 HF)',
      color: const Color(0xFF38BDF8),
      icon: Icons.campaign_rounded,
    );
    _showToast(
      'İhbarın sonuç verdi! Kuzgun Ailesi şafak baskını yedi (4 hafta pasif, +1 Dosya).',
    );
  }

  Future<void> _openAdvisorsDialog() async {
    await _withModalBgm(
      BgmTrack.ambient,
      () => AdvisorsDialog.show(
        context,
        advisors: _advisors,
        currentBalance: _balance,
        getBalance: () => _balance,
        onAction: _handleAdvisorAction,
      ),
    );
  }

  bool _isProcessingAdvisorAction = false;

  Future<void> _handleAdvisorAction(
    AdvisorModel advisor,
    AdvisorActionType action,
  ) async {
    if (_isProcessingAdvisorAction) return;
    switch (action) {
      case AdvisorActionType.hire:
        if (advisor.isHired || _balance < advisor.hireCost) return;
        _isProcessingAdvisorAction = true;
        try {
          final hireOk = await showActionConfirmDialog(
            context,
            title: 'Kurmay Atama: ${advisor.name}',
            description: '${advisor.roleTitle} ekibine dahil edilsin mi?',
            costTl: advisor.hireCost,
            effectSummary: advisor.currentEffectText,
            confirmLabel: 'İşe Al',
          );
          if (!hireOk ||
              !mounted ||
              advisor.isHired ||
              _balance < advisor.hireCost) {
            return;
          }
          setState(() {
            _balance -= advisor.hireCost;
            advisor.isHired = true;
            advisor.level = 1;
            advisor.loyalty = 80.0;
            _recordEvent(
              category: EventLogCategory.rankUp,
              title: 'Kurmay Atandı: ${advisor.name}',
              detail: '${advisor.roleTitle} • ${advisor.currentEffectText}',
            );
          });
          _persistState();
          _audioService.playReward();
          FloatingFeedbackOverlay.show(
            context,
            text: 'KURMAY: ${advisor.roleTitle.toUpperCase()}',
            color: advisor.accentColor,
            icon: advisor.icon,
          );
          _showToast('${advisor.name} (${advisor.roleTitle}) ekibine katıldı!');
        } finally {
          _isProcessingAdvisorAction = false;
        }
        break;

      case AdvisorActionType.promote:
        if (!advisor.canPromote || _balance < advisor.promoteCost) return;
        final cost = advisor.promoteCost;
        final promoteOk = await showActionConfirmDialog(
          context,
          title: 'Kurmay Terfisi: ${advisor.name}',
          description:
              '${advisor.roleTitle} seviye ${advisor.level + 1} düzeyine yükseltilsin mi?',
          costTl: cost,
          effectSummary: 'Sadakat +%8 ve kurmay bonusları güçlenecek',
          confirmLabel: 'Terfi Ettir',
        );
        if (!promoteOk || !mounted || !advisor.canPromote || _balance < cost) {
          return;
        }
        setState(() {
          _balance -= cost;
          advisor.level = (advisor.level + 1).clamp(1, AdvisorModel.maxLevel);
          advisor.loyalty = (advisor.loyalty + 8.0).clamp(0.0, 100.0);
          _recordEvent(
            category: EventLogCategory.upgrade,
            title: '${advisor.name} Terfi Etti (Sv.${advisor.level})',
            detail: advisor.currentEffectText,
          );
        });
        _persistState();
        _audioService.playUpgrade();
        FloatingFeedbackOverlay.show(
          context,
          text: '${advisor.roleTitle}: Sv.${advisor.level}!',
          color: advisor.accentColor,
          icon: Icons.upgrade_rounded,
        );
        _showToast('${advisor.name} Sv.${advisor.level} seviyesine yükseldi!');
        break;

      case AdvisorActionType.giveBonus:
        if (_balance < advisor.bonusCost) return;
        final cost = advisor.bonusCost;
        setState(() {
          _balance -= cost;
          advisor.loyalty = (advisor.loyalty + 25.0).clamp(0.0, 100.0);
        });
        _persistState();
        _audioService.playPurchaseOrCash();
        FloatingFeedbackOverlay.show(
          context,
          text: '${advisor.name}: Sadakat %${advisor.loyalty.round()}',
          color: const Color(0xFF4ADE80),
          icon: Icons.verified_user_rounded,
        );
        _showToast('${advisor.name} ikramiyesini aldı (Sadakat: %${advisor.loyalty.round()}).');
        break;

      case AdvisorActionType.fire:
        setState(() {
          advisor.isHired = false;
        });
        _persistState();
        _audioService.playClick();
        _showToast('${advisor.name} kurmay ekibinden çıkarıldı.');
        break;
    }
  }

  Future<void> _openTendersDialog() async {
    final hasPoliticsWin = _politicsState.hasActiveTermAt(_week) &&
        _politicsState.didWinActiveTerm;
    final hasMuniShield = MunicipalityHelper.hasAnyAuditShield(_regions);
    final selection = await _withModalBgm(
      BgmTrack.ambient,
      () => TendersDialog.show(
        context,
        currentBalance: _balance,
        actionPoints: _actionPoints,
        intelFiles: _intelFiles,
        hasPoliticsWinBonus: hasPoliticsWin,
        hasMunicipalityShield: hasMuniShield,
        currentRadar: _radar,
        wonTenderIds: _wonTenderIds,
      ),
    );
    if (selection == null || !mounted) return;

    final tender = selection.tender;
    if (_wonTenderIds.contains(tender.id)) return;
    if (tender.maxAllowedRadar != null && _radar >= tender.maxAllowedRadar!) {
      _showToast(
        '${tender.title} için Devlet Radarı %${(tender.maxAllowedRadar! * 100).round()} altında olmalı!',
      );
      return;
    }
    final cost = tender.costForMethod(selection.method) *
        MunicipalityHelper.tenderCostMultiplier(_regions);
    if (_balance < cost) {
      _showToast('İhale bedeli için yetersiz bakiye!');
      return;
    }
    if (selection.method == TenderBidMethod.intelBlackmail &&
        _intelFiles < 1) {
      _showToast('Elde Şantaj Dosyası yok!');
      return;
    }
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return;
    }
    final estRadarDelta = _scaledRadarDelta(
      selection.method == TenderBidMethod.intelBlackmail
          ? tender.radarImpact * 0.65
          : tender.radarImpact,
    );
    final tenderOk = await showActionConfirmDialog(
      context,
      title: 'Kamu İhalesi Onayı',
      description: '${tender.title} ihalesine teklif verilsin mi?',
      costTl: cost,
      costAp: 1,
      radarIncrease: estRadarDelta,
      effectSummary:
          'Haftalık Gelir: +${MoneyFormatter.formatTl(tender.weeklyPassiveIncome)}/hf • Prestij: +${tender.prestigeBonus}',
      confirmLabel: 'Teklif Ver',
    );
    if (!tenderOk || !mounted) return;
    if (_wonTenderIds.contains(tender.id) || _balance < cost) return;
    if (!_consumeActionPoint()) return;

    final radarDelta = _scaledRadarDelta(
      selection.method == TenderBidMethod.intelBlackmail
          ? tender.radarImpact * 0.5
          : tender.radarImpact,
    );

    setState(() {
      _balance -= cost;
      if (selection.method == TenderBidMethod.intelBlackmail) {
        _intelFiles = (_intelFiles - 1).clamp(0, 999);
      }
      _wonTenderIds = {..._wonTenderIds, tender.id};
      _bonusPrestige += tender.prestigeBonus;
      _radar = (_radar + radarDelta).clamp(0.0, 1.0);
      _latestTabloidHeadline =
          'BÜYÜK İHALE: "${tender.title}" ihalesi gizemli konsorsiyumun oldu (+${MoneyFormatter.formatTl(tender.weeklyPassiveIncome)}/hf)!';
      _recordEvent(
        category: EventLogCategory.economy,
        title: 'Kamu İhalesi Kazanıldı: ${tender.title}',
        detail:
            '-${MoneyFormatter.formatTl(cost)} • +${MoneyFormatter.formatTl(tender.weeklyPassiveIncome)}/hf • +${tender.prestigeBonus} Prestij',
      );
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playTenderWin();
    _impactController.triggerTriumph(color: tender.accentColor);
    FloatingFeedbackOverlay.show(
      context,
      text: 'İHALE SENİN: +${MoneyFormatter.formatTl(tender.weeklyPassiveIncome)}/hf!',
      color: tender.accentColor,
      icon: tender.icon,
    );
    _showToast('${tender.title} ihalesi kazanıldı!');
  }

  double get _currentBailCost {
    final base = (_prisonWeeksLeft * 2200.0).clamp(2200.0, 12000.0);
    return _advisorLevel(AdvisorRole.legalMole) > 0 ? base * 0.65 : base;
  }

  void _handlePrisonAction(PrisonActionType action) {
    if (!_isInPrison) return;

    switch (action) {
      case PrisonActionType.meetMobster:
        if (_prisonActionUsedWeek >= _week) return;
        setState(() {
          _prisonActionUsedWeek = _week;
          _shadowNetwork = (_shadowNetwork + 0.05).clamp(0.0, 1.0);
          _recordEvent(
            category: EventLogCategory.silent,
            title: 'Cezaevi Bağlantısı: Eski Kabadayı',
            detail: 'Koğuşta yeraltı itibarın yükseldi (Gölge Ağı +%5).',
          );
        });
        _persistState();
        _audioService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'KOĞUŞ İTİBARI: +AĞ %5!',
          color: const Color(0xFFD4AF37),
          icon: Icons.groups_rounded,
        );
        _showToast('Eski Kabadayı koğuşta arkanda durdu (+%5 Ağ).');
        break;

      case PrisonActionType.meetStockFraudster:
        if (_prisonActionUsedWeek >= _week) return;
        setState(() {
          _prisonActionUsedWeek = _week;
          _intelFiles++;
          _balance += 400.0;
          _recordEvent(
            category: EventLogCategory.silent,
            title: 'Cezaevi Bağlantısı: Borsa Dolandırıcısı',
            detail: '+1 Şantaj Dosyası ve +400 TL içeriden tüyo kazancı.',
          );
        });
        _persistState();
        _audioService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: '+1 ŞANTAJ DOSYASI & +400 TL!',
          color: const Color(0xFF38BDF8),
          icon: Icons.folder_special_rounded,
        );
        _showToast('Borsa Dolandırıcısı gizli dosya paylaştı (+1 Dosya, +400 TL).');
        break;

      case PrisonActionType.payBailEarlyRelease:
        final bail = _currentBailCost;
        if (_balance < bail) {
          _showToast('Kefalet için yetersiz bakiye!');
          return;
        }
        setState(() {
          _balance -= bail;
          _isInPrison = false;
          _prisonWeeksLeft = 0;
          _radar = 0.50;
          _latestTabloidHeadline =
              'SON DAKİKA: Tutuklu iş insanı yüksek kefaletle sürpriz biçimde tahliye edildi!';
          _recordEvent(
            category: EventLogCategory.crisis,
            title: 'Erken Tahliye (Kefalet)',
            detail:
                '-${MoneyFormatter.formatTl(bail)} ödenerek cezaevinden çıkıldı (Radar %50).',
          );
        });
        _persistState();
        _audioService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'TAHLİYE OLDUN!',
          color: const Color(0xFF4ADE80),
          icon: Icons.lock_open_rounded,
        );
        _showToast('Kefalet onaylandı, özgürsün!');
        break;

      case PrisonActionType.serveOneWeek:
        _nextTurn();
        break;
    }
  }

  Future<void> _openShareCard() async {
    double totalWealth = _balance +
        _dirtyCash +
        _bankState.totalDepositedAmount +
        _bankState.totalInvestedAmount;
    for (final a in _assets) {
      totalWealth += a.ownedQuantity * a.currentPrice;
    }
    for (final l in _luxuryAssets) {
      totalWealth += l.ownedCount * l.sellPrice;
    }
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) totalWealth += p.price;
      }
    }
    final totalPrestige = _calculateTotalPrestige();
    final prestigeTitle =
        LuxuryAssetCatalog.statusTitleForPrestige(totalPrestige);
    final conquered = _regions.where((r) => r.isConquered).length;
    final advisorsCount = _advisors.where((a) => a.isHired).length;

    await ShareCardDialog.show(
      context,
      codename: _profile?.codename ?? 'GÖLGE',
      rankTitle: _currentRank.localizedTitle,
      prestigeTitle: prestigeTitle,
      totalPrestige: totalPrestige,
      totalWealth: totalWealth,
      week: _week,
      conqueredRegions: conquered,
      totalRegions: _regions.length,
      advisorsCount: advisorsCount,
      generationLabel: _legacy.generationLabel,
      isVip: _isVip,
      isDarkModeConqueror: _legacy.hasConqueredHardMode,
    );
  }

  ({
    double cash,
    double properties,
    double market,
    double tendersAndLuxury,
    double total,
  }) _calculateWealthBreakdown() {
    final cash = _balance + _dirtyCash + _bankState.totalDepositedAmount;
    double properties = 0.0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) {
          properties += p.price * (1.0 + (p.level - 1) * 0.55);
        }
      }
    }
    double market = _bankState.totalInvestedAmount;
    for (final a in _assets) {
      market += a.ownedQuantity * a.currentPrice;
    }
    double tendersAndLuxury = 0.0;
    for (final l in _luxuryAssets) {
      tendersAndLuxury += l.ownedCount * l.sellPrice;
    }
    for (final tenderId in _wonTenderIds) {
      final tender = TenderCatalog.findById(tenderId);
      if (tender != null) tendersAndLuxury += tender.baseBidCost;
    }
    return (
      cash: cash,
      properties: properties,
      market: market,
      tendersAndLuxury: tendersAndLuxury,
      total: cash + properties + market + tendersAndLuxury,
    );
  }

  void _recordEconomySnapshot() {
    final breakdown = _calculateWealthBreakdown();
    final grossIncome = _calculateWeeklyIncome();
    final expense = _calculateWeeklyUpkeep() + _totalWeeklyLoanPayment;
    final snapshot = EconomySnapshot(
      week: _week,
      totalWealth: breakdown.total,
      weeklyNetIncome: grossIncome - expense,
      weeklyGrossIncome: grossIncome,
      weeklyExpense: expense,
    );
    if (_economyHistory.isNotEmpty && _economyHistory.last.week == _week) {
      _economyHistory[_economyHistory.length - 1] = snapshot;
    } else {
      _economyHistory.add(snapshot);
    }
    if (_economyHistory.length > EconomySnapshot.maxSnapshots) {
      _economyHistory = _economyHistory.sublist(
        _economyHistory.length - EconomySnapshot.maxSnapshots,
      );
    }
  }

  Future<void> _openEconomyCharts() async {
    _audioService.playClick();
    _recordEconomySnapshot();
    final breakdown = _calculateWealthBreakdown();
    final grossIncome = _calculateWeeklyIncome();
    final expense = _calculateWeeklyUpkeep() + _totalWeeklyLoanPayment;
    await EconomyChartsDialog.show(
      context,
      currentWeek: _week,
      history: List.unmodifiable(_economyHistory),
      cashValue: breakdown.cash,
      propertiesValue: breakdown.properties,
      marketPortfolioValue: breakdown.market,
      tendersAndLuxuryValue: breakdown.tendersAndLuxury,
      weeklyGrossIncome: grossIncome,
      weeklyExpense: expense,
    );
  }

  bool get _isAuctionOpenNow =>
      _auctionService.isAuctionWeek(_week) &&
      _lastCompletedAuctionWeek < _week;

  Future<void> _openShadowAuction() async {
    if (!_auctionService.isAuctionWeek(_week)) {
      final left = _auctionService.weeksUntilNextAuction(_week);
      _showToast(
        'Gölge Müzayede her 4 haftada bir açılır (Sonraki müzayede: $left hafta sonra).',
      );
      return;
    }

    final item = _auctionService.itemForWeek(
      _week,
      ownedAuctionItemIds: _ownedAuctionItemIds,
    );
    final result = await _withModalBgm(
      BgmTrack.ambient,
      () => AuctionDialog.show(
        context,
        week: _week,
        item: item,
        currentBalance: _balance,
        actionPoints: _actionPoints,
        alreadyCompletedThisWeek: _lastCompletedAuctionWeek >= _week,
        canClaimAdAp: _actionPoints == 0 && _lastAdApWeek < _week,
        onClaimAdAp: () async {
          final before = _actionPoints;
          await _claimRewardedActionPoint();
          return _actionPoints > before;
        },
      ),
    );
    if (result == null || !mounted) return;

    if (result.playerWon) {
      if (_balance < result.finalBid) {
        _showToast('Teklif tutarı için yetersiz bakiye!');
        return;
      }
      if (!_consumeActionPoint()) return;
      setState(() {
        _balance -= result.finalBid;
        _lastCompletedAuctionWeek = _week;
        _ownedAuctionItemIds = {..._ownedAuctionItemIds, item.id};
        _bonusPrestige += item.prestigeBonus;
        _intelFiles += item.intelFilesBonus;
        if (item.radarReduction > 0) {
          _radar = (_radar - item.radarReduction).clamp(0.0, 1.0);
        }
        _latestTabloidHeadline =
            'GÖLGE MÜZAYEDE: "${item.title}" ${MoneyFormatter.formatTl(result.finalBid)} bedelle gizemli bir patrona satıldı!';
        _recordEvent(
          category: EventLogCategory.lifestyle,
          title: 'Müzayede Kazanıldı: ${item.title}',
          detail:
              '-${MoneyFormatter.formatTl(result.finalBid)} • ${item.rewardSummary}',
        );
        _syncRankAndRegions();
      });
      _persistState();
      _audioService.playTenderWin();
      _impactController.triggerTriumph(color: item.accentColor);
      FloatingFeedbackOverlay.show(
        context,
        text: 'MÜZAYEDE SENİN: ${item.title}!',
        color: item.accentColor,
        icon: Icons.gavel_rounded,
      );
      FloatingFeedbackOverlay.show(
        context,
        text: '-${MoneyFormatter.formatTl(result.finalBid)}',
        color: const Color(0xFFFF4D4F),
        icon: Icons.payments_outlined,
      );
      _showToast('${item.title} kazanıldı! ${item.rewardSummary}');
    } else {
      setState(() {
        _lastCompletedAuctionWeek = _week;
        _latestTabloidHeadline =
            'GÖLGE MÜZAYEDE: "${item.title}" parçası ${result.winnerName} koleksiyonuna gitti.';
      });
      _persistState();
      _audioService.playClick();
      _showToast('Müzayededen çekildin (${result.winnerName} kazandı).');
    }
  }

  Future<void> _openPoliticsTable() async {
    final chosen = await _withModalBgm(
      BgmTrack.ambient,
      () => PoliticsDialog.show(
        context,
        currentWeek: _week,
        currentBalance: _balance,
        currentNetwork: _shadowNetwork,
        actionPoints: _actionPoints,
        state: _politicsState,
        regions: _regions,
      ),
    );
    if (chosen == null || !mounted) return;

    const cost = PoliticsStateModel.fundingCashCost;
    const netCost = PoliticsStateModel.fundingNetworkCost;
    if (_balance < cost || _shadowNetwork < netCost) {
      _showToast('Fonlama için 2.500 TL ve %3 Gölge Ağı gerekiyor!');
      return;
    }
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return;
    }
    final politicsOk = await showActionConfirmDialog(
      context,
      title: 'Seçim Fonu & Lobi',
      description:
          '${chosen.candidateName} (${chosen.archetypeTitle}) kampanyasına gizli destek verilsin mi?',
      costTl: cost,
      costAp: 1,
      effectSummary: 'Belediye İlişkisi +%12 • Gölge Ağı -%3 • Kazanma şansı artar',
      confirmLabel: 'Fonla',
    );
    if (!politicsOk || !mounted) return;
    if (_balance < cost || _shadowNetwork < netCost) return;
    if (!_consumeActionPoint()) return;

    setState(() {
      _balance -= cost;
      _shadowNetwork = (_shadowNetwork - netCost).clamp(0.0, 1.0);
      if (_politicsState.fundedCandidate == chosen) {
        _politicsState.fundingCount++;
      } else {
        _politicsState.fundedCandidate = chosen;
        _politicsState.fundingCount = 1;
      }
      _boostMunicipalityRelations(0.12, onlyUnlocked: true);
      _latestTabloidHeadline =
          'SİYASET KULİSİ: ${chosen.candidateName} (${chosen.archetypeTitle}) kampanyasına gizli fon aktığı konuşuluyor.';
      _recordEvent(
        category: EventLogCategory.economy,
        title: 'Seçim Fonu: ${chosen.candidateName}',
        detail:
            '-${MoneyFormatter.formatTl(cost)} & -%3 Ağ • Tahmini kazanma şansı: %${(_politicsState.estimatedWinChance * 100).round()}',
      );
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: 'SEÇİM FONU: %${(_politicsState.estimatedWinChance * 100).round()} ŞANS',
      color: chosen.color,
      icon: Icons.how_to_vote_rounded,
    );
    _showToast(
      '${chosen.candidateName} gizlice fonlandı (Kazanma şansı: %${(_politicsState.estimatedWinChance * 100).round()}).',
    );
  }

  bool _spendFromDirtyThenClean(double amount) {
    if (_dirtyCash + _balance < amount) return false;
    if (_dirtyCash >= amount) {
      _dirtyCash -= amount;
    } else {
      final rem = amount - _dirtyCash;
      _dirtyCash = 0.0;
      _balance -= rem;
    }
    return true;
  }

  Future<void> _openSabotageDialog() async {
    final suppressedLeft = (_rivalSuppressedUntilWeek - _week).clamp(0, 99);
    final result = await _withModalBgm(
      BgmTrack.crisis,
      () => SabotageDialog.show(
        context,
        cleanBalance: _balance,
        dirtyCash: _dirtyCash,
        currentNetwork: _shadowNetwork,
        actionPoints: _actionPoints,
        assets: _assets,
        suppressedWeeksRemaining: suppressedLeft,
        manipulationUsedThisWeek: _lastManipulationWeek >= _week,
      ),
    );
    if (result == null || !mounted) return;

    if (result.type == SabotageOpType.rivalSabotage) {
      if (_dirtyCash + _balance < SabotageDialog.rivalSabotageCost) {
        _showToast('Sabotaj için yetersiz fon!');
        return;
      }
      if (_actionPoints <= 0) {
        _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
        return;
      }
      final radarDelta = _scaledRadarDelta(0.07);
      final sabOk = await showActionConfirmDialog(
        context,
        title: 'Sabotaj Operasyonu',
        description:
            'Kuzgun Ailesi\'nin depolarına sabotaj düzenlensin mi? Rakip 3 hafta bastırılır.',
        costTl: SabotageDialog.rivalSabotageCost,
        costAp: 1,
        radarIncrease: radarDelta,
        isDanger: true,
        confirmLabel: 'Sabotajı Başlat',
      );
      if (!sabOk || !mounted) return;
      if (_dirtyCash + _balance < SabotageDialog.rivalSabotageCost) return;
      if (!_consumeActionPoint()) return;
      setState(() {
        _spendFromDirtyThenClean(SabotageDialog.rivalSabotageCost);
        _rivalSuppressedUntilWeek = _week + 3;
        _radar = (_radar + radarDelta).clamp(0.0, 1.0);
        _pendingRivalMove = null;
        _latestTabloidHeadline =
            'SABOTAJ: Kuzgun Ailesi\'nin gece depolarında gizemli yangın! Rakip örgüt 3 hafta geri çekildi.';
        _recordEvent(
          category: EventLogCategory.rival,
          title: 'Kuzgun Ailesi Sabotajı',
          detail:
              'Rakip baskısı 3 hafta bastırıldı • Radar +%${(radarDelta * 100).round()}.',
        );
        _checkEndConditions();
      });
      _persistState();
      _audioService.playAlert();
      _impactController.triggerDanger(intensity: 6.5);
      FloatingFeedbackOverlay.show(
        context,
        text: 'SABOTAJ BAŞARILI: KUZGUN 3 HF BASTIRILDI!',
        color: const Color(0xFFC084FC),
        icon: Icons.local_fire_department_rounded,
      );
      _showToast('Kuzgun Ailesi 3 hafta boyunca bastırıldı!');
    } else if (result.type == SabotageOpType.marketManipulation &&
        result.targetAsset != null) {
      if (_shadowNetwork < SabotageDialog.manipulationMinNetwork) {
        _showToast('Piyasa Manipülasyonu için en az %30 Gölge Ağı gerekir!');
        return;
      }
      if (_lastManipulationWeek >= _week) {
        _showToast('Bu hafta zaten piyasa manipülasyonu yaptın.');
        return;
      }
      if (_dirtyCash + _balance < SabotageDialog.manipulationCost) {
        _showToast('Manipülasyon için yetersiz fon!');
        return;
      }
      if (!_consumeActionPoint()) return;

      final asset = result.targetAsset!;
      final radarDelta = _scaledRadarDelta(0.08);
      setState(() {
        _spendFromDirtyThenClean(SabotageDialog.manipulationCost);
        asset.currentPrice = (asset.currentPrice * 0.75)
            .clamp(asset.basePrice * 0.35, asset.basePrice * 2.5);
        asset.syncLatestPricePoint(asset.currentPrice);
        _manipulatedAssetId = asset.id;
        _manipulatedAssetRecoverWeek = _week + 1;
        _lastManipulationWeek = _week;
        _radar = (_radar + radarDelta).clamp(0.0, 1.0);
        _latestTabloidHeadline =
            'BORSA ŞOKU: ${asset.name} hakkında sızan sahte kriz haberi fiyatı bir gecede %25 çökertti!';
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Piyasa Manipülasyonu: ${asset.name}',
          detail:
              'Fiyat 1 haftalığına -%25 düştü (${MoneyFormatter.formatTl(asset.currentPrice)}) • Gelecek hafta toparlayacak.',
        );
        _checkEndConditions();
      });
      _persistState();
      AppHaptics.heavy();
      _audioService.playReward();
      _impactController.triggerDanger(intensity: 4.5);
      FloatingFeedbackOverlay.show(
        context,
        text: '${asset.name.toUpperCase()} -%25 DÜŞTÜ!',
        color: const Color(0xFF38BDF8),
        icon: Icons.trending_down_rounded,
      );
      _showToast(
        '${asset.name} fiyatı %25 düşürüldü! Ucuza topla, gelecek hafta toparlayacak.',
      );
    }
  }

  String? get _activeEventChainBannerLabel {
    final active = _activeEventChain;
    if (active == null || !active.stageReady) return null;
    final chain = EventChainsSeed.findById(active.chainId);
    if (chain == null) return null;
    return '${chain.title} (${active.currentStage}/3)';
  }

  Future<void> _openActiveEventChain() async {
    final active = _activeEventChain;
    if (active == null || !active.stageReady) return;
    final chain = EventChainsSeed.findById(active.chainId);
    if (chain == null) return;
    final stage = chain.stageByNumber(active.currentStage);

    final choice = await EventChainDialog.show(
      context,
      chain: chain,
      stage: stage,
      currentBalance: _balance,
    );
    if (choice == null || !mounted) return;

    final isFinalStage =
        choice.endsChainImmediately || active.currentStage >= chain.stages.length;

    setState(() {
      _balance = (_balance + choice.cleanCashDelta).clamp(0.0, double.infinity);
      _dirtyCash =
          (_dirtyCash + choice.dirtyCashDelta).clamp(0.0, double.infinity);
      _radar = (_radar + _scaledRadarDelta(choice.radarDelta)).clamp(0.0, 1.0);
      _shadowNetwork =
          (_shadowNetwork + choice.networkDelta).clamp(0.0, 1.0);
      _bonusPrestige += choice.prestigeDelta;
      _intelFiles += choice.intelFilesDelta;

      if (isFinalStage) {
        _completedEventChainIds = {..._completedEventChainIds, chain.id};
        _activeEventChain = null;
      } else {
        _activeEventChain = ActiveEventChainState(
          chainId: chain.id,
          currentStage: active.currentStage + 1,
          dueWeek: _week + 1,
          stageReady: false,
        );
      }

      _latestTabloidHeadline = choice.tickerHeadline;
      _recordEvent(
        category: EventLogCategory.story,
        title: '${chain.title} (${active.currentStage}/3): ${choice.stampText}',
        detail: choice.outcomeText,
      );
      _syncRankAndRegions();
      _checkEndConditions();
    });

    _persistState();
    _audioService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: '${chain.title.toUpperCase()}: ${choice.stampText}',
      color: const Color(0xFFF59E0B),
      icon: Icons.timeline_rounded,
    );
    _showToast(choice.outcomeText);
  }

  Future<void> _ascendNewGeneration() async {
    if (_currentRank.tier < 4) {
      _showToast('İmparatorluğu devretmek için İmparator rütbesine ulaşmalısın.');
      return;
    }
    final confirmed = await LegacyDialog.show(
      context,
      currentLegacy: _legacy,
    );
    if (!confirmed || !mounted) return;

    final upgradedLegacy = await _legacyService.ascendNextGeneration(_legacy);
    if (!mounted) return;
    setState(() {
      _legacy = upgradedLegacy;
    });
    _startFreshGame(_gameMode);
    FloatingFeedbackOverlay.show(
      context,
      text: 'YENİ NESİL BAŞLADI: ${upgradedLegacy.generationLabel.toUpperCase()}!',
      color: const Color(0xFFD4AF37),
      icon: Icons.auto_awesome_rounded,
    );
  }

  int get _unreadMessagesCount =>
      _shadowMessages.where((m) => !m.isRead).length;

  Set<String> _phoneContactIdsForRelationship(String relationshipId) {
    switch (relationshipId) {
      case 'rel_businesswoman':
        return const {'selin_arslan'};
      case 'rel_journalist':
        return const {'defne_karaca'};
      case 'rel_lawyer':
        return const {'maya_demir'};
      case 'rel_model':
        return const {'ece_yalcin'};
      default:
        return const {};
    }
  }

  Future<void> _openShadowChat() async {
    _audioService.playClick();
    final incomingCaller = _pendingIncomingCallerId;
    if (_pendingIncomingCallerId != null) {
      setState(() => _pendingIncomingCallerId = null);
    }
    await ShadowPhoneDialog.show(
      context,
      week: _week,
      messages: _shadowMessages,
      advisors: _advisors,
      usedCallContactIdsThisWeek: _usedCallContactIdsThisWeek,
      callLogs: _phoneCallLogs,
      isAuctionOpen: _isAuctionOpenNow,
      initialIncomingCallerId: incomingCaller,
      unlockedContactIds: _unlockedPhoneContactIds,
      contentPool: _contentPool,
      onQuickReply: _handleMessageQuickReply,
      onCallOutcome: _handlePhoneCallOutcome,
      onMessagesOpened: _markAllMessagesRead,
      onOpenMarket: () {
        if (_selectedIndex != 1) {
          _audioService.playClick();
          setState(() => _selectedIndex = 1);
        }
      },
      onOpenCharts: _openEconomyCharts,
      onOpenAuction: _openShadowAuction,
      onOpenPolitics: _openPoliticsTable,
      onOpenTenders: _openTendersDialog,
      onOpenSabotage: _openSabotageDialog,
    );
  }

  void _markAllMessagesRead() {
    if (_unreadMessagesCount <= 0) return;
    setState(() {
      for (final msg in _shadowMessages) {
        msg.isRead = true;
      }
    });
    _persistState();
  }

  void _handlePhoneCallOutcome(PhoneCallOutcome outcome) {
    if (outcome.accepted &&
        outcome.balanceDelta < 0 &&
        _balance < (-outcome.balanceDelta)) {
      _showToast('Bu çağrı teklifi için yetersiz bakiye!');
      return;
    }

    final minute = (42 + (_week * 3)) % 60;
    final hour = 21 + ((_week ~/ 4) % 3);
    final timeStr =
        'HF $_week • ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

    setState(() {
      _usedCallContactIdsThisWeek.add(outcome.contact.id);
      _phoneCallLogs.insert(
        0,
        PhoneCallLogEntry(
          contactId: outcome.contact.id,
          contactName: outcome.contact.name,
          phoneNumber: outcome.contact.phoneNumber,
          statusLabel: outcome.accepted ? 'Yanıtlandı' : 'Reddedildi',
          wasAccepted: outcome.accepted,
          timeLabel: timeStr,
          accentColor: outcome.contact.accentColor,
        ),
      );
      if (_phoneCallLogs.length > 15) {
        _phoneCallLogs.removeRange(15, _phoneCallLogs.length);
      }

      _balance = (_balance + outcome.balanceDelta).clamp(0.0, double.infinity);
      _radar =
          (_radar + _scaledRadarDelta(outcome.radarDelta)).clamp(0.0, 1.0);
      _shadowNetwork =
          (_shadowNetwork + outcome.networkDelta).clamp(0.0, 1.0);
      if (outcome.intelDelta > 0) {
        _intelFiles += outcome.intelDelta;
      }
      if (outcome.relationshipId != null && outcome.relationshipDelta != 0) {
        for (final rel in _relationships) {
          if (rel.id == outcome.relationshipId) {
            rel.relationshipLevel =
                (rel.relationshipLevel + outcome.relationshipDelta)
                    .clamp(0, 100);
            if (outcome.relationshipDelta > 0) {
              rel.weeksNeglected = 0;
            }
          }
        }
      }

      _recordEvent(
        category: outcome.contact.id == 'kuzgun'
            ? EventLogCategory.rival
            : EventLogCategory.economy,
        title:
            'Gölge Telefon: ${outcome.contact.name} (${outcome.accepted ? "Yanıtlandı" : "Reddedildi"})',
        detail: outcome.summaryNote,
      );
      _refreshAchievements();
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();

    if (outcome.accepted) {
      _audioService.playQuickReply();
      FloatingFeedbackOverlay.show(
        context,
        text: outcome.contact.acceptEffectSummary,
        color: outcome.contact.accentColor,
        icon: Icons.call_rounded,
      );
    } else {
      _audioService.playClick();
    }
    _showToast(outcome.summaryNote);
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
      msg.chosenReplyLabel = reply.label;
      msg.chosenReplyEffect = reply.effectHint;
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
    _audioService.playQuickReply();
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
    _audioService.playReward();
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
      _audioService.playPurchaseOrCash();
    } else {
      _audioService.playReward();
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
    final activeNow = await _monetizationService.refreshVipExpiry();
    if (!mounted) return;
    if (_isVip != activeNow) {
      setState(() => _isVip = activeNow);
    }
    final result = await VipStoreDialog.show(
      context,
      isVip: activeNow,
      dailyAdRewardCount: _monetizationService.dailyAdRewardCount,
      remainingDays: _monetizationService.remainingVipDays,
      expiryDateText: activeNow
          ? _monetizationService.formattedVipExpiryDate
          : null,
    );
    if (result == null || !mounted) return;

    await _monetizationService.setVip(result);
    if (!mounted) return;

    setState(() {
      _isVip = _monetizationService.isVip;
      _recordEvent(
        category: EventLogCategory.rankUp,
        title: result
            ? 'Aylık VIP Üyelik Aktif Edildi'
            : 'VIP Üyelik Sıfırlandı (Test)',
        detail: result
            ? 'Bitiş: ${_monetizationService.formattedVipExpiryDate} (${_monetizationService.remainingVipDays} gün) • Anlık ödüller ve +1 ek ücretsiz kimlik değişikliği açıldı.'
            : 'Standart reklam simülasyonu moduna dönüldü.',
      );
    });

    if (result) {
      _audioService.playReward();
      FloatingFeedbackOverlay.show(
        context,
        text: 'AYLIK VIP AKTİF! (${_monetizationService.remainingVipDays} GÜN)',
        color: const Color(0xFFD4AF37),
        icon: Icons.workspace_premium_rounded,
      );
      _showToast(
        'Aylık VIP aktif edildi! Kalan süre: ${_monetizationService.remainingVipDays} gün (${_monetizationService.formattedVipExpiryDate}).',
      );
    } else {
      _audioService.playClick();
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
        _audioService.playReward();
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

        _audioService.playReward();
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

  bool get _hasAnyActiveLoan =>
      _activeLoan != null || _bankState.loans.isNotEmpty;

  double get _totalWeeklyLoanPayment =>
      (_activeLoan?.nextPayment ?? 0.0) + _bankState.totalWeeklyBankLoanPayment;

  List<PropertyModel> get _allOwnedProperties {
    final owned = <PropertyModel>[];
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) owned.add(p);
      }
    }
    return owned;
  }

  void _handleEmergencyFundReward(double amount) {
    setState(() {
      _balance += amount;
      _recordEvent(
        category: EventLogCategory.economy,
        title: '[ACİL DESTEK FONU]',
        detail:
            'Ödüllü reklam izlenerek kasaya +${MoneyFormatter.formatTl(amount)} acil destek aktarıldı.',
      );
      _syncRankAndRegions();
      _checkEndConditions();
    });
    _audioService.playReward();
    _persistState();
    if (mounted) {
      FloatingFeedbackOverlay.show(
        context,
        text: '+${MoneyFormatter.formatTl(amount)} ACİL DESTEK!',
        color: const Color(0xFF4ADE80),
        icon: Icons.volunteer_activism_rounded,
      );
    }
  }

  Future<void> _openShadowBank() async {
    _audioService.playClick();
    await _withModalBgm(
      BgmTrack.ambient,
      () => BankDialog.show(
        context,
        bankState: _bankState,
        economicCycle: _currentCycle,
        ownedProperties: _allOwnedProperties,
        accountantLevel: _advisorLevel(AdvisorRole.accountant),
        hasFoundation: _philanthropy.hasFoundation,
        currentWeek: _week,
        getBalance: () => _balance,
        getDirtyCash: () => _dirtyCash,
        getLegacyLoan: () => _activeLoan,
        onOpenDeposit: _handleOpenDeposit,
        onBreakDeposit: _handleBreakDeposit,
        onInvestFund: _handleInvestFund,
        onRedeemFund: _handleRedeemFund,
        onTakeLoan: _handleTakeBankLoan,
        onPayOffBankLoan: _handlePayOffBankLoan,
        onPayOffLegacyLoan: _handlePayOffLegacyLoan,
        onOffshoreTransfer: _handleOffshoreTransfer,
        onOpenCashflow: _openCashflowSheet,
        onEmergencyFundEarned: _handleEmergencyFundReward,
      ),
    );
  }

  Future<void> _buyLifestyleItem(LifestyleItem item) async {
    if (_ownedLifestyleItemIds.contains(item.id)) {
      _showToast('Bu varlığa zaten sahipsin.');
      return;
    }
    if (_balance < item.buyPrice) {
      _showToast(
        'Yetersiz bakiye! Gerekli: ${MoneyFormatter.formatTl(item.buyPrice)}',
      );
      return;
    }
    final impactParts = <String>[
      if (item.weeklyUpkeep > 0)
        'Bakım: -${MoneyFormatter.formatTl(item.weeklyUpkeep)}/hf',
      if (item.weeklyIncome > 0)
        'Gelir: +${MoneyFormatter.formatTl(item.weeklyIncome)}/hf',
      if (item.bonusDescription.isNotEmpty) item.bonusDescription,
    ];
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Satın Alma Onayı',
      message: '${item.name} satın alınsın mı?',
      amountDelta: -item.buyPrice,
      currentBalance: _balance,
      weeklyImpact: impactParts.join(' • '),
      confirmLabel: 'Satın Al',
      accentColor: item.category.color,
      icon: item.icon,
    );
    if (!mounted || !confirmed) return;
    if (_ownedLifestyleItemIds.contains(item.id) || _balance < item.buyPrice) {
      return;
    }
    setState(() {
      _balance = (_balance - item.buyPrice).clamp(0.0, double.infinity);
      _ownedLifestyleItemIds = {..._ownedLifestyleItemIds, item.id};
      if (item.extraActionPoints > 0) {
        _actionPoints += item.extraActionPoints;
      }
      _recordEvent(
        category: EventLogCategory.economy,
        title: 'Yaşam Varlığı Alındı: ${item.name}',
        detail:
            '-${MoneyFormatter.formatTl(item.buyPrice)} • ${item.bonusDescription}',
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '${item.name.toUpperCase()} ALINDI!',
      color: item.category.color,
      icon: item.icon,
    );
    _showToast('${item.name} satın alındı.');
  }

  Future<void> _sellLifestyleItem(LifestyleItem item) async {
    if (!_ownedLifestyleItemIds.contains(item.id)) return;
    final refund = item.sellPrice;
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Satış Onayı',
      message:
          '${item.name} ikinci el (%${(item.sellRatio * 100).round()}) fiyatıyla satılsın mı?',
      amountDelta: refund,
      currentBalance: _balance,
      weeklyImpact: item.weeklyUpkeep > 0
          ? 'Haftalık bakım gideri (-${MoneyFormatter.formatTl(item.weeklyUpkeep)}/hf) kalkacak'
          : null,
      confirmLabel: 'Sat',
      accentColor: const Color(0xFF4ADE80),
      icon: Icons.sell_rounded,
    );
    if (!mounted || !confirmed) return;
    if (!_ownedLifestyleItemIds.contains(item.id)) return;
    setState(() {
      _ownedLifestyleItemIds = Set<String>.from(_ownedLifestyleItemIds)
        ..remove(item.id);
      _balance += refund;
      if (_actionPoints > _effectiveMaxActionPoints) {
        _actionPoints = _effectiveMaxActionPoints;
      }
      _recordEvent(
        category: EventLogCategory.economy,
        title: 'Yaşam Varlığı Satıldı: ${item.name}',
        detail:
            '+${MoneyFormatter.formatTl(refund)} (ikinci el %${(item.sellRatio * 100).round()})',
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.formatTl(refund)}',
      color: const Color(0xFF4ADE80),
      icon: Icons.sell_rounded,
    );
    _showToast('${item.name} satıldı (+${MoneyFormatter.formatTl(refund)}).');
  }

  WeeklyCashflowData _buildWeeklyCashflowData() {
    double rawPropAndTenderIncome = 0.0;
    for (final r in _regions) {
      double regionPropIncome = 0.0;
      for (final p in r.properties) {
        regionPropIncome += p.effectiveWeeklyIncome;
      }
      rawPropAndTenderIncome += regionPropIncome * r.municipalityIncomeMultiplier;
    }
    final logisticsLevel = _advisorLevel(AdvisorRole.logisticsChief);
    if (logisticsLevel > 0) {
      rawPropAndTenderIncome *= (1.0 + logisticsLevel * 0.04);
    }
    for (final tenderId in _wonTenderIds) {
      final tender = TenderCatalog.findById(tenderId);
      if (tender != null) rawPropAndTenderIncome += tender.weeklyPassiveIncome;
    }
    final politicsIncomeMult = _politicsState.isTradeBonusActiveAt(_week)
        ? 1.15
        : (_politicsState.isTradePenaltyActiveAt(_week) ? 0.92 : 1.0);
    final prisonMult = _isInPrison ? 0.50 : 1.0;
    final originIncomeMult =
        _selectedOrigin?.earlyPropertyIncomeMultiplierAt(_week) ?? 1.0;
    final combinedIncomeMult = _currentCycle.propertyIncomeMultiplier *
        politicsIncomeMult *
        prisonMult *
        originIncomeMult;

    final marketSectorIncome =
        rawPropAndTenderIncome * combinedIncomeMult +
            _calculateSynergyBonusIncome();

    double relAndAuctionOther = 0.0;
    for (final rel in _relationships) {
      if (rel.id == 'rel_businesswoman' && rel.isPerkActive) {
        relAndAuctionOther += 650.0;
      }
    }
    if (_ownedAuctionItemIds.contains(AuctionCatalog.mansionShareId)) {
      relAndAuctionOther += 450.0;
    }
    final bankExpected = _bankState.investments.fold<double>(
      0.0,
      (sum, f) {
        final ret = f.investedAmount * f.weeklyReturnRate;
        return sum + (ret.isFinite && ret > 0 ? ret : 0.0);
      },
    );
    final otherIncome =
        relAndAuctionOther * combinedIncomeMult + bankExpected;

    final lifestyleInc = _lifestyleWeeklyIncome * combinedIncomeMult;

    double propAndLuxUpkeep = 0.0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) propAndLuxUpkeep += p.weeklyUpkeep;
      }
    }
    for (final a in _luxuryAssets) {
      propAndLuxUpkeep += a.totalWeeklyUpkeep;
    }
    for (final tenderId in _wonTenderIds) {
      final tender = TenderCatalog.findById(tenderId);
      if (tender != null) propAndLuxUpkeep += tender.weeklyMaintenance;
    }
    propAndLuxUpkeep += _lifestyleMaintenanceUpkeep;

    final securityAndStaff =
        _calculateSecuritySalaries() + _lifestyleStaffSalaries;

    final advisorMult = 1.0 - _lifestyleAdvisorDiscount;
    double advisorAndContacts = 0.0;
    for (final adv in _advisors) {
      advisorAndContacts += adv.weeklySalary * advisorMult;
    }
    for (final c in _contacts) {
      if (c.isRecruited) advisorAndContacts += c.upkeep;
    }
    for (final rel in _relationships) {
      if (rel.isDating) advisorAndContacts += rel.upkeepCost;
    }
    advisorAndContacts += _philanthropy.totalWeeklyScholarshipCost;

    final grossIncome = _calculateWeeklyIncome();
    if (grossIncome > 6000.0) {
      propAndLuxUpkeep += (grossIncome - 6000.0) * 0.12;
    }

    double loans = _activeLoan?.nextPayment ?? 0.0;
    for (final bl in _bankState.loans) {
      if (bl.remainingAmount > 0 && bl.remainingWeeks > 0) {
        loans += bl.weeklyPayment;
      }
    }

    final totalNet = (marketSectorIncome + lifestyleInc + otherIncome) -
        (propAndLuxUpkeep + securityAndStaff + advisorAndContacts + loans);

    return WeeklyCashflowData(
      week: _week,
      marketSectorIncome: marketSectorIncome,
      lifestyleIncome: lifestyleInc,
      otherIncome: otherIncome,
      propertyVehicleUpkeep: propAndLuxUpkeep,
      securityStaffSalaries: securityAndStaff,
      advisorAndContactExpenses: advisorAndContacts,
      loanInstallments: loans,
      advisorDiscountPercent: _lifestyleAdvisorDiscount * 100.0,
      warningNote: totalNet < 0
          ? 'Haftalık giderlerin gelirlerini aşıyor. Bir varlığı satmayı veya yeni gelir kaynağı açmayı düşün.'
          : null,
    );
  }

  Future<void> _openCyprusExpansion() async {
    await CyprusExpansionDialog.show(
      context,
      facilityLevels: _cyprusFacilityLevels,
      currentNetwork: _shadowNetwork,
      getBalance: () => _balance,
      onBuyOrUpgrade: _handleBuyOrUpgradeCyprusFacility,
    );
  }

  bool _isProcessingCyprusAction = false;

  Future<bool> _handleBuyOrUpgradeCyprusFacility(
    CyprusFacilityModel facility,
  ) async {
    if (_isProcessingCyprusAction) return false;
    if (_shadowNetwork < CyprusExpansionCatalog.requiredNetwork) {
      _showToast('Kıbrıs operasyonları için Gölge Ağı %70 gerekli!');
      return false;
    }
    final currentLevel =
        (_cyprusFacilityLevels[facility.id] ?? 0).clamp(0, CyprusFacilityModel.maxLevel);
    if (currentLevel >= CyprusFacilityModel.maxLevel) return false;
    final isUpgrade = currentLevel > 0;
    final cost = isUpgrade
        ? facility.upgradeCostFromLevel(currentLevel)
        : facility.buyPrice;
    if (_balance < cost) {
      _showToast(
        'Yetersiz bakiye! Gerekli: ${MoneyFormatter.formatTl(cost)}',
      );
      return false;
    }
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return false;
    }
    final targetLevel = currentLevel + 1;
    final newIncome = facility.incomeAtLevel(targetLevel);
    final newUpkeep = facility.upkeepAtLevel(targetLevel);

    _isProcessingCyprusAction = true;
    try {
      final confirmed = await showConfirmActionDialog(
        context,
        title: isUpgrade
            ? 'Kıbrıs Tesis Yükseltme Onayı'
            : 'Kıbrıs Tesis Alım Onayı',
        message: isUpgrade
            ? '${facility.city.label} • ${facility.name} Sv.$targetLevel seviyesine yükseltilsin mi? (1 AP)'
            : '${facility.city.label} • ${facility.name} satın alınsın mı? (1 AP)',
        amountDelta: -cost,
        currentBalance: _balance,
        weeklyImpact:
            'Gelir: +${MoneyFormatter.formatTl(newIncome)}/hf • Bakım: -${MoneyFormatter.formatTl(newUpkeep)}/hf • ${facility.bonusBadge}',
        confirmLabel: isUpgrade ? 'Yükselt' : 'Satın Al',
        accentColor: facility.city.accentColor,
        icon: facility.fallbackIcon,
      );
      if (!mounted || !confirmed) return false;
      if (_balance < cost) return false;
      if (!_consumeActionPoint()) return false;

      setState(() {
        _balance = (_balance - cost).clamp(0.0, double.infinity);
        _cyprusFacilityLevels = {
          ..._cyprusFacilityLevels,
          facility.id: targetLevel,
        };
        if (!isUpgrade) {
          _shadowNetwork =
              (_shadowNetwork + facility.networkGainOnBuy).clamp(0.0, 1.0);
        }
        final radarDelta = facility.radarImpactOnBuy >= 0
            ? _scaledRadarDelta(facility.radarImpactOnBuy)
            : facility.radarImpactOnBuy;
        _radar = (_radar + radarDelta).clamp(0.0, 1.0);
        _recordEvent(
          category: EventLogCategory.property,
          title: isUpgrade
              ? 'Kıbrıs Yükseltme: ${facility.name} (Sv.$targetLevel)'
              : 'Kıbrıs Yatırımı: ${facility.name}',
          detail:
              '${facility.city.fullLabel} • -${MoneyFormatter.formatTl(cost)} • ${facility.bonusBadge}',
        );
        _recordEconomySnapshot();
      });
      _persistState();
    } finally {
      _isProcessingCyprusAction = false;
    }
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: isUpgrade
          ? '${facility.name.toUpperCase()} SV.$targetLevel!'
          : 'KIBRIS: ${facility.name.toUpperCase()}!',
      color: facility.city.accentColor,
      icon: facility.fallbackIcon,
    );
    _showToast(
      isUpgrade
          ? '${facility.name} Sv.$targetLevel seviyesine yükseltildi.'
          : '${facility.name} satın alındı.',
    );
    return true;
  }

  Future<void> _openCashflowSheet() async {
    await CashflowSheet.show(context, _buildWeeklyCashflowData());
  }

  bool _handleOpenDeposit(double amount, int weeks, double weeklyRate) {
    if (_bankState.depositsUsedAtWeek(_week) >=
        BankStateModel.maxDepositsPerWeek) {
      _showToast('Bu hafta en fazla 2 yeni vadeli hesap açabilirsin!');
      return false;
    }
    if (amount <= 0 || _balance < amount) {
      _showToast('Vadeli mevduat için yetersiz bakiye!');
      return false;
    }
    final isSecondThisWeek = _bankState.depositsUsedAtWeek(_week) >= 1;
    final radarPenalty = _bankState.previewDepositRadarPenalty(
      amount: amount,
      week: _week,
    );
    final deposit = DepositAccount(
      id: 'dep_${DateTime.now().microsecondsSinceEpoch}',
      amount: amount,
      weeklyInterestRate: weeklyRate,
      remainingWeeks: weeks,
      totalWeeks: weeks,
      isOffshore: false,
    );
    setState(() {
      _balance = (_balance - amount).clamp(0.0, double.infinity);
      _bankState.deposits = [..._bankState.deposits, deposit];
      if (_bankState.lastDepositWeek == _week) {
        _bankState.depositsOpenedThisWeek += 1;
      } else {
        _bankState.lastDepositWeek = _week;
        _bankState.depositsOpenedThisWeek = 1;
      }
      if (radarPenalty > 0) {
        _radar = (_radar + radarPenalty).clamp(0.0, 1.0);
      }
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_deposit_open_title',
        titleParams: {'weeks': '$weeks'},
        detailKey: 'ev_deposit_open_detail',
        detailParams: {
          'amount': MoneyFormatter.formatTl(amount),
          'total': MoneyFormatter.formatTl(deposit.maturityTotal),
        },
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    if (radarPenalty > 0) {
      final pct = (radarPenalty * 100).round();
      _showToast(
        isSecondThisWeek
            ? 'Yüksek/ardışık nakit girişi takibe takıldı: Radar +%$pct'
            : 'Yüksek nakit girişi takibe takıldı: Radar +%$pct',
      );
    }
    FloatingFeedbackOverlay.show(
      context,
      text: 'VADELİ: ${MoneyFormatter.formatTl(amount)} ($weeks hf)',
      color: const Color(0xFFD4AF37),
      icon: Icons.savings_rounded,
    );
    _showToast(
      '$weeks haftalık vadeli hesap açıldı! Vade sonu getiri: ${MoneyFormatter.formatTl(deposit.maturityTotal)}.',
    );
    return true;
  }

  void _handleBreakDeposit(DepositAccount deposit) {
    if (!_bankState.deposits.any((d) => d.id == deposit.id)) return;
    setState(() {
      _bankState.deposits =
          _bankState.deposits.where((d) => d.id != deposit.id).toList();
      _balance += deposit.amount;
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_deposit_break_title',
        detailKey: 'ev_deposit_break_detail',
        detailParams: {'amount': MoneyFormatter.formatTl(deposit.amount)},
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playClick();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.formatTl(deposit.amount)} (Faiz Yandı)',
      color: const Color(0xFFF59E0B),
      icon: Icons.warning_amber_rounded,
    );
    _showToast(
      'Vadeli hesap erken bozuldu: ${MoneyFormatter.formatTl(deposit.amount)} anapara iade edildi.',
    );
  }

  bool _handleInvestFund(BankInvestment fund, double amount) {
    if (amount <= 0 || _balance < amount) {
      _showToast('Fon yatırımı için yetersiz bakiye!');
      return false;
    }
    setState(() {
      _balance = (_balance - amount).clamp(0.0, double.infinity);
      fund.investedAmount += amount;
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_fund_invest_title',
        titleParams: {'fund': fund.name},
        detailKey: 'ev_fund_invest_detail',
        detailParams: {
          'amount': MoneyFormatter.formatTl(amount),
          'total': MoneyFormatter.formatTl(fund.investedAmount),
        },
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '${fund.name}: +${MoneyFormatter.formatTl(amount)}',
      color: fund.accentColor,
      icon: fund.icon,
    );
    _showToast(
      '${fund.name} pozisyonuna ${MoneyFormatter.formatTl(amount)} yatırıldı.',
    );
    return true;
  }

  void _handleRedeemFund(BankInvestment fund) {
    if (!fund.hasInvestment) return;
    final payout = fund.investedAmount;
    setState(() {
      fund.investedAmount = 0.0;
      _balance += payout;
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_fund_redeem_title',
        titleParams: {'fund': fund.name},
        detailKey: 'ev_fund_redeem_detail',
        detailParams: {'amount': MoneyFormatter.formatTl(payout)},
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.formatTl(payout)}',
      color: const Color(0xFF4ADE80),
      icon: Icons.monetization_on_outlined,
    );
    _showToast('${fund.name} bozuldu: +${MoneyFormatter.formatTl(payout)}.');
  }

  bool _handleTakeBankLoan(LoanOffer offer, PropertyModel? collateral) {
    if (_bankState.lastLoanWeek >= _week) {
      _showToast('Bu hafta zaten kredi başvurusu yaptın! Yeni hafta bekle.');
      return false;
    }
    final ownedProps = _allOwnedProperties;
    final totalPropVal =
        ownedProps.fold<double>(0.0, (sum, p) => sum + p.price);
    final maxLimit = _bankState.maxCreditLimit(
      ownedPropertiesCount: ownedProps.length,
      totalPropertyValue: totalPropVal,
    );
    final currentDebt =
        _bankState.totalBankLoansDebt + (_activeLoan?.remainingDebt ?? 0.0);
    final remainingLimit = (maxLimit - currentDebt).clamp(0.0, double.infinity);
    if (offer.principal > remainingLimit) {
      _showToast('Kredi limitin bu paket için yetersiz!');
      return false;
    }

    final rawRate = offer.interestRate * _bankState.interestRateModifier;
    final effectiveRate =
        (rawRate - (collateral != null ? 0.04 : 0.0)).clamp(0.06, 0.40);
    final totalRepay = offer.principal * (1.0 + effectiveRate);
    final weeklyPay = totalRepay / offer.totalWeeks;
    final loan = BankLoan(
      id: 'loan_${DateTime.now().microsecondsSinceEpoch}',
      title: offer.title,
      principal: offer.principal,
      remainingAmount: totalRepay,
      weeklyPayment: weeklyPay,
      interestRate: effectiveRate,
      remainingWeeks: offer.totalWeeks,
      collateralPropertyId: collateral?.id,
      collateralPropertyTitle: collateral?.title,
    );

    setState(() {
      _balance += offer.principal;
      _bankState.lastLoanWeek = _week;
      _bankState.loans = [..._bankState.loans, loan];
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_loan_taken_title',
        titleParams: {'loan': offer.title},
        detailKey: 'ev_loan_taken_detail',
        detailParams: {
          'principal': MoneyFormatter.formatTl(offer.principal),
          'weekly': MoneyFormatter.formatTl(weeklyPay),
          'weeks': '${offer.totalWeeks}',
        },
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.formatTl(offer.principal)}',
      color: const Color(0xFF4ADE80),
      icon: Icons.account_balance_rounded,
    );
    _showToast(
      '${offer.title} onaylandı: +${MoneyFormatter.formatTl(offer.principal)} (${MoneyFormatter.formatTl(weeklyPay)}/hf).',
    );
    return true;
  }

  bool _handlePayOffBankLoan(BankLoan loan) {
    final payoff = loan.remainingAmount;
    if (_balance < payoff) {
      _showToast('Erken kapatma için yetersiz bakiye!');
      return false;
    }
    setState(() {
      _balance = (_balance - payoff).clamp(0.0, double.infinity);
      _bankState.loans =
          _bankState.loans.where((l) => l.id != loan.id).toList();
      _bankState.creditScore =
          (_bankState.creditScore + 18).clamp(0, BankStateModel.maxCreditScore);
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_loan_paid_early_title',
        titleParams: {'loan': loan.title},
        detailKey: 'ev_loan_paid_early_detail',
        detailParams: {
          'amount': MoneyFormatter.formatTl(payoff),
          'boost': '18',
          'score': '${_bankState.creditScore}',
        },
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: 'BORÇ KAPATILDI! NOT +18',
      color: const Color(0xFF4ADE80),
      icon: Icons.check_circle_outline_rounded,
    );
    _showToast(
      '${loan.title} erken kapatıldı! Kredi notun ${_bankState.creditScore}/1000 oldu.',
    );
    return true;
  }

  bool _handlePayOffLegacyLoan() {
    if (_activeLoan == null) return false;
    final payoff = _activeLoan!.remainingDebt;
    if (_balance < payoff) {
      _showToast('Erken kapatma için yetersiz bakiye!');
      return false;
    }
    final title = _activeLoan!.title;
    setState(() {
      _balance = (_balance - payoff).clamp(0.0, double.infinity);
      _activeLoan = null;
      _bankState.creditScore =
          (_bankState.creditScore + 15).clamp(0, BankStateModel.maxCreditScore);
      _recordEvent(
        category: EventLogCategory.economy,
        titleKey: 'ev_loan_paid_early_title',
        titleParams: {'loan': title},
        detailKey: 'ev_loan_paid_early_detail',
        detailParams: {
          'amount': MoneyFormatter.formatTl(payoff),
          'boost': '15',
          'score': '${_bankState.creditScore}',
        },
      );
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: 'BORÇ KAPATILDI! NOT +15',
      color: const Color(0xFF4ADE80),
      icon: Icons.check_circle_outline_rounded,
    );
    _showToast('Mevcut borcun erken kapatıldı! Kredi notu +15.');
    return true;
  }

  bool _handleOffshoreTransfer({required bool toDeposit}) {
    if (_dirtyCash < 100.0) {
      _showToast('Offshore aktarım için en az 100 TL İzli Para gerekli!');
      return false;
    }
    final feeRate = BankStateModel.offshoreCommissionRate(
      accountantLevel: _advisorLevel(AdvisorRole.accountant),
      hasFoundation: _philanthropy.hasFoundation,
    );
    final gross = _dirtyCash;
    final netTransfer = gross * (1.0 - feeRate);

    setState(() {
      _dirtyCash = 0.0;
      if (toDeposit) {
        final offshoreDep = DepositAccount(
          id: 'offshore_${DateTime.now().microsecondsSinceEpoch}',
          amount: netTransfer,
          weeklyInterestRate: 0.032,
          remainingWeeks: 4,
          totalWeeks: 4,
          isOffshore: true,
        );
        _bankState.deposits = [..._bankState.deposits, offshoreDep];
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Offshore Vadeli Aktarımı (4 Hafta)',
          detail:
              '${MoneyFormatter.formatTl(gross)} İzli Para -> ${MoneyFormatter.formatTl(netTransfer)} Offshore Vadeli (%${(feeRate * 100).toStringAsFixed(1)} komisyon).',
        );
      } else {
        BankInvestment? realEstate;
        for (final f in _bankState.investments) {
          if (f.id == 'fund_real_estate') {
            realEstate = f;
            break;
          }
        }
        if (realEstate != null) {
          realEstate.investedAmount += netTransfer;
        } else {
          _balance += netTransfer;
        }
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Offshore Fon Aktarımı (Gayrimenkul)',
          detail:
              '${MoneyFormatter.formatTl(gross)} İzli Para -> ${MoneyFormatter.formatTl(netTransfer)} Gayrimenkul Fonu (%${(feeRate * 100).toStringAsFixed(1)} komisyon).',
        );
      }
      _recordEconomySnapshot();
    });
    _persistState();
    _audioService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: toDeposit
          ? 'OFFSHORE VADELİ: +${MoneyFormatter.formatTl(netTransfer)}'
          : 'GAYRİMENKUL FONU: +${MoneyFormatter.formatTl(netTransfer)}',
      color: const Color(0xFF38BDF8),
      icon: Icons.public_rounded,
    );
    _showToast(
      toDeposit
          ? '${MoneyFormatter.formatTl(netTransfer)} 4 haftalık Offshore Vadeliye aktarıldı!'
          : '${MoneyFormatter.formatTl(netTransfer)} Gayrimenkul Fonuna aktarıldı!',
    );
    return true;
  }

  PlayerAlignmentInfo get _currentAlignment => AlignmentService.resolve(
        darkChoices: _darkChoicesCount,
        cleanChoices: _cleanChoicesCount,
        philanthropyScore: _philanthropy.philanthropyScore,
        policeRelation: _policeRelation.relation,
      );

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
    final currentTotalWealth = _calculateWealthBreakdown().total;
    double peakWealth = currentTotalWealth > _balance
        ? currentTotalWealth
        : _balance;
    for (final snap in _economyHistory) {
      if (snap.totalWealth > peakWealth) {
        peakWealth = snap.totalWealth;
      }
    }
    final unlockedAch = _achievements.where((a) => a.isCompleted).length;
    final nextBonus = (_legacy.legacyLoyaltyBonus > 0
            ? _legacy.legacyLoyaltyBonus
            : 0.05)
        .clamp(0.05, 0.15);

    final cyprusOwnedCount = CyprusExpansionCatalog.allFacilities
        .where((f) => (_cyprusFacilityLevels[f.id] ?? 0) > 0)
        .length;
    final cyprusConquered =
        cyprusOwnedCount >= CyprusExpansionCatalog.allFacilities.length ? 1 : 0;

    return EndGameStatsModel(
      weeksSurvived: _week,
      finalBalance: _balance,
      peakWealth: peakWealth,
      highestRank: _rankService.rankByTier(highestRankTier),
      peakWeeklyIncome: peakIncome,
      ownedPropertiesCount: ownedProps,
      totalPropertiesCount: totalProps,
      totalUpgradesCount: totalUpgrades,
      recruitedContactsCount: recruitedCount,
      totalContactsCount: _contacts.length,
      resolvedCrisesCount: _resolvedCrisesCount,
      conqueredRegionsCount: conqueredCount + cyprusConquered,
      totalRegionsCount: _regions.length + 1,
      rivalHostileMovesCount: _rivalHostileMovesCount,
      unlockedAchievementsCount: unlockedAch,
      totalAchievementsCount:
          _achievements.isNotEmpty ? _achievements.length : 12,
      nextRunLoyaltyBonus: nextBonus,
      gameMode: _gameMode,
      alignmentInfo: _currentAlignment,
    );
  }

  void _checkEndConditions() {
    if (_radar >= 1.0) {
      if (!_isInPrison) {
        final rawWeeks = 3 + _lifestyleRandom.nextInt(3); // 3..5 hafta
        final legalLevel = _advisorLevel(AdvisorRole.legalMole);
        final reduction = (legalLevel >= 3 ? 2 : (legalLevel >= 1 ? 1 : 0)) +
            _policeRelation.prisonWeeksReduction;
        _isInPrison = true;
        _prisonWeeksLeft = (rawWeeks - reduction).clamp(2, 5);
        _radar = 0.75;
        _impactController.triggerDanger(intensity: 8.5);
        _audioService.playPrisonLock();
        _latestTabloidHeadline =
            'ŞAFAK OPERASYONU: Ünlü gölge patron $_prisonWeeksLeft haftalığına tutuklanarak cezaevine gönderildi!';
        _recordEvent(
          category: EventLogCategory.crisis,
          title: 'Cezaevine Düştün ($_prisonWeeksLeft Hafta)',
          detail:
              'Radar %100 oldu! Kurmayların dışarıda işleri %50 verimle yürütüyor.',
        );
        _shadowMessages = [
          ShadowMessageModel(
            id: 'msg_prison_w$_week',
            week: _week,
            senderName: 'Savcı Emeklisi Tarık',
            senderRole: 'Hukuk Kanalı',
            category: ShadowMessageCategory.rivalThreat,
            body:
                'Tutuklama kararı çıktı. İçerideki bağlantıları kullan ya da kefaletle erken tahliye ol!',
            isRead: false,
          ),
          ..._shadowMessages,
        ].take(20).toList();
      }
      return;
    } else if (_inflation >= 1.0) {
      _isGameOver = true;
      _isVictory = false;
      _endTitle = 'Ekonomik Çöküş!';
      _endDescription =
          'Çok hızlı alım yaptığın için piyasa kilitlendi. Hükümet olağanüstü hal ilan edip para birimini tekrar sıfırladı.';
      _awardCompletedRunLegacy(isVictory: false);
    } else if (_loyalty <= 0.0) {
      _isGameOver = true;
      _isVictory = false;
      _endTitle = 'İçeriden İhanet!';
      _endDescription =
          'Sadakat sıfıra düştü. Güvendiğin kuklalardan biri seni savcılığa ihbar etti.';
      _awardCompletedRunLegacy(isVictory: false);
    } else if (_regions.every((r) => r.isConquered)) {
      if (_gameMode.allowsClassicVictory) {
        _isGameOver = true;
        _isVictory = true;
        _endTitle = 'Gölge İmparator!';
        _endDescription =
            'Mahalleden ülkeye kadar tüm ekonomiyi ve hükümeti sessizce ele geçirdin. Artık yeni kuralları sen yazıyorsun.';
        _audioService.playVictory();
        _awardCompletedRunLegacy(isVictory: true);
        _modeUnlockProgress = _modeUnlockProgress.copyWith(
          victories: _modeUnlockProgress.victories + 1,
          hardModeMaxWeek: _gameMode == GameMode.hard
              ? max(_modeUnlockProgress.hardModeMaxWeek, _week)
              : _modeUnlockProgress.hardModeMaxWeek,
        );
        _saveService.saveModeUnlockProgress(_modeUnlockProgress);
        if (_gameMode == GameMode.hard && !_legacy.hasConqueredHardMode) {
          _legacy = _legacy.withHardModeConquered();
          _legacyService.saveLegacy(_legacy);
        }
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

  void _awardCompletedRunLegacy({required bool isVictory}) {
    if (_recordedRunLegacyBonus) return;
    _recordedRunLegacyBonus = true;
    _legacy = _legacy.withCompletedRun(isVictory: isVictory);
    _legacyService.saveLegacy(_legacy);
  }

  void _nextTurn({RivalMoveModel? preRolledRivalMove}) {
    AppHaptics.heavy();
    final prevCycle = _currentCycle;
    final nextWeek = _week + 1;
    final newCycle = _economyCycleService.cycleForWeek(nextWeek);
    final didCycleChange = newCycle.type != prevCycle.type;
    final income = _calculateWeeklyIncome();
    final upkeep = _calculateWeeklyUpkeep();
    final legacyLoanPayment = _activeLoan?.nextPayment ?? 0.0;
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
          difficulty: _difficulty,
          isSuppressed: nextWeek <= _rivalSuppressedUntilWeek,
          isTruceActive: nextWeek <= _rivalTruceUntilWeek,
        );
    final effectiveRivalPenalty = hasBodyguard
        ? rivalMove.incomePenalty * 0.5
        : rivalMove.incomePenalty;
    final effectiveRivalRadarBase = hasBodyguard
        ? rivalMove.radarDelta * 0.5
        : rivalMove.radarDelta;
    final effectiveRivalRadarDelta = effectiveRivalRadarBase > 0
        ? effectiveRivalRadarBase *
            (_selectedOrigin?.kuzgunRadarMultiplier ?? 1.0)
        : effectiveRivalRadarBase;
    final bankTick = _weeklySimulationService.processBankWeek(
      bankState: _bankState,
      cycle: newCycle,
      random: _lifestyleRandom,
    );
    final loanPayment = legacyLoanPayment + bankTick.bankLoansDue;
    final net = income +
        laundering.net +
        bankTick.totalBankCashInflow -
        upkeep -
        loanPayment -
        effectiveRivalPenalty;
    String extraMessage = '';
    late WeeklySimulationReport simReport;
    late BankLoanSettlementResult loanSettlement;

    setState(() {
      _week = nextWeek;
      if (_gameMode == GameMode.hard &&
          _week > _modeUnlockProgress.hardModeMaxWeek) {
        _modeUnlockProgress = _modeUnlockProgress.copyWith(
          hardModeMaxWeek: _week,
        );
        _saveService.saveModeUnlockProgress(_modeUnlockProgress);
      }
      _actionPoints = _effectiveMaxActionPoints;
      _usedCallContactIdsThisWeek.clear();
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
          titleKey: 'ev_cycle_change_title',
          titleParams: {'cycle': newCycle.localizedTitle},
          detail: newCycle.localizedEffectSummary,
        );
        extraMessage += ' [${newCycle.localizedShortTag}]';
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
      if (_ownedAuctionItemIds.contains(AuctionCatalog.armoredId)) {
        _radar = (_radar - 0.02).clamp(0.0, 1.0);
      }
      if (_lifestyleWeeklyRadarDrop > 0) {
        _radar = (_radar - _lifestyleWeeklyRadarDrop).clamp(0.0, 1.0);
      }
      if (_lifestyleWeeklyLoyaltyGain > 0) {
        _loyalty = (_loyalty + _lifestyleWeeklyLoyaltyGain).clamp(0.0, 1.0);
      }
      final cyprusRadarDelta = CyprusExpansionCatalog.calculateWeeklyRadarDelta(
        _cyprusFacilityLevels,
      );
      if (cyprusRadarDelta != 0) {
        _radar = (_radar + cyprusRadarDelta).clamp(0.0, 1.0);
      }
      if (_politicsState.isSecurityPenaltyActiveAt(nextWeek)) {
        _radar = (_radar + 0.02).clamp(0.0, 1.0);
        extraMessage += ' [SİYASET BASKISI: Radar +%2]';
      }
      // Merkezi 5 Aşamalı Haftalık Simülasyon Döngüsü (Gelir/İmar -> Hayırseverlik -> Emniyet/Radar -> İkili Yol -> Dinamik Unvan)
      simReport = _weeklySimulationService.processWeek(
        targetWeek: nextWeek,
        regions: _regions,
        currentShadowNetwork: _shadowNetwork,
        currentRadar: _radar,
        totalWeeklyIncome: income,
        totalWeeklyUpkeep: upkeep,
        netCashChange: net,
        philanthropy: _philanthropy,
        policeRelation: _policeRelation,
        hasPoliceChiefRecruited: _hasPoliceChiefRecruited,
        darkChoicesCount: _darkChoicesCount,
        cleanChoicesCount: _cleanChoicesCount,
        rivalMove: rivalMove,
        silentRadarDrop: silentRadarDrop,
        passiveModeRadarHeat: _gameMode.weeklyPassiveRadarHeat,
        hasWatchman: hasWatchman,
        bankTick: bankTick,
      );
      if (bankTick.maturedDepositsPayout > 0) {
        _recordEvent(
          category: EventLogCategory.economy,
          titleKey: 'ev_deposit_matured_title',
          titleParams: {'count': '${bankTick.maturedDepositsCount}'},
          detailKey: 'ev_deposit_matured_detail',
          detailParams: {
            'payout': MoneyFormatter.formatTl(bankTick.maturedDepositsPayout),
          },
        );
        extraMessage +=
            ' Vadeli: +${MoneyFormatter.formatTl(bankTick.maturedDepositsPayout)}.';
      }
      if (bankTick.fundReturnCash > 0.01) {
        extraMessage +=
            ' Fonlar: +${MoneyFormatter.formatTl(bankTick.fundReturnCash)}.';
      }
      if (bankTick.fundValuationLoss > 0.01) {
        extraMessage +=
            ' Fon Dalgalanması: -${MoneyFormatter.formatTl(bankTick.fundValuationLoss)}.';
      }
      if (simReport.publicWorksRadarDrop > 0) {
        _radar = (_radar - simReport.publicWorksRadarDrop).clamp(0.0, 1.0);
        extraMessage +=
            ' Hayır Eserleri (-%${(simReport.publicWorksRadarDrop * 100).toStringAsFixed(1)} Radar).';
      }
      if (simReport.loyaltyGain > 0) {
        _loyalty = (_loyalty + simReport.loyaltyGain).clamp(0.0, 1.0);
      }
      if (simReport.reputationGain > 0) {
        extraMessage += ' Temiz Yüz (+${simReport.reputationGain} İtibar).';
      }
      if (simReport.bonusIntelFiles > 0) {
        _intelFiles += simReport.bonusIntelFiles;
        extraMessage += ' [Devlet Kulisi: +${simReport.bonusIntelFiles} Dosya]';
      }
      if (simReport.triggeredDualCrisisId != null &&
          _activeLifestyleCrisisId == null) {
        final idx = initialCrisisDeck
            .indexWhere((c) => c.id == simReport.triggeredDualCrisisId);
        if (idx >= 0) {
          _crisisIndex = idx;
        }
      }
      if (simReport.highRadarWarningTriggered) {
        _recordEvent(
          category: EventLogCategory.crisis,
          title: simReport.featuredEventTitle,
          detail: simReport.featuredEventDetail,
        );
      }
      if (simReport.didAlignmentTitleChange) {
        _recordEvent(
          category: EventLogCategory.rankUp,
          title: 'Yeni Kimlik Unvanı: ${simReport.updatedAlignment.title}',
          detail: simReport.updatedAlignment.subtitle,
        );
      }
      // Karanlık / Zor mod haftalık pasif takip ve radar baskısı
      if (_gameMode.weeklyPassiveRadarHeat > 0) {
        _radar = (_radar + _gameMode.weeklyPassiveRadarHeat).clamp(0.0, 1.0);
        extraMessage +=
            ' [KARANLIK MOD: Radar +%${(_gameMode.weeklyPassiveRadarHeat * 100).round()}]';
      }

      // 8 haftalık seçim sonuçlanması (Hafta 8, 16, 24...)
      if (nextWeek % PoliticsStateModel.electionPeriodWeeks == 0 &&
          _politicsState.fundedCandidate != null &&
          _politicsState.lastElectionWeek < nextWeek) {
        final backed = _politicsState.fundedCandidate!;
        final won =
            _lifestyleRandom.nextDouble() <= _politicsState.estimatedWinChance;
        _politicsState.activeResultCandidate = backed;
        _politicsState.didWinActiveTerm = won;
        _politicsState.activeTermUntilWeek = nextWeek + (won ? 8 : 4);
        _politicsState.lastElectionWeek = nextWeek;
        _politicsState.fundedCandidate = null;
        _politicsState.fundingCount = 0;
        if (won) {
          _boostMunicipalityRelations(0.15, onlyUnlocked: false);
        }

        final headline = won
            ? 'SEÇİM SONUCU: ${backed.candidateName} kazandı! ${backed.winBonusSummary}.'
            : 'SEÇİM SONUCU: Desteklediğin ${backed.candidateName} kaybetti! ${backed.lossPenaltySummary}.';
        _latestTabloidHeadline = headline;
        _recordEvent(
          category: EventLogCategory.economy,
          title: won
              ? 'Seçim Zaferi: ${backed.candidateName}'
              : 'Seçim Kaybı: ${backed.candidateName}',
          detail: won ? backed.winBonusSummary : backed.lossPenaltySummary,
        );
        extraMessage += won ? ' [SEÇİM ZAFERİ!]' : ' [SEÇİM KAYBI]';
      }

      // Borsa manipülasyonu yapılan emtianın ertesi hafta toparlanması
      if (_manipulatedAssetId != null &&
          nextWeek >= _manipulatedAssetRecoverWeek) {
        for (final asset in _assets) {
          if (asset.id == _manipulatedAssetId) {
            asset.currentPrice = (asset.currentPrice * 1.33)
                .clamp(asset.basePrice * 0.4, asset.basePrice * 2.5);
            asset.syncLatestPricePoint(asset.currentPrice);
            _latestTabloidHeadline =
                'PİYASA TOPARLANDI: ${asset.name} sert düşüşün ardından yeniden yükselişe geçti!';
            break;
          }
        }
        _manipulatedAssetId = null;
        _manipulatedAssetRecoverWeek = 0;
      }

      // 3 Haftalık Olay Zinciri ilerletme veya yeni zincir başlatma
      if (_activeEventChain != null &&
          !_activeEventChain!.stageReady &&
          nextWeek >= _activeEventChain!.dueWeek) {
        _activeEventChain = ActiveEventChainState(
          chainId: _activeEventChain!.chainId,
          currentStage: _activeEventChain!.currentStage,
          dueWeek: nextWeek,
          stageReady: true,
        );
        final chain = EventChainsSeed.findById(_activeEventChain!.chainId);
        if (chain != null) {
          _shadowMessages = [
            ShadowMessageModel(
              id: 'msg_chain_${chain.id}_s${_activeEventChain!.currentStage}_w$nextWeek',
              week: nextWeek,
              senderName: 'Operasyon Hattı',
              senderRole: chain.badgeLabel,
              category: ShadowMessageCategory.intelBrief,
              body:
                  '"${chain.title}" (${_activeEventChain!.currentStage}/3) yeni aşaması hazır! Üstteki hedef çubuğundan kararını ver.',
              isRead: false,
            ),
            ..._shadowMessages,
          ].take(20).toList();
        }
      } else if (_activeEventChain == null) {
        for (final chain in EventChainsSeed.allChains) {
          if (!_completedEventChainIds.contains(chain.id) &&
              nextWeek >= chain.minStartWeek) {
            _activeEventChain = ActiveEventChainState(
              chainId: chain.id,
              currentStage: 1,
              dueWeek: nextWeek,
              stageReady: true,
            );
            _shadowMessages = [
              ShadowMessageModel(
                id: 'msg_chain_start_${chain.id}_w$nextWeek',
                week: nextWeek,
                senderName: 'Operasyon Hattı',
                senderRole: chain.badgeLabel,
                category: ShadowMessageCategory.intelBrief,
                body:
                    'Yeni 3 haftalık operasyon: "${chain.title}" (1/3). Üstteki hedef çubuğuna tıklayarak ilk kararını ver.',
                isRead: false,
              ),
              ..._shadowMessages,
            ].take(20).toList();
            break;
          }
        }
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

      loanSettlement = _weeklySimulationService.settleBankLoans(
        bankState: _bankState,
        paidOnTime: upkeepPaid,
        hadAnyLoanDue: loanPayment > 0.01,
      );
      if (loanSettlement.defaulted) {
        _recordEvent(
          category: EventLogCategory.crisis,
          titleKey: 'ev_loan_default_title',
          detailKey: 'ev_loan_default_detail',
          detailParams: {
            'delta': '${loanSettlement.creditScoreDelta}',
            'score': '${_bankState.creditScore}',
          },
        );
        extraMessage +=
            ' [KREDİ NOTU ${loanSettlement.creditScoreDelta} -> ${_bankState.creditScore}]';
      } else if (loanSettlement.closedLoansCount > 0) {
        _recordEvent(
          category: EventLogCategory.economy,
          title: 'Banka Kredisi Tamamlandı!',
          detail:
              '${loanSettlement.closedLoansCount} kredi kapandı • Kredi Notu +${loanSettlement.creditScoreDelta} (${_bankState.creditScore}/1000).',
        );
        extraMessage +=
            ' Banka kredisi kapandı (Not: ${_bankState.creditScore})!';
      }

      if (upkeepPaid && _activeLoan != null && legacyLoanPayment > 0) {
        _activeLoan!.remainingDebt =
            (_activeLoan!.remainingDebt - legacyLoanPayment)
                .clamp(0.0, double.infinity);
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

      // Medya Patronu haftalık Prestij katkısı & Kurmay sadakat takibi
      final mediaLvl = _advisorLevel(AdvisorRole.mediaMogul);
      if (mediaLvl > 0) {
        _bonusPrestige += mediaLvl * 3;
      }
      final advDecay =
          5.0 * _perkService.contactLoyaltyDecayMultiplier(_activePerks);
      for (final adv in _advisors) {
        if (!adv.isHired) continue;
        adv.loyalty = (adv.loyalty - advDecay).clamp(0.0, 100.0);
        if (adv.hasLeakRisk && _lifestyleRandom.nextDouble() < 0.35) {
          _radar = (_radar + 0.04).clamp(0.0, 1.0);
          _latestTabloidHeadline =
              'SIZINTI: Düşük sadakatli kurmay ${adv.name} Kuzgun Ailesi\'ne bilgi sızdırdı (Radar +%4)!';
          _recordEvent(
            category: EventLogCategory.rival,
            title: 'Kurmay Sızıntısı: ${adv.name}',
            detail: 'Sadakat %30 altında kaldı; Kuzgun Ailesi istihbarat aldı (Radar +%4).',
          );
          extraMessage += ' [KURMAY SIZINTISI: ${adv.name}]';
        }
      }

      // Cezaevi süresi geri sayımı
      if (_isInPrison) {
        _prisonWeeksLeft = (_prisonWeeksLeft - 1).clamp(0, 99);
        if (_prisonWeeksLeft <= 0) {
          _isInPrison = false;
          _radar = 0.50;
          _latestTabloidHeadline =
              'TAHLİYE: Cezaevinden çıkan gölge patron yeniden şehrin sokaklarında!';
          _recordEvent(
            category: EventLogCategory.crisis,
            title: 'Tahliye Oldun!',
            detail: 'Ceza süresi tamamlandı; işlerin tam verimle devam ediyor.',
          );
          extraMessage += ' [TAHLİYE OLDUN!]';
        }
      }

      // Bağlı kişilerin haftalık sadakat değişimi (Demir Disiplin kaybı yarıya, Acımasız zorluk 1.5x artırır)
      final decayMultiplier =
          _perkService.contactLoyaltyDecayMultiplier(_activePerks) *
              _difficulty.loyaltyDecayMultiplier;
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
          triggerChance: ((0.48 + _gameMode.crisisFrequencyBonus) *
                  _difficulty.crisisFrequencyMultiplier)
              .clamp(0.0, 0.92),
        );
        if (triggeredLifestyle != null) {
          _activeLifestyleCrisisId = triggeredLifestyle.id;
          _pendingIncomingCallerId = 'ece_yalcin';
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
        _pendingIncomingCallerId = 'kuzgun';
        _economyEngine.applyMarketShock(
          _assets,
          intensity: 0.05,
          isNegative: true,
        );
        _recordEvent(
          category: EventLogCategory.rival,
          title: '${rivalMove.familyName}: ${rivalMove.title}',
          detail: rivalMove.description,
        );
      }
      // Gölge Hat şifreli mesaj kutusuna yalnızca tanışılmış kişi veya aktif
      // kurmay varsa cooldown havuzundan tekrarsız mesaj düşür.
      if (_unlockedPhoneContactIds.isNotEmpty ||
          _advisors.any((a) => a.isHired) ||
          _relationships.any((r) => r.isDating)) {
        final incomingMessages = ShadowMessageGenerator.generateForWeek(
          week: nextWeek,
          random: _lifestyleRandom,
          isRivalHostile: rivalMove.isHostileAction,
          hasActiveRelationships: _relationships.any((r) => r.isDating),
          existingMessages: _shadowMessages,
          contentPool: _contentPool,
        );
        if (incomingMessages.isNotEmpty) {
          _shadowMessages = [...incomingMessages, ..._shadowMessages]
              .take(20)
              .toList();
        }
      }

      _refreshAchievements();
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _rivalAiService.saveLastMove(rivalMove);
    _persistState();
    _syncBaseBgm();
    if (didCycleChange && newCycle.type == EconomicCycleType.goldenAge) {
      _audioService.playTriumphMoment(duration: const Duration(seconds: 10));
    }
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
    if (bankTick.maturedDepositsPayout > 0) {
      FloatingFeedbackOverlay.show(
        context,
        text:
            'VADELİ ÖDEME: +${MoneyFormatter.formatTl(bankTick.maturedDepositsPayout)}',
        color: const Color(0xFFD4AF37),
        icon: Icons.savings_rounded,
      );
    }
    if (loanSettlement.defaulted) {
      _audioService.playCrisisAlarm();
      _impactController.triggerDanger(intensity: 6.0);
      FloatingFeedbackOverlay.show(
        context,
        text:
            'KREDİ TEMERRÜDÜ! NOT: ${_bankState.creditScore}/1000',
        color: const Color(0xFFFF4D4F),
        icon: Icons.account_balance_rounded,
      );
    }
    if (simReport.didAlignmentTitleChange) {
      FloatingFeedbackOverlay.show(
        context,
        text: 'YENİ UNVAN: ${simReport.updatedAlignment.title.toUpperCase()}',
        color: simReport.updatedAlignment.color,
        icon: simReport.updatedAlignment.icon,
      );
    }
    if (simReport.highRadarWarningTriggered) {
      _audioService.playCrisisAlarm();
      _impactController.triggerDanger(intensity: 6.0);
      FloatingFeedbackOverlay.show(
        context,
        text: simReport.featuredEventTitle,
        color: const Color(0xFFFF4D4F),
        icon: Icons.warning_amber_rounded,
      );
    }
    if (rivalMove.isHostileAction) {
      _audioService.playAlert();
      _impactController.triggerDanger(intensity: 5.5);
      FloatingFeedbackOverlay.show(
        context,
        text: '${rivalMove.familyName.toUpperCase()}: ${rivalMove.title}',
        color: const Color(0xFFC084FC),
        icon: Icons.visibility_rounded,
      );
    } else {
      _audioService.playMessageReceived();
    }
    if (net < 0) {
      _showToast(
        'Dikkat: Haftalık nakit akışı negatif (${MoneyFormatter.formatTl(net)})! Bilanço\'yu kontrol et.',
      );
    } else {
      _showToast('Hafta $_week.$extraMessage');
    }
  }

  Future<void> _requestNextTurnWithReport() async {
    if (_isProcessingTurn) return;
    _isProcessingTurn = true;
    try {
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
        difficulty: _difficulty,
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
    final hasWatchman = _isSecurityHired(SecurityCatalog.watchmanId);
    final previewTotalUpkeep = upkeepExcludingSecurity + securitySalaries;
    final previewRivalPenalty = hasBodyguard
        ? _pendingRivalMove!.incomePenalty * 0.5
        : _pendingRivalMove!.incomePenalty;
    final bankPreview = _weeklySimulationService.previewBankWeek(
      bankState: _bankState,
      cycle: _currentCycle,
    );
    final previewTotalLoanPayment =
        (_activeLoan?.nextPayment ?? 0.0) + bankPreview.bankLoansDue;
    final previewLoanTitle = _activeLoan?.title ??
        (_bankState.loans.isNotEmpty
            ? (_bankState.loans.length == 1
                ? _bankState.loans.first.title
                : '${_bankState.loans.length} Aktif Banka Kredisi')
            : null);
    final previewNet = totalIncome +
        laundering.net +
        bankPreview.totalBankCashInflow -
        previewTotalUpkeep -
        previewTotalLoanPayment -
        previewRivalPenalty;
    final simPreview = _weeklySimulationService.previewWeek(
      targetWeek: nextWeek,
      regions: _regions,
      currentShadowNetwork: _shadowNetwork,
      currentRadar: _radar,
      totalWeeklyIncome: totalIncome,
      totalWeeklyUpkeep: previewTotalUpkeep,
      netCashChange: previewNet,
      philanthropy: _philanthropy,
      policeRelation: _policeRelation,
      hasPoliceChiefRecruited: _hasPoliceChiefRecruited,
      darkChoicesCount: _darkChoicesCount,
      cleanChoicesCount: _cleanChoicesCount,
      rivalMove: _pendingRivalMove!,
      silentRadarDrop: silentRadarDrop,
      passiveModeRadarHeat: _gameMode.weeklyPassiveRadarHeat,
      hasWatchman: hasWatchman,
      bankTick: bankPreview,
    );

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
      expectedLoanInstallment: previewTotalLoanPayment,
      activeLoanTitle: previewLoanTitle,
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
      simulationSummary: simPreview,
    );

    _audioService.playWeekTransition();
    await WeekTransitionOverlay.play(
      context,
      nextWeek: nextWeek,
      hasRivalActivity: _pendingRivalMove!.isHostileAction,
    );
    if (!mounted) return;

    final confirmed = await NewspaperDialog.show(context, newspaperData);
    if (confirmed && mounted) {
      final prevCycleType = _currentCycle.type;
      final rolledMove = _pendingRivalMove;
      _nextTurn(preRolledRivalMove: rolledMove);

      final isPeriodicEdition = _week > 1 && _week % 4 == 0;
      final cycleShifted = _currentCycle.type != prevCycleType;
      final isMajorEvent = (rolledMove?.isHostileAction ?? false) ||
          _radar >= 0.75 ||
          cycleShifted ||
          _isInPrison;

      if (mounted && !_isGameOver && (isPeriodicEdition || isMajorEvent)) {
        final leadAsset = _assets.reduce(
          (a, b) => a.changePercent.abs() >= b.changePercent.abs() ? a : b,
        );
        final edition = NewsFlashPoolSeed.buildEdition(
          week: _week,
          balance: _balance,
          radar: _radar,
          cycleTitle: _currentCycle.localizedTitle,
          leadAssetName: leadAsset.name,
          leadAssetPrice: leadAsset.currentPrice,
          leadAssetChangePercent: leadAsset.changePercent,
          weeksUntilElection: _politicsState.weeksUntilNextElection(_week),
          philanthropyScore: _philanthropy.philanthropyScore,
          hasActivePoliticsTerm: _politicsState.hasActiveTermAt(_week),
          didWinPoliticsTerm: _politicsState.didWinActiveTerm,
          rivalMoveTitle: rolledMove?.title ?? 'Yeraltı sessizliğini koruyor',
          isRivalHostile: rolledMove?.isHostileAction ?? false,
          cycleShifted: cycleShifted,
          isInPrison: _isInPrison,
          difficultyLabel: _difficulty.label,
          poolService: _contentPool,
          random: _lifestyleRandom,
        );
        await NewsFlashDialog.show(context, edition);
      }

      // Kurmay İhanet / Sadakat İkilemi kontrolü (en az 3 hafta arayla, 10 hafta cooldown)
      if (mounted &&
          !_isGameOver &&
          !_isInPrison &&
          (_week - _lastAdvisorDilemmaWeek) >= 3) {
        final dilemma = AdvisorDilemmaCatalog.pickWeeklyDilemma(
          advisors: _advisors,
          week: _week,
          random: _lifestyleRandom,
          triggerChance:
              (0.28 * _difficulty.crisisFrequencyMultiplier).clamp(0.15, 0.70),
          contentPool: _contentPool,
        );
        if (dilemma != null) {
          _lastAdvisorDilemmaWeek = _week;
          final chosenOpt = await _withModalBgm(
            BgmTrack.crisis,
            () => AdvisorDilemmaDialog.show(
              context,
              event: dilemma,
              currentBalance: _balance,
            ),
          );
          if (chosenOpt != null && mounted) {
            _applyAdvisorDilemmaOutcome(dilemma, chosenOpt);
          }
        }
      }
    }
    } finally {
      _isProcessingTurn = false;
    }
  }

  void _applyAdvisorDilemmaOutcome(
    AdvisorDilemmaEvent event,
    AdvisorDilemmaOption opt,
  ) {
    setState(() {
      _balance = (_balance + opt.balanceDelta).clamp(0.0, double.infinity);
      _radar = (_radar + _scaledRadarDelta(opt.radarDelta)).clamp(0.0, 1.0);
      _shadowNetwork = (_shadowNetwork + opt.networkDelta).clamp(0.0, 1.0);
      _intelFiles = (_intelFiles + opt.intelFilesDelta).clamp(0, 999);
      for (final adv in _advisors) {
        if (adv.id == event.advisorId) {
          adv.loyalty = (adv.loyalty + opt.loyaltyDelta).clamp(0.0, 100.0);
          break;
        }
      }
      _recordEvent(
        category: EventLogCategory.crisis,
        title: 'Kurmay İkilemi: ${event.advisorName}',
        detail: '${opt.label} • ${opt.outcomeNote}',
      );
      _refreshAchievements();
      _checkEndConditions();
    });
    _persistState();
    if (opt.loyaltyDelta >= 0) {
      _audioService.playReward();
    } else {
      _audioService.playCrisisAlarm();
    }
    FloatingFeedbackOverlay.show(
      context,
      text: opt.outcomeNote,
      color: opt.accentColor,
      icon: event.fallbackIcon,
    );
    _showToast(opt.outcomeNote);
  }

  Future<void> _buyProperty(RegionModel region, PropertyModel prop) async {
    if (prop.isOwned) return;
    if (_balance < prop.price) {
      _showToast('Yetersiz bakiye!');
      return;
    }
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return;
    }
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Mülk Devralma Onayı',
      message: '${region.name} bölgesindeki "${prop.title}" satın alınsın mı? (1 AP)',
      amountDelta: -prop.price,
      currentBalance: _balance,
      weeklyImpact:
          'Gelir: +${MoneyFormatter.formatTl(prop.weeklyIncome)}/hf • Bakım: -${MoneyFormatter.formatTl(prop.weeklyUpkeep)}/hf',
      confirmLabel: 'Devral',
      accentColor: const Color(0xFFD4AF37),
      icon: Icons.domain_add_rounded,
    );
    if (!mounted || !confirmed) return;
    if (prop.isOwned || _balance < prop.price) return;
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
        titleKey: 'ev_prop_bought_title',
        titleParams: {'prop': prop.title},
        detailKey: 'ev_prop_bought_detail',
        detailParams: {
          'region': region.name,
          'price': MoneyFormatter.format(prop.price),
        },
      );
      _refreshAchievements();
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    AppHaptics.medium();
    final activatedSynergy = _synergyService.activeSynergyForRegion(region);
    if (!hadSynergyBefore && activatedSynergy != null) {
      _audioService.playReward();
      FloatingFeedbackOverlay.show(
        context,
        text:
            'SİNERJİ: ${activatedSynergy.synergy.title} (+%${activatedSynergy.synergy.bonusPercent})',
        color: const Color(0xFFD4AF37),
        icon: Icons.auto_awesome_rounded,
      );
    } else {
      _audioService.playPurchaseOrCash();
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
        titleKey: prop.isSilent ? 'ev_prop_silent_title' : 'ev_prop_active_title',
        titleParams: {'prop': prop.title},
        detailKey:
            prop.isSilent ? 'ev_prop_silent_detail' : 'ev_prop_active_detail',
        detailParams: {'income': MoneyFormatter.format(prop.weeklyIncome)},
      );
      _syncRankAndRegions();
    });
    _persistState();

    if (prop.isSilent) {
      _audioService.playClick();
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
        _audioService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text:
              'SİNERJİ AKTİF: ${activatedSynergy.synergy.title} (+%${activatedSynergy.synergy.bonusPercent})',
          color: const Color(0xFFD4AF37),
          icon: Icons.auto_awesome_rounded,
        );
      } else {
        _audioService.playClick();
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

  Future<void> _upgradeProperty(RegionModel region, PropertyModel prop) async {
    if (!prop.canUpgrade) return;
    final cost = prop.upgradeCost *
        _perkService.propertyUpgradeCostMultiplier(_activePerks);
    if (_balance < cost) {
      _showToast('Yükseltme için yetersiz bakiye!');
      return;
    }
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return;
    }
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Yükseltme Onayı',
      message:
          '"${prop.title}" seviye ${prop.level + 1} düzeyine yükseltilsin mi? (1 AP)',
      amountDelta: -cost,
      currentBalance: _balance,
      weeklyImpact: 'Bölge geliri ve ağ gücü kalıcı olarak artacak',
      confirmLabel: 'Yükselt',
      accentColor: const Color(0xFF38BDF8),
      icon: Icons.upgrade_rounded,
    );
    if (!mounted || !confirmed) return;
    if (!prop.canUpgrade || _balance < cost) return;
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
        titleKey: 'ev_prop_upgraded_title',
        titleParams: {'prop': prop.title, 'level': '${prop.level}'},
        detailKey: 'ev_prop_upgraded_detail',
        detailParams: {
          'cost': MoneyFormatter.format(cost),
          'income': MoneyFormatter.format(prop.weeklyIncome),
        },
      );
      _refreshAchievements();
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playUpgrade();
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

  Future<void> _buyAsset(AssetModel asset, int qty, bool isBlackMarket) async {
    final unitPrice = isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final totalCost = unitPrice * qty;
    if (_balance < totalCost) {
      _showToast('Yetersiz bakiye!');
      return;
    }
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return;
    }
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Alım Onayı',
      message:
          '$qty ${asset.unit} ${asset.name} (${isBlackMarket ? "Kara Borsa" : "Resmi"}) alınsın mı? (1 AP)',
      amountDelta: -totalCost,
      currentBalance: _balance,
      weeklyImpact: 'Birim fiyat: ${MoneyFormatter.formatTl(unitPrice)}',
      confirmLabel: 'Al',
      accentColor:
          isBlackMarket ? const Color(0xFFFB923C) : const Color(0xFFD4AF37),
      icon: Icons.candlestick_chart_rounded,
    );
    if (!mounted || !confirmed) return;
    if (_balance < totalCost) return;
    if (!_consumeActionPoint()) return;
    setState(() {
      final qtyEffect = qty.clamp(1, 10);
      final riskMult = asset.isHighRisk ? 1.55 : 1.0;
      _balance -= totalCost;
      asset.recordPurchase(qty, unitPrice);
      _economyEngine.applyBuyPressure(
        asset,
        (isBlackMarket ? 0.015 : 0.012) * qtyEffect,
      );
      if (!isBlackMarket) {
        _radar = (_radar + _scaledRadarDelta(0.008 * qtyEffect * riskMult))
            .clamp(0.0, 1.0);
      } else {
        _shadowNetwork = (_shadowNetwork + 0.003 * qtyEffect).clamp(0.0, 1.0);
        if (asset.isHighRisk) {
          _radar = (_radar + _scaledRadarDelta(0.010 * qtyEffect))
              .clamp(0.0, 1.0);
        }
      }
      _inflation = (_inflation + 0.0025 * qtyEffect).clamp(0.0, 1.0);
      if (asset.id == 'gold_kg') {
        _achievementState = _achievementState.copyWith(hasBoughtGold: true);
      }
      _refreshAchievements();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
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

  Future<void> _sellAsset(AssetModel asset, int qty, bool isBlackMarket) async {
    if (qty <= 0 || asset.ownedQuantity < qty) return;
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return;
    }
    final unitPrice = isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final perkSellMult = _perkService.marketSellMultiplier(_activePerks);
    final cycleBlackMarketMult =
        isBlackMarket ? _currentCycle.blackMarketSellMultiplier : 1.0;
    final totalGain = unitPrice * qty * perkSellMult * cycleBlackMarketMult;
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Satış Onayı',
      message:
          '$qty ${asset.unit} ${asset.name} (${isBlackMarket ? "Kara Borsa • İzli Para" : "Resmi"}) satılsın mı? (1 AP)',
      amountDelta: totalGain,
      currentBalance: isBlackMarket ? _dirtyCash : _balance,
      weeklyImpact: isBlackMarket
          ? 'Kazanç izli (dirty) nakit bakiyesine eklenecek'
          : 'Kazanç temiz nakit bakiyesine eklenecek',
      confirmLabel: 'Sat',
      accentColor:
          isBlackMarket ? const Color(0xFFFB923C) : const Color(0xFF4ADE80),
      icon: Icons.sell_rounded,
    );
    if (!mounted || !confirmed) return;
    if (qty <= 0 || asset.ownedQuantity < qty) return;
    if (!_consumeActionPoint()) return;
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
    _audioService.playPurchaseOrCash();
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

    final legalMoleLevel = _advisorLevel(AdvisorRole.legalMole);
    final legalDiscount = (1.0 - (legalMoleLevel * 0.04)).clamp(0.80, 1.0);
    final muniShieldMult =
        MunicipalityHelper.crisisPenaltyMultiplier(_regions);
    final penaltyMult = _gameMode.crisisPenaltyMultiplier *
        _difficulty.crisisPenaltyMultiplier *
        legalDiscount *
        muniShieldMult;
    final effectiveBalanceDelta = usedIntelFile
        ? 0.0
        : (choice.balanceDelta < 0
            ? choice.balanceDelta * penaltyMult
            : choice.balanceDelta);
    if (_balance + effectiveBalanceDelta < 0) {
      _showToast('Bu hamle için yetersiz bakiye!');
      return;
    }
    final activeCard = _currentCrisisCard;
    final isKuzgunCrisis =
        activeCard.source.toLowerCase().contains('kuzgun') ||
            activeCard.title.toLowerCase().contains('kuzgun') ||
            activeCard.description.toLowerCase().contains('kuzgun');
    final effectiveRadarDelta = usedIntelFile
        ? 0.0
        : _scaledRadarDelta(choice.radarDelta, isKuzgunCrisis: isKuzgunCrisis);
    final effectiveLoyaltyDelta = usedIntelFile
        ? 0.0
        : (choice.loyaltyDelta < 0
            ? choice.loyaltyDelta * penaltyMult
            : choice.loyaltyDelta);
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
        if (choice.philanthropyDelta != 0) {
          _philanthropy.philanthropyScore =
              (_philanthropy.philanthropyScore + choice.philanthropyDelta)
                  .clamp(0, 100);
        }
        if (choice.policeDelta != 0) {
          _policeRelation.relation =
              (_policeRelation.relation + choice.policeDelta).clamp(0, 100);
        }
        if (choice.rivalSuppressWeeks > 0) {
          _rivalSuppressedUntilWeek = max(
            _rivalSuppressedUntilWeek,
            _week + choice.rivalSuppressWeeks,
          );
          if (_rivalHostileMovesCount > 0) {
            _rivalHostileMovesCount =
                (_rivalHostileMovesCount - 1).clamp(0, 999);
          }
        }
        if (choice.pathType == MoralPathType.darkPath) {
          _darkChoicesCount++;
        } else if (choice.pathType == MoralPathType.cleanHands) {
          _cleanChoicesCount++;
        }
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
      _economyEngine.applyMarketShock(
        _assets,
        intensity: isCleanClosure ? 0.03 : 0.06,
        isNegative: !isCleanClosure,
      );
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _audioService.playCrisisClosed(isCleanClosure: isCleanClosure);
    if (!isCleanClosure) {
      _impactController.triggerDanger(intensity: 5.0);
    }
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
      if (contact.id == 'police_chief') {
        _policeRelation.relation =
            (_policeRelation.relation + 25).clamp(0, 100);
      }
      _refreshAchievements();
      _syncRankAndRegions();
      _recordEconomySnapshot();
      _checkEndConditions();
    });
    _persistState();
    _audioService.playPurchaseOrCash();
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
    _audioService.playPurchaseOrCash();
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
      _recordEconomySnapshot();
      _checkEndConditions();
    });

    _persistState();
    _audioService.playReward();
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
      _audioService.playReward();
    } else {
      _audioService.playClick();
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
    _audioService.playReward();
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
          triggerChance:
              ((0.32 + _gameMode.crisisFrequencyBonus * 0.5) *
                      _difficulty.crisisFrequencyMultiplier)
                  .clamp(0.0, 0.85),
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
    _audioService.playReward();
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

  Future<void> _buyLuxuryAsset(LuxuryAssetModel asset) async {
    if (!asset.canBuyMore) return;
    if (_balance < asset.buyPrice) {
      _showToast('Bu lüks varlık için yetersiz bakiye!');
      return;
    }

    final radarDelta = _scaledRadarDelta(asset.radarImpact);
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Lüks Alım Onayı',
      message: '${asset.name} satın alınsın mı?',
      amountDelta: -asset.buyPrice,
      currentBalance: _balance,
      weeklyImpact:
          'Prestij +${asset.prestigePoints} • Radar +%${(radarDelta * 100).round()}',
      confirmLabel: 'Satın Al',
      accentColor: const Color(0xFFD4AF37),
      icon: asset.categoryType.icon,
    );
    if (!mounted || !confirmed) return;
    if (!asset.canBuyMore || _balance < asset.buyPrice) return;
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
    _audioService.playPurchaseOrCash();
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

  Future<void> _sellLuxuryAsset(LuxuryAssetModel asset) async {
    if (!asset.isOwned) return;
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Satış Onayı',
      message: '${asset.name} ikinci el fiyatıyla satılsın mı?',
      amountDelta: asset.sellPrice,
      currentBalance: _balance,
      confirmLabel: 'Sat',
      accentColor: const Color(0xFF4ADE80),
      icon: Icons.monetization_on_outlined,
    );
    if (!mounted || !confirmed) return;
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
    _audioService.playPurchaseOrCash();
    FloatingFeedbackOverlay.show(
      context,
      text: '+${MoneyFormatter.formatTl(asset.sellPrice)}',
      color: const Color(0xFF4ADE80),
      icon: Icons.monetization_on_outlined,
    );
    _showToast('${asset.name} satıldı: +${MoneyFormatter.formatTl(asset.sellPrice)}');
  }

  Future<void> _startDating(RelationshipModel person) async {
    if (person.isDating) return;
    const cost = RelationshipModel.startDatingCost;
    if (_balance < cost) {
      _showToast('Tanışma daveti için yetersiz bakiye!');
      return;
    }
    final confirmed = await showConfirmActionDialog(
      context,
      title: 'Tanışma & İlişki Onayı',
      message:
          '${person.name} (${person.profession}) ile tanışıp ilişki başlatılsın mı?',
      amountDelta: -cost,
      currentBalance: _balance,
      weeklyImpact:
          'Telefon Rehberine eklenecek • Bakım: -${MoneyFormatter.formatTl(person.upkeepCost)}/hf',
      confirmLabel: 'Tanış',
      accentColor: person.accentColor,
      icon: Icons.favorite_rounded,
    );
    if (!mounted || !confirmed) return;
    if (person.isDating || _balance < cost) return;

    setState(() {
      _balance -= cost;
      person.isDating = true;
      person.affection = 45.0;
      person.weeksNeglected = 0;
      person.lastInteractionWeek = _week;
      final newContactIds = _phoneContactIdsForRelationship(person.id);
      if (newContactIds.isNotEmpty) {
        _unlockedPhoneContactIds = {
          ..._unlockedPhoneContactIds,
          ...newContactIds,
        };
      }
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
    _audioService.playReward();
    FloatingFeedbackOverlay.show(
      context,
      text: 'İLİŞKİ BAŞLADI: ${person.name}',
      color: person.accentColor,
      icon: Icons.favorite_rounded,
    );
    _showToast('${person.name} ile ilişki başladı!');
  }

  Future<void> _interactRelationship(
    RelationshipModel person,
    RelationshipInteractionType type,
  ) async {
    if (!person.isDating) return;

    switch (type) {
      case RelationshipInteractionType.dinner:
        if (person.relationshipLevel >= 100) {
          _showToast('${person.name} ile ilgi seviyesi zaten %100.');
          return;
        }
        if (person.lastDinnerWeek >= _week) {
          _showToast('${person.name} ile bu hafta zaten yemeğe çıktın!');
          return;
        }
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
          person.lastDinnerWeek = _week;
          _latestTabloidHeadline =
              'MAGAZİN: ${person.name} ile Boğaz\'da baş başa akşam yemeği görüntülendi.';
        });
        _persistState();
        _audioService.playClick();
        FloatingFeedbackOverlay.show(
          context,
          text: '${person.name}: İlgi +14',
          color: const Color(0xFFF472B6),
          icon: Icons.restaurant_rounded,
        );
        _showToast('${person.name} ile akşam yemeği (Seviye: %${person.relationshipLevel}).');
        break;

      case RelationshipInteractionType.spendTimeAp:
        if (person.relationshipLevel >= 100) {
          _showToast('${person.name} ile ilgi seviyesi zaten %100.');
          return;
        }
        if (!_consumeActionPoint()) return;
        setState(() {
          person.relationshipLevel = (person.relationshipLevel + 18).clamp(0, 100);
          person.weeksNeglected = 0;
          person.lastInteractionWeek = _week;
          _latestTabloidHeadline =
              'CEMİYET KULİSİ: ${person.name} ile özel bir sanat sergisinde baş başa görüldün.';
        });
        _persistState();
        _audioService.playReward();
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
        _audioService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'YATTA TATİL: ${person.name} +28',
          color: const Color(0xFF2DD4BF),
          icon: Icons.sailing_rounded,
        );
        _showToast('${person.name} yatta tatile bayıldı (Seviye: %${person.relationshipLevel})!');
        break;

      case RelationshipInteractionType.giftJewelry:
        if (person.relationshipLevel >= 100) {
          _showToast('${person.name} ile ilgi seviyesi zaten %100.');
          return;
        }
        if (person.lastGiftWeek >= _week) {
          _showToast('${person.name} için bu hafta zaten hediye verdin!');
          return;
        }
        final ownedJewelries = _luxuryAssets
            .where((item) =>
                item.categoryType == LuxuryCategory.jewelry && item.isOwned)
            .toList();
        if (ownedJewelries.isEmpty) {
          _showToast(
            'Hediye etmek için Yaşam → Mücevher sekmesinden takı satın almalısın!',
          );
          return;
        }
        final selectedJewelry = await _showJewelryGiftPickerDialog(
          person: person,
          items: ownedJewelries,
        );
        if (selectedJewelry == null || !mounted) return;
        if (!selectedJewelry.isOwned || person.lastGiftWeek >= _week) return;
        final giftedName = selectedJewelry.name;
        final affectionGain = selectedJewelry.affectionBonus;
        setState(() {
          selectedJewelry.ownedCount =
              (selectedJewelry.ownedCount - 1).clamp(0, 999);
          person.relationshipLevel =
              (person.relationshipLevel + affectionGain).clamp(0, 100);
          person.weeksNeglected = 0;
          person.lastInteractionWeek = _week;
          person.lastGiftWeek = _week;
          _latestTabloidHeadline =
              'CEMİYET: ${person.name}, hediye edilen "$giftedName" ile davette göz kamaştırdı!';
          _recordEvent(
            category: EventLogCategory.lifestyle,
            title: 'Mücevher Hediyesi: ${person.name}',
            detail:
                '$giftedName hediye edildi • İlgi +$affectionGain (Güncel: %${person.relationshipLevel}).',
          );
        });
        _persistState();
        AppHaptics.medium();
        _audioService.playReward();
        FloatingFeedbackOverlay.show(
          context,
          text: 'HEDİYE: ${person.name} +$affectionGain%!',
          color: const Color(0xFFD4AF37),
          icon: Icons.diamond_rounded,
        );
        _showToast(
          '${person.name} hediyeni çok beğendi ($giftedName • İlgi +$affectionGain% • Seviye: %${person.relationshipLevel})!',
        );
        break;
    }
  }

  Future<LuxuryAssetModel?> _showJewelryGiftPickerDialog({
    required RelationshipModel person,
    required List<LuxuryAssetModel> items,
  }) {
    return showDialog<LuxuryAssetModel>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF10141D),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: const Color(0xFFE879F9).withValues(alpha: 0.7),
            width: 1.3,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 460),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.card_giftcard_rounded,
                      color: Color(0xFFE879F9),
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Hediye Seç • ${person.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(null),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white60,
                        size: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Envanterindeki takılardan birini seç. Hediye edilen takı 1 adet eksilir (Mevcut İlgi: %${person.relationshipLevel}).',
                  style: const TextStyle(fontSize: 10.6, color: Colors.white60),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () => Navigator.of(ctx).pop(item),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B28),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: const Color(0xFFE879F9)
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  item.imagePath,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 48,
                                    height: 48,
                                    color: const Color(0xFF1E2433),
                                    child: const Icon(
                                      Icons.diamond_rounded,
                                      color: Color(0xFFE879F9),
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Elde: x${item.ownedCount} • İlgi +%${item.affectionBonus}',
                                      style: const TextStyle(
                                        fontSize: 10.4,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFF5D0FE),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFFE879F9),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Color(0xFF333C4F)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(null),
                  child: const Text('Vazgeç'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

    if (!_hasSeenIntro) {
      return IntroStoryScreen(
        onComplete: _completeIntroWithOrigin,
      );
    }

    if (_profile == null) {
      return ProfileScreen(
        initialPhotoSlots: _photoSlots,
        selectedGameMode: _gameMode,
        selectedDifficulty: _difficulty,
        onDifficultyChanged: _handleDifficultyChanged,
        modeUnlockProgress: _modeUnlockProgress,
        isVip: _isVip,
        onOpenVipStore: _openVipStore,
        selectedScenario: _startingScenario,
        currentLanguage: LocalizationService.instance.language,
        onLanguageChanged: (lang) =>
            LocalizationService.instance.setLanguage(lang),
        onGameModeChanged: (mode) {
          if (_modeUnlockProgress.isModeUnlocked(mode, isVip: _isVip)) {
            setState(() => _initGame(mode: mode));
          }
        },
        onScenarioChanged: (scenario) {
          setState(() => _initGame(scenario: scenario));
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
        modeUnlockProgress: _modeUnlockProgress,
        isVip: _isVip,
        onOpenVipStore: _openVipStore,
        onRestart: _startFreshGame,
      );
    }

    final counterOpReady = _lastCounterOpWeek < _week;
    final upgradeCostMult =
        _perkService.propertyUpgradeCostMultiplier(_activePerks);
    final weeklyGrossIncome = _calculateWeeklyIncome();
    final weeklyTotalExpense =
        _calculateWeeklyUpkeep() + _totalWeeklyLoanPayment;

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
        weeklyGrossIncome: weeklyGrossIncome,
        weeklyExpense: weeklyTotalExpense,
        isAuctionOpen: _isAuctionOpenNow,
        onBuyProperty: _buyProperty,
        onUpgradeProperty: _upgradeProperty,
        onTogglePropertySilent: _togglePropertySilent,
        onOpenRivalOps: _openRivalCounterOps,
        onOpenAuction: _openShadowAuction,
        onOpenPolitics: _openPoliticsTable,
        onOpenTenders: _openTendersDialog,
        onOpenSabotage: _openSabotageDialog,
        onOpenAdvisors: _openAdvisorsDialog,
        onOpenEconomyCharts: _openEconomyCharts,
        onOpenCyprus: _openCyprusExpansion,
        cyprusOwnedCount:
            _cyprusFacilityLevels.values.where((lvl) => lvl > 0).length,
      ),
      MarketScreen(
        assets: _assets,
        currentBalance: _balance,
        economicCycle: _currentCycle,
        cycleWeeksRemaining: _economyCycleService.weeksRemainingInCycle(_week),
        hasActiveLoan: _hasAnyActiveLoan,
        isAuctionOpen: _isAuctionOpenNow,
        weeksUntilAuction: _auctionService.weeksUntilNextAuction(_week),
        onBuy: _buyAsset,
        onSell: _sellAsset,
        onNextTurn: _requestNextTurnWithReport,
        onOpenBank: _openShadowBank,
        onOpenAuction: _openShadowAuction,
        onOpenTenders: _openTendersDialog,
        onOpenCharts: _openEconomyCharts,
      ),
      NetworkScreen(
        contacts: _contacts,
        securityUnits: _securityUnits,
        policeRelation: _policeRelation,
        currentNetwork: _shadowNetwork,
        currentWeek: _week,
        intelFiles: _intelFiles,
        truceWeeksRemaining: _truceWeeksRemaining,
        counterOpReady: counterOpReady,
        hiredAdvisorsCount: _advisors.where((a) => a.isHired).length,
        totalAdvisorsCount: _advisors.length,
        philanthropyScore: _philanthropy.philanthropyScore,
        weeksUntilElection: _politicsState.weeksUntilNextElection(_week),
        currentRadar: _radar,
        hostileMovesCount: _rivalHostileMovesCount,
        suppressedWeeksRemaining:
            (_rivalSuppressedUntilWeek - _week).clamp(0, 99),
        isRuthlessDifficulty: _difficulty == GameDifficulty.ruthless,
        latestRivalMoveTitle: _latestRivalMove?.title,
        kuzgunStockPrice: _assets
            .where((a) => a.id == 'kuzgun_holding')
            .map((a) => a.currentPrice)
            .firstOrNull,
        kuzgunStockChangePercent: _assets
            .where((a) => a.id == 'kuzgun_holding')
            .map((a) => a.changePercent)
            .firstOrNull,
        onRecruit: _recruitContact,
        onPayHushMoney: _payContactHushMoney,
        onUseSpecialAction: _useContactSpecialAction,
        onSecurityScan: _runSecurityScan,
        onToggleSecurityUnit: _toggleSecurityUnit,
        onOpenRivalOps: _openRivalCounterOps,
        onOpenPolitics: _openPoliticsTable,
        onOpenPhilanthropy: _openPhilanthropyDialog,
        onOpenSabotage: _openSabotageDialog,
        onOpenAdvisors: _openAdvisorsDialog,
        onDonatePolice: _handleDonatePolice,
        onTipOffRival: _handleTipOffRivalDawnRaid,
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
      LifestyleTabScreen(
        totalPrestige: _calculateTotalPrestige(),
        currentBalance: _balance,
        actionPoints: _actionPoints,
        currentWeek: _week,
        weeklyIncome: _buildWeeklyCashflowData().totalIncome,
        weeklyExpense: _buildWeeklyCashflowData().totalExpense,
        weeklyNetCashflow: _buildWeeklyCashflowData().netCashflow,
        luxuryAssets: _luxuryAssets,
        relationships: _relationships,
        ownsAnyYacht: _ownsAnyYacht,
        ownedJewelryCount: _ownedJewelryCount,
        canHostParty: _canHostParty,
        partyUsedThisWeek: _partyUsedThisWeek,
        ownedLifestyleItemIds: _ownedLifestyleItemIds,
        onOpenPartyDialog: _openPartyDialog,
        onOpenCashflow: _openCashflowSheet,
        onBuyLuxury: _buyLuxuryAsset,
        onSellLuxury: _sellLuxuryAsset,
        onStartDating: _startDating,
        onInteractRelationship: _interactRelationship,
        onBuyLifestyleItem: _buyLifestyleItem,
        onSellLifestyleItem: _sellLifestyleItem,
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

    return ScreenImpactWrapper(
      controller: _impactController,
      child: AtmosphereTintLayer(
        cycleType: _currentCycle.type,
        radar: _radar,
        isInPrison: _isInPrison,
        isCrisisTab: _selectedIndex == 3,
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
              child: Column(
                children: [
                  _buildTopStatusPanel(),
                  MarketTickerBar(
                    assets: _assets,
                    onTapAsset: () {
                      if (_selectedIndex != 1) {
                        _audioService.playClick();
                        setState(() => _selectedIndex = 1);
                        _syncBaseBgm();
                      }
                    },
                    onTapCharts: _openEconomyCharts,
                  ),
                  ActiveObjectiveBar(
                    hasUrgentCrisis: hasUrgentCrisis,
                    activeEventChainLabel: _activeEventChainBannerLabel,
                    isAuctionOpen: _isAuctionOpenNow,
                    ownedPropertiesCount: ownedPropertiesCount,
                    hasCoolingRelationship: hasCoolingRelationship,
                    actionPoints: _actionPoints,
                    onOpenEventChain: _openActiveEventChain,
                    onOpenAuction: _openShadowAuction,
                    onNavigateTab: (tabIndex) {
                      if (tabIndex != _selectedIndex) {
                        _audioService.playClick();
                        setState(() => _selectedIndex = tabIndex);
                        _syncBaseBgm();
                      }
                    },
                  ),
                  if (!_hasSeenOnboarding && _week <= 3)
                    OnboardingBanner(
                      week: _week,
                      onDismiss: () {
                        setState(() => _hasSeenOnboarding = true);
                        _persistState();
                      },
                      onQuickAction: () {
                        if (_week == 1) {
                          _openAdvisorsDialog();
                        } else if (_week == 2) {
                          setState(() => _selectedIndex = 1);
                          _syncBaseBgm();
                        } else {
                          setState(() => _hasSeenOnboarding = true);
                          _persistState();
                        }
                      },
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: screens[_selectedIndex],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationMenu(
              items: _buildNavItems(),
              selectedIndex: _selectedIndex,
              onItemSelected: (index) {
                if (index != _selectedIndex) {
                  if (index == 3) {
                    _audioService.playCrisisAlarm();
                  } else {
                    _audioService.playClick();
                  }
                }
                setState(() => _selectedIndex = index);
                _syncBaseBgm();
              },
            ),
          ),
          DangerVignetteOverlay(
            isHighRadar: _radar >= 0.70,
            isCrisisActive: _selectedIndex == 3,
          ),
          if (_isInPrison)
            Positioned.fill(
              child: PrisonOverlay(
                weeksLeft: _prisonWeeksLeft,
                currentBalance: _balance,
                bailCost: _currentBailCost,
                hasLegalMoleAdvisor: _advisorLevel(AdvisorRole.legalMole) > 0,
                prisonActionUsedThisWeek: _prisonActionUsedWeek >= _week,
                hiredAdvisorsCount: _advisors.where((a) => a.isHired).length,
                onAction: _handlePrisonAction,
              ),
            ),
        ],
      ),
      ),
    );
  }

  Widget _buildTopStatusPanel() {
    final loc = LocalizationService.instance;
    final income = _calculateWeeklyIncome();
    final upkeep = _calculateWeeklyUpkeep();
    final net = income - upkeep;
    final avatarIndex = (_profile?.avatarIndex ?? 0)
        .clamp(0, ProfileScreen.avatarIcons.length - 1);
    final avatarIcon = ProfileScreen.avatarIcons[avatarIndex];
    final avatarColor = ProfileScreen.avatarColors[avatarIndex];

    final isWideTopBar = MediaQuery.sizeOf(context).width >= 560;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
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
            children: [
              Expanded(
                child: InkWell(
                  onTap: _openEditProfile,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6, top: 2, bottom: 2),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: avatarColor.withValues(alpha: 0.2),
                          backgroundImage: _topAvatarPhotoBytes != null
                              ? MemoryImage(_topAvatarPhotoBytes!)
                              : null,
                          child: _topAvatarPhotoBytes == null
                              ? Icon(avatarIcon, size: 13, color: avatarColor)
                              : null,
                        ),
                        if (isWideTopBar) ...[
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
                        ],
                        const SizedBox(width: 5),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _currentRank.color.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    _currentRank.color.withValues(alpha: 0.6),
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
                                Flexible(
                                  child: Text(
                                    _currentRank.localizedTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: _currentRank.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Büyük, belirgin ve kolay tıklanır Telefon / İstihbarat Butonu
                  Tooltip(
                    message: _pendingIncomingCallerId != null
                        ? (loc.isEnglish
                            ? 'Incoming Encrypted Call!'
                            : 'Gelen Şifreli Çağrı!')
                        : (loc.isEnglish
                            ? 'Shadow Phone & Intel'
                            : 'Gölge Telefon & İstihbarat'),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2, right: 3),
                      child: InkWell(
                        onTap: () {
                          AppHaptics.light();
                          _openShadowChat();
                        },
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5.5,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _pendingIncomingCallerId != null
                                      ? const [
                                          Color(0xFF4A141A),
                                          Color(0xFF280D12),
                                        ]
                                      : const [
                                          Color(0xFF103036),
                                          Color(0xFF0B1E24),
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: (_pendingIncomingCallerId != null
                                          ? const Color(0xFFFF4D4F)
                                          : const Color(0xFF2DD4BF))
                                      .withValues(alpha: 0.92),
                                  width: 1.25,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (_pendingIncomingCallerId != null
                                            ? const Color(0xFFFF4D4F)
                                            : const Color(0xFF2DD4BF))
                                        .withValues(alpha: 0.25),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _pendingIncomingCallerId != null
                                        ? Icons.ring_volume_rounded
                                        : Icons.phone_locked_rounded,
                                    size: 16,
                                    color: _pendingIncomingCallerId != null
                                        ? const Color(0xFFFF6B6B)
                                        : const Color(0xFF2DD4BF),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _pendingIncomingCallerId != null
                                        ? (loc.isEnglish ? 'CALL' : 'ÇAĞRI')
                                        : (loc.isEnglish ? 'INTEL' : 'HAT'),
                                    style: TextStyle(
                                      fontSize: 9.2,
                                      letterSpacing: 0.5,
                                      fontWeight: FontWeight.w900,
                                      color: _pendingIncomingCallerId != null
                                          ? const Color(0xFFFF8585)
                                          : const Color(0xFF5EEAD4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_unreadMessagesCount > 0 ||
                                _pendingIncomingCallerId != null)
                              Positioned(
                                top: -6,
                                right: -6,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF4D4F),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFF141820),
                                      width: 1.3,
                                    ),
                                  ),
                                  child: Text(
                                    _pendingIncomingCallerId != null
                                        ? '!'
                                        : (_unreadMessagesCount > 9
                                            ? '9+'
                                            : '$_unreadMessagesCount'),
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      height: 1.0,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  // Tek Şık Ayarlar (Dişli Çark) Butonu -> Modal Bottom Sheet
                  Tooltip(
                    message: loc.t('settings_title'),
                    child: InkWell(
                      onTap: _openSettingsBottomSheet,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(5.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A202C),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.55),
                            width: 1.0,
                          ),
                        ),
                        child: const Icon(
                          Icons.settings_rounded,
                          size: 16,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: _openVipStore,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5.5,
                        vertical: 3.5,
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
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: () {
                      AppHaptics.medium();
                      _requestNextTurnWithReport();
                    },
                    borderRadius: BorderRadius.circular(5),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _actionPoints == 0
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF1D3B2A),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        loc.t('hud_next_week'),
                        style: TextStyle(
                          fontSize: 8.8,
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            AppHaptics.light();
                            _openEconomyCharts();
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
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
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.show_chart_rounded,
                                size: 15,
                                color: Color(0xFF38BDF8),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () {
                            AppHaptics.light();
                            _openShadowBank();
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _hasAnyActiveLoan
                                    ? const [
                                        Color(0xFF3A141A),
                                        Color(0xFF230E12),
                                      ]
                                    : const [
                                        Color(0xFF2A2311),
                                        Color(0xFF17130A),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: (_hasAnyActiveLoan
                                        ? const Color(0xFFFF4D4F)
                                        : const Color(0xFFD4AF37))
                                    .withValues(alpha: 0.9),
                                width: 1.15,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (_hasAnyActiveLoan
                                          ? const Color(0xFFFF4D4F)
                                          : const Color(0xFFD4AF37))
                                      .withValues(alpha: 0.24),
                                  blurRadius: 7,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.account_balance_rounded,
                                  size: 12,
                                  color: _hasAnyActiveLoan
                                      ? const Color(0xFFFF6B6B)
                                      : const Color(0xFFD4AF37),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _hasAnyActiveLoan
                                      ? loc.t('hud_debt')
                                      : loc.t('hud_bank'),
                                  style: TextStyle(
                                    fontSize: 9.2,
                                    letterSpacing: 0.4,
                                    fontWeight: FontWeight.w900,
                                    color: _hasAnyActiveLoan
                                        ? const Color(0xFFFF8585)
                                        : const Color(0xFFF3E5AB),
                                  ),
                                ),
                                if (_bankState.deposits.isNotEmpty) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF4ADE80),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Tıklanabilir Gölge Coin Rozeti (💎 X Coin) + HF X + AP Y/Z Rozetleri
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
                    // Hafta Rozeti (HF X / WK X)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B2130),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                          width: 0.9,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 9.5,
                            color: Color(0xFFD4AF37),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${loc.t('hud_week_short')} $_week',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 8.8,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Aksiyon Puanı Rozeti (AP Y/Z)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: (_actionPoints == 0
                                ? const Color(0xFFFF4D4F)
                                : const Color(0xFF4ADE80))
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: (_actionPoints == 0
                                  ? const Color(0xFFFF4D4F)
                                  : const Color(0xFF4ADE80))
                              .withValues(alpha: 0.65),
                          width: 0.9,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 10.5,
                            color: _actionPoints == 0
                                ? const Color(0xFFFF6B6B)
                                : const Color(0xFF4ADE80),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${loc.t('hud_ap_short')} $_actionPoints/$_effectiveMaxActionPoints',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 8.8,
                              fontWeight: FontWeight.w900,
                              color: _actionPoints == 0
                                  ? const Color(0xFFFF8A8A)
                                  : const Color(0xFF86EFAC),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_actionPoints == 0 && _lastAdApWeek < _week)
                      InkWell(
                        onTap: _claimRewardedActionPoint,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E293B),
                            borderRadius: BorderRadius.circular(6),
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
                    if (_gameMode != GameMode.standard)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: _gameMode.accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color:
                                _gameMode.accentColor.withValues(alpha: 0.65),
                            width: 0.9,
                          ),
                        ),
                        child: Text(
                          _gameMode.shortTag,
                          style: TextStyle(
                            fontSize: 8.4,
                            fontWeight: FontWeight.w900,
                            color: _gameMode.accentColor,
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
                              '${loc.t('hud_dirty')}: ${MoneyFormatter.formatTl(_dirtyCash)}',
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
                          _currentCycle.localizedShortTag,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: _currentCycle.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (income > 0 || upkeep > 0 || _hasAnyActiveLoan) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${(net - _totalWeeklyLoanPayment) >= 0 ? '+' : ''}${MoneyFormatter.formatTl(net - _totalWeeklyLoanPayment)}${loc.perWeekSuffix}',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: (net - _totalWeeklyLoanPayment) >= 0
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
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xE6141A26),
                  Color(0xE60F131D),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.28),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _buildMiniBar(
                      loc.t('hud_radar'),
                      _radar,
                      const Color(0xFFFF5A5F),
                      Icons.radar_rounded,
                    ),
                  ),
                  _buildMetricDivider(),
                  Expanded(
                    child: _buildMiniBar(
                      loc.t('hud_market'),
                      _inflation,
                      const Color(0xFFF59E0B),
                      Icons.trending_up_rounded,
                    ),
                  ),
                  _buildMetricDivider(),
                  Expanded(
                    child: _buildMiniBar(
                      loc.t('hud_network'),
                      _shadowNetwork,
                      const Color(0xFFD4AF37),
                      Icons.hub_rounded,
                    ),
                  ),
                  _buildMetricDivider(),
                  Expanded(
                    child: _buildMiniBar(
                      loc.t('hud_loyalty'),
                      _loyalty,
                      const Color(0xFF38BDF8),
                      Icons.shield_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricDivider() {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      color: Colors.white.withValues(alpha: 0.10),
    );
  }

  Widget _buildMiniBar(
    String label,
    double value,
    Color color,
    IconData icon,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, animatedVal, _) {
        final pctText = '%${(animatedVal * 100).round()}';
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 11, color: color),
                  const SizedBox(width: 2),
                  Text(
                    label,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    pctText,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.2,
                      color: color,
                      fontWeight: FontWeight.w700,
                      shadows: [
                        Shadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Container(
              height: 6.5,
              decoration: BoxDecoration(
                color: const Color(0xFF0A0E16),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                  width: 0.6,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final fillWidth =
                      (constraints.maxWidth * animatedVal).clamp(0.0, constraints.maxWidth);
                  if (fillWidth <= 0.5) return const SizedBox.shrink();
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: fillWidth,
                      height: 6.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: 0.72),
                            color,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.42),
                            blurRadius: 6,
                            spreadRadius: 0.2,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}