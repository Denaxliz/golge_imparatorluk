import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/lifestyle_items.dart';
import '../../data/models/player_profile_model.dart';
import '../../data/models/profile_photo_slot_model.dart';
import '../../data/services/save_service.dart';
import '../../models/achievement_model.dart';
import '../../models/auction_item_model.dart';
import '../../models/difficulty_model.dart';
import '../../models/event_log_model.dart';
import '../../models/game_mode_model.dart';
import '../../models/legacy_model.dart';
import '../../models/luxury_asset_model.dart';
import '../../models/relationship_model.dart';
import '../../models/scenario_model.dart';
import '../../models/story_chapter_model.dart';
import '../../services/alignment_service.dart';
import '../../services/localization_service.dart';
import '../../services/perk_service.dart';
import '../../services/photo_moderation_service.dart';
import '../../services/rank_service.dart';
import '../../widgets/achievements_section.dart';
import '../../widgets/dialog_cover_banner.dart';
import '../../widgets/empire_setup_dossier_view.dart';
import '../../widgets/event_log_section.dart';
import '../../widgets/game_mode_selector.dart';
import '../../widgets/lifestyle_zone_section.dart';
import '../../widgets/luxury_and_relationships_section.dart';
import '../../widgets/profile_photo_slots_section.dart';
import '../../widgets/save_backup_section.dart';
import '../../widgets/scenario_selector.dart';
import '../../widgets/settings_section.dart';
import '../../widgets/story_progress_section.dart';

class ProfileScreen extends StatefulWidget {
  final PlayerProfileModel? initialProfile;
  final List<ProfilePhotoSlotModel>? initialPhotoSlots;
  final List<AchievementModel> achievements;
  final RankInfo? currentRank;
  final double rankProgress;
  final Set<PlayerPerk> activePerks;
  final List<EventLogModel> eventLogs;
  final List<CompletedStoryRecord> completedStoryRecords;
  final bool showEventLog;
  final GameMode selectedGameMode;
  final GameDifficulty selectedDifficulty;
  final ModeUnlockProgress modeUnlockProgress;
  final StartingScenario selectedScenario;
  final ValueChanged<GameMode>? onGameModeChanged;
  final ValueChanged<GameDifficulty>? onDifficultyChanged;
  final ValueChanged<StartingScenario>? onScenarioChanged;
  final Future<String?> Function()? onExportBackupCode;
  final Future<String?> Function(String code)? onImportBackupCode;
  final void Function(GameMode mode, StartingScenario scenario)?
      onStartNewGameWithMode;
  final VoidCallback? onOpenShareCard;
  final VoidCallback? onOpenEconomyCharts;
  final VoidCallback? onOpenCashflow;
  final VoidCallback? onOpenPhilanthropy;
  final Set<String> ownedLifestyleItemIds;
  final void Function(LifestyleItem item)? onBuyLifestyleItem;
  final void Function(LifestyleItem item)? onSellLifestyleItem;
  final int philanthropyScore;
  final PlayerAlignmentInfo? alignmentInfo;
  final double currentBalance;
  final int actionPoints;
  final int totalPrestige;
  final List<LuxuryAssetModel> luxuryAssets;
  final List<RelationshipModel> relationships;
  final bool ownsAnyYacht;
  final int ownedJewelryCount;
  final bool canHostParty;
  final bool partyUsedThisWeek;
  final VoidCallback? onOpenPartyDialog;
  final void Function(LuxuryAssetModel asset)? onBuyLuxury;
  final void Function(LuxuryAssetModel asset)? onSellLuxury;
  final void Function(RelationshipModel person)? onStartDating;
  final void Function(
    RelationshipModel person,
    RelationshipInteractionType type,
  )? onInteractRelationship;
  final bool sfxEnabled;
  final bool musicEnabled;
  final bool isVip;
  final VoidCallback? onOpenVipStore;
  final LegacyModel legacy;
  final Set<String> ownedAuctionItemIds;
  final VoidCallback? onAscendNewGeneration;
  final ValueChanged<PlayerProfileModel> onSave;
  final ValueChanged<List<ProfilePhotoSlotModel>>? onPhotoSlotsChanged;
  final void Function(AchievementModel achievement)? onClaimAchievement;
  final ValueChanged<bool>? onSfxChanged;
  final ValueChanged<bool>? onMusicChanged;
  final AppLanguage? currentLanguage;
  final ValueChanged<AppLanguage>? onLanguageChanged;
  final bool isEditing;
  final bool isEmbedded;
  final bool hideLifeTab;
  final VoidCallback? onReplayIntro;

