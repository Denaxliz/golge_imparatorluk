import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../data/models/profile_photo_slot_model.dart';
import '../models/game_mode_model.dart';
import '../models/scenario_model.dart';
import '../services/localization_service.dart';
import 'profile_photo_slots_section.dart';

/// Yeni Oyun / Profil Kurulumu ekranının iki sütunlu, modern "İmparatorluk Dosyası"
/// görünümü. Geniş ekranlarda yan yana 2 sütun, dar ekranlarda alt alta akış kullanır.
class EmpireSetupDossierView extends StatelessWidget {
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
  final AppLanguage activeLanguage;
  final ValueChanged<int> onAvatarSelected;
  final void Function(int slotIndex) onPickPhoto;
  final void Function(int slotIndex) onDeletePhoto;
  final VoidCallback onLockExpired;
  final ValueChanged<StartingScenario> onScenarioSelected;
  final ValueChanged<GameMode> onModeSelected;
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
    required this.activeLanguage,
    required this.onAvatarSelected,
    required this.onPickPhoto,
    required this.onDeletePhoto,
    required this.onLockExpired,
    required this.onScenarioSelected,
    required this.onModeSelected,
    required this.onLanguageChanged,
    required this.onStartGame,
  });

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final isMedium = constraints.maxWidth >= 560;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 24 : 14,
            vertical: 14,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDossierHeader(loc, isMedium: isMedium),
                  const SizedBox(height: 16),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildLeftIdentityColumn(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 7,
                          child: _buildRightStrategyColumn(
                            useThreeColumns: true,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _buildLeftIdentityColumn(),
                    const SizedBox(height: 16),
                    _buildRightStrategyColumn(
                      useThreeColumns: isMedium,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildStartActionArea(loc),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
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
                label: 'v2.7 GÖLGE OS',
                color: const Color(0xFFD4AF37),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeaderBadge(
                    icon: Icons.verified_user_rounded,
                    label: 'GÜVENLİ BAĞLANTI',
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
          const Text(
            'YENİ İMPARATORLUK KURULUMU • Yeraltı Dünyasına İlk Adım',
            textAlign: TextAlign.center,
            style: TextStyle(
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
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KİMLİK & DOSYA',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                      Text(
                        'Gizli profil & biyometrik kayıtlar',
                        style: TextStyle(fontSize: 10, color: Colors.white54),
                      ),
                    ],
                  ),
                ],
              ),
              // Kompakt Yedek Simge Avatarı şeridi
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Yedek Simge',
                    style: TextStyle(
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
                const Text(
                  'KİMLİK BİLGİLERİ',
                  style: TextStyle(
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
                    labelText: 'Ad Soyad (Resmi Kimlik)',
                    labelStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    hintText: 'Örn: Ahmet Yılmaz',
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
                    labelText: 'Takma Ad / Kod Adı (Yeraltı)',
                    labelStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    hintText: 'Örn: KARA ŞAHİN',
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

  /// 2B. SAĞ SÜTUN — BAŞLANGIÇ SENARYOSU & ZORLUK
  Widget _buildRightStrategyColumn({required bool useThreeColumns}) {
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
          // Bölüm 1: BAŞLANGIÇ SENARYOSU SEÇ
          const Row(
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 15,
                color: Color(0xFFD4AF37),
              ),
              SizedBox(width: 6),
              Text(
                'BAŞLANGIÇ SENARYOSU SEÇ',
                style: TextStyle(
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

          const SizedBox(height: 18),

          // Bölüm 2: ZORLUK / OYUN MODU SEÇ
          const Row(
            children: [
              Icon(
                Icons.tune_rounded,
                size: 15,
                color: Color(0xFFD4AF37),
              ),
              SizedBox(width: 6),
              Text(
                'ZORLUK / OYUN MODU SEÇ',
                style: TextStyle(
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
                  for (int i = 0; i < GameMode.values.length; i++) ...[
                    Expanded(
                      child: _buildGameModeCard(GameMode.values[i]),
                    ),
                    if (i < GameMode.values.length - 1)
                      const SizedBox(width: 10),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (int i = 0; i < GameMode.values.length; i++) ...[
                  _buildGameModeCard(GameMode.values[i]),
                  if (i < GameMode.values.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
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
                      label: 'Nakit',
                      valueText:
                          '${(scenario.startingBalance / 1000).round()}K TL',
                      ratio: cashNorm,
                      color: const Color(0xFF4ADE80),
                    ),
                    const SizedBox(height: 6),
                    _buildMiniStatBar(
                      label: 'Ağ',
                      valueText: '%${(scenario.startingNetwork * 100).round()}',
                      ratio: networkNorm,
                      color: const Color(0xFFD4AF37),
                    ),
                    const SizedBox(height: 6),
                    _buildMiniStatBar(
                      label: isHeir ? 'Borç / Risk' : 'Radar',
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

  Widget _buildGameModeCard(GameMode mode) {
    final isSelected = selectedMode == mode;
    final accent = mode.accentColor;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onModeSelected(mode),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFD4AF37).withValues(alpha: 0.12)
                : const Color(0xFF0E121B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFD4AF37)
                  : const Color(0xFF262F42),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(mode.icon, size: 16, color: accent),
                  ),
                  const Spacer(),
                  if (isSelected)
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
                  color: isSelected ? Colors.white : Colors.white70,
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
            ],
          ),
        ),
      ),
    );
  }

  /// 3. ALT AKSİYON ALANI — ALTIN PARLAMALI "OYUNA BAŞLA" BUTONU
  Widget _buildStartActionArea(LocalizationService loc) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: onStartGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: Text(
                loc.t('start_game'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
