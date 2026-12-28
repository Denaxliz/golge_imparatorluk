import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/contact_model.dart';
import '../../models/police_model.dart';
import '../../models/security_model.dart';
import '../../services/contact_action_service.dart';
import '../../services/localization_service.dart';
import '../../widgets/kuzgun_intel_card.dart';
import '../../widgets/security_section.dart';
import '../../widgets/tactile_card.dart';

enum _NetworkFilter { all, official, underground, boss }

class NetworkScreen extends StatefulWidget {
  final List<ContactModel> contacts;
  final List<SecurityUnitModel> securityUnits;
  final PoliceRelationModel? policeRelation;
  final double currentNetwork;
  final int currentWeek;
  final int intelFiles;
  final int truceWeeksRemaining;
  final bool counterOpReady;
  final int hiredAdvisorsCount;
  final int totalAdvisorsCount;
  final int philanthropyScore;
  final int weeksUntilElection;
  final double currentRadar;
  final int hostileMovesCount;
  final int suppressedWeeksRemaining;
  final bool isRuthlessDifficulty;
  final String? latestRivalMoveTitle;
  final double? kuzgunStockPrice;
  final double? kuzgunStockChangePercent;
  final void Function(ContactModel contact) onRecruit;
  final void Function(ContactModel contact) onPayHushMoney;
  final void Function(ContactModel contact) onUseSpecialAction;
  final void Function(ContactModel contact) onSecurityScan;
  final void Function(SecurityUnitModel unit) onToggleSecurityUnit;
  final VoidCallback onOpenRivalOps;
  final VoidCallback? onOpenPolitics;
  final VoidCallback? onOpenPhilanthropy;
  final VoidCallback? onOpenSabotage;
  final VoidCallback? onOpenAdvisors;
  final VoidCallback? onDonatePolice;
  final VoidCallback? onTipOffRival;

  const NetworkScreen({
    super.key,
    required this.contacts,
    required this.securityUnits,
    this.policeRelation,
    required this.currentNetwork,
    required this.currentWeek,
    this.intelFiles = 0,
    this.truceWeeksRemaining = 0,
    required this.counterOpReady,
    this.hiredAdvisorsCount = 0,
    this.totalAdvisorsCount = 4,
    this.philanthropyScore = 0,
    this.weeksUntilElection = 8,
    this.currentRadar = 0.0,
    this.hostileMovesCount = 0,
    this.suppressedWeeksRemaining = 0,
    this.isRuthlessDifficulty = false,
    this.latestRivalMoveTitle,
    this.kuzgunStockPrice,
    this.kuzgunStockChangePercent,
    required this.onRecruit,
    required this.onPayHushMoney,
    required this.onUseSpecialAction,
    required this.onSecurityScan,
    required this.onToggleSecurityUnit,
    required this.onOpenRivalOps,
    this.onOpenPolitics,
    this.onOpenPhilanthropy,
    this.onOpenSabotage,
    this.onOpenAdvisors,
    this.onDonatePolice,
    this.onTipOffRival,
  });

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final ContactActionService _actionService = const ContactActionService();
  _NetworkFilter _selectedFilter = _NetworkFilter.all;

