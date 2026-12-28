import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../data/models/profile_photo_slot_model.dart';
import '../models/difficulty_model.dart';
import '../models/game_mode_model.dart';
import '../models/scenario_model.dart';
import '../services/localization_service.dart';
import 'mode_locked_dialog.dart';
import 'profile_photo_slots_section.dart';
import 'tactile_card.dart';

/// Yeni Oyun / Profil Kurulumu ekranının 3 adımlı, sağa-sola kaydırılabilir
/// modern "İmparatorluk Dosyası" sihirbazı (wizard).
class EmpireSetupDossierView extends StatefulWidget {
  final TextEditingController fullNameController;
  final TextEditingController codenameController;
  final int selectedAvatarIndex;
  final List<IconData> avatarIcons;
  final List<Color> avatarColors;
  final Uint8List? primaryPhotoBytes;
  final List<ProfilePhotoSlotModel> photoSlots;
  final bool isPhotoBusy;
  final StartingScenario selectedScenario;
  final GameMode selectedMode;
  final GameDifficulty selectedDifficulty;
  final ModeUnlockProgress modeUnlockProgress;
  final bool isVip;
  final VoidCallback? onOpenVipStore;
  final AppLanguage activeLanguage;
  final ValueChanged<int> onAvatarSelected;
  final void Function(int slotIndex) onPickPhoto;
  final void Function(int slotIndex) onDeletePhoto;
  final VoidCallback onLockExpired;
  final ValueChanged<StartingScenario> onScenarioSelected;
  final ValueChanged<GameMode> onModeSelected;
  final ValueChanged<GameDifficulty>? onDifficultySelected;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onStartGame;

  const EmpireSetupDossierView({
    super.key,
    required this.fullNameController,
    required this.codenameController,
    required this.selectedAvatarIndex,
    required this.avatarIcons,
    required this.avatarColors,
    required this.primaryPhotoBytes,
    required this.photoSlots,
    required this.isPhotoBusy,
    required this.selectedScenario,
    required this.selectedMode,
    this.selectedDifficulty = GameDifficulty.standard,
    this.modeUnlockProgress = const ModeUnlockProgress(),
    this.isVip = false,
    this.onOpenVipStore,
    required this.activeLanguage,
    required this.onAvatarSelected,
    required this.onPickPhoto,
    required this.onDeletePhoto,
    required this.onLockExpired,
    required this.onScenarioSelected,
    required this.onModeSelected,
    this.onDifficultySelected,
    required this.onLanguageChanged,
    required this.onStartGame,
  });

  @override
  State<EmpireSetupDossierView> createState() => _EmpireSetupDossierViewState();
}

class _EmpireSetupDossierViewState extends State<EmpireSetupDossierView> {
  static const int _totalSteps = 3;
  late final PageController _pageController;
  int _currentStep = 0;

