import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/player_profile_model.dart';
import '../../data/models/profile_photo_slot_model.dart';
import '../../data/services/save_service.dart';
import '../../models/achievement_model.dart';
import '../../models/difficulty_model.dart';
import '../../models/event_log_model.dart';
import '../../models/game_mode_model.dart';
import '../../models/legacy_model.dart';
import '../../models/scenario_model.dart';
import '../../models/story_chapter_model.dart';
import '../../services/alignment_service.dart';
import '../../services/localization_service.dart';
import '../../services/perk_service.dart';
import '../../services/photo_moderation_service.dart';
import '../../services/rank_service.dart';
import '../../widgets/achievements_section.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/event_log_section.dart';
import '../../widgets/profile_photo_slots_section.dart';
import '../../widgets/save_backup_section.dart';
import '../../widgets/settings_section.dart';
import '../../widgets/tactile_card.dart';
import 'profile_screen.dart';

/// Üst bardaki sol üst profil fotoğrafına (avatar/rütbe rozetine) tıklandığında açılan
/// sadeleştirilmiş, koyu noir Accordion (açılır-kapanır) "Oyuncu Profili" ekranı.
class PlayerProfileScreen extends StatefulWidget {
  final PlayerProfileModel? initialProfile;
  final List<ProfilePhotoSlotModel>? initialPhotoSlots;
  final List<AchievementModel> achievements;
  final RankInfo? currentRank;
  final double rankProgress;
  final Set<PlayerPerk> activePerks;
  final List<EventLogModel> eventLogs;
  final List<CompletedStoryRecord> completedStoryRecords;
  final GameMode selectedGameMode;
  final GameDifficulty selectedDifficulty;
  final ModeUnlockProgress modeUnlockProgress;
  final StartingScenario selectedScenario;
  final ValueChanged<GameDifficulty>? onDifficultyChanged;
  final Future<String?> Function()? onExportBackupCode;
  final Future<String?> Function(String code)? onImportBackupCode;
  final void Function(GameMode mode, StartingScenario scenario)?
      onStartNewGameWithMode;
  final VoidCallback? onOpenShareCard;
  final VoidCallback? onOpenEconomyCharts;
  final VoidCallback? onOpenCashflow;
  final VoidCallback? onOpenPhilanthropy;
  final VoidCallback? onReplayIntro;
  final int philanthropyScore;
  final PlayerAlignmentInfo? alignmentInfo;
  final double currentBalance;
  final int actionPoints;
  final int totalPrestige;
  final bool sfxEnabled;
  final bool musicEnabled;
  final bool isVip;
  final VoidCallback? onOpenVipStore;
  final int shadowCoins;
  final int Function()? getShadowCoins;
  final VoidCallback? onOpenCoinStore;
  final Future<bool> Function(int cost)? onSpendCoins;
  final int remainingFreeNameChanges;
  final int maxFreeNameChanges;
  final int Function()? getRemainingFreeNameChanges;
  final Future<void> Function()? onConsumeFreeNameChange;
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

  const PlayerProfileScreen({
    super.key,
    this.initialProfile,
    this.initialPhotoSlots,
    this.achievements = const [],
    this.currentRank,
    this.rankProgress = 0.0,
    this.activePerks = const {},
    this.eventLogs = const [],
    this.completedStoryRecords = const [],
    this.selectedGameMode = GameMode.standard,
    this.selectedDifficulty = GameDifficulty.standard,
    this.modeUnlockProgress = const ModeUnlockProgress(),
    this.selectedScenario = StartingScenario.classic,
    this.onDifficultyChanged,
    this.onExportBackupCode,
    this.onImportBackupCode,
    this.onStartNewGameWithMode,
    this.onOpenShareCard,
    this.onOpenEconomyCharts,
    this.onOpenCashflow,
    this.onOpenPhilanthropy,
    this.onReplayIntro,
    this.philanthropyScore = 0,
    this.alignmentInfo,
    this.currentBalance = 0.0,
    this.actionPoints = 0,
    this.totalPrestige = 0,
    this.sfxEnabled = true,
    this.musicEnabled = true,
    this.isVip = false,
    this.onOpenVipStore,
    this.shadowCoins = 0,
    this.getShadowCoins,
    this.onOpenCoinStore,
    this.onSpendCoins,
    this.remainingFreeNameChanges = 1,
    this.maxFreeNameChanges = 1,
    this.getRemainingFreeNameChanges,
    this.onConsumeFreeNameChange,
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
  });

