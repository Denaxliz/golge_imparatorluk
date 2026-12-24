import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/crisis_data.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/crisis_card_model.dart';
import '../../models/game_mode_model.dart';
import '../../services/alignment_service.dart';
import '../../widgets/crisis_history_section.dart';
import '../../widgets/dialog_cover_banner.dart';

class CrisisScreen extends StatefulWidget {
  final CrisisCardModel currentCard;
  final int cardNumber;
  final int totalCards;
  final GameMode gameMode;
  final List<ContactModel> contacts;
  final List<ResolvedCrisisRecord> resolvedCrises;
  final int intelFiles;
  final bool isVip;
  final VoidCallback? onEmergencyShield;
  final void Function(
    CrisisChoice choice, {
    ContactModel? helperContact,
    bool usedIntelFile,
  }) onChoose;

  const CrisisScreen({
    super.key,
    required this.currentCard,
    required this.cardNumber,
    required this.totalCards,
    required this.gameMode,
    required this.contacts,
    required this.resolvedCrises,
    this.intelFiles = 0,
    this.isVip = false,
    this.onEmergencyShield,
    required this.onChoose,
  });

  @override
  State<CrisisScreen> createState() => _CrisisScreenState();
}

class _CrisisScreenState extends State<CrisisScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stampController;
  late final Animation<double> _stampScale;
  late final Animation<double> _stampOpacity;

  bool _isStamping = false;
  String _activeStampLabel = '';
  Color _activeStampColor = const Color(0xFF4ADE80);

  @override
  void initState() {
    super.initState();
    _stampController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _stampScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 2.1, end: 0.94)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.94, end: 1.0),
        weight: 62,
      ),
    ]).animate(_stampController);

    _stampOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 56,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0),
        weight: 22,
      ),
    ]).animate(_stampController);
  }

  @override
  void dispose() {
    _stampController.dispose();
    super.dispose();
  }

  ContactModel? _findHelperContact() {
    final helperId = widget.currentCard.helperContactId;
    if (helperId == null) return null;
    for (final c in widget.contacts) {
      if (c.id == helperId) return c;
    }
    return null;
  }

  CrisisChoice _buildHelperChoice(ContactModel helper) {
    final rawCost = widget.currentCard.optionA.balanceDelta;
    final discountedCost = rawCost < 0 ? (rawCost * 0.25) : 0.0;
    final costText = discountedCost < 0
        ? '${MoneyFormatter.format(discountedCost.abs())} masrafla '
        : '';

    return CrisisChoice(
      label:
          '${helper.name} (${helper.role}) devreye girsin ve ${costText}dosyayı sessizce kapatsın.',
      stampText: 'BAĞLANTI',
      resultMessage:
          '${helper.name} nüfuzunu kullanarak krizi büyümeden sümen altı etti.',
      balanceDelta: discountedCost,
      radarDelta: -0.08,
      networkDelta: 0.04,
      loyaltyDelta: 0.0,
    );
  }

  CrisisChoice _buildIntelFileChoice() {
    return const CrisisChoice(
      label:
          'Dosyayı Masaya Koy (1 Dosya) — Para ve Radar cezası olmadan krizi anında kapat.',
      stampText: 'ŞANTAJ',
      resultMessage:
          'Şantaj dosyasını masaya koydun; karşı taraf tek kelime etmeden geri çekildi.',
      balanceDelta: 0.0,
      radarDelta: 0.0,
      networkDelta: 0.0,
      loyaltyDelta: 0.0,
    );
  }

  Future<void> _triggerChoice(
    CrisisChoice choice, {
    ContactModel? helperContact,
    bool usedIntelFile = false,
  }) async {
    if (_isStamping) return;

    final effectiveRadar = choice.radarDelta > 0
        ? choice.radarDelta * widget.gameMode.radarGainMultiplier
        : choice.radarDelta;
    final effectiveLoyalty = choice.loyaltyDelta < 0
        ? choice.loyaltyDelta * widget.gameMode.crisisPenaltyMultiplier
        : choice.loyaltyDelta;

    final bool isClean = usedIntelFile ||
        helperContact != null ||
        (effectiveRadar <= 0 && effectiveLoyalty >= 0);

    setState(() {
      _isStamping = true;
      if (usedIntelFile) {
        _activeStampLabel = 'ŞANTAJLA KAPATILDI';
        _activeStampColor = const Color(0xFFD4AF37);
      } else if (helperContact != null) {
        _activeStampLabel = 'BAĞLANTI ÇÖZDÜ';
        _activeStampColor = const Color(0xFF38BDF8);
      } else if (isClean) {
        _activeStampLabel = 'DOSYA KAPATILDI';
        _activeStampColor = const Color(0xFF4ADE80);
      } else {
        _activeStampLabel = 'HASAR ALINDI';
        _activeStampColor = const Color(0xFFFF4D4F);
      }
    });

    await _stampController.forward(from: 0.0);
    if (!mounted) return;

    setState(() => _isStamping = false);
    widget.onChoose(
      choice,
      helperContact: helperContact,
      usedIntelFile: usedIntelFile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.currentCard;
    final isLifestyleStory = CrisisData.isLifestyleCrisis(card.id);
    final severity = card.severity;
    final severityColor = severity.color;
    final helperContact = _findHelperContact();
    final isHelperAvailable = helperContact != null && helperContact.isRecruited;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kriz Masası Üst Kapak Görseli (feat_crisis.jpg + karanlık kırmızı overlay)
          DialogCoverBanner(
            imagePath: FeatureCoverAssets.crisis,
            badgeText: isLifestyleStory
                ? 'CEMİYET KRİZİ'
                : 'KRİZ MASASI • ${widget.cardNumber}/${widget.totalCards}',
            rightBadgeText: card.source,
            title: card.title,
            subtitle: 'Stratejik kararını ver — her hamle Radar ve Sadakati etkiler.',
            accentColor:
                isLifestyleStory ? const Color(0xFFF472B6) : severityColor,
            fallbackIcon: Icons.gavel_rounded,
            height: 106,
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(height: 9),
          // Üst Bilgi Satırı: Dosya No + Ciddiyet Seviyesi + Kaynak
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              Text(
                isLifestyleStory
                    ? 'KRİZ MASASI • CEMİYET HİKÂYESİ'
                    : 'KRİZ MASASI • DOSYA ${widget.cardNumber}/${widget.totalCards}',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  color: isLifestyleStory
                      ? const Color(0xFFF472B6)
                      : severityColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(
                        alpha: widget.intelFiles > 0 ? 0.18 : 0.06,
                      ),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(
                          alpha: widget.intelFiles > 0 ? 0.8 : 0.3,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_special_rounded,
                          size: 11,
                          color: widget.intelFiles > 0
                              ? const Color(0xFFD4AF37)
                              : Colors.white38,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'ŞANTAJ: ${widget.intelFiles}',
                          style: TextStyle(
                            fontSize: 8.5,
                            color: widget.intelFiles > 0
                                ? const Color(0xFFD4AF37)
                                : Colors.white38,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: severityColor.withValues(alpha: 0.16),
                      border: Border.all(
                        color: severityColor.withValues(alpha: 0.8),
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(severity.icon, size: 11, color: severityColor),
                        const SizedBox(width: 4),
                        Text(
                          severity.labelTr,
                          style: TextStyle(
                            fontSize: 8.5,
                            color: severityColor,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF3E4658)),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      card.source,
                      style: const TextStyle(
                        fontSize: 8.5,
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Ana Kriz Dosyası Kartı + Damga Efekti Katmanı
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D24),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: severityColor.withValues(alpha: 0.65),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: severityColor.withValues(alpha: 0.16),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF3E5AB),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Color(0xFF2D3340), height: 1),
                    const SizedBox(height: 10),
                    Text(
                      card.description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.48,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'KARARINI DAMGALA (TAHMİNİ ETKİLER):',
                      style: TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.3,
                        color: Colors.white38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Seçenek A
                    _buildStampOption(
                      choice: card.optionA,
                      accentColor: const Color(0xFFD4AF37),
                      onTap: () => _triggerChoice(card.optionA),
                    ),
                    const SizedBox(height: 10),

                    // Seçenek B
                    _buildStampOption(
                      choice: card.optionB,
                      accentColor: const Color(0xFFC0392B),
                      onTap: () => _triggerChoice(card.optionB),
                    ),

                    // Kişiyi Devreye Sok Özel Opsiyonu (Bağlıysa aktif, değilse stratejik ipucu)
                    if (isHelperAvailable) ...[
                      const SizedBox(height: 10),
                      _buildStampOption(
                        choice: _buildHelperChoice(helperContact),
                        accentColor: const Color(0xFF38BDF8),
                        helperTag: 'KİŞİYİ DEVREYE SOK • ${helperContact.name}',
                        extraNegativeBadge:
                            '${helperContact.name} Sadakat -%10',
                        onTap: () => _triggerChoice(
                          _buildHelperChoice(helperContact),
                          helperContact: helperContact,
                        ),
                      ),
                    ] else if (helperContact != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF12151C),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF262D3D)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: Colors.white38,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                'Ağ İpucu: ${helperContact.name} (${helperContact.role}) bağlı olsaydı "Kişiyi Devreye Sok" seçeneği açılırdı.',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Şantaj Dosyası Özel Butonu (Elde en az 1 dosya varsa)
                    if (widget.intelFiles >= 1) ...[
                      const SizedBox(height: 10),
                      _buildStampOption(
                        choice: _buildIntelFileChoice(),
                        accentColor: const Color(0xFFD4AF37),
                        helperTag:
                            'ŞANTAJ DOSYASI • ELDE: ${widget.intelFiles} DOSYA',
                        extraPositiveBadges: const [
                          'Bakiye 0 TL',
                          'Radar %0',
                          'Anında Temiz Kapanış',
                        ],
                        extraNegativeBadge: '-1 Şantaj Dosyası',
                        onTap: () => _triggerChoice(
                          _buildIntelFileChoice(),
                          usedIntelFile: true,
                        ),
                      ),
                    ],
                    // Acil Kalkan (Ödüllü Video / VIP Anlık Kalkan)
                    if (widget.onEmergencyShield != null) ...[
                      const SizedBox(height: 10),
                      _buildStampOption(
                        choice: CrisisChoice(
                          label: widget.isVip
                              ? 'Acil Kalkan (VIP) — Beklemeden bu krizi cezasız ve ücretsiz kapat.'
                              : 'Acil Kalkan (Video) — 3 sn sponsorlu video ile krizi cezasız ve ücretsiz kapat.',
                          stampText: widget.isVip ? 'VIP KALKAN' : 'VİDEO İZLE',
                          resultMessage:
                              'Acil Kalkan devreye girdi; kriz hasarsız kapatıldı.',
                        ),
                        accentColor: const Color(0xFF2DD4BF),
                        helperTag: widget.isVip
                            ? 'ACİL KALKAN • VIP ANLIK KORUMA'
                            : 'ACİL KALKAN • SPONSORLU VİDEO ÖDÜLÜ',
                        extraPositiveBadges: const [
                          'Bakiye 0 TL',
                          'Radar %0',
                          'Ücretsiz Kapanış',
                        ],
                        onTap: widget.onEmergencyShield!,
                      ),
                    ],
                  ],
                ),
              ),

              // Animasyonlu Sonuç Damgası Katmanı
              if (_isStamping)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.48),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: AnimatedBuilder(
                          animation: _stampController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _stampOpacity.value.clamp(0.0, 1.0),
                              child: Transform.rotate(
                                angle: -0.14,
                                child: Transform.scale(
                                  scale: _stampScale.value,
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0E121B)
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _activeStampColor,
                                width: 3.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      _activeStampColor.withValues(alpha: 0.55),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                            child: Text(
                              _activeStampLabel,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.0,
                                color: _activeStampColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Son 5 Çözülen Kriz Arşivi
          CrisisHistorySection(records: widget.resolvedCrises),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildStampOption({
    required CrisisChoice choice,
    required Color accentColor,
    required VoidCallback onTap,
    String? helperTag,
    List<String> extraPositiveBadges = const [],
    String? extraNegativeBadge,
  }) {
    final isDarkPath = choice.pathType == MoralPathType.darkPath;
    final isCleanPath = choice.pathType == MoralPathType.cleanHands;
    final effectiveAccent = isDarkPath
        ? const Color(0xFFFF4D4F)
        : (isCleanPath ? const Color(0xFF38BDF8) : accentColor);
    final impactBadges = _buildImpactBadges(
      choice,
      extraPositiveBadges: extraPositiveBadges,
      extraNegativeBadge: extraNegativeBadge,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: _isStamping ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: isDarkPath
                ? const Color(0xFF1F1216)
                : (isCleanPath
                    ? const Color(0xFF0E1D28)
                    : (helperTag != null
                        ? const Color(0xFF10202C)
                        : const Color(0xFF12151C))),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: effectiveAccent.withValues(
                alpha: (helperTag != null || isDarkPath || isCleanPath)
                    ? 0.85
                    : 0.6,
              ),
              width: (helperTag != null || isDarkPath || isCleanPath)
                  ? 1.4
                  : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDarkPath || isCleanPath) ...[
                Row(
                  children: [
                    Icon(
                      isDarkPath
                          ? Icons.local_fire_department_rounded
                          : Icons.shield_rounded,
                      size: 13,
                      color: effectiveAccent,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        isDarkPath
                            ? 'KARANLIK YOL • YÜKSEK NAKİT & RİSK'
                            : 'TEMİZ ELLER / DEVLETÇİ YOL • EMNİYET & İTİBAR',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.2,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                          color: effectiveAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
              ] else if (helperTag != null) ...[
                Row(
                  children: [
                    Icon(Icons.handshake_rounded,
                        size: 13, color: effectiveAccent),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        helperTag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                          color: effectiveAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      choice.label,
                      style: const TextStyle(fontSize: 12.5, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      border: Border.all(color: effectiveAccent, width: 1.6),
                      borderRadius: BorderRadius.circular(6),
                      color: effectiveAccent.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      choice.stampText,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                        color: effectiveAccent,
                      ),
                    ),
                  ),
                ],
              ),
              if (impactBadges.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: impactBadges,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildImpactBadges(
    CrisisChoice choice, {
    List<String> extraPositiveBadges = const [],
    String? extraNegativeBadge,
  }) {
    final badges = <Widget>[];
    final penaltyMult = widget.gameMode.crisisPenaltyMultiplier;
    final radarMult = widget.gameMode.radarGainMultiplier;

    for (final text in extraPositiveBadges) {
      badges.add(_impactChip(text: text, isPositive: true));
    }

    if (choice.balanceDelta != 0) {
      final effectiveBal = choice.balanceDelta < 0
          ? choice.balanceDelta * penaltyMult
          : choice.balanceDelta;
      final isGood = effectiveBal > 0;
      badges.add(
        _impactChip(
          text:
              'Bakiye ${isGood ? '+' : '-'}${MoneyFormatter.format(effectiveBal.abs())}',
          isPositive: isGood,
        ),
      );
    }

    if (choice.radarDelta != 0) {
      final effectiveRadar = choice.radarDelta > 0
          ? choice.radarDelta * radarMult
          : choice.radarDelta;
      final pct = (effectiveRadar * 100).round();
      final isGood = effectiveRadar < 0;
      badges.add(
        _impactChip(
          text: 'Radar ${pct > 0 ? '+' : ''}%$pct',
          isPositive: isGood,
        ),
      );
    }

    if (choice.networkDelta != 0) {
      final pct = (choice.networkDelta * 100).round();
      badges.add(
        _impactChip(
          text: 'Ağ ${pct > 0 ? '+' : ''}%$pct',
          isPositive: choice.networkDelta > 0,
        ),
      );
    }

    if (choice.philanthropyDelta != 0) {
      final v = choice.philanthropyDelta;
      badges.add(
        _impactChip(
          text: 'İtibar ${v > 0 ? '+' : ''}$v',
          isPositive: v > 0,
        ),
      );
    }

    if (choice.policeDelta != 0) {
      final v = choice.policeDelta;
      badges.add(
        _impactChip(
          text: 'Emniyet ${v > 0 ? '+' : ''}$v',
          isPositive: v > 0,
        ),
      );
    }

    if (choice.rivalSuppressWeeks > 0) {
      badges.add(
        _impactChip(
          text: 'Kuzgun Darbe: ${choice.rivalSuppressWeeks}hf',
          isPositive: true,
        ),
      );
    }

    if (choice.loyaltyDelta != 0) {
      final effectiveLoy = choice.loyaltyDelta < 0
          ? choice.loyaltyDelta * penaltyMult
          : choice.loyaltyDelta;
      final pct = (effectiveLoy * 100).round();
      badges.add(
        _impactChip(
          text: 'Sadakat ${pct > 0 ? '+' : ''}%$pct',
          isPositive: effectiveLoy > 0,
        ),
      );
    }

    if (choice.inflationDelta != 0) {
      final pct = (choice.inflationDelta * 100).round();
      badges.add(
        _impactChip(
          text: 'Piyasa ${pct > 0 ? '+' : ''}%$pct',
          isPositive: choice.inflationDelta < 0,
        ),
      );
    }

    if (extraNegativeBadge != null) {
      badges.add(
        _impactChip(
          text: extraNegativeBadge,
          isPositive: false,
        ),
      );
    }

    return badges;
  }

  Widget _impactChip({
    required String text,
    required bool isPositive,
  }) {
    final color =
        isPositive ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