  List<ContactModel> get _filteredContacts {
    switch (_selectedFilter) {
      case _NetworkFilter.official:
        return widget.contacts
            .where((c) => c.layer == ContactLayer.official)
            .toList();
      case _NetworkFilter.underground:
        return widget.contacts
            .where((c) => c.layer == ContactLayer.underground)
            .toList();
      case _NetworkFilter.boss:
        return widget.contacts
            .where((c) => c.layer == ContactLayer.boss)
            .toList();
      case _NetworkFilter.all:
        return widget.contacts;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final recruitedContacts =
        widget.contacts.where((c) => c.isRecruited).toList();
    final recruitedCount = recruitedContacts.length;
    final betrayalRiskCount =
        recruitedContacts.where((c) => c.isLowLoyalty).length;
    final totalWeeklyUpkeep = recruitedContacts.fold<double>(
      0.0,
      (sum, c) => sum + c.upkeep,
    );
    final avgLoyalty = recruitedCount > 0
        ? recruitedContacts.fold<double>(0.0, (sum, c) => sum + c.loyalty) /
            recruitedCount
        : 0.0;
    final hiredSecurityCount =
        widget.securityUnits.where((u) => u.isHired).length;
    final policeRelPct = widget.policeRelation?.relation ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Başlık ve İhanet / Ateşkes Uyarıları
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  loc.t('net_title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.truceWeeksRemaining > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF2DD4BF).withValues(alpha: 0.75),
                        ),
                      ),
                      child: Text(
                        '${loc.isEnglish ? "Truce" : "Ateşkes"} ${widget.truceWeeksRemaining}${loc.isEnglish ? "wk" : "hf"}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2DD4BF),
                        ),
                      ),
                    ),
                  if (betrayalRiskCount > 0) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B4A).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.8),
                        ),
                      ),
                      child: Text(
                        '$betrayalRiskCount ${loc.isEnglish ? "RISK!" : "İHANET!"}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFBBF24),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 1. Sade Üst Özet Satırı: Bağlı Kişi, Haftalık Pay, Ort. Sadakat, Şantaj
          _buildSummaryStrip(
            recruitedCount: recruitedCount,
            totalCount: widget.contacts.length,
            totalWeeklyUpkeep: totalWeeklyUpkeep,
            avgLoyalty: avgLoyalty,
          ),
          const SizedBox(height: 10),

          // 1B. Kuzgun Ailesi — Rakip İstihbarat Özet Kartı
          KuzgunIntelCard(
            currentRadar: widget.currentRadar,
            hostileMovesCount: widget.hostileMovesCount,
            truceWeeksRemaining: widget.truceWeeksRemaining,
            suppressedWeeksRemaining: widget.suppressedWeeksRemaining,
            isRuthlessDifficulty: widget.isRuthlessDifficulty,
            latestMoveTitle: widget.latestRivalMoveTitle,
            kuzgunStockPrice: widget.kuzgunStockPrice,
            kuzgunStockChangePercent: widget.kuzgunStockChangePercent,
            onTap: widget.onOpenRivalOps,
          ),
          const SizedBox(height: 11),

          // 2. Koyu / Altın Temalı 2x3 Kompakt Modül Izgarası
          _buildCompactModulesGrid(
            hiredSecurityCount: hiredSecurityCount,
            policeRelPct: policeRelPct,
          ),
          const SizedBox(height: 12),

          // 3. Gölge Meclisi • Bağlantılar Kartı (Açılır Pencerede Kişileri Yönet)
          _buildContactsHubCard(
            recruitedCount: recruitedCount,
            totalCount: widget.contacts.length,
            betrayalRiskCount: betrayalRiskCount,
          ),
        ],
      ),
    );
  }

  Widget _buildContactsHubCard({
    required int recruitedCount,
    required int totalCount,
    required int betrayalRiskCount,
  }) {
    final loc = LocalizationService.instance;
    final accent = betrayalRiskCount > 0
        ? const Color(0xFFF59E0B)
        : const Color(0xFFD4AF37);

    return TactileCard(
      onTap: _openContactsModal,
      borderRadius: BorderRadius.circular(14),
      splashColor: accent.withValues(alpha: 0.22),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1710), Color(0xFF131823)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent.withValues(alpha: 0.72),
            width: 1.2,
          ),
        ),
        child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: accent.withValues(alpha: 0.6)),
                ),
                child: Icon(Icons.groups_rounded, size: 21, color: accent),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.t('net_mod_contacts'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loc.t('net_mod_contacts_sub'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.2,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accent.withValues(alpha: 0.65)),
                ),
                child: Text(
                  '$recruitedCount/$totalCount',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: accent),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactModulesGrid({
    required int hiredSecurityCount,
    required int policeRelPct,
  }) {
    final loc = LocalizationService.instance;
    final wk = loc.isEnglish ? 'wk' : 'hf';
    final counterOpStatus = widget.truceWeeksRemaining > 0
        ? '${loc.isEnglish ? "Truce" : "Ateşkes"} ${widget.truceWeeksRemaining}$wk'
        : (widget.counterOpReady
            ? loc.t('net_status_ready')
            : loc.t('net_status_done'));

    final items = <Widget>[
      if (widget.onOpenAdvisors != null)
        _moduleGridCard(
          label: loc.t('net_mod_advisors'),
          status: '${widget.hiredAdvisorsCount}/${widget.totalAdvisorsCount}',
          icon: Icons.military_tech_rounded,
          color: const Color(0xFF4ADE80),
          imagePath: 'assets/images/card_kurmaylar.jpg',
          onTap: widget.onOpenAdvisors!,
        ),
      if (widget.onOpenPolitics != null)
        _moduleGridCard(
          label: loc.t('net_mod_politics'),
          status:
              '${loc.isEnglish ? "Ballot" : "Seçim"} ${widget.weeksUntilElection}$wk',
          icon: Icons.how_to_vote_rounded,
          color: const Color(0xFFD4AF37),
          imagePath: 'assets/images/card_siyaset_belediye.jpg',
          onTap: widget.onOpenPolitics!,
        ),
      if (widget.onOpenPhilanthropy != null)
        _moduleGridCard(
          label: loc.t('net_mod_foundation'),
          status: '${widget.philanthropyScore}/100',
          icon: Icons.volunteer_activism_rounded,
          color: const Color(0xFF2DD4BF),
          imagePath: 'assets/images/card_vakif_hayirseverlik.jpg',
          onTap: widget.onOpenPhilanthropy!,
        ),
      if (widget.onOpenSabotage != null)
        _moduleGridCard(
          label: loc.t('net_mod_sabotage'),
          status: loc.t('net_mod_sabotage_sub'),
          icon: Icons.local_fire_department_rounded,
          color: const Color(0xFFFF6B6B),
          imagePath: 'assets/images/card_sabotaj.jpg',
          onTap: widget.onOpenSabotage!,
        ),
      _moduleGridCard(
        label: loc.t('net_mod_counter_op'),
        status: counterOpStatus,
        icon: Icons.visibility_rounded,
        color: const Color(0xFFC084FC),
        imagePath: 'assets/images/card_karsi_op.jpg',
        active: widget.counterOpReady,
        onTap: widget.onOpenRivalOps,
      ),
      _moduleGridCard(
        label: loc.t('net_mod_security'),
        status: '$policeRelPct/100 • $hiredSecurityCount/${widget.securityUnits.length}',
        icon: Icons.local_police_rounded,
        color: const Color(0xFF38BDF8),
        imagePath: 'assets/images/card_guvenlik_emniyet.jpg',
        onTap: _openSecurityAndPoliceSheet,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 680 ? 3 : 2;
        const spacing = 10.0;
        final itemWidth =
            ((constraints.maxWidth - (spacing * (cols - 1))) / cols)
                .clamp(120.0, 420.0);

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map((card) => SizedBox(width: itemWidth, child: card))
              .toList(),
        );
      },
    );
  }

  Widget _moduleGridCard({
    required String label,
    required String status,
    required IconData icon,
    required Color color,
    required String imagePath,
    bool active = true,
    required VoidCallback onTap,
  }) {
    final borderColor = active
        ? const Color(0xFFD4AF37).withValues(alpha: 0.62)
        : color.withValues(alpha: 0.28);

    return TactileCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      splashColor: const Color(0xFFD4AF37).withValues(alpha: 0.24),
      child: Container(
        height: 112,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Arka plan kategori görseli (yüklenemezse koyu degrade yedek)
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withValues(alpha: active ? 0.20 : 0.08),
                        const Color(0xFF121620),
                      ],
                    ),
                  ),
                ),
              ),
              // Metin ve ikonların net okunması için koyu LinearGradient karartma
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: active ? 0.38 : 0.62),
                      const Color(0xFF0D111A)
                          .withValues(alpha: active ? 0.72 : 0.84),
                      const Color(0xFF090C12)
                          .withValues(alpha: active ? 0.94 : 0.96),
                    ],
                    stops: const [0.0, 0.52, 1.0],
                  ),
                ),
              ),
              // Kart içeriği
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.58),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: color.withValues(
                                alpha: active ? 0.78 : 0.35,
                              ),
                            ),
                          ),
                          child: Icon(
                            icon,
                            size: 17,
                            color: active ? color : Colors.white54,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.open_in_new_rounded,
                            size: 12,
                            color: active
                                ? const Color(0xFFF3E5AB)
                                : Colors.white38,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w900,
                        color: active ? Colors.white : Colors.white60,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 6),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.2,
                        fontWeight: FontWeight.w900,
                        color: active ? const Color(0xFFF3E5AB) : Colors.white54,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 5),
                        ],
                      ),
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

  Future<void> _openResponsiveModal({
    required Color accentColor,
    required Widget Function(BuildContext modalCtx, StateSetter setModalState)
        builder,
  }) async {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    if (isWide) {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogCtx) {
          final maxH = MediaQuery.sizeOf(dialogCtx).height * 0.84;
          return Dialog(
            backgroundColor: const Color(0xFF10141D),
            insetPadding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: accentColor, width: 1.2),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 560, maxHeight: maxH),
              child: StatefulBuilder(
                builder: (ctx, setModalState) =>
                    builder(dialogCtx, setModalState),
              ),
            ),
          );
        },
      );
    } else {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF10141D),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: accentColor, width: 1.1),
        ),
        builder: (sheetCtx) {
          final maxH = MediaQuery.sizeOf(sheetCtx).height * 0.84;
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: SafeArea(
              top: false,
              child: StatefulBuilder(
                builder: (ctx, setModalState) =>
                    builder(sheetCtx, setModalState),
              ),
            ),
          );
        },
      );
    }
  }

  Future<void> _openSecurityAndPoliceSheet() async {
    await _openResponsiveModal(
      accentColor: const Color(0xFF38BDF8),
      builder: (modalCtx, setModalState) {
        final loc = LocalizationService.instance;
        final hasPoliceChief = widget.contacts.any(
          (c) => c.id == 'police_chief' && c.isRecruited,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 10, 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_police_rounded,
                    size: 19,
                    color: Color(0xFF38BDF8),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      loc.t('net_security_sheet_title'),
                      style: const TextStyle(
                        fontSize: 13,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF38BDF8),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(modalCtx).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white60,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF232B3C), height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                child: SecuritySection(
                  units: widget.securityUnits,
                  policeRelation: widget.policeRelation,
                  currentWeek: widget.currentWeek,
                  hasPoliceChiefRecruited: hasPoliceChief,
                  onToggleHire: (unit) {
                    widget.onToggleSecurityUnit(unit);
                    setModalState(() {});
                  },
                  onDonatePolice: widget.onDonatePolice != null
                      ? () {
                          widget.onDonatePolice!();
                          setModalState(() {});
                        }
                      : null,
                  onTipOffRival: widget.onTipOffRival != null
                      ? () {
                          widget.onTipOffRival!();
                          setModalState(() {});
                        }
                      : null,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openContactsModal() async {
    await _openResponsiveModal(
      accentColor: const Color(0xFFD4AF37),
      builder: (modalCtx, setModalState) {
        final loc = LocalizationService.instance;
        final filtered = _filteredContacts;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 10, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.groups_rounded,
                    size: 19,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      loc.t('net_mod_contacts'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(modalCtx).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white60,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildFilterChip(
                      filter: _NetworkFilter.all,
                      label:
                          '${loc.t('net_filter_all')} (${widget.contacts.length})',
                      accentColor: const Color(0xFFD4AF37),
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      filter: _NetworkFilter.official,
                      label:
                          '${loc.t('net_filter_official')} (${widget.contacts.where((c) => c.layer == ContactLayer.official).length})',
                      accentColor: const Color(0xFF4ADE80),
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      filter: _NetworkFilter.underground,
                      label:
                          '${loc.t('net_filter_underground')} (${widget.contacts.where((c) => c.layer == ContactLayer.underground).length})',
                      accentColor: const Color(0xFFC084FC),
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      filter: _NetworkFilter.boss,
                      label:
                          '${loc.t('net_filter_boss')} (${widget.contacts.where((c) => c.layer == ContactLayer.boss).length})',
                      accentColor: const Color(0xFFE74C3C),
                      onChanged: () => setModalState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: Color(0xFF232B3C), height: 1),
            Flexible(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (details) {
                  final v = details.primaryVelocity ?? 0;
                  if (v.abs() < 260) return;
                  const filters = _NetworkFilter.values;
                  final idx = filters.indexOf(_selectedFilter);
                  if (v < 0 && idx < filters.length - 1) {
                    setModalState(() => _selectedFilter = filters[idx + 1]);
                    setState(() {});
                  } else if (v > 0 && idx > 0) {
                    setModalState(() => _selectedFilter = filters[idx - 1]);
                    setState(() {});
                  }
                },
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  itemBuilder: (_, idx) => _buildContactCard(
                    filtered[idx],
                    onAfterAction: () => setModalState(() {}),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryStrip({
    required int recruitedCount,
    required int totalCount,
    required double totalWeeklyUpkeep,
    required double avgLoyalty,
  }) {
    final Color avgColor;
    if (recruitedCount == 0) {
      avgColor = Colors.white54;
    } else if (avgLoyalty < ContactModel.lowLoyaltyThreshold) {
      avgColor = const Color(0xFFFF4D4F);
    } else if (avgLoyalty < 65) {
      avgColor = const Color(0xFFF39C12);
    } else {
      avgColor = const Color(0xFF4ADE80);
    }

    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF262D3D)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryStat(
              label: loc.t('net_stat_recruited'),
              value: '$recruitedCount / $totalCount',
              valueColor: const Color(0xFFD4AF37),
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
          Expanded(
            child: _buildSummaryStat(
              label: loc.t('net_stat_upkeep'),
              value: MoneyFormatter.formatTl(totalWeeklyUpkeep),
              valueColor: const Color(0xFFE74C3C),
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
          Expanded(
            child: _buildSummaryStat(
              label: loc.t('net_stat_loyalty'),
              value: recruitedCount == 0
                  ? '—'
                  : (loc.isEnglish
                      ? '${avgLoyalty.round()}%'
                      : '%${avgLoyalty.round()}'),
              valueColor: avgColor,
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
          Expanded(
            child: _buildSummaryStat(
              label: loc.t('net_stat_intel'),
              value: '${widget.intelFiles}',
              valueColor: const Color(0xFFF3E5AB),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              letterSpacing: 0.7,
              color: Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required _NetworkFilter filter,
    required String label,
    required Color accentColor,
    VoidCallback? onChanged,
  }) {
    final isSelected = _selectedFilter == filter;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? Colors.white : Colors.white70,
        ),
      ),
      backgroundColor: const Color(0xFF141820),
      selectedColor: accentColor.withValues(alpha: 0.22),
      side: BorderSide(
        color: isSelected ? accentColor : const Color(0xFF2A3142),
        width: isSelected ? 1.3 : 1.0,
      ),
      visualDensity: VisualDensity.compact,
      onSelected: (_) {
        setState(() => _selectedFilter = filter);
        onChanged?.call();
      },
    );
  }

  Widget _buildContactCard(
    ContactModel contact, {
    VoidCallback? onAfterAction,
  }) {
    final isBoss = contact.layer == ContactLayer.boss;
    final isUnderground = contact.layer == ContactLayer.underground;

    // İlk kodomanı devralmak için en az %20 Gölge Ağı gerekir
    final bossLocked =
        isBoss && widget.currentNetwork < 0.20 && !contact.isRecruited;

    Color accentColor = const Color(0xFF4ADE80); // Resmi
    String layerTag = 'RESMİ';
    if (isUnderground) {
      accentColor = const Color(0xFFC084FC); // Yeraltı
      layerTag = 'YERALTI';
    } else if (isBoss) {
      accentColor = const Color(0xFFE74C3C); // Kodoman
      layerTag = 'KODOMAN';
    }

    final hasBetrayalRisk = contact.isLowLoyalty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: hasBetrayalRisk
            ? const Color(0xFF1D1519)
            : const Color(0xFF161A22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasBetrayalRisk
              ? const Color(0xFFFF6B4A)
              : (contact.isRecruited
                  ? const Color(0xFFD4AF37)
                  : accentColor.withValues(alpha: 0.45)),
          width: hasBetrayalRisk ? 1.6 : 1.0,
        ),
        boxShadow: hasBetrayalRisk
            ? [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accentColor.withValues(alpha: 0.25),
                        const Color(0xFF0E121B),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (contact.isRecruited
                              ? const Color(0xFFD4AF37)
                              : accentColor)
                          .withValues(alpha: 0.72),
                      width: 1.2,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: contact.imagePath != null
                      ? Image.asset(
                          contact.imagePath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            isBoss
                                ? Icons.workspace_premium_rounded
                                : (isUnderground
                                    ? Icons.visibility_rounded
                                    : Icons.account_balance_rounded),
                            size: 22,
                            color: accentColor,
                          ),
                        )
                      : Icon(
                          isBoss
                              ? Icons.workspace_premium_rounded
                              : (isUnderground
                                  ? Icons.visibility_rounded
                                  : Icons.account_balance_rounded),
                          size: 22,
                          color: accentColor,
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        contact.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                    border:
                        Border.all(color: accentColor.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    layerTag,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              contact.perk,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Radar: ${contact.radarImpact <= 0 ? '' : '+'}${(contact.radarImpact * 100).round()}%  •  Ağ: +${(contact.networkGain * 100).round()}%',
                    style: const TextStyle(fontSize: 11, color: Colors.white60),
                  ),
                ),
                const SizedBox(width: 8),
                if (contact.isRecruited)
                  const Chip(
                    label: Text(
                      'KONTROLDE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    backgroundColor: Color(0xFFD4AF37),
                    visualDensity: VisualDensity.compact,
                  )
                else
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bossLocked ? Colors.grey : accentColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: bossLocked
                        ? null
                        : () {
                            widget.onRecruit(contact);
                            onAfterAction?.call();
                          },
                    child: Text(
                      bossLocked
                          ? 'Ağ %20 Gerekli'
                          : (isBoss
                              ? 'Devral • ${MoneyFormatter.format(contact.bribeCost)}'
                              : 'Bağla • ${MoneyFormatter.format(contact.bribeCost)}'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            if (contact.isRecruited) ...[
              const SizedBox(height: 10),
              _buildRecruitedActionsPanel(
                contact,
                onAfterAction: onAfterAction,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecruitedActionsPanel(
    ContactModel contact, {
    VoidCallback? onAfterAction,
  }) {
    final loyaltyPct = contact.loyalty.round();
    final hasBetrayalRisk = contact.isLowLoyalty;
    final Color barColor;
    if (hasBetrayalRisk) {
      barColor = const Color(0xFFFF6B4A);
    } else if (contact.loyalty < 65) {
      barColor = const Color(0xFFF39C12);
    } else {
      barColor = const Color(0xFF4ADE80);
    }

    final isFull = contact.loyalty >= 99.5;
    final actionInfo = _actionService.actionForContact(contact);
    final canUseAction = contact.canUseWeeklyAction(widget.currentWeek);

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: hasBetrayalRisk
            ? const Color(0xFF26161B)
            : const Color(0xFF10141C),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: hasBetrayalRisk
              ? const Color(0xFFF59E0B).withValues(alpha: 0.7)
              : const Color(0xFF252D3D),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                hasBetrayalRisk
                    ? Icons.warning_amber_rounded
                    : Icons.verified_user_outlined,
                size: 13,
                color: hasBetrayalRisk ? const Color(0xFFFBBF24) : barColor,
              ),
              const SizedBox(width: 4),
              Text(
                'Sadakat: %$loyaltyPct',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: barColor,
                ),
              ),
              if (hasBetrayalRisk) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4D4F).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.8),
                    ),
                  ),
                  child: const Text(
                    'İhanet Riski!',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFBBF24),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                'Pay: ${MoneyFormatter.formatTl(contact.upkeep)}/hf',
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: contact.loyaltyFraction,
              minHeight: 5,
              backgroundColor: const Color(0xFF232937),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 8),

          // Çift Aksiyon Satırı: Sus Payı Öde + Kişiye Özel Haftalık Görev
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFull
                          ? const Color(0xFF1E3A2F)
                          : (hasBetrayalRisk
                              ? const Color(0xFFFF4D4F)
                              : const Color(0xFF262E3F)),
                      foregroundColor: isFull
                          ? const Color(0xFF4ADE80)
                          : (hasBetrayalRisk
                              ? Colors.white
                              : const Color(0xFFD4AF37)),
                      disabledBackgroundColor: const Color(0xFF1E3A2F),
                      disabledForegroundColor: const Color(0xFF4ADE80),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: isFull
                        ? null
                        : () {
                            widget.onPayHushMoney(contact);
                            onAfterAction?.call();
                          },
                    icon: Icon(
                      isFull
                          ? Icons.check_circle_outline
                          : Icons.payments_outlined,
                      size: 13,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        isFull
                            ? 'Sadakat Tam'
                            : 'Sus Payı • ${MoneyFormatter.format(contact.hushMoneyCost)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: canUseAction
                          ? actionInfo.accentColor
                          : Colors.white38,
                      disabledForegroundColor: Colors.white38,
                      backgroundColor: canUseAction
                          ? actionInfo.accentColor.withValues(alpha: 0.12)
                          : const Color(0xFF151923),
                      side: BorderSide(
                        color: canUseAction
                            ? actionInfo.accentColor.withValues(alpha: 0.7)
                            : const Color(0xFF2A3142),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: canUseAction
                        ? () {
                            widget.onUseSpecialAction(contact);
                            onAfterAction?.call();
                          }
                        : null,
                    icon: Icon(
                      canUseAction
                          ? actionInfo.icon
                          : Icons.check_rounded,
                      size: 13,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        canUseAction ? actionInfo.label : 'Bu Hafta Bitti',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (hasBetrayalRisk) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 30,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2DD4BF),
                  backgroundColor:
                      const Color(0xFF2DD4BF).withValues(alpha: 0.12),
                  side: BorderSide(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.75),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                onPressed: () {
                  widget.onSecurityScan(contact);
                  onAfterAction?.call();
                },
                icon: const Icon(Icons.radar_rounded, size: 13),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Güvenlik Taraması (1 AP • ${MoneyFormatter.formatTl(contact.securityScanCost)}) — İhaneti Sıfırla',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (canUseAction) ...[
            const SizedBox(height: 5),
            Text(
              'Özel Eylem: ${actionInfo.effectHint}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 9.5,
                color: actionInfo.accentColor.withValues(alpha: 0.85),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