  @override
  State<PlayerProfileScreen> createState() => _PlayerProfileScreenState();
}

class _PlayerProfileScreenState extends State<PlayerProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final SaveService _saveService = SaveService();
  final PhotoModerationService _moderationService =
      const PhotoModerationService();

  late final TextEditingController _fullNameController;
  late final TextEditingController _codenameController;
  late int _selectedAvatar;
  late List<ProfilePhotoSlotModel> _photoSlots;
  late bool _sfxEnabled;
  late bool _musicEnabled;
  late GameDifficulty _difficulty;
  late AppLanguage _language;
  late Set<String> _claimedAchievementIds;
  final Set<String> _claimingAchievementIds = <String>{};
  late String _lastSavedFullName;
  late String _lastSavedCodename;
  late int _remainingFreeNameChanges;
  late int _shadowCoins;
  bool _isPhotoBusy = false;
  bool _isSavingIdentity = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(
      text: widget.initialProfile?.fullName ?? '',
    );
    _codenameController = TextEditingController(
      text: widget.initialProfile?.codename ?? '',
    );
    _lastSavedFullName = _fullNameController.text.trim();
    _lastSavedCodename = _codenameController.text.trim();
    _remainingFreeNameChanges = widget.getRemainingFreeNameChanges?.call() ??
        widget.remainingFreeNameChanges;
    _shadowCoins = widget.getShadowCoins?.call() ?? widget.shadowCoins;
    _selectedAvatar = (widget.initialProfile?.avatarIndex ?? 0)
        .clamp(0, ProfileScreen.avatarIcons.length - 1);
    _photoSlots = widget.initialPhotoSlots != null
        ? List<ProfilePhotoSlotModel>.from(widget.initialPhotoSlots!)
        : ProfilePhotoSlotModel.createEmptySlots();
    _sfxEnabled = widget.sfxEnabled;
    _musicEnabled = widget.musicEnabled;
    _difficulty = widget.selectedDifficulty;
    _language =
        widget.currentLanguage ?? LocalizationService.instance.language;
    _claimedAchievementIds = widget.achievements
        .where((a) => a.isClaimed)
        .map((a) => a.id)
        .toSet();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _codenameController.dispose();
    super.dispose();
  }

  Uint8List? get _primaryPhotoBytes {
    for (final slot in _photoSlots) {
      final b64 = slot.imageBase64;
      if (b64 != null && b64.isNotEmpty) {
        try {
          return base64Decode(b64);
        } catch (_) {
          continue;
        }
      }
    }
    return null;
  }

  Future<void> _pickPhotoForSlot(int slotIndex) async {
    if (_isPhotoBusy || slotIndex < 0 || slotIndex >= _photoSlots.length) {
      return;
    }
    final currentSlot = _photoSlots[slotIndex].clearExpiredLock();
    if (currentSlot.isLocked) {
      _showToast('Slot kilitli. 24 saatlik sürenin dolmasını bekleyin.');
      return;
    }
    setState(() => _isPhotoBusy = true);
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (pickedFile == null) return;
      final bytes = await pickedFile.readAsBytes();
      final mod = await _moderationService.submitPhoto(
        slotIndex: slotIndex,
        imageBytes: bytes,
        fileName: pickedFile.name,
      );
      if (mod.status == PhotoModerationStatus.rejected) {
        _showToast(mod.message);
        return;
      }
      final updated = List<ProfilePhotoSlotModel>.from(_photoSlots);
      updated[slotIndex] = ProfilePhotoSlotModel(
        slotIndex: slotIndex,
        imageBase64: base64Encode(bytes),
        moderationStatus: mod.status,
        moderationNote: mod.message,
        uploadedAt: mod.checkedAt,
        lockedUntil: null,
      );
      await _saveService.savePhotoSlots(updated);
      if (!mounted) return;
      setState(() => _photoSlots = updated);
      widget.onPhotoSlotsChanged?.call(List.unmodifiable(updated));
      _showToast('${slotIndex + 1}. slota fotoğraf yüklendi.');
    } catch (_) {
      _showToast('Fotoğraf seçilirken bir hata oluştu.');
    } finally {
      if (mounted) setState(() => _isPhotoBusy = false);
    }
  }

  Future<void> _deletePhotoFromSlot(int slotIndex) async {
    if (_isPhotoBusy || slotIndex < 0 || slotIndex >= _photoSlots.length) {
      return;
    }
    final updated = List<ProfilePhotoSlotModel>.from(_photoSlots);
    updated[slotIndex] = updated[slotIndex].deletedWithCooldown();
    await _saveService.savePhotoSlots(updated);
    if (!mounted) return;
    setState(() => _photoSlots = updated);
    widget.onPhotoSlotsChanged?.call(List.unmodifiable(updated));
    _showToast('${slotIndex + 1}. slot temizlendi (24 saat kilit).');
  }

  Future<void> _saveIdentity() async {
    if (_isSavingIdentity) return;
    final en = LocalizationService.instance.isEnglish;
    final fullName = _fullNameController.text.trim();
    final codename = _codenameController.text.trim();
    if (fullName.isEmpty || codename.isEmpty) {
      _showToast(
        en
            ? 'Full Name and Codename cannot be empty.'
            : 'Ad Soyad ve Mahlas boş bırakılamaz.',
      );
      return;
    }

    final nameChanged =
        fullName != _lastSavedFullName || codename != _lastSavedCodename;

    if (!nameChanged) {
      AppHaptics.medium();
      widget.onSave(
        PlayerProfileModel(
          fullName: fullName,
          codename: codename,
          avatarIndex: _selectedAvatar,
        ),
      );
      setState(() {});
      return;
    }

    final remainingFree = widget.getRemainingFreeNameChanges?.call() ??
        _remainingFreeNameChanges;
    final currentCoins = widget.getShadowCoins?.call() ?? _shadowCoins;
    const coinCost = 5000;

    _isSavingIdentity = true;
    try {
      if (remainingFree > 0) {
        final ok = await showActionConfirmDialog(
          context,
          title: en ? 'Confirm Identity Change' : 'Kimlik Değişikliği Onayı',
          description: en
              ? 'Are you sure? This change will use your free allowance for this month.'
              : 'Emin misiniz? Bu değişiklik bu ayki ücretsiz hakkınızı kullanacaktır.',
          effectSummary: en
              ? 'Remaining free changes after this: ${remainingFree - 1}/${widget.maxFreeNameChanges}'
              : 'Bu işlemden sonra kalan ücretsiz hak: ${remainingFree - 1}/${widget.maxFreeNameChanges}',
          confirmLabel: en ? 'Confirm' : 'Onayla',
          cancelLabel: en ? 'Cancel' : 'Vazgeç',
        );
        if (!ok || !mounted) return;
        await widget.onConsumeFreeNameChange?.call();
        if (!mounted) return;
        setState(() {
          _remainingFreeNameChanges =
              (remainingFree - 1).clamp(0, widget.maxFreeNameChanges);
          _lastSavedFullName = fullName;
          _lastSavedCodename = codename;
        });
      } else {
        final ok = await showActionConfirmDialog(
          context,
          title: en
              ? 'Paid Identity Change'
              : 'Ücretli Kimlik Değişikliği',
          description: en
              ? '5,000 Coins will be spent for this change. Do you confirm?'
              : 'Bu değişiklik için 5.000 Coin harcanacaktır. Onaylıyor musunuz?',
          effectSummary: en
              ? 'Current balance: $currentCoins Coin'
              : 'Mevcut bakiye: $currentCoins Coin',
          confirmLabel: en ? 'Pay 5,000 Coin' : '5.000 Coin Öde',
          cancelLabel: en ? 'Cancel' : 'Vazgeç',
        );
        if (!ok || !mounted) return;

        final freshCoins = widget.getShadowCoins?.call() ?? _shadowCoins;
        if (freshCoins < coinCost) {
          _showToast(
            en
                ? 'Insufficient Coin! You can buy a Starter Pouch (5,000 Coin).'
                : 'Yetersiz Coin! Başlangıç Kesesi (5.000 Coin) alabilirsiniz.',
          );
          widget.onOpenCoinStore?.call();
          return;
        }

        final paid = await widget.onSpendCoins?.call(coinCost) ?? false;
        if (!paid || !mounted) {
          _showToast(
            en
                ? 'Insufficient Coin! You can buy a Starter Pouch (5,000 Coin).'
                : 'Yetersiz Coin! Başlangıç Kesesi (5.000 Coin) alabilirsiniz.',
          );
          widget.onOpenCoinStore?.call();
          return;
        }
        setState(() {
          _shadowCoins =
              widget.getShadowCoins?.call() ?? (freshCoins - coinCost);
          _lastSavedFullName = fullName;
          _lastSavedCodename = codename;
        });
      }

      AppHaptics.medium();
      widget.onSave(
        PlayerProfileModel(
          fullName: fullName,
          codename: codename,
          avatarIndex: _selectedAvatar,
        ),
      );
      if (mounted) setState(() {});
    } finally {
      _isSavingIdentity = false;
    }
  }

  void _showToast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg, style: const TextStyle(fontSize: 12)),
          backgroundColor: const Color(0xFF1A202E),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _confirmNewGame() async {
    final en = _language == AppLanguage.en;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131722),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
          ),
        ),
        title: Text(
          en ? 'Start New Game?' : 'Yeni Oyun Başlatılsın mı?',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Color(0xFFF3E5AB),
          ),
        ),
        content: Text(
          en
              ? 'Current run progress will be reset. Make sure you copied a backup code if needed.'
              : 'Mevcut oyun ilerlemen sıfırlanacak. Gerekirse önce kayıt kodunu yedeklediğinden emin ol.',
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(en ? 'Cancel' : 'Vazgeç'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D4F),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              en ? 'New Game' : 'Yeni Oyun',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      widget.onStartNewGameWithMode?.call(
        widget.selectedGameMode,
        widget.selectedScenario,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final en = _language == AppLanguage.en;
    final avatarIcon = ProfileScreen.avatarIcons[_selectedAvatar];
    final avatarColor = ProfileScreen.avatarColors[_selectedAvatar];
    final photoBytes = _primaryPhotoBytes;
    final codename = _codenameController.text.trim().isNotEmpty
        ? _codenameController.text.trim()
        : (widget.initialProfile?.codename ?? 'GÖLGE');
    final fullName = _fullNameController.text.trim().isNotEmpty
        ? _fullNameController.text.trim()
        : (widget.initialProfile?.fullName ?? '');
    final completedAchievements =
        widget.achievements.where((a) => a.isCompleted).length;
    final rank = widget.currentRank;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10141D),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          tooltip: en ? 'Back' : 'Geri',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Color(0xFFD4AF37),
          ),
        ),
        title: Text(
          en ? 'PLAYER PROFILE' : 'OYUNCU PROFİLİ',
          style: const TextStyle(
            fontSize: 13.5,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFFD4AF37),
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. ÜST ÖZET KARTI (Her zaman açık)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF161B26),
                    widget.isVip
                        ? const Color(0xFF261F10)
                        : const Color(0xFF121620),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.isVip
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF2C3446),
                  width: widget.isVip ? 1.4 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: avatarColor.withValues(alpha: 0.18),
                        backgroundImage:
                            photoBytes != null ? MemoryImage(photoBytes) : null,
                        child: photoBytes == null
                            ? Icon(avatarIcon, size: 28, color: avatarColor)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    codename.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      letterSpacing: 0.9,
                                      fontWeight: FontWeight.w900,
                                      color: avatarColor,
                                    ),
                                  ),
                                ),
                                if (widget.isVip) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4AF37),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: const Text(
                                      'VIP',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (fullName.isNotEmpty)
                              Text(
                                fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white70,
                                ),
                              ),
                            if (rank != null) ...[
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Icon(
                                    rank.icon,
                                    size: 13,
                                    color: rank.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      rank.localizedTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.6,
                                        fontWeight: FontWeight.w800,
                                        color: rank.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (rank != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: widget.rankProgress.clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: const Color(0xFF0C1018),
                        valueColor: AlwaysStoppedAnimation<Color>(rank.color),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _summaryPill(
                        MoneyFormatter.formatTl(widget.currentBalance),
                        const Color(0xFF4ADE80),
                      ),
                      _summaryPill(
                        '${widget.totalPrestige} P',
                        const Color(0xFFD4AF37),
                      ),
                      if (widget.onOpenShareCard != null)
                        _actionChip(
                          Icons.share_rounded,
                          en ? 'Share' : 'Paylaş',
                          const Color(0xFFD4AF37),
                          widget.onOpenShareCard!,
                        ),
                      if (widget.onOpenEconomyCharts != null)
                        _actionChip(
                          Icons.analytics_rounded,
                          en ? 'Charts' : 'Analiz',
                          const Color(0xFF38BDF8),
                          widget.onOpenEconomyCharts!,
                        ),
                      if (widget.onOpenCashflow != null)
                        _actionChip(
                          Icons.receipt_long_rounded,
                          en ? 'Balance' : 'Bilanço',
                          const Color(0xFF2DD4BF),
                          widget.onOpenCashflow!,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. KİMLİK & AVATAR (Varsayılan kapalı)
            _buildAccordion(
              icon: Icons.badge_outlined,
              accent: const Color(0xFFD4AF37),
              title: en ? 'Identity & Avatar' : 'Kimlik & Avatar',
              badge: codename,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfilePhotoSlotsSection(
                    slots: _photoSlots,
                    isBusy: _isPhotoBusy,
                    onPickPhoto: _pickPhotoForSlot,
                    onDeletePhoto: _deletePhotoFromSlot,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(
                      ProfileScreen.avatarIcons.length,
                      (index) {
                        final selected = _selectedAvatar == index;
                        final col = ProfileScreen.avatarColors[index];
                        return InkWell(
                          onTap: () {
                            AppHaptics.selection();
                            setState(() => _selectedAvatar = index);
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: selected
                                  ? col.withValues(alpha: 0.24)
                                  : const Color(0xFF0E121B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    selected ? col : const Color(0xFF2A3142),
                                width: selected ? 1.6 : 1.0,
                              ),
                            ),
                            child: Icon(
                              ProfileScreen.avatarIcons[index],
                              size: 20,
                              color: selected ? col : Colors.white54,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _fullNameController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: en
                          ? 'Full Name (Official Identity)'
                          : 'Ad Soyad (Resmi Kimlik)',
                      filled: true,
                      fillColor: const Color(0xFF0E121B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _codenameController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: en
                          ? 'Codename (Underground)'
                          : 'Takma Ad / Mahlas (Yeraltı)',
                      filled: true,
                      fillColor: const Color(0xFF0E121B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _remainingFreeNameChanges > 0
                              ? (en
                                  ? 'Free changes this month: $_remainingFreeNameChanges/${widget.maxFreeNameChanges}'
                                  : 'Bu ay ücretsiz hak: $_remainingFreeNameChanges/${widget.maxFreeNameChanges}')
                              : (en
                                  ? 'No free changes left • Cost: 5,000 Coin'
                                  : 'Ücretsiz hak doldu • Ücret: 5.000 Coin'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.2,
                            fontWeight: FontWeight.w700,
                            color: _remainingFreeNameChanges > 0
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Coin: ${widget.getShadowCoins?.call() ?? _shadowCoins}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _remainingFreeNameChanges > 0
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFFF59E0B),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      onPressed: _isSavingIdentity ? null : _saveIdentity,
                      icon: Icon(
                        _remainingFreeNameChanges > 0
                            ? Icons.save_rounded
                            : Icons.monetization_on_rounded,
                        size: 16,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _remainingFreeNameChanges > 0
                              ? (en ? 'Save Identity' : 'Kimliği Kaydet')
                              : (en
                                  ? 'Save Identity • 5,000 Coin'
                                  : 'Kimliği Kaydet • 5.000 Coin'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 3. İSTİHBARAT GEÇMİŞİ (Varsayılan kapalı)
            _buildAccordion(
              icon: Icons.history_edu_rounded,
              accent: const Color(0xFF38BDF8),
              title: en ? 'Intelligence Log' : 'İstihbarat Geçmişi',
              badge: '${widget.eventLogs.length}',
              child: EventLogSection(events: widget.eventLogs),
            ),
            const SizedBox(height: 10),

            // 4. BAŞARIMLAR (Varsayılan kapalı)
            _buildAccordion(
              icon: Icons.emoji_events_outlined,
              accent: const Color(0xFFF59E0B),
              title: en ? 'Achievements' : 'Başarımlar',
              badge: '$completedAchievements/${widget.achievements.length}',
              child: AchievementsSection(
                achievements: widget.achievements,
                claimedIds: _claimedAchievementIds,
                claimingIds: _claimingAchievementIds,
                onClaimReward: (a) {
                  if (a.isClaimed || _claimedAchievementIds.contains(a.id)) {
                    return;
                  }
                  if (_claimingAchievementIds.contains(a.id)) return;
                  setState(() {
                    _claimingAchievementIds.add(a.id);
                    _claimedAchievementIds.add(a.id);
                  });
                  try {
                    widget.onClaimAchievement?.call(a);
                  } finally {
                    if (mounted) {
                      setState(() => _claimingAchievementIds.remove(a.id));
                    } else {
                      _claimingAchievementIds.remove(a.id);
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 10),

            // 5. AYARLAR, SES & DİL (Varsayılan kapalı — anlık yerel setState)
            _buildAccordion(
              icon: Icons.settings_rounded,
              accent: const Color(0xFF4ADE80),
              title: en ? 'Settings, Audio & Language' : 'Ayarlar, Ses & Dil',
              badge:
                  '${_language.label} • ${_sfxEnabled ? (en ? "Audio On" : "Ses Açık") : (en ? "Muted" : "Sessiz")}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.onSfxChanged != null &&
                      widget.onMusicChanged != null)
                    SettingsSection(
                      sfxEnabled: _sfxEnabled,
                      musicEnabled: _musicEnabled,
                      onSfxChanged: (enabled) {
                        setState(() => _sfxEnabled = enabled);
                        widget.onSfxChanged!(enabled);
                      },
                      onMusicChanged: (enabled) {
                        setState(() => _musicEnabled = enabled);
                        widget.onMusicChanged!(enabled);
                      },
                      currentDifficulty: _difficulty,
                      onDifficultyChanged: (diff) {
                        setState(() => _difficulty = diff);
                        widget.onDifficultyChanged?.call(diff);
                      },
                      currentLanguage: _language,
                      onLanguageChanged: (lang) {
                        setState(() => _language = lang);
                        widget.onLanguageChanged?.call(lang);
                      },
                    ),
                  if (widget.onReplayIntro != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF5EEAD4),
                          backgroundColor: const Color(0xFF0E2024),
                          side: BorderSide(
                            color: const Color(0xFF2DD4BF)
                                .withValues(alpha: 0.65),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: widget.onReplayIntro,
                        icon: const Icon(Icons.auto_stories_rounded, size: 15),
                        label: Text(
                          en ? 'Replay Story Intro' : 'Hikayeyi Tekrar İzle',
                          style: const TextStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 6. KAYIT & YEDEKLEME (Varsayılan kapalı)
            _buildAccordion(
              icon: Icons.cloud_sync_rounded,
              accent: const Color(0xFFC084FC),
              title: en ? 'Save & Backup' : 'Kayıt & Yedekleme',
              badge: 'Base64',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.onExportBackupCode != null &&
                      widget.onImportBackupCode != null)
                    SaveBackupSection(
                      onExportBackupCode: widget.onExportBackupCode!,
                      onImportBackupCode: widget.onImportBackupCode!,
                    ),
                  if (widget.onStartNewGameWithMode != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFF8A8A),
                          side: BorderSide(
                            color: const Color(0xFFFF4D4F)
                                .withValues(alpha: 0.65),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: _confirmNewGame,
                        icon: const Icon(Icons.restart_alt_rounded, size: 17),
                        label: Text(
                          en ? 'Start New Game' : 'Yeni Oyun Başlat',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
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
      ),
    );
  }

  Widget _buildAccordion({
    required IconData icon,
    required Color accent,
    required String title,
    required String badge,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262D3E)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
          iconColor: accent,
          collapsedIconColor: Colors.white54,
          leading: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Icon(icon, size: 17, color: accent),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.6,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.2,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
          children: [child],
        ),
      ),
    );
  }

  Widget _summaryPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 9.8,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _actionChip(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return TactileCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
