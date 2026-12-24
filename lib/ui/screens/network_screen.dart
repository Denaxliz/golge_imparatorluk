import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/contact_model.dart';
import '../../models/security_model.dart';
import '../../services/contact_action_service.dart';
import '../../widgets/security_section.dart';

enum _NetworkFilter { all, official, underground, boss }

class NetworkScreen extends StatefulWidget {
  final List<ContactModel> contacts;
  final List<SecurityUnitModel> securityUnits;
  final double currentNetwork;
  final int currentWeek;
  final int intelFiles;
  final int truceWeeksRemaining;
  final bool counterOpReady;
  final void Function(ContactModel contact) onRecruit;
  final void Function(ContactModel contact) onPayHushMoney;
  final void Function(ContactModel contact) onUseSpecialAction;
  final void Function(ContactModel contact) onSecurityScan;
  final void Function(SecurityUnitModel unit) onToggleSecurityUnit;
  final VoidCallback onOpenRivalOps;
  final VoidCallback? onOpenPolitics;
  final VoidCallback? onOpenSabotage;
  final VoidCallback? onOpenAdvisors;

  const NetworkScreen({
    super.key,
    required this.contacts,
    required this.securityUnits,
    required this.currentNetwork,
    required this.currentWeek,
    this.intelFiles = 0,
    this.truceWeeksRemaining = 0,
    required this.counterOpReady,
    required this.onRecruit,
    required this.onPayHushMoney,
    required this.onUseSpecialAction,
    required this.onSecurityScan,
    required this.onToggleSecurityUnit,
    required this.onOpenRivalOps,
    this.onOpenPolitics,
    this.onOpenSabotage,
    this.onOpenAdvisors,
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

    final filtered = _filteredContacts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Üst Başlık ve İhanet Riski / Strateji Butonları
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            const Text(
              'GÖLGE MECLİSİ & AĞ',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.2,
                color: Color(0xFFD4AF37),
                fontWeight: FontWeight.bold,
              ),
            ),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.truceWeeksRemaining > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.75),
                      ),
                    ),
                    child: Text(
                      'Ateşkes ${widget.truceWeeksRemaining}hf',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2DD4BF),
                      ),
                    ),
                  ),
                if (betrayalRiskCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B4A).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.8),
                      ),
                    ),
                    child: Text(
                      '$betrayalRiskCount İHANET!',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFBBF24),
                      ),
                    ),
                  ),
                if (widget.onOpenAdvisors != null)
                  _headerActionChip(
                    label: 'Kurmaylar',
                    icon: Icons.military_tech_rounded,
                    color: const Color(0xFF4ADE80),
                    active: true,
                    onTap: widget.onOpenAdvisors!,
                  ),
                if (widget.onOpenPolitics != null)
                  _headerActionChip(
                    label: 'Siyaset',
                    icon: Icons.how_to_vote_rounded,
                    color: const Color(0xFFD4AF37),
                    active: true,
                    onTap: widget.onOpenPolitics!,
                  ),
                if (widget.onOpenSabotage != null)
                  _headerActionChip(
                    label: 'Sabotaj',
                    icon: Icons.local_fire_department_rounded,
                    color: const Color(0xFFFF6B6B),
                    active: true,
                    onTap: widget.onOpenSabotage!,
                  ),
                _headerActionChip(
                  label: widget.counterOpReady ? 'Karşı Op' : 'Karşı Op ✓',
                  icon: Icons.visibility_rounded,
                  color: const Color(0xFFC084FC),
                  active: widget.counterOpReady,
                  onTap: widget.onOpenRivalOps,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Üst Özet Şeridi: Bağlı Kişi, Haftalık Sus Payı, Ortalama Sadakat
        _buildSummaryStrip(
          recruitedCount: recruitedCount,
          totalCount: widget.contacts.length,
          totalWeeklyUpkeep: totalWeeklyUpkeep,
          avgLoyalty: avgLoyalty,
        ),
        const SizedBox(height: 8),

        // Kategori Filtre Sekmeleri (FilterChip)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(
                filter: _NetworkFilter.all,
                label: 'Tümü (${widget.contacts.length})',
                accentColor: const Color(0xFFD4AF37),
              ),
              const SizedBox(width: 6),
              _buildFilterChip(
                filter: _NetworkFilter.official,
                label:
                    'Resmi (${widget.contacts.where((c) => c.layer == ContactLayer.official).length})',
                accentColor: const Color(0xFF4ADE80),
              ),
              const SizedBox(width: 6),
              _buildFilterChip(
                filter: _NetworkFilter.underground,
                label:
                    'Yeraltı (${widget.contacts.where((c) => c.layer == ContactLayer.underground).length})',
                accentColor: const Color(0xFFC084FC),
              ),
              const SizedBox(width: 6),
              _buildFilterChip(
                filter: _NetworkFilter.boss,
                label:
                    'Kodoman (${widget.contacts.where((c) => c.layer == ContactLayer.boss).length})',
                accentColor: const Color(0xFFE74C3C),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Güvenlik Kadrosu + Kişi Kartları Listesi
        Expanded(
          child: ListView.builder(
            itemCount: filtered.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return SecuritySection(
                  units: widget.securityUnits,
                  onToggleHire: widget.onToggleSecurityUnit,
                );
              }
              return _buildContactCard(filtered[index - 1]);
            },
          ),
        ),
      ],
    );
  }

  Widget _headerActionChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: active ? 0.18 : 0.07),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withValues(alpha: active ? 0.8 : 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11.5, color: active ? color : Colors.white54),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.8,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : Colors.white54,
                ),
              ),
            ],
          ),
        ),
      ),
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF262D3D)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryStat(
              label: 'BAĞLI KİŞİ',
              value: '$recruitedCount / $totalCount',
              valueColor: const Color(0xFFD4AF37),
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
          Expanded(
            child: _buildSummaryStat(
              label: 'HAFTALIK PAY',
              value: MoneyFormatter.formatTl(totalWeeklyUpkeep),
              valueColor: const Color(0xFFE74C3C),
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
          Expanded(
            child: _buildSummaryStat(
              label: 'ORT. SADAKAT',
              value: recruitedCount == 0 ? '—' : '%${avgLoyalty.round()}',
              valueColor: avgColor,
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
          Expanded(
            child: _buildSummaryStat(
              label: 'ŞANTAJ',
              value: '${widget.intelFiles} Dosya',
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
      onSelected: (_) => setState(() => _selectedFilter = filter),
    );
  }

  Widget _buildContactCard(ContactModel contact) {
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
                    onPressed:
                        bossLocked ? null : () => widget.onRecruit(contact),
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
              _buildRecruitedActionsPanel(contact),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecruitedActionsPanel(ContactModel contact) {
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
                    onPressed:
                        isFull ? null : () => widget.onPayHushMoney(contact),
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
                        ? () => widget.onUseSpecialAction(contact)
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
                onPressed: () => widget.onSecurityScan(contact),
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
