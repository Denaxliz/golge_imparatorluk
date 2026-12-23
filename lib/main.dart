import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'core/utils/money_formatter.dart';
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
import 'ui/screens/crisis_screen.dart';
import 'ui/screens/end_game_screen.dart';
import 'ui/screens/map_screen.dart';
import 'ui/screens/market_screen.dart';
import 'ui/screens/network_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'widgets/navigation_menu.dart';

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
  double _radar = 0.08;
  double _inflation = 0.12;
  double _shadowNetwork = 0.10;
  double _loyalty = 0.75;

  final EconomyEngine _economyEngine = EconomyEngine();
  final SaveService _saveService = SaveService();
  late List<AssetModel> _assets;
  late List<ContactModel> _contacts;
  late List<RegionModel> _regions;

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

  void _initGame() {
    _selectedIndex = 0;
    _week = 1;
    _crisisIndex = 0;
    _actionPoints = _maxActionPoints;
    _balance = 100000.00;
    _radar = 0.08;
    _inflation = 0.12;
    _shadowNetwork = 0.10;
    _loyalty = 0.75;
    _isGameOver = false;
    _isVictory = false;
    _assets = _economyEngine.createInitialAssets();
    _contacts = createInitialContacts();
    _regions = createInitialRegions();
  }

  Future<void> _loadInitialData() async {
    final profile = await _saveService.loadProfile();
    final photoSlots = await _saveService.loadPhotoSlots();
    final data = await _saveService.loadGame();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _photoSlots = photoSlots;
      _topAvatarPhotoBytes = _extractPrimaryPhotoBytes(photoSlots);
      _isProfileLoaded = true;

      if (data != null) {
        _week = (data['week'] as num?)?.toInt() ?? 1;
        _crisisIndex = (data['crisisIndex'] as num?)?.toInt() ?? 0;
        _balance = (data['balance'] as num?)?.toDouble() ?? 100000.00;
        _radar = (data['radar'] as num?)?.toDouble() ?? 0.08;
        _inflation = (data['inflation'] as num?)?.toDouble() ?? 0.12;
        _shadowNetwork = (data['shadowNetwork'] as num?)?.toDouble() ?? 0.10;
        _loyalty = (data['loyalty'] as num?)?.toDouble() ?? 0.75;
        _actionPoints = _maxActionPoints;

        final ownedProps = List<String>.from(data['ownedProperties'] ?? []);
        for (final region in _regions) {
          for (final prop in region.properties) {
            prop.isOwned = ownedProps.contains(prop.id);
          }
        }

        final recruited = List<String>.from(data['recruitedContacts'] ?? []);
        for (final c in _contacts) {
          c.isRecruited = recruited.contains(c.id);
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
            }
          }
        }
        _checkEndConditions();
      }
    });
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
      radar: _radar,
      inflation: _inflation,
      shadowNetwork: _shadowNetwork,
      loyalty: _loyalty,
      assets: _assets,
      contacts: _contacts,
      regions: _regions,
    );
  }

  /// Sahip olunan mülklerden gelen haftalık pasif kârı hesaplar
  double _calculateWeeklyIncome() {
    double income = 0.0;
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) {
          income += p.price * 0.045;
        }
      }
    }
    return income;
  }

  /// Haftalık bakım ve sessizlik giderini hesaplar
  double _calculateWeeklyUpkeep() {
    double upkeep = 0.0;
    for (final c in _contacts) {
      if (c.isRecruited) {
        upkeep += (c.bribeCost * 0.05).clamp(0.05, 50.0);
      }
    }
    for (final r in _regions) {
      for (final p in r.properties) {
        if (p.isOwned) {
          upkeep += (p.price * 0.015).clamp(0.10, 400.0);
        }
      }
    }
    return upkeep;
  }

  bool _consumeActionPoint() {
    if (_actionPoints <= 0) {
      _showToast('Bu hafta hamle hakkın bitti! Sağ üstten "Hafta Atla"ya bas.');
      return false;
    }
    _actionPoints--;
    return true;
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
      _isGameOver = true;
      _isVictory = true;
      _endTitle = 'Gölge İmparator!';
      _endDescription =
          'Mahalleden ülkeye kadar tüm ekonomiyi ve hükümeti sessizce ele geçirdin. Artık yeni kuralları sen yazıyorsun.';
    }
  }

  void _nextTurn() {
    final income = _calculateWeeklyIncome();
    final upkeep = _calculateWeeklyUpkeep();
    final net = income - upkeep;
    String extraMessage = '';

    setState(() {
      _week++;
      _actionPoints = _maxActionPoints;
      _economyEngine.tickPrices(_assets);

      // Haftalık net kâr / gider hesabı
      if (net >= 0) {
        _balance += net;
        extraMessage += ' Haftalık net kâr: +${MoneyFormatter.format(net)}.';
      } else {
        final loss = -net;
        if (_balance >= loss) {
          _balance -= loss;
          extraMessage += ' Haftalık net gider: -${MoneyFormatter.format(loss)}.';
        } else {
          _balance = 0;
          _loyalty = (_loyalty - 0.12).clamp(0.0, 1.0);
          extraMessage += ' Paylar ödenemedi! Sadakat -%12.';
        }
      }

      // Radar baskısı: %50 üstündeyse kartopu etkisiyle artar, altındaysa hafif soğur
      if (_radar >= 0.50) {
        _radar = (_radar + 0.03).clamp(0.0, 1.0);
        extraMessage += ' Yüksek şüphe (+%3 Radar).';
      } else {
        _radar = (_radar - 0.01).clamp(0.0, 1.0);
      }

      // Her 4 haftada bir Merkez Bankası Denetimi
      if (_week % 4 == 0) {
        final requiredNetwork = (_week / 40.0).clamp(0.15, 0.75);
        if (_shadowNetwork < requiredNetwork) {
          _radar = (_radar + 0.08).clamp(0.0, 1.0);
          _loyalty = (_loyalty - 0.05).clamp(0.0, 1.0);
          extraMessage += ' [DENETİM] Ağ yetersiz! Radar +%8.';
        } else {
          _radar = (_radar - 0.02).clamp(0.0, 1.0);
          extraMessage += ' [DENETİM] Dosyan sümen altı edildi.';
        }
      }

      _checkEndConditions();
    });
    _persistState();
    _showToast('Hafta $_week.$extraMessage');
  }

  void _buyProperty(RegionModel region, PropertyModel prop) {
    if (prop.isOwned) return;
    if (_balance < prop.price) {
      _showToast('Yetersiz bakiye!');
      return;
    }
    if (!_consumeActionPoint()) return;
    setState(() {
      _balance -= prop.price;
      prop.isOwned = true;
      _radar = (_radar + prop.radarImpact).clamp(0.0, 1.0);
      _shadowNetwork = (_shadowNetwork + prop.networkGain).clamp(0.0, 1.0);
      _inflation = (_inflation + prop.inflationImpact).clamp(0.0, 1.0);
      _checkEndConditions();
    });
    _persistState();
    _showToast('${prop.title} satın alındı: -${MoneyFormatter.format(prop.price)}');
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
      asset.ownedQuantity += qty;
      _economyEngine.applyBuyPressure(asset, isBlackMarket ? 0.02 * qty : 0.015 * qty);
      if (!isBlackMarket) {
        _radar = (_radar + (0.012 * qty)).clamp(0.0, 1.0);
      } else {
        _shadowNetwork = (_shadowNetwork + 0.004 * qty).clamp(0.0, 1.0);
      }
      _inflation = (_inflation + 0.004 * qty).clamp(0.0, 1.0);
      _checkEndConditions();
    });
    _persistState();
    _showToast(
      '$qty ${asset.unit} ${asset.name} alındı (${isBlackMarket ? "Kara Borsa" : "Resmi"}): -${MoneyFormatter.format(totalCost)}',
    );
  }

  void _sellAsset(AssetModel asset, int qty, bool isBlackMarket) {
    if (asset.ownedQuantity < qty) return;
    if (!_consumeActionPoint()) return;
    final unitPrice = isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final totalGain = unitPrice * qty;
    setState(() {
      _balance += totalGain;
      asset.ownedQuantity -= qty;
    });
    _persistState();
    _showToast('$qty ${asset.unit} ${asset.name} satıldı: +${MoneyFormatter.format(totalGain)}');
  }

  void _handleCrisisChoice(CrisisChoice choice) {
    if (_balance + choice.balanceDelta < 0) {
      _showToast('Bu hamle için yetersiz bakiye!');
      return;
    }
    setState(() {
      _balance += choice.balanceDelta;
      _radar = (_radar + choice.radarDelta).clamp(0.0, 1.0);
      _inflation = (_inflation + choice.inflationDelta).clamp(0.0, 1.0);
      _shadowNetwork = (_shadowNetwork + choice.networkDelta).clamp(0.0, 1.0);
      _loyalty = (_loyalty + choice.loyaltyDelta).clamp(0.0, 1.0);
      _crisisIndex = (_crisisIndex + 1) % initialCrisisDeck.length;
      _checkEndConditions();
    });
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
      _radar = (_radar + contact.radarImpact).clamp(0.0, 1.0);
      _shadowNetwork = (_shadowNetwork + contact.networkGain).clamp(0.0, 1.0);
      _checkEndConditions();
    });
    _persistState();
    final actionText = contact.layer == ContactLayer.boss ? 'devralındı' : 'ağa bağlandı';
    _showToast('${contact.name} $actionText!');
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
        onPhotoSlotsChanged: _handlePhotoSlotsChanged,
        onSave: (profile) async {
          await _saveProfile(profile);
        },
      );
    }

    if (_isGameOver) {
      return EndGameScreen(
        isVictory: _isVictory,
        title: _endTitle,
        description: _endDescription,
        weeksSurvived: _week,
        finalBalance: _balance,
        onRestart: () {
          _saveService.clearSave();
          setState(_initGame);
        },
      );
    }

    final screens = [
      MapScreen(
        regions: _regions,
        currentNetwork: _shadowNetwork,
        onBuyProperty: _buyProperty,
      ),
      MarketScreen(
        assets: _assets,
        onBuy: _buyAsset,
        onSell: _sellAsset,
        onNextTurn: _nextTurn,
      ),
      NetworkScreen(
        contacts: _contacts,
        currentNetwork: _shadowNetwork,
        onRecruit: _recruitContact,
      ),
      CrisisScreen(
        currentCard: initialCrisisDeck[_crisisIndex],
        cardNumber: _crisisIndex + 1,
        totalCards: initialCrisisDeck.length,
        onChoose: _handleCrisisChoice,
      ),
      ProfileScreen(
        initialProfile: _profile,
        initialPhotoSlots: _photoSlots,
        isEditing: true,
        isEmbedded: true,
        onPhotoSlotsChanged: _handlePhotoSlotsChanged,
        onSave: (updated) async {
          await _saveProfile(updated);
          _showToast('Profil güncellendi: ${updated.codename}');
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopStatusPanel(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: screens[_selectedIndex],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationMenu(
        items: _navItems,
        selectedIndex: _selectedIndex,
        onItemSelected: (index) => setState(() => _selectedIndex = index),
      ),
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
      decoration: const BoxDecoration(
        color: Color(0xFF141820),
        border: Border(bottom: BorderSide(color: Color(0xFF262C3A))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: _openEditProfile,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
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
                      Text(
                        (_profile?.codename ?? 'GÖLGE').toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.0,
                          color: avatarColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• HF $_week • AP $_actionPoints/$_maxActionPoints',
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.8,
                          color: Colors.white60,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: _nextTurn,
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                      color: _actionPoints == 0 ? Colors.black : const Color(0xFF4ADE80),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                MoneyFormatter.format(_balance),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4ADE80),
                  letterSpacing: 0.8,
                ),
              ),
              if (income > 0 || upkeep > 0)
                Text(
                  '${net >= 0 ? '+' : ''}${MoneyFormatter.format(net)}/hf',
                  style: TextStyle(
                    fontSize: 11,
                    color: net >= 0 ? const Color(0xFF4ADE80) : const Color(0xFFE74C3C),
                    fontWeight: FontWeight.w600,
                  ),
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