  const ProfileScreen({
    super.key,
    this.initialProfile,
    this.initialPhotoSlots,
    this.achievements = const [],
    this.currentRank,
    this.rankProgress = 0.0,
    this.activePerks = const {},
    this.eventLogs = const [],
    this.completedStoryRecords = const [],
    this.showEventLog = false,
    this.selectedGameMode = GameMode.standard,
    this.selectedDifficulty = GameDifficulty.standard,
    this.modeUnlockProgress = const ModeUnlockProgress(),
    this.selectedScenario = StartingScenario.classic,
    this.onGameModeChanged,
    this.onDifficultyChanged,
    this.onScenarioChanged,
    this.onExportBackupCode,
    this.onImportBackupCode,
    this.onStartNewGameWithMode,
    this.onOpenShareCard,
    this.onOpenEconomyCharts,
    this.onOpenCashflow,
    this.onOpenPhilanthropy,
    this.ownedLifestyleItemIds = const {},
    this.onBuyLifestyleItem,
    this.onSellLifestyleItem,
    this.philanthropyScore = 0,
    this.alignmentInfo,
    this.currentBalance = 0.0,
    this.actionPoints = 0,
    this.totalPrestige = 0,
    this.luxuryAssets = const [],
    this.relationships = const [],
    this.ownsAnyYacht = false,
    this.ownedJewelryCount = 0,
    this.canHostParty = false,
    this.partyUsedThisWeek = false,
    this.onOpenPartyDialog,
    this.onBuyLuxury,
    this.onSellLuxury,
    this.onStartDating,
    this.onInteractRelationship,
    this.sfxEnabled = true,
    this.musicEnabled = true,
    this.isVip = false,
    this.onOpenVipStore,
    this.legacy = const LegacyModel(),
    this.ownedAuctionItemIds = const {},
    this.onAscendNewGeneration,
    required this.onSave,
    this.onPhotoSlotsChanged,
    this.onClaimAchievement,
    this.onSfxChanged,
    this.onMusicChanged,
    this.currentLanguage,
    this.onLanguageChanged,
    this.isEditing = false,
    this.isEmbedded = false,
    this.hideLifeTab = false,
    this.onReplayIntro,
  });

  static const List<IconData> avatarIcons = [
    Icons.person_outline,
    Icons.shield_outlined,
    Icons.visibility_outlined,
    Icons.account_balance_outlined,
    Icons.business_center_outlined,
    Icons.local_fire_department_outlined,
  ];

  static const List<Color> avatarColors = [
    Color(0xFFD4AF37),
    Color(0xFFE74C3C),
    Color(0xFF3498DB),
    Color(0xFF4ADE80),
    Color(0xFF9B59B6),
    Color(0xFFF39C12),
  ];

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _fullNameController;
  late final TextEditingController _codenameController;
  late int _selectedAvatar;

  final ImagePicker _imagePicker = ImagePicker();
  final SaveService _saveService = SaveService();
  final PhotoModerationService _moderationService =
      const PhotoModerationService();

  late List<ProfilePhotoSlotModel> _photoSlots;
  late GameMode _selectedMode;
  late GameDifficulty _selectedDifficulty;
  late StartingScenario _selectedScenario;
  int _activeTab = 0; // 0: Kimlik & Arşiv, 1: Yaşam & İlişkiler
  bool _isPhotoBusy = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(
      text: widget.initialProfile?.fullName ?? '',
    );
    _codenameController = TextEditingController(
      text: widget.initialProfile?.codename ?? '',
    );
    _selectedAvatar = widget.initialProfile?.avatarIndex ?? 0;
    _selectedMode = widget.selectedGameMode;
    _selectedDifficulty = widget.selectedDifficulty;
    _selectedScenario = widget.selectedScenario;
    _photoSlots = widget.initialPhotoSlots != null
        ? List<ProfilePhotoSlotModel>.from(widget.initialPhotoSlots!)
        : ProfilePhotoSlotModel.createEmptySlots();

