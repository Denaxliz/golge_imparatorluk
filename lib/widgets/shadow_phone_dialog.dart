import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/character_dialogues_seed.dart';
import '../models/advisor_model.dart';
import '../models/message_model.dart';
import '../models/phone_contact_model.dart';
import '../services/content_pool_service.dart';
import '../services/localization_service.dart';

enum _PhonePage {
  home,
  contacts,
  messages,
  callLog,
  call,
}

enum _CallStage {
  dialing,
  outgoingRinging,
  incomingRinging,
  connected,
  finished,
}

/// Oyun içi akıllı telefon penceresi (Gölge Telefon).
/// Ana Ekran (duvar kağıdı + uygulama ızgarası), Rehber, Şifreli Mesajlar,
/// Çağrı Kaydı ve Gelen/Aktif Arama ekranları arasında kesintisiz geçiş sağlar.
class ShadowPhoneDialog extends StatefulWidget {
  final int week;
  final List<ShadowMessageModel> messages;
  final List<AdvisorModel> advisors;
  final Set<String> usedCallContactIdsThisWeek;
  final List<PhoneCallLogEntry> callLogs;
  final bool isAuctionOpen;
  final String? initialIncomingCallerId;
  final Set<String>? unlockedContactIds;
  final ContentPoolService? contentPool;
  final void Function(ShadowMessageModel message, MessageQuickReply reply)
      onQuickReply;
  final void Function(PhoneCallOutcome outcome) onCallOutcome;
  final VoidCallback onMessagesOpened;
  final VoidCallback onOpenMarket;
  final VoidCallback onOpenCharts;
  final VoidCallback onOpenAuction;
  final VoidCallback onOpenPolitics;
  final VoidCallback onOpenTenders;
  final VoidCallback onOpenSabotage;

  const ShadowPhoneDialog({
    super.key,
    required this.week,
    required this.messages,
    required this.advisors,
    required this.usedCallContactIdsThisWeek,
    required this.callLogs,
    required this.isAuctionOpen,
    this.initialIncomingCallerId,
    this.unlockedContactIds,
    this.contentPool,
    required this.onQuickReply,
    required this.onCallOutcome,
    required this.onMessagesOpened,
    required this.onOpenMarket,
    required this.onOpenCharts,
    required this.onOpenAuction,
    required this.onOpenPolitics,
    required this.onOpenTenders,
    required this.onOpenSabotage,
  });

  static Future<void> show(
    BuildContext context, {
    required int week,
    required List<ShadowMessageModel> messages,
    required List<AdvisorModel> advisors,
    required Set<String> usedCallContactIdsThisWeek,
    required List<PhoneCallLogEntry> callLogs,
    required bool isAuctionOpen,
    String? initialIncomingCallerId,
    Set<String>? unlockedContactIds,
    ContentPoolService? contentPool,
    required void Function(ShadowMessageModel message, MessageQuickReply reply)
        onQuickReply,
    required void Function(PhoneCallOutcome outcome) onCallOutcome,
    required VoidCallback onMessagesOpened,
    required VoidCallback onOpenMarket,
    required VoidCallback onOpenCharts,
    required VoidCallback onOpenAuction,
    required VoidCallback onOpenPolitics,
    required VoidCallback onOpenTenders,
    required VoidCallback onOpenSabotage,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => ShadowPhoneDialog(
        week: week,
        messages: messages,
        advisors: advisors,
        usedCallContactIdsThisWeek: usedCallContactIdsThisWeek,
        callLogs: callLogs,
        isAuctionOpen: isAuctionOpen,
        initialIncomingCallerId: initialIncomingCallerId,
        unlockedContactIds: unlockedContactIds,
        contentPool: contentPool,
        onQuickReply: onQuickReply,
        onCallOutcome: onCallOutcome,
        onMessagesOpened: onMessagesOpened,
        onOpenMarket: onOpenMarket,
        onOpenCharts: onOpenCharts,
        onOpenAuction: onOpenAuction,
        onOpenPolitics: onOpenPolitics,
        onOpenTenders: onOpenTenders,
        onOpenSabotage: onOpenSabotage,
      ),
    );
  }

  @override
  State<ShadowPhoneDialog> createState() => _ShadowPhoneDialogState();
}