  TextEditingController get fullNameController => widget.fullNameController;
  TextEditingController get codenameController => widget.codenameController;
  int get selectedAvatarIndex => widget.selectedAvatarIndex;
  List<IconData> get avatarIcons => widget.avatarIcons;
  List<Color> get avatarColors => widget.avatarColors;
  Uint8List? get primaryPhotoBytes => widget.primaryPhotoBytes;
  List<ProfilePhotoSlotModel> get photoSlots => widget.photoSlots;
  bool get isPhotoBusy => widget.isPhotoBusy;
  StartingScenario get selectedScenario => widget.selectedScenario;
  GameMode get selectedMode => widget.selectedMode;
  GameDifficulty get selectedDifficulty => widget.selectedDifficulty;
  ModeUnlockProgress get modeUnlockProgress => widget.modeUnlockProgress;
  bool get isVip => widget.isVip;
  VoidCallback? get onOpenVipStore => widget.onOpenVipStore;
  AppLanguage get activeLanguage => widget.activeLanguage;
  ValueChanged<int> get onAvatarSelected => widget.onAvatarSelected;
  void Function(int slotIndex) get onPickPhoto => widget.onPickPhoto;
  void Function(int slotIndex) get onDeletePhoto => widget.onDeletePhoto;
  VoidCallback get onLockExpired => widget.onLockExpired;
  ValueChanged<StartingScenario> get onScenarioSelected =>
      widget.onScenarioSelected;
  ValueChanged<GameMode> get onModeSelected => widget.onModeSelected;
  ValueChanged<GameDifficulty>? get onDifficultySelected =>
      widget.onDifficultySelected;
  ValueChanged<AppLanguage> get onLanguageChanged => widget.onLanguageChanged;
  VoidCallback get onStartGame => widget.onStartGame;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentStep);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    final target = step.clamp(0, _totalSteps - 1);
    AppHaptics.selection();
    setState(() => _currentStep = target);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final en = loc.isEnglish;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final isMedium = constraints.maxWidth >= 560;
        final hPad = isWide ? 24.0 : 12.0;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Üst Başlık & Adım Göstergesi (Sabit)
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDossierHeader(loc, isMedium: isMedium),
                      const SizedBox(height: 10),
                      _buildStepIndicator(en),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),

                // Orta Alan: Parmakla sağa-sola kaydırılabilir 3 adımlı PageView
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (index) {
                      if (_currentStep != index) {
                        setState(() => _currentStep = index);
                      }
                    },
                    children: [
                      // Adım 1: Kimlik & Dosya
                      SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 14),
                        physics: const BouncingScrollPhysics(),
                        child: _buildLeftIdentityColumn(),
                      ),
                      // Adım 2: Senaryo Seçimi
                      SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 14),
                        physics: const BouncingScrollPhysics(),
                        child: _buildScenarioStepSection(
                          useThreeColumns: isMedium,
                        ),
                      ),
                      // Adım 3: Mod & Zorluk
                      SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 14),
                        physics: const BouncingScrollPhysics(),
                        child: _buildModeAndDifficultyStepSection(
                          context,
                          useTwoColumns: isMedium,
                        ),
                      ),
                    ],
                  ),
                ),

                // Alt Sabit Navigasyon Barı (Geri / İleri / Oyuna Başla)
                _buildWizardBottomBar(loc, hPad: hPad),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Tıklanabilir 1 - 2 - 3 Adım Göstergesi (Step Indicator)
  Widget _buildStepIndicator(bool en) {
    final labels = en
        ? const ['Identity & Dossier', 'Scenario', 'Mode & Difficulty']
        : const ['Kimlik & Dosya', 'Senaryo Seçimi', 'Mod & Zorluk'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF10141F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _totalSteps; i++) ...[
            Expanded(
              child: _buildStepItem(
                index: i,
                label: labels[i],
              ),
            ),
            if (i < _totalSteps - 1)
              Container(
                width: 18,
                height: 2,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: i < _currentStep
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF283145),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required int index,
    required String label,
  }) {
    final isCompleted = index < _currentStep;
    final isActive = index == _currentStep;
    const gold = Color(0xFFD4AF37);

    return InkWell(
      onTap: () => _goToStep(index),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? gold
                    : (isActive
                        ? gold.withValues(alpha: 0.20)
                        : const Color(0xFF161C29)),
                border: Border.all(
                  color: (isCompleted || isActive)
                      ? gold
                      : const Color(0xFF2F394F),
                  width: isActive ? 1.8 : 1.1,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: gold.withValues(alpha: 0.30),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Colors.black,
                      )
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: isActive ? gold : Colors.white54,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 9.8,
                  fontWeight: (isActive || isCompleted)
                      ? FontWeight.w800
                      : FontWeight.w600,
                  color: isCompleted
                      ? gold
                      : (isActive ? Colors.white : Colors.white54),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Alttaki Sabit Navigasyon Barı
  Widget _buildWizardBottomBar(
    LocalizationService loc, {
    required double hPad,
  }) {
    final en = loc.isEnglish;
    final isFirst = _currentStep == 0;
    final isLast = _currentStep == _totalSteps - 1;

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 12),
        decoration: const BoxDecoration(
          color: Color(0xFF0B0F17),
          border: Border(
            top: BorderSide(color: Color(0xFF232B3C)),
          ),
        ),
        child: Row(
          children: [
            if (!isFirst) ...[
              Expanded(
                flex: isLast ? 4 : 5,
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => _goToStep(_currentStep - 1),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      backgroundColor: const Color(0xFF121722),
                      side: const BorderSide(color: Color(0xFF333E54)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: Text(
                      en ? 'BACK' : 'GERİ',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: isLast ? 6 : 5,
              child: isLast
                  ? _buildStartActionArea(loc)
                  : SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => _goToStep(_currentStep + 1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              en ? 'NEXT' : 'İLERİ',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, size: 19),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1. ÜST BAŞLIK (Header + Yan Rozetler + TR|EN)
  Widget _buildDossierHeader(
    LocalizationService loc, {
    required bool isMedium,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF151926),
            Color(0xFF0E121B),
            Color(0xFF1A1610),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.08),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildHeaderBadge(
                icon: Icons.terminal_rounded,
                label: loc.t('setup_os_badge'),
                color: const Color(0xFFD4AF37),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeaderBadge(
                    icon: Icons.verified_user_rounded,
                    label: loc.t('setup_secure_link'),
                    color: const Color(0xFF2DD4BF),
                  ),
                  const SizedBox(width: 8),
                  _buildLanguagePill(),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            loc.t('app_title'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMedium ? 26 : 21,
              letterSpacing: 3.2,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFD4AF37),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            loc.t('setup_subtitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              letterSpacing: 0.8,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagePill() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0B0E15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2B3244)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AppLanguage.values.map((lang) {
          final selected = activeLanguage == lang;
          return InkWell(
            borderRadius: BorderRadius.circular(7),
            onTap: () => onLanguageChanged(lang),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFD4AF37) : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                lang.label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.black : Colors.white60,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 2A. SOL SÜTUN — KİMLİK & DOSYA
  Widget _buildLeftIdentityColumn() {
    final loc = LocalizationService.instance;
    final safeIdx = selectedAvatarIndex.clamp(0, avatarIcons.length - 1);
    final selectedIcon = avatarIcons[safeIdx];
    final selectedColor = avatarColors[safeIdx];

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262E40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Başlık + Sağ Üstte Kompakt Yedek Simge Avatarı Seçici
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selectedColor.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: selectedColor, width: 1.8),
                    ),
                    child: ClipOval(
                      child: primaryPhotoBytes != null
                          ? Image.memory(
                              primaryPhotoBytes!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            )
                          : Icon(selectedIcon, size: 22, color: selectedColor),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.t('setup_identity_dossier'),
                        style: const TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                      Text(
                        loc.t('setup_identity_sub'),
                        style: const TextStyle(fontSize: 10, color: Colors.white54),
                      ),
                    ],
                  ),
                ],
              ),
              // Kompakt Yedek Simge Avatarı şeridi
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    loc.t('setup_backup_icon'),
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.white54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: List.generate(avatarIcons.length, (i) {
                      final isSelected = i == safeIdx;
                      final color = avatarColors[i];
                      return InkWell(
                        onTap: () => onAvatarSelected(i),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withValues(alpha: 0.25)
                                : const Color(0xFF0E121B),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? color
                                  : const Color(0xFF2A3244),
                              width: isSelected ? 1.6 : 1.0,
                            ),
                          ),
                          child: Icon(
                            avatarIcons[i],
                            size: 14,
                            color: isSelected ? color : Colors.white54,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3'lü Profil Fotoğrafı Slotu (mevcut 24 saat kilit & moderasyon mantığı korunur)
          ProfilePhotoSlotsSection(
            slots: photoSlots,
            isBusy: isPhotoBusy,
            onPickPhoto: onPickPhoto,
            onDeletePhoto: onDeletePhoto,
            onLockExpired: onLockExpired,
          ),
          const SizedBox(height: 14),

          // Resmi Kimlik ve Yeraltı Kod Adı Kartı
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFF0E121B),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.t('setup_identity_info'),
                  style: const TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w900,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: fullNameController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: loc.t('field_full_name_label'),
                    labelStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    hintText: loc.t('field_full_name_hint'),
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                      color: Color(0xFFD4AF37),
                      size: 19,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF151A25),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF2A3346)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFFD4AF37),
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: codenameController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: loc.t('field_codename_label'),
                    labelStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    hintText: loc.t('field_codename_hint'),
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(
                      Icons.masks_outlined,
                      color: Color(0xFFC0392B),
                      size: 19,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF151A25),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF2A3346)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFFD4AF37),
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ADIM 2 — BAŞLANGIÇ SENARYOSU SEÇ
  Widget _buildScenarioStepSection({required bool useThreeColumns}) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262E40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                size: 15,
                color: Color(0xFFD4AF37),
              ),
              const SizedBox(width: 6),
              Text(
                loc.t('setup_choose_scenario'),
                style: const TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (useThreeColumns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < StartingScenario.values.length; i++) ...[
                    Expanded(
                      child: _buildScenarioCard(StartingScenario.values[i]),
                    ),
                    if (i < StartingScenario.values.length - 1)
                      const SizedBox(width: 10),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (int i = 0; i < StartingScenario.values.length; i++) ...[
                  _buildScenarioCard(StartingScenario.values[i]),
                  if (i < StartingScenario.values.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }

  /// ADIM 3 — ZORLUK / OYUN MODU SEÇ
  Widget _buildModeAndDifficultyStepSection(
    BuildContext context, {
    required bool useTwoColumns,
  }) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262E40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                size: 15,
                color: Color(0xFFD4AF37),
              ),
              const SizedBox(width: 6),
              Text(
                loc.t('setup_choose_mode'),
                style: const TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (useTwoColumns)
            Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildGameModeCard(context, GameMode.standard),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildGameModeCard(context, GameMode.hard),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildGameModeCard(context, GameMode.endless),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildGameModeCard(context, GameMode.sandbox),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                for (int i = 0; i < GameMode.values.length; i++) ...[
                  _buildGameModeCard(context, GameMode.values[i]),
                  if (i < GameMode.values.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          if (onDifficultySelected != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  selectedDifficulty.icon,
                  size: 15,
                  color: selectedDifficulty.accentColor,
                ),
                const SizedBox(width: 6),
                Text(
                  loc.isEnglish
                      ? 'GAME DIFFICULTY'
                      : 'OYUN ZORLUĞU',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w900,
                    color: selectedDifficulty.accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: GameDifficulty.values.map((diff) {
                final selected = diff == selectedDifficulty;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: diff == GameDifficulty.standard ? 8 : 0,
                    ),
                    child: TactileCard(
                      onTap: () => onDifficultySelected!(diff),
                      borderRadius: BorderRadius.circular(11),
                      splashColor: diff.accentColor.withValues(alpha: 0.25),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: selected
                              ? diff.accentColor.withValues(alpha: 0.16)
                              : const Color(0xFF0E121A),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: selected
                                ? diff.accentColor
                                : const Color(0xFF283044),
                            width: selected ? 1.4 : 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  diff.icon,
                                  size: 14,
                                  color: selected
                                      ? diff.accentColor
                                      : Colors.white54,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    diff.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                      color: selected
                                          ? diff.accentColor
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 14,
                                    color: diff.accentColor,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              diff.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9.8,
                                color: Colors.white60,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScenarioCard(StartingScenario scenario) {
    final isSelected = selectedScenario == scenario;
    final accent = scenario.color;

    final cashNorm = (scenario.startingBalance / 100000.0).clamp(0.1, 1.0);
    final networkNorm = (scenario.startingNetwork / 0.35).clamp(0.1, 1.0);
    final radarNorm = (scenario.startingRadar / 0.25).clamp(0.0, 1.0);
    final isHeir = scenario == StartingScenario.bankruptHeir;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: () => onScenarioSelected(scenario),
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.13)
                : const Color(0xFF0E121B),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isSelected ? const Color(0xFFD4AF37) : const Color(0xFF262F42),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.18),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Üst sinematik senaryo kapak görseli (Image.asset + BoxFit.cover + koyu gradient + errorBuilder)
              SizedBox(
                height: 92,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        scenario.coverImagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                accent.withValues(alpha: isSelected ? 0.34 : 0.20),
                                const Color(0xFF101521),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              scenario.icon,
                              size: 32,
                              color: accent.withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                      ),
                      // Koyu gradient overlay (rozet & geçiş okunabilirliği için)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              const Color(0xFF0E121B).withValues(alpha: 0.86),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 7,
                        left: 7,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.7),
                              width: 0.9,
                            ),
                          ),
                          child: Icon(scenario.icon, size: 13, color: accent),
                        ),
                      ),
                      if (isSelected)
                        Positioned(
                          top: 7,
                          right: 7,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.black87,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Orta başlık & açıklama + Alt mini istatistik çubukları
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scenario.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w900,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      scenario.summary,
                      style: const TextStyle(
                        fontSize: 9.8,
                        color: Colors.white60,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildMiniStatBar(
                      label: LocalizationService.instance.t('setup_stat_cash'),
                      valueText:
                          '${(scenario.startingBalance / 1000).round()}K TL',
                      ratio: cashNorm,
                      color: const Color(0xFF4ADE80),
                    ),
                    const SizedBox(height: 6),
                    _buildMiniStatBar(
                      label:
                          LocalizationService.instance.t('setup_stat_network'),
                      valueText: '%${(scenario.startingNetwork * 100).round()}',
                      ratio: networkNorm,
                      color: const Color(0xFFD4AF37),
                    ),
                    const SizedBox(height: 6),
                    _buildMiniStatBar(
                      label: isHeir
                          ? LocalizationService.instance
                              .t('setup_stat_debt_risk')
                          : LocalizationService.instance.t('setup_stat_radar'),
                      valueText: isHeir
                          ? '40K • %${(scenario.startingRadar * 100).round()}'
                          : '%${(scenario.startingRadar * 100).round()}',
                      ratio: isHeir ? 0.92 : radarNorm,
                      color: isHeir
                          ? const Color(0xFFFF4D4F)
                          : (scenario.startingRadar == 0
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFFF59E0B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStatBar({
    required String label,
    required String valueText,
    required double ratio,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                color: Colors.white54,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              valueText,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 4.5,
            backgroundColor: const Color(0xFF1A2233),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildGameModeCard(BuildContext context, GameMode mode) {
    final isUnlocked = modeUnlockProgress.isModeUnlocked(mode, isVip: isVip);
    final isSelected = isUnlocked && selectedMode == mode;
    final accent = mode.accentColor;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          if (isUnlocked) {
            onModeSelected(mode);
          } else {
            ModeLockedDialog.show(
              context,
              mode: mode,
              unlockProgress: modeUnlockProgress,
              onOpenVipStore: onOpenVipStore,
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: !isUnlocked
                ? const Color(0xFF0A0D14)
                : (isSelected
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.12)
                    : const Color(0xFF0E121B)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !isUnlocked
                  ? const Color(0xFF212838)
                  : (isSelected
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF262F42)),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Opacity(
            opacity: isUnlocked ? 1.0 : 0.62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: (!isUnlocked ? Colors.white24 : accent)
                            .withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isUnlocked ? mode.icon : Icons.lock_rounded,
                        size: 16,
                        color: isUnlocked ? accent : Colors.white54,
                      ),
                    ),
                    const Spacer(),
                    if (!isUnlocked)
                      const Icon(
                        Icons.lock_rounded,
                        size: 16,
                        color: Color(0xFFD4AF37),
                      )
                    else if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 17,
                        color: Color(0xFFD4AF37),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  mode.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w900,
                    color: !isUnlocked
                        ? Colors.white60
                        : (isSelected ? Colors.white : Colors.white70),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  mode.description,
                  style: const TextStyle(
                    fontSize: 9.8,
                    color: Colors.white60,
                    height: 1.35,
                  ),
                ),
                if (!isUnlocked) ...[
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      modeUnlockProgress.lockBadgeLabel(mode),
                      style: const TextStyle(
                        fontSize: 8.8,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFF3E5AB),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 3. ALT AKSİYON ALANI — ALTIN PARLAMALI "OYUNA BAŞLA" BUTONU
  Widget _buildStartActionArea(LocalizationService loc) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.32),
            blurRadius: 16,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: onStartGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 21),
          label: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              loc.t('start_game'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