    if (widget.initialPhotoSlots == null) {
      _loadPhotoSlots();
    }
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPhotoSlots != null &&
        widget.initialPhotoSlots != oldWidget.initialPhotoSlots) {
      _photoSlots = List<ProfilePhotoSlotModel>.from(widget.initialPhotoSlots!);
    }
    if (widget.selectedGameMode != oldWidget.selectedGameMode) {
      _selectedMode = widget.selectedGameMode;
    }
    if (widget.selectedDifficulty != oldWidget.selectedDifficulty) {
      _selectedDifficulty = widget.selectedDifficulty;
    }
    if (widget.selectedScenario != oldWidget.selectedScenario) {
      _selectedScenario = widget.selectedScenario;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _codenameController.dispose();
    super.dispose();
  }

  Future<void> _loadPhotoSlots() async {
    final loaded = await _saveService.loadPhotoSlots();
    if (!mounted) return;
    setState(() {
      _photoSlots = loaded;
    });
  }

  Future<void> _pickPhotoForSlot(int slotIndex) async {
    if (_isPhotoBusy) return;
    if (slotIndex < 0 || slotIndex >= _photoSlots.length) return;

    final currentSlot = _photoSlots[slotIndex].clearExpiredLock();
    if (currentSlot.isLocked) {
      _showFeedback(
        '${slotIndex + 1}. slot kilitli. Yeni fotoğraf için 24 saatlik sürenin dolmasını bekleyin.',
      );
      return;
    }

    setState(() => _isPhotoBusy = true);

    try {
      // Web (Chrome) ve mobil uyumlu galeri/dosya seçimi
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile == null) {
        return;
      }

      final bytes = await pickedFile.readAsBytes();
      final moderationResult = await _moderationService.submitPhoto(
        slotIndex: slotIndex,
        imageBytes: bytes,
        fileName: pickedFile.name,
      );

      if (moderationResult.status == PhotoModerationStatus.rejected) {
        _showFeedback(moderationResult.message);
        return;
      }

      final updatedSlot = ProfilePhotoSlotModel(
        slotIndex: slotIndex,
        imageBase64: base64Encode(bytes),
        moderationStatus: moderationResult.status,
        moderationNote: moderationResult.message,
        uploadedAt: moderationResult.checkedAt,
        lockedUntil: null,
      );

      final updatedSlots = List<ProfilePhotoSlotModel>.from(_photoSlots);
      updatedSlots[slotIndex] = updatedSlot;

      await _saveService.savePhotoSlots(updatedSlots);
      if (!mounted) return;

      setState(() {
        _photoSlots = updatedSlots;
      });
      widget.onPhotoSlotsChanged?.call(List.unmodifiable(updatedSlots));
      _showFeedback(
        '${slotIndex + 1}. slota fotoğraf yüklendi (${moderationResult.status.labelTr}).',
      );
    } catch (_) {
      _showFeedback('Fotoğraf seçilirken bir hata oluştu. Lütfen tekrar deneyin.');
    } finally {
      if (mounted) {
        setState(() => _isPhotoBusy = false);
      }
    }
  }

  Future<void> _deletePhotoFromSlot(int slotIndex) async {
    if (_isPhotoBusy) return;
    if (slotIndex < 0 || slotIndex >= _photoSlots.length) return;

    final updatedSlots = List<ProfilePhotoSlotModel>.from(_photoSlots);
    updatedSlots[slotIndex] = updatedSlots[slotIndex].deletedWithCooldown();

    await _saveService.savePhotoSlots(updatedSlots);
    if (!mounted) return;

    setState(() {
      _photoSlots = updatedSlots;
    });
    widget.onPhotoSlotsChanged?.call(List.unmodifiable(updatedSlots));
    _showFeedback(
      '${slotIndex + 1}. slottaki fotoğraf silindi. Slot 24 saatliğine kilitlendi.',
    );
  }

  Future<void> _handleLockExpired() async {
    final now = DateTime.now();
    final updatedSlots =
        _photoSlots.map((slot) => slot.clearExpiredLock(now: now)).toList();

    await _saveService.savePhotoSlots(updatedSlots);
    if (!mounted) return;

    setState(() {
      _photoSlots = updatedSlots;
    });
    widget.onPhotoSlotsChanged?.call(List.unmodifiable(updatedSlots));
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1F2430),
        duration: const Duration(seconds: 2),
        content: Text(
          message,
          style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12),
        ),
      ),
    );
  }

  Uint8List? _primaryPhotoBytes() {
    for (final slot in _photoSlots) {
      if (slot.hasPhoto) {
        final bytes = slot.decodeBytes();
        if (bytes != null) return bytes;
      }
    }
    return null;
  }

  void _submit() {
    final fullName = _fullNameController.text.trim().isEmpty
        ? 'Sıradan Vatandaş'
        : _fullNameController.text.trim();
    final codename = _codenameController.text.trim().isEmpty
        ? 'Gölge'
        : _codenameController.text.trim();

    widget.onSave(
      PlayerProfileModel(
        fullName: fullName,
        codename: codename,
        avatarIndex: _selectedAvatar,
      ),
    );
  }

  Widget _buildBodyContent() {
    final loc = LocalizationService.instance;
    final activeLang = widget.currentLanguage ?? loc.language;
    final selectedIcon = ProfileScreen.avatarIcons[
        _selectedAvatar.clamp(0, ProfileScreen.avatarIcons.length - 1)];
    final selectedColor = ProfileScreen.avatarColors[
        _selectedAvatar.clamp(0, ProfileScreen.avatarColors.length - 1)];
    final primaryPhoto = _primaryPhotoBytes();

    if (!widget.isEditing) {
      return EmpireSetupDossierView(
        fullNameController: _fullNameController,
        codenameController: _codenameController,
        selectedAvatarIndex: _selectedAvatar,
        avatarIcons: ProfileScreen.avatarIcons,
        avatarColors: ProfileScreen.avatarColors,
        primaryPhotoBytes: primaryPhoto,
        photoSlots: _photoSlots,
        isPhotoBusy: _isPhotoBusy,
        selectedScenario: _selectedScenario,
        selectedMode: _selectedMode,
        selectedDifficulty: _selectedDifficulty,
        modeUnlockProgress: widget.modeUnlockProgress,
        isVip: widget.isVip,
        onOpenVipStore: widget.onOpenVipStore,
        activeLanguage: activeLang,
        onAvatarSelected: (i) => setState(() => _selectedAvatar = i),
        onPickPhoto: _pickPhotoForSlot,
        onDeletePhoto: _deletePhotoFromSlot,
        onLockExpired: _handleLockExpired,
        onScenarioSelected: (scenario) {
          setState(() => _selectedScenario = scenario);
          widget.onScenarioChanged?.call(scenario);
        },
        onModeSelected: (mode) {
          setState(() => _selectedMode = mode);
          widget.onGameModeChanged?.call(mode);
        },
        onDifficultySelected: (diff) {
          setState(() => _selectedDifficulty = diff);
          widget.onDifficultyChanged?.call(diff);
        },
        onLanguageChanged: (lang) {
          if (widget.onLanguageChanged != null) {
            widget.onLanguageChanged!(lang);
          } else {
            loc.setLanguage(lang);
          }
          setState(() {});
        },
        onStartGame: _submit,
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isEmbedded ? 6 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.isEditing) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF141820),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF2B3244)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: AppLanguage.values.map((lang) {
                      final selected = activeLang == lang;
                      return InkWell(
                        borderRadius: BorderRadius.circular(7),
                        onTap: () {
                          if (widget.onLanguageChanged != null) {
                            widget.onLanguageChanged!(lang);
                          } else {
                            loc.setLanguage(lang);
                          }
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFD4AF37)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            lang.label,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: selected ? Colors.black : Colors.white60,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              loc.t('app_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 2.0,
                color: Color(0xFFD4AF37),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.t('create_identity'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              loc.t('identity_subtitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white54),
            ),
            const SizedBox(height: 22),
          ] else if (widget.isEmbedded) ...[
            Builder(
              builder: (_) {
                final statusInfo = LuxuryAssetCatalog.statusInfoForPrestige(
                  widget.totalPrestige,
                );
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Text(
                      loc.t('profile_and_life'),
                      style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.isVip) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFD4AF37), Color(0xFFF59E0B)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFD4AF37)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.workspace_premium_rounded,
                                  size: 10,
                                  color: Colors.black,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'VIP',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusInfo.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusInfo.color.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                statusInfo.icon,
                                size: 10,
                                color: statusInfo.color,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                statusInfo.title,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: statusInfo.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                          child: Text(
                            loc.tf('profile_prestige_label', {
                              'val': '${widget.totalPrestige}',
                            }),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            if (!widget.hideLifeTab && widget.luxuryAssets.isNotEmpty) ...[
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text(
                      loc.t('tab_identity_archive'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    icon: const Icon(Icons.badge_outlined, size: 15),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text(
                      loc.t('tab_life_relations'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    icon: const Icon(Icons.diamond_outlined, size: 15),
                  ),
                ],
                selected: {_activeTab},
                onSelectionChanged: (set) =>
                    setState(() => _activeTab = set.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return _activeTab == 1
                          ? const Color(0xFF3A1F38)
                          : const Color(0xFF1F2A3C);
                    }
                    return const Color(0xFF161A22);
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    return states.contains(WidgetState.selected)
                        ? Colors.white
                        : Colors.white70;
                  }),
                  side: WidgetStateProperty.all(
                    const BorderSide(color: Color(0xFF323A4B)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
          ],
          if (widget.isEmbedded &&
              !widget.hideLifeTab &&
              _activeTab == 1 &&
              widget.luxuryAssets.isNotEmpty &&
              widget.onBuyLuxury != null &&
              widget.onSellLuxury != null &&
              widget.onStartDating != null &&
              widget.onInteractRelationship != null &&
              widget.onOpenPartyDialog != null) ...[
            LuxuryAndRelationshipsSection(
              assets: widget.luxuryAssets,
              relationships: widget.relationships,
              totalPrestige: widget.totalPrestige,
              currentBalance: widget.currentBalance,
              actionPoints: widget.actionPoints,
              ownsAnyYacht: widget.ownsAnyYacht,
              ownedJewelryCount: widget.ownedJewelryCount,
              canHostParty: widget.canHostParty,
              partyUsedThisWeek: widget.partyUsedThisWeek,
              onOpenPartyDialog: widget.onOpenPartyDialog!,
              onBuyAsset: widget.onBuyLuxury!,
              onSellAsset: widget.onSellLuxury!,
              onStartDating: widget.onStartDating!,
              onInteractRelationship: widget.onInteractRelationship!,
            ),
            if (widget.onBuyLifestyleItem != null &&
                widget.onSellLifestyleItem != null) ...[
              const SizedBox(height: 12),
              LifestyleZoneSection(
                ownedIds: widget.ownedLifestyleItemIds,
                currentBalance: widget.currentBalance,
                onBuy: widget.onBuyLifestyleItem!,
                onSell: widget.onSellLifestyleItem!,
                onOpenCashflow: widget.onOpenCashflow,
              ),
            ],
            const SizedBox(height: 12),
          ] else ...[
            Center(
              child: Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: selectedColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.isVip
                        ? const Color(0xFFFFD700)
                        : selectedColor,
                    width: widget.isVip ? 3.0 : 2.0,
                  ),
                  boxShadow: widget.isVip
                      ? [
                          BoxShadow(
                            color: const Color(0xFFD4AF37)
                                .withValues(alpha: 0.55),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: ClipOval(
                  child: primaryPhoto != null
                      ? Image.memory(
                          primaryPhoto,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        )
                      : Icon(selectedIcon, size: 42, color: selectedColor),
                ),
              ),
            ),
            if (widget.onOpenVipStore != null) ...[
              const SizedBox(height: 12),
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(11),
                child: InkWell(
                  onTap: widget.onOpenVipStore,
                  borderRadius: BorderRadius.circular(11),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: widget.isVip
                            ? [
                                const Color(0xFF282112),
                                const Color(0xFF1A1710),
                              ]
                            : [
                                const Color(0xFF171B26),
                                const Color(0xFF221C12),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(
                          alpha: widget.isVip ? 0.9 : 0.55,
                        ),
                        width: widget.isVip ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 20,
                          color: Color(0xFFD4AF37),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isVip
                                    ? loc.t('profile_vip_active')
                                    : loc.t('profile_vip_pack'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
                              Text(
                                widget.isVip
                                    ? loc.t('profile_vip_active_sub')
                                    : loc.t('profile_vip_pack_sub'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Color(0xFFD4AF37),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (widget.onOpenShareCard != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF3E5AB),
                    backgroundColor: const Color(0xFF18150E),
                    side: const BorderSide(color: Color(0xFFD4AF37)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: widget.onOpenShareCard,
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: Text(
                    loc.t('share_create_btn'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
            if (widget.onOpenEconomyCharts != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7DD3FC),
                    backgroundColor: const Color(0xFF0E1B2B),
                    side: const BorderSide(color: Color(0xFF38BDF8)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: widget.onOpenEconomyCharts,
                  icon: const Icon(Icons.analytics_rounded, size: 16),
                  label: Text(
                    loc.t('profile_economy_btn'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
            if (widget.onOpenCashflow != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF3E5AB),
                    backgroundColor: const Color(0xFF1A1710),
                    side: BorderSide(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.8),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: widget.onOpenCashflow,
                  icon: const Icon(Icons.receipt_long_rounded, size: 16),
                  label: Text(
                    loc.isEnglish
                        ? 'WEEKLY BALANCE SHEET (CASH FLOW)'
                        : 'HAFTALIK BİLANÇO (NAKİT AKIŞI)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
            if (widget.onOpenPhilanthropy != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF86EFAC),
                    backgroundColor: const Color(0xFF0E211B),
                    side: const BorderSide(color: Color(0xFF4ADE80)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: widget.onOpenPhilanthropy,
                  icon: const Icon(Icons.volunteer_activism_rounded, size: 16),
                  label: Text(
                    loc.tf('profile_philanthropy_btn', {
                      'score': '${widget.philanthropyScore}',
                    }),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
            if (widget.currentRank != null) ...[
              const SizedBox(height: 14),
              _buildRankBadgeCard(widget.currentRank!),
            ],
            if (widget.alignmentInfo != null) ...[
              const SizedBox(height: 10),
              _buildAlignmentBadgeCard(widget.alignmentInfo!),
            ],
            const SizedBox(height: 14),
            Text(
              loc.t('profile_backup_avatar'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: List.generate(ProfileScreen.avatarIcons.length, (i) {
                final isSelected = i == _selectedAvatar;
                final color = ProfileScreen.avatarColors[i];
                return GestureDetector(
                  onTap: () => setState(() => _selectedAvatar = i),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withValues(alpha: 0.25)
                          : const Color(0xFF161A22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? color : const Color(0xFF262C3A),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      ProfileScreen.avatarIcons[i],
                      size: 20,
                      color: isSelected ? color : Colors.white54,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            // 3 Slotlu Profil Fotoğrafı & 24 Saat Bekleme Bileşeni
            ProfilePhotoSlotsSection(
              slots: _photoSlots,
              isBusy: _isPhotoBusy,
              onPickPhoto: _pickPhotoForSlot,
              onDeletePhoto: _deletePhotoFromSlot,
              onLockExpired: _handleLockExpired,
            ),
            if (widget.achievements.isNotEmpty &&
                widget.onClaimAchievement != null) ...[
              const SizedBox(height: 18),
              AchievementsSection(
                achievements: widget.achievements,
                onClaimReward: widget.onClaimAchievement!,
              ),
            ],
            if (widget.showEventLog) ...[
              const SizedBox(height: 18),
              _buildLegacyAndAuctionCard(),
              const SizedBox(height: 18),
              StoryProgressSection(
                completedRecords: widget.completedStoryRecords,
              ),
              const SizedBox(height: 18),
              EventLogSection(events: widget.eventLogs),
            ],
            if (widget.onSfxChanged != null && widget.onMusicChanged != null) ...[
              const SizedBox(height: 18),
              SettingsSection(
                sfxEnabled: widget.sfxEnabled,
                musicEnabled: widget.musicEnabled,
                onSfxChanged: widget.onSfxChanged!,
                onMusicChanged: widget.onMusicChanged!,
                currentDifficulty: _selectedDifficulty,
                onDifficultyChanged: widget.onDifficultyChanged != null
                    ? (diff) {
                        setState(() => _selectedDifficulty = diff);
                        widget.onDifficultyChanged!(diff);
                      }
                    : null,
                currentLanguage: activeLang,
                onLanguageChanged: widget.onLanguageChanged,
              ),
              if (widget.onReplayIntro != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF5EEAD4),
                      backgroundColor: const Color(0xFF0E2024),
                      side: BorderSide(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.65),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: widget.onReplayIntro,
                    icon: const Icon(Icons.auto_stories_rounded, size: 15),
                    label: Text(
                      activeLang == AppLanguage.en
                          ? 'Replay Story Intro'
                          : 'Hikayeyi Tekrar İzle',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ],
            if (widget.isEditing &&
                widget.onExportBackupCode != null &&
                widget.onImportBackupCode != null) ...[
              const SizedBox(height: 14),
              SaveBackupSection(
                onExportBackupCode: widget.onExportBackupCode!,
                onImportBackupCode: widget.onImportBackupCode!,
              ),
            ],
            const SizedBox(height: 20),
            TextField(
              controller: _fullNameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: loc.t('field_full_name_label'),
                hintText: loc.t('field_full_name_hint'),
                prefixIcon:
                    const Icon(Icons.badge_outlined, color: Color(0xFFD4AF37)),
                filled: true,
                fillColor: const Color(0xFF161A22),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF262C3A)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _codenameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: loc.t('field_codename_label'),
                hintText: loc.t('field_codename_hint'),
                prefixIcon:
                    const Icon(Icons.masks_outlined, color: Color(0xFFC0392B)),
                filled: true,
                fillColor: const Color(0xFF161A22),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF262C3A)),
                ),
              ),
            ),
            if (!widget.isEditing) ...[
              const SizedBox(height: 18),
              ScenarioSelector(
                selectedScenario: _selectedScenario,
                onSelected: (scenario) {
                  setState(() => _selectedScenario = scenario);
                  widget.onScenarioChanged?.call(scenario);
                },
              ),
              const SizedBox(height: 16),
              GameModeSelector(
                selectedMode: _selectedMode,
                unlockProgress: widget.modeUnlockProgress,
                isVip: widget.isVip,
                onOpenVipStore: widget.onOpenVipStore,
                onModeSelected: (mode) {
                  setState(() => _selectedMode = mode);
                  widget.onGameModeChanged?.call(mode);
                },
              ),
            ],
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                widget.isEditing ? loc.t('save_profile') : loc.t('start_game'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            if (widget.isEditing && widget.onStartNewGameWithMode != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE74C3C),
                  side: BorderSide(
                    color: const Color(0xFFE74C3C).withValues(alpha: 0.6),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _showNewGameModeDialog,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: Text(
                  loc.tf('profile_new_game_btn', {
                    'mode': widget.selectedGameMode.shortTag,
                  }),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Future<void> _showNewGameModeDialog() async {
    GameMode chosen = widget.selectedGameMode;
    StartingScenario chosenScenario = widget.selectedScenario;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: const Color(0xFF121620),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF2B3242)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Yeni Oyun Başlat',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Mevcut ilerleme sıfırlanacak (profil, miras ve fotoğraflar korunur). Senaryo ve mod seçin:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white60,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ScenarioSelector(
                    selectedScenario: chosenScenario,
                    onSelected: (s) => setDialogState(() => chosenScenario = s),
                  ),
                  const SizedBox(height: 12),
                  GameModeSelector(
                    selectedMode: chosen,
                    unlockProgress: widget.modeUnlockProgress,
                    isVip: widget.isVip,
                    onOpenVipStore: () {
                      Navigator.of(ctx).pop(false);
                      widget.onOpenVipStore?.call();
                    },
                    onModeSelected: (mode) =>
                        setDialogState(() => chosen = mode),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Color(0xFF333C4F)),
                          ),
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Vazgeç'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE74C3C),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text(
                            'Sıfırla & Başla',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true) {
      widget.onStartNewGameWithMode?.call(chosen, chosenScenario);
    }
  }

  Widget _buildLegacyAndAuctionCard() {
    final isEmperor = (widget.currentRank?.tier ?? 0) >= 4;
    final nextGen = widget.legacy.nextGeneration();
    final ownedAuctionItems = AuctionCatalog.pool
        .where((i) => widget.ownedAuctionItemIds.contains(i.id))
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DialogCoverBanner(
            imagePath: FeatureCoverAssets.legacy,
            badgeText: 'MİRAS & VASİYET',
            rightBadgeText: widget.legacy.generationLabel.toUpperCase(),
            title: 'Hanedan Mirası & Koleksiyon',
            subtitle: 'Yeni Nesil (New Game+) bonusları ve nadir müzayede parçaları',
            accentColor: const Color(0xFFD4AF37),
            fallbackIcon: Icons.account_tree_rounded,
            height: 122,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.legacy.hasLegacy)
                  Text(
                    'Aktif Miras Bonusları: +%${(widget.legacy.legacyNetworkBonus * 100).round()} Başlangıç Ağı • +${MoneyFormatter.formatTl(widget.legacy.legacyCashBonus)} Miras Fonu${widget.legacy.legacyStartApBonus > 0 ? " • +${widget.legacy.legacyStartApBonus} Başlangıç AP" : ""}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF4ADE80),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  const Text(
                    'İmparator rütbesine ulaştığında imparatorluğunu yeni nesle devredip kalıcı New Game+ miras bonusları kazanabilirsin.',
                    style: TextStyle(fontSize: 10.5, color: Colors.white54),
                  ),
                if (ownedAuctionItems.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: ownedAuctionItems.map((item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: item.accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: item.accentColor.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(item.icon, size: 11, color: item.accentColor),
                            const SizedBox(width: 4),
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: item.accentColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
                if (widget.onAscendNewGeneration != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isEmperor
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF202636),
                        foregroundColor:
                            isEmperor ? Colors.black : Colors.white38,
                        disabledBackgroundColor: const Color(0xFF202636),
                        disabledForegroundColor: Colors.white38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      onPressed:
                          isEmperor ? widget.onAscendNewGeneration : null,
                      icon: Icon(
                        isEmperor
                            ? Icons.auto_awesome_rounded
                            : Icons.lock_outline_rounded,
                        size: 15,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isEmperor
                              ? 'İmparatorluğu Devret (Yeni Nesil: +%${(nextGen.legacyNetworkBonus * 100).round()} Ağ, +${MoneyFormatter.formatTl(nextGen.legacyCashBonus)})'
                              : 'İmparatorluğu Devret (İmparator Rütbesi Gerekli)',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlignmentBadgeCard(PlayerAlignmentInfo alignment) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: alignment.color.withValues(alpha: 0.65),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: alignment.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(alignment.icon, size: 18, color: alignment.color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.t('profile_alignment_header'),
                  style: const TextStyle(
                    fontSize: 8.8,
                    letterSpacing: 1.0,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  alignment.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: alignment.color,
                  ),
                ),
                Text(
                  alignment.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white60,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                loc.tf('profile_dark_count', {
                  'count': '${alignment.darkChoices}',
                }),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9.2,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B6B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                loc.tf('profile_clean_count', {
                  'count': '${alignment.cleanChoices}',
                }),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9.2,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF38BDF8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRankBadgeCard(RankInfo rank) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank.color.withValues(alpha: 0.65),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: rank.color.withValues(alpha: 0.16),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: rank.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(rank.icon, size: 18, color: rank.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.t('profile_rank_header'),
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.1,
                        color: Colors.white54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      rank.localizedTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: rank.color,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: rank.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: rank.color.withValues(alpha: 0.55)),
                ),
                child: Text(
                  loc.tf('profile_rank_tier', {'tier': '${rank.tier + 1}'}),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: rank.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: widget.rankProgress.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: const Color(0xFF232937),
              valueColor: AlwaysStoppedAnimation<Color>(rank.color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            rank.localizedNextHint,
            style: const TextStyle(fontSize: 10.5, color: Colors.white60),
          ),
          if (widget.activePerks.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(color: Color(0xFF252D3D), height: 1),
            const SizedBox(height: 8),
            Text(
              loc.t('profile_active_perks'),
              style: const TextStyle(
                fontSize: 9,
                letterSpacing: 1.0,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.activePerks.map((perk) {
                final info = PerkService.infoFor(perk);
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: info.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: info.color.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(info.icon, size: 12, color: info.color),
                      const SizedBox(width: 4),
                      Text(
                        '${info.title} (${info.shortEffect})',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: info.color,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEmbedded) {
      return _buildBodyContent();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: widget.isEditing
          ? AppBar(
              backgroundColor: const Color(0xFF141820),
              title: const Text(
                'Oyuncu Profili',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: SafeArea(
        child: _buildBodyContent(),
      ),
    );
  }
}