class _ShadowPhoneDialogState extends State<ShadowPhoneDialog>
    with SingleTickerProviderStateMixin {
  static final Map<String, String> _lastCallScenarioByContact = {};
  final Random _random = Random();
  late final List<PhoneContactModel> _contacts;
  late final AnimationController _ringPulseController;

  _PhonePage _page = _PhonePage.home;
  String? _messageSenderFilter;
  PhoneContactModel? _activeCallContact;
  _CallStage _callStage = _CallStage.incomingRinging;
  String? _callResultBanner;
  bool _offerAppliedInCurrentCall = false;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  int _callSeconds = 0;
  Timer? _callDurationTimer;
  Timer? _outgoingStepTimer;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    final allContacts =
        PhoneDirectoryCatalog.buildContacts(advisors: widget.advisors);
    if (widget.unlockedContactIds != null) {
      _contacts = allContacts
          .where((c) =>
              widget.unlockedContactIds!.contains(c.id) ||
              (c.isAdvisor &&
                  widget.advisors
                      .any((a) => a.isHired && 'adv_${a.id}' == c.id)))
          .toList();
    } else {
      _contacts = allContacts;
    }
    _ringPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      final fresh = DateTime.now();
      if (mounted &&
          (fresh.minute != _now.minute || fresh.hour != _now.hour || fresh.day != _now.day)) {
        setState(() => _now = fresh);
      }
    });

    if (widget.initialIncomingCallerId != null) {
      final caller = _findContactById(widget.initialIncomingCallerId!);
      if (caller != null) {
        _activeCallContact = _resolveFreshCallContact(caller);
        _callStage = _CallStage.incomingRinging;
        _page = _PhonePage.call;
      }
    }
  }

  /// Kuzgun Ailesi ve Ece Yalçın için üst üste aynı senaryonun gelmesini
  /// önleyerek çoklu arama havuzundan taze bir diyalog seçer.
  PhoneContactModel _resolveFreshCallContact(PhoneContactModel contact) {
    final scenarios = CharacterDialoguesSeed.callScenariosForContact(contact.id);
    if (scenarios.isEmpty) return contact;

    final lastId = _lastCallScenarioByContact[contact.id];
    final excluded = lastId != null ? <String>{lastId} : const <String>{};

    PhoneCallScenario? picked;
    if (widget.contentPool != null) {
      picked = widget.contentPool!.pickFresh(
        pool: scenarios,
        idOf: (s) => s.id,
        currentWeek: widget.week,
        random: _random,
        cooldownWeeks: 6,
        extraExcludedIds: excluded,
      );
    } else {
      final fresh = scenarios.where((s) => !excluded.contains(s.id)).toList();
      final source = fresh.isNotEmpty ? fresh : scenarios;
      picked = source[_random.nextInt(source.length)];
    }

    if (picked == null) return contact;
    _lastCallScenarioByContact[contact.id] = picked.id;
    return contact.withScenario(picked);
  }

  void _cancelCallTimers() {
    _callDurationTimer?.cancel();
    _callDurationTimer = null;
    _outgoingStepTimer?.cancel();
    _outgoingStepTimer = null;
  }

  @override
  void dispose() {
    _cancelCallTimers();
    _clockTimer?.cancel();
    _clockTimer = null;
    _ringPulseController.dispose();
    super.dispose();
  }

  PhoneContactModel? _findContactById(String id) {
    for (final c in _contacts) {
      if (c.id == id) return c;
    }
    return null;
  }

  String get _clockText {
    final hStr = _now.hour.toString().padLeft(2, '0');
    final mStr = _now.minute.toString().padLeft(2, '0');
    return '$hStr:$mStr';
  }

  String get _shortDateText {
    const trMonths = [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final en = LocalizationService.instance.isEnglish;
    final months = en ? enMonths : trMonths;
    return '${_now.day} ${months[(_now.month - 1).clamp(0, 11)]}';
  }

  int get _unreadCount => widget.messages.where((m) => !m.isRead).length;

  void _openMessages({String? senderFilter}) {
    widget.onMessagesOpened();
    setState(() {
      _messageSenderFilter = senderFilter;
      _page = _PhonePage.messages;
    });
  }

  void _startCall(PhoneContactModel contact, {bool incoming = false}) {
    _cancelCallTimers();
    final freshContact = _resolveFreshCallContact(contact);
    setState(() {
      _activeCallContact = freshContact;
      _callStage = incoming ? _CallStage.incomingRinging : _CallStage.dialing;
      _callResultBanner = null;
      _offerAppliedInCurrentCall = false;
      _isMuted = false;
      _isSpeakerOn = false;
      _callSeconds = 0;
      _page = _PhonePage.call;
    });

    // Giden arama akışı: ARANIYOR... (1.5s) -> ÇALIYOR... (1.5s) -> Otomatik bağlantı
    if (!incoming) {
      _outgoingStepTimer = Timer(const Duration(milliseconds: 1500), () {
        if (!mounted ||
            _page != _PhonePage.call ||
            _callStage != _CallStage.dialing) {
          return;
        }
        setState(() => _callStage = _CallStage.outgoingRinging);
        _outgoingStepTimer = Timer(const Duration(milliseconds: 1500), () {
          if (!mounted ||
              _page != _PhonePage.call ||
              _callStage != _CallStage.outgoingRinging) {
            return;
          }
          _enterConnectedCall();
        });
      });
    }
  }

  /// Hem giden arama açılınca hem gelen arama yanıtlanınca canlı konuşmayı başlatır.
  void _enterConnectedCall() {
    if (_activeCallContact == null) return;
    _cancelCallTimers();
    setState(() {
      _callStage = _CallStage.connected;
      _callSeconds = 0;
    });
    _callDurationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _callSeconds++);
    });
  }

  String _formatCallDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _applyCallOfferDuringTalk() {
    final contact = _activeCallContact;
    if (contact == null || _offerAppliedInCurrentCall) return;

    final alreadyUsed = widget.usedCallContactIdsThisWeek.contains(contact.id);
    if (!alreadyUsed) {
      widget.onCallOutcome(
        PhoneCallOutcome(
          contact: contact,
          accepted: true,
          summaryNote: contact.acceptOutcomeNote,
          balanceDelta: contact.acceptBalanceDelta,
          radarDelta: contact.acceptRadarDelta,
          networkDelta: contact.acceptNetworkDelta,
          intelDelta: contact.acceptIntelDelta,
          relationshipId: contact.relationshipId,
          relationshipDelta: contact.acceptRelationshipDelta,
        ),
      );
    }

    setState(() {
      _offerAppliedInCurrentCall = true;
      _callResultBanner = alreadyUsed
          ? 'Bu hattan haftalık ek teklif zaten kullanılmıştı.'
          : contact.acceptOutcomeNote;
    });
  }

  void _declineOrEndCall() {
    final contact = _activeCallContact;
    _cancelCallTimers();

    if (contact != null && _callStage == _CallStage.incomingRinging) {
      final alreadyUsed =
          widget.usedCallContactIdsThisWeek.contains(contact.id);
      if (!alreadyUsed) {
        widget.onCallOutcome(
          PhoneCallOutcome(
            contact: contact,
            accepted: false,
            summaryNote: contact.declineOutcomeNote,
            radarDelta: contact.declineRadarDelta,
            networkDelta: contact.declineNetworkDelta,
          ),
        );
      }
      setState(() {
        _callStage = _CallStage.finished;
        _callResultBanner = contact.declineOutcomeNote;
      });
      return;
    }

    setState(() {
      _page = _PhonePage.home;
      _activeCallContact = null;
      _callResultBanner = null;
      _offerAppliedInCurrentCall = false;
    });
  }

  void _handleBackButton() {
    if (_page == _PhonePage.home) {
      Navigator.of(context).pop();
      return;
    }
    _cancelCallTimers();
    setState(() {
      _page = _PhonePage.home;
      _messageSenderFilter = null;
      _callResultBanner = null;
      _offerAppliedInCurrentCall = false;
    });
  }

  void _handleHomeButton() {
    _cancelCallTimers();
    setState(() {
      _page = _PhonePage.home;
      _messageSenderFilter = null;
      _callResultBanner = null;
      _offerAppliedInCurrentCall = false;
    });
  }

  void _launchExternalAction(VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final phoneWidth = screenSize.width < 390 ? screenSize.width - 28 : 352.0;
    final phoneHeight = (screenSize.height * 0.86).clamp(480.0, 650.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      elevation: 0,
      child: Center(
        child: Container(
          width: phoneWidth,
          height: phoneHeight,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0D14),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.72),
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.85),
                blurRadius: 34,
                spreadRadius: 6,
              ),
              BoxShadow(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                blurRadius: 20,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Material(
              color: const Color(0xFF0D111A),
              child: Column(
                children: [
                  _buildTopStatusBar(),
                  Expanded(child: _buildActiveScreen()),
                  _buildBottomNavigationBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Üst Telefon Durum Çubuğu: Saat, Çentik, GÖLGE 5G ve Pil
  Widget _buildTopStatusBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 7, 14, 6),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0E16),
        border: Border(
          bottom: BorderSide(color: Color(0xFF1B2333), width: 0.8),
        ),
      ),
      child: Row(
        children: [
          Text(
            _clockText,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          // Ahize / Kamera adası
          Container(
            width: 54,
            height: 11,
            decoration: BoxDecoration(
              color: const Color(0xFF151C29),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF283348), width: 0.7),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 20,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2DD4BF),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_rounded,
                size: 10,
                color: Color(0xFF2DD4BF),
              ),
              SizedBox(width: 3),
              Text(
                'GÖLGE 5G',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                  color: Color(0xFF2DD4BF),
                ),
              ),
              SizedBox(width: 5),
              Icon(
                Icons.signal_cellular_alt_rounded,
                size: 12,
                color: Colors.white70,
              ),
              SizedBox(width: 3),
              Icon(
                Icons.battery_5_bar_rounded,
                size: 13,
                color: Color(0xFF4ADE80),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Alt Dokunmatik Navigasyon Çubuğu: Geri (<), Ana Ekran (○), Kapat (✕)
  Widget _buildBottomNavigationBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0E16),
        border: Border(
          top: BorderSide(color: Color(0xFF1B2333), width: 0.8),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavActionButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Geri',
            onTap: _handleBackButton,
          ),
          _buildNavActionButton(
            icon: Icons.radio_button_unchecked_rounded,
            tooltip: 'Ana Ekran',
            isCenter: true,
            onTap: _handleHomeButton,
          ),
          _buildNavActionButton(
            icon: Icons.close_rounded,
            tooltip: 'Telefonu Kapat',
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavActionButton({
    required IconData icon,
    required String tooltip,
    bool isCenter = false,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: isCenter ? 46 : 40,
          height: 32,
          alignment: Alignment.center,
          decoration: isCenter
              ? BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                  ),
                )
              : null,
          child: Icon(
            icon,
            size: isCenter ? 19 : 21,
            color: isCenter ? const Color(0xFFD4AF37) : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildActiveScreen() {
    switch (_page) {
      case _PhonePage.home:
        return _buildHomeScreen();
      case _PhonePage.contacts:
        return _buildContactsScreen();
      case _PhonePage.messages:
        return _buildMessagesScreen();
      case _PhonePage.callLog:
        return _buildCallLogScreen();
      case _PhonePage.call:
        return _buildCallScreen();
    }
  }

  /// 1. ANA EKRAN (Duvar Kağıdı + 3x3 Uygulama Izgarası)
  Widget _buildHomeScreen() {
    final loc = LocalizationService.instance;
    final unread = _unreadCount;
    final apps = [
      (
        label: loc.t('phone_app_messages'),
        icon: Icons.chat_bubble_rounded,
        color: const Color(0xFF2DD4BF),
        badge: unread > 0 ? '$unread' : null,
        onTap: () => _openMessages(),
      ),
      (
        label: loc.t('phone_app_contacts'),
        icon: Icons.contacts_rounded,
        color: const Color(0xFFD4AF37),
        badge: null,
        onTap: () => setState(() => _page = _PhonePage.contacts),
      ),
      (
        label: loc.t('phone_app_calls'),
        icon: Icons.call_rounded,
        color: const Color(0xFF4ADE80),
        badge: null,
        onTap: () => setState(() => _page = _PhonePage.callLog),
      ),
      (
        label: loc.t('phone_app_market'),
        icon: Icons.candlestick_chart_rounded,
        color: const Color(0xFF34D399),
        badge: null,
        onTap: () => _launchExternalAction(widget.onOpenMarket),
      ),
      (
        label: loc.t('phone_app_analysis'),
        icon: Icons.analytics_rounded,
        color: const Color(0xFF38BDF8),
        badge: null,
        onTap: () => _launchExternalAction(widget.onOpenCharts),
      ),
      (
        label: loc.t('phone_app_auction'),
        icon: Icons.gavel_rounded,
        color: const Color(0xFFF59E0B),
        badge: widget.isAuctionOpen ? loc.t('phone_badge_open') : null,
        onTap: () => _launchExternalAction(widget.onOpenAuction),
      ),
      (
        label: loc.t('phone_app_politics'),
        icon: Icons.account_balance_rounded,
        color: const Color(0xFF60A5FA),
        badge: null,
        onTap: () => _launchExternalAction(widget.onOpenPolitics),
      ),
      (
        label: loc.t('phone_app_tenders'),
        icon: Icons.domain_verification_rounded,
        color: const Color(0xFFA3E635),
        badge: null,
        onTap: () => _launchExternalAction(widget.onOpenTenders),
      ),
      (
        label: loc.t('phone_app_sabotage'),
        icon: Icons.bolt_rounded,
        color: const Color(0xFFFF6B6B),
        badge: null,
        onTap: () => _launchExternalAction(widget.onOpenSabotage),
      ),
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        // Telefon duvar kağıdı (assets/images/phone_bg.jpg + koyu altın fallback)
        Image.asset(
          PhoneAssets.wallpaper,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF151926),
                  Color(0xFF0B0E17),
                  Color(0xFF1C1610),
                ],
              ),
            ),
          ),
        ),
        // Koyu yarı saydam okunabilirlik maskesi
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.48),
                const Color(0xFF0A0D15).withValues(alpha: 0.78),
                const Color(0xFF080A10).withValues(alpha: 0.90),
              ],
            ),
          ),
        ),
        // Ana Ekran İçeriği
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dijital Saat & Hat Özeti Widget'ı
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1420).withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.42),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _clockText,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$_shortDateText • ${loc.tf('phone_os_week', {'week': '${widget.week}'})}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF2DD4BF).withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        loc.t('phone_encrypted_line'),
                        style: const TextStyle(
                          fontSize: 9.2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF99F6E4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3x3 Uygulama Izgarası
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.90,
                ),
                itemCount: apps.length,
                itemBuilder: (context, index) {
                  final app = apps[index];
                  return InkWell(
                    onTap: app.onTap,
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    app.color.withValues(alpha: 0.28),
                                    const Color(0xFF101522)
                                        .withValues(alpha: 0.92),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: app.color.withValues(alpha: 0.65),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: app.color.withValues(alpha: 0.18),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Icon(
                                app.icon,
                                size: 25,
                                color: app.color,
                              ),
                            ),
                            if (app.badge != null)
                              Positioned(
                                top: -5,
                                right: -6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF4D4F),
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color: const Color(0xFF0D111A),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    app.badge!,
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          app.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 2. REHBER EKRANI
  Widget _buildContactsScreen() {
    return Column(
      children: [
        _buildSubHeader(
          title: 'REHBER',
          subtitle: '${_contacts.length} kayıtlı şifreli hat',
          accent: const Color(0xFFD4AF37),
          icon: Icons.contacts_rounded,
        ),
        Expanded(
          child: _contacts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131823),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_search_rounded,
                            size: 36,
                            color: Color(0xFFD4AF37),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Henüz rehberde kayıtlı kişi yok.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.6,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Yaşam sekmesinden insanlarla tanışarak veya senaryo olaylarıyla karşılaşarak ağını genişlet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.35,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _contacts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
              final contact = _contacts[index];
              final usedThisWeek =
                  widget.usedCallContactIdsThisWeek.contains(contact.id);

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF141A26),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: contact.accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildContactAvatar(
                          primaryPath: contact.avatarPath,
                          fallbackPath: contact.fallbackAvatarPath,
                          accentColor: contact.accentColor,
                          fallbackIcon: contact.icon,
                          size: 46,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      contact.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (usedThisWeek) ...[
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 11,
                                      color: Color(0xFF4ADE80),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                contact.role,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 9.8,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Wrap(
                                spacing: 5,
                                runSpacing: 3,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    contact.phoneNumber,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 9.2,
                                      fontWeight: FontWeight.w700,
                                      color: contact.accentColor,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: contact.accentColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: contact.accentColor
                                            .withValues(alpha: 0.45),
                                        width: 0.7,
                                      ),
                                    ),
                                    child: Text(
                                      contact.effectBadge,
                                      style: TextStyle(
                                        fontSize: 8.2,
                                        fontWeight: FontWeight.w800,
                                        color: contact.accentColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Mesaj ikonu
                        Tooltip(
                          message: 'Mesajlar',
                          child: InkWell(
                            onTap: () =>
                                _openMessages(senderFilter: contact.name),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2DD4BF)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF2DD4BF)
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                              child: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 15,
                                color: Color(0xFF2DD4BF),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Ara ikonu
                        Tooltip(
                          message: 'Ara',
                          child: InkWell(
                            onTap: () => _startCall(contact, incoming: false),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF4ADE80)
                                      .withValues(alpha: 0.75),
                                ),
                              ),
                              child: const Icon(
                                Icons.call_rounded,
                                size: 16,
                                color: Color(0xFF4ADE80),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (contact.story.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        contact.story,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.8,
                          height: 1.32,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool _matchesSenderFilter(String senderName, String filterName) {
    final s = senderName.toLowerCase();
    final f = filterName.toLowerCase();
    if (s.contains(f) || f.contains(s)) return true;
    final parts = f
        .split(' ')
        .where((p) => p.length > 2 && !p.startsWith('av.'))
        .toList();
    return parts.any((part) => s.contains(part));
  }

  /// 3. ŞİFRELİ MESAJLAR / SOHBET EKRANI
  Widget _buildMessagesScreen() {
    final filtered = _messageSenderFilter == null
        ? widget.messages
        : widget.messages
            .where((m) => _matchesSenderFilter(m.senderName, _messageSenderFilter!))
            .toList();

    return Column(
      children: [
        _buildSubHeader(
          title: 'ŞİFRELİ MESAJLAR',
          subtitle: _messageSenderFilter != null
              ? 'Filtre: $_messageSenderFilter'
              : '${widget.messages.length} mesaj • Gölge Hat',
          accent: const Color(0xFF2DD4BF),
          icon: Icons.chat_bubble_rounded,
          trailing: _messageSenderFilter != null
              ? InkWell(
                  onTap: () => setState(() => _messageSenderFilter = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F2838),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Text(
                      'Tümü',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              : null,
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131823),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF2DD4BF).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.mark_email_read_outlined,
                            size: 36,
                            color: Color(0xFF2DD4BF),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _messageSenderFilter != null
                                ? '$_messageSenderFilter kişisinden henüz mesaj gelmedi.'
                                : 'Şifreli mesaj kutusu boş.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.6,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Tanıştığın kişiler ve kurmayların haftalık istihbaratlarını buradan gönderecek.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.35,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _buildChatBubble(filtered[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(ShadowMessageModel msg) {
    final accent = msg.category.color;
    final phoneNo = PhoneDirectoryCatalog.phoneNumberForSender(msg.senderName);
    final avatarInfo = PhoneDirectoryCatalog.avatarForSender(
      msg.senderName,
      msg.avatarImagePath,
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF141A26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: msg.hasPendingReplies
              ? accent.withValues(alpha: 0.72)
              : const Color(0xFF252E40),
          width: msg.hasPendingReplies ? 1.2 : 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _buildContactAvatar(
                primaryPath: avatarInfo.primary,
                fallbackPath: avatarInfo.fallback,
                accentColor: accent,
                fallbackIcon: msg.category.icon,
                size: 34,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            msg.senderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          'HF ${msg.week}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 8.8,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      phoneNo,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 9,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          // Gelen mesaj balonu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF0E131D),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(12),
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Text(
              msg.body,
              style: const TextStyle(
                fontSize: 11.2,
                height: 1.38,
                color: Colors.white,
              ),
            ),
          ),
          if (msg.quickReplies.isNotEmpty) ...[
            const SizedBox(height: 7),
            if (msg.chosenReplyId != null)
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14281E),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    border: Border.all(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.55),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.done_all_rounded,
                            size: 11,
                            color: Color(0xFF4ADE80),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'YANITLANDI',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF4ADE80),
                            ),
                          ),
                          if (msg.chosenReplyEffect != null &&
                              msg.chosenReplyEffect!.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Text(
                              msg.chosenReplyEffect!,
                              style: const TextStyle(
                                fontSize: 8.8,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (msg.chosenReplyLabel != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          msg.chosenReplyLabel!,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 10.2,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: msg.quickReplies.map((reply) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: InkWell(
                      onTap: () {
                        widget.onQuickReply(msg, reply);
                        setState(() {});
                      },
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A2233),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.reply_rounded, size: 12, color: accent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                reply.label,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (reply.effectHint.isNotEmpty) ...[
                              const SizedBox(width: 5),
                              Text(
                                reply.effectHint,
                                style: TextStyle(
                                  fontSize: 8.8,
                                  fontWeight: FontWeight.w900,
                                  color: accent,
                                ),
                              ),
                            ],
                          ],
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

  /// 4. ÇAĞRI KAYDI EKRANI
  Widget _buildCallLogScreen() {
    return Column(
      children: [
        _buildSubHeader(
          title: 'ÇAĞRI KAYDI',
          subtitle: 'Son şifreli sesli görüşmeler',
          accent: const Color(0xFF4ADE80),
          icon: Icons.call_rounded,
        ),
        Expanded(
          child: widget.callLogs.isEmpty
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      const Icon(
                        Icons.phone_in_talk_rounded,
                        size: 38,
                        color: Colors.white24,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Henüz kayıtlı çağrı yok.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Aşağıdan hızlı arama başlatabilir veya Rehber ekranını kullanabilirsin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10.5, color: Colors.white54),
                      ),
                      const SizedBox(height: 14),
                      ..._contacts.take(3).map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SizedBox(
                            width: double.infinity,
                            height: 36,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.accentColor,
                                side: BorderSide(
                                  color: c.accentColor.withValues(alpha: 0.6),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => _startCall(c, incoming: false),
                              icon: const Icon(Icons.call_rounded, size: 15),
                              label: Text(
                                '${c.name} (${c.phoneNumber})',
                                style: const TextStyle(
                                  fontSize: 10.8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: widget.callLogs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final log = widget.callLogs[index];
                    final contact = _findContactById(log.contactId);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141A26),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF252E40)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            log.wasAccepted
                                ? Icons.call_received_rounded
                                : Icons.call_missed_rounded,
                            size: 17,
                            color: log.wasAccepted
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFFF4D4F),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.contactName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '${log.statusLabel} • ${log.timeLabel}',
                                  style: const TextStyle(
                                    fontSize: 9.8,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (contact != null)
                            IconButton(
                              onPressed: () =>
                                  _startCall(contact, incoming: false),
                              icon: const Icon(
                                Icons.call_rounded,
                                size: 18,
                                color: Color(0xFF4ADE80),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// 5. GİDEN ARAMA / GELEN ARAMA / AKTİF KONUŞMA EKRANI
  Widget _buildCallScreen() {
    final loc = LocalizationService.instance;
    final contact = _activeCallContact ?? _contacts.first;
    final alreadyUsed =
        widget.usedCallContactIdsThisWeek.contains(contact.id);
    final durationStr = _formatCallDuration(_callSeconds);
    final isPulsingStage = _callStage == _CallStage.dialing ||
        _callStage == _CallStage.outgoingRinging ||
        _callStage == _CallStage.incomingRinging;

    String statusBadgeText;
    Color statusBadgeColor = contact.accentColor;
    switch (_callStage) {
      case _CallStage.dialing:
        statusBadgeText = loc.t('phone_status_dialing');
        statusBadgeColor = const Color(0xFFD4AF37);
        break;
      case _CallStage.outgoingRinging:
        statusBadgeText = loc.t('phone_status_ringing');
        statusBadgeColor = const Color(0xFF38BDF8);
        break;
      case _CallStage.incomingRinging:
        statusBadgeText = loc.t('phone_status_incoming');
        statusBadgeColor = const Color(0xFF4ADE80);
        break;
      case _CallStage.connected:
        statusBadgeText =
            loc.tf('phone_status_connected', {'dur': durationStr});
        statusBadgeColor = const Color(0xFF4ADE80);
        break;
      case _CallStage.finished:
        statusBadgeText = loc.t('phone_status_ended');
        statusBadgeColor = const Color(0xFFFF6B6B);
        break;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            contact.accentColor.withValues(alpha: 0.22),
            const Color(0xFF0C1019),
            const Color(0xFF080A10),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Üst durum rozeti / canlı konuşma sayacı
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: statusBadgeColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: statusBadgeColor.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_callStage == _CallStage.connected) ...[
                    const Icon(
                      Icons.circle,
                      size: 8,
                      color: Color(0xFF4ADE80),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    statusBadgeText,
                    style: TextStyle(
                      fontFamily: _callStage == _CallStage.connected
                          ? 'monospace'
                          : null,
                      fontSize: _callStage == _CallStage.connected ? 11 : 9.8,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w900,
                      color: statusBadgeColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Nabızlı büyük yuvarlak avatar
            AnimatedBuilder(
              animation: _ringPulseController,
              builder: (context, child) {
                final pulse =
                    isPulsingStage ? _ringPulseController.value : 0.2;
                return Container(
                  padding: EdgeInsets.all(5 + (pulse * 5)),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: contact.accentColor.withValues(
                        alpha: 0.35 + (pulse * 0.45),
                      ),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: contact.accentColor.withValues(
                          alpha: 0.25 + (pulse * 0.25),
                        ),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: _buildContactAvatar(
                primaryPath: contact.avatarPath,
                fallbackPath: contact.fallbackAvatarPath,
                accentColor: contact.accentColor,
                fallbackIcon: contact.icon,
                size: 98,
                isCircular: true,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              contact.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              contact.role,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.2, color: Colors.white60),
            ),
            const SizedBox(height: 4),
            Text(
              contact.phoneNumber,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11.2,
                fontWeight: FontWeight.bold,
                color: contact.accentColor,
              ),
            ),
            const SizedBox(height: 18),

            // GİDEN ARAMA: ARANIYOR... / ÇALIYOR... (Yanıtla yok, ortada kırmızı Kapat + pasif sessiz/hoparlör)
            if (_callStage == _CallStage.dialing ||
                _callStage == _CallStage.outgoingRinging) ...[
              Text(
                _callStage == _CallStage.dialing
                    ? loc.t('phone_hint_dialing')
                    : loc.t('phone_hint_ringing'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildSecondaryCallIcon(
                    icon: _isMuted
                        ? Icons.mic_off_rounded
                        : Icons.mic_none_rounded,
                    label: loc.t('phone_btn_mute'),
                    active: _isMuted,
                    onTap: () => setState(() => _isMuted = !_isMuted),
                  ),
                  _buildBigCallAction(
                    icon: Icons.call_end_rounded,
                    label: loc.t('phone_btn_hangup'),
                    color: const Color(0xFFFF4D4F),
                    onTap: _declineOrEndCall,
                  ),
                  _buildSecondaryCallIcon(
                    icon: _isSpeakerOn
                        ? Icons.volume_up_rounded
                        : Icons.volume_down_rounded,
                    label: loc.t('phone_btn_speaker'),
                    active: _isSpeakerOn,
                    onTap: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
                  ),
                ],
              ),
            ]
            // GELEN ARAMA: Yalnızca gelen aramalarda Reddet / Yanıtla butonları
            else if (_callStage == _CallStage.incomingRinging) ...[
              Text(
                contact.incomingReason,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBigCallAction(
                    icon: Icons.call_end_rounded,
                    label: loc.t('phone_btn_decline'),
                    color: const Color(0xFFFF4D4F),
                    onTap: _declineOrEndCall,
                  ),
                  _buildBigCallAction(
                    icon: Icons.call_rounded,
                    label: loc.t('phone_btn_answer'),
                    color: const Color(0xFF4ADE80),
                    onTap: _enterConnectedCall,
                  ),
                ],
              ),
            ]
            // AKTİF KONUŞMA: Canlı sayaç üstte akarken karşı tarafın cevabı + altta yalnızca kırmızı "Aramayı Sonlandır"
            else if (_callStage == _CallStage.connected) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF131926),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: contact.accentColor.withValues(alpha: 0.55),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      contact.callDialogue,
                      style: const TextStyle(
                        fontSize: 11.6,
                        height: 1.45,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_offerAppliedInCurrentCall &&
                        _callResultBanner != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ADE80).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF4ADE80).withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          _callResultBanner!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10.2,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF86EFAC),
                          ),
                        ),
                      )
                    else if (alreadyUsed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          loc.t('phone_offer_used'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white54,
                          ),
                        ),
                      )
                    else
                      InkWell(
                        onTap: _applyCallOfferDuringTalk,
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: contact.accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: contact.accentColor.withValues(alpha: 0.72),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                contact.acceptButtonLabel.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                  color: contact.accentColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                contact.acceptEffectSummary,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9.8,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Altta yalnızca kırmızı "Aramayı Sonlandır" butonu
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4D4F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _declineOrEndCall,
                  icon: const Icon(Icons.call_end_rounded, size: 18),
                  label: Text(
                    loc.t('phone_btn_end_call'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ]
            // ÇAĞRI SONLANDI (Reddedilen gelen arama notu)
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF141A26),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  _callResultBanner ?? loc.t('phone_call_ended_default'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.8,
                    height: 1.4,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _handleHomeButton,
                  child: Text(
                    loc.t('phone_btn_back_home'),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryCallIcon({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFFD4AF37).withValues(alpha: 0.22)
                  : const Color(0xFF161C29),
              shape: BoxShape.circle,
              border: Border.all(
                color: active
                    ? const Color(0xFFD4AF37)
                    : const Color(0xFF2B3548),
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: active ? const Color(0xFFD4AF37) : Colors.white60,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: active ? const Color(0xFFD4AF37) : Colors.white54,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBigCallAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(36),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(icon, size: 30, color: Colors.black),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildSubHeader({
    required String title,
    required String subtitle,
    required Color accent,
    required IconData icon,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF121723),
        border: Border(
          bottom: BorderSide(color: accent.withValues(alpha: 0.35)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.8,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildContactAvatar({
    required String? primaryPath,
    required String? fallbackPath,
    required Color accentColor,
    required IconData fallbackIcon,
    required double size,
    bool isCircular = false,
  }) {
    Widget iconPlaceholder() => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accentColor.withValues(alpha: 0.30),
                const Color(0xFF10141F),
              ],
            ),
          ),
          child: Icon(fallbackIcon, size: size * 0.46, color: accentColor),
        );

    Widget buildImage() {
      if (primaryPath != null && primaryPath.isNotEmpty) {
        return Image.asset(
          primaryPath,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) {
            if (fallbackPath != null && fallbackPath.isNotEmpty) {
              return Image.asset(
                fallbackPath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => iconPlaceholder(),
              );
            }
            return iconPlaceholder();
          },
        );
      }
      if (fallbackPath != null && fallbackPath.isNotEmpty) {
        return Image.asset(
          fallbackPath,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => iconPlaceholder(),
        );
      }
      return iconPlaceholder();
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : BorderRadius.circular(11),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.72),
          width: 1.3,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: buildImage(),
    );
  }
}
