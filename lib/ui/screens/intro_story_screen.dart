import 'package:material_ui/material_ui.dart';
import '../../models/player_origin_model.dart';
import '../../widgets/tactile_card.dart';

class _StorySlideData {
  final String tag;
  final String title;
  final String body;
  final IconData icon;
  final Color accentColor;
  final String? secondaryNote;

  const _StorySlideData({
    required this.tag,
    required this.title,
    required this.body,
    required this.icon,
    required this.accentColor,
    this.secondaryNote,
  });
}

/// Oyuna ilk kez giren oyuncular için 4 slaytlık sinematik
/// "Hikaye Başlangıcı & Köken Seçimi" (Onboarding / Intro) ekranı.
///
/// [isReplay] true olduğunda yalnızca Slayt 1-3 gösterilir ve
/// mevcut oyun durumu / köken seçimi asla sıfırlanmaz.
class IntroStoryScreen extends StatefulWidget {
  final bool isReplay;
  final ValueChanged<PlayerOrigin>? onComplete;
  final VoidCallback? onCloseReplay;

  const IntroStoryScreen({
    super.key,
    this.isReplay = false,
    this.onComplete,
    this.onCloseReplay,
  });

  @override
  State<IntroStoryScreen> createState() => _IntroStoryScreenState();
}

class _IntroStoryScreenState extends State<IntroStoryScreen> {
  static const List<_StorySlideData> _storySlides = [
    _StorySlideData(
      tag: 'SİSTEMSEL HATA • BÖLÜM I',
      title: 'Altı Sıfırlık Gece',
      body:
          'Bir gecede paradan 6 sıfır atıldı. Şehirde herkesin serveti ve tüm mülk fiyatları bir anda yeniden etiketlendi. Fakat eski bir banka sunucusunda tek bir satır güncellenmedi; senin maaşının sıfırları olduğu gibi kaldı.',
      icon: Icons.chair_alt_rounded,
      accentColor: Color(0xFFD4AF37),
      secondaryNote: 'İstanbul • Gece 02:14',
    ),
    _StorySlideData(
      tag: 'SİSTEMSEL HATA • BÖLÜM II',
      title: 'Şifreli Mesaj',
      body:
          'Eski sıfırlı bakiyenle artık bir daire fiyatına dev limanlar, fabrikalar ve holdingler alabilirsin. Ama Gölge Hat çaldı: Kuzgun Ailesi ve Bozkurt Holding bu anormal para akışının kokusunu aldı; her büyük harcama ve ani banka işlemi seni Radar\'a yaklaştırıyor.',
      icon: Icons.phone_locked_rounded,
      accentColor: Color(0xFF2DD4BF),
      secondaryNote: 'Gölge Hat • Şifreli Kanal #99',
    ),
    _StorySlideData(
      tag: 'SİSTEMSEL HATA • BÖLÜM III',
      title: 'İlk Hamle',
      body:
          'Hata fark edilmeden ve paranın kaynağı takibe düşmeden bu parayı akıllıca dağıt. Bölgeleri sırayla kontrol altına al, ağını kur ve kendi Gölge İmparatorluğunu inşa et.',
      icon: Icons.local_fire_department_rounded,
      accentColor: Color(0xFFF59E0B),
      secondaryNote: 'Masanın sırası sende.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  PlayerOrigin? _selectedOrigin;

  int get _totalPages => widget.isReplay ? 3 : 4;
  bool get _isLastPage => _currentPage >= _totalPages - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    AppHaptics.light();
    _pageController.animateToPage(
      index.clamp(0, _totalPages - 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleSkip() {
    if (widget.isReplay) {
      AppHaptics.light();
      if (widget.onCloseReplay != null) {
        widget.onCloseReplay!();
      } else {
        Navigator.of(context).maybePop();
      }
      return;
    }
    _goToPage(3);
  }

  void _handleNextOrFinish() {
    if (!_isLastPage) {
      _goToPage(_currentPage + 1);
      return;
    }

    if (widget.isReplay) {
      AppHaptics.light();
      if (widget.onCloseReplay != null) {
        widget.onCloseReplay!();
      } else {
        Navigator.of(context).maybePop();
      }
      return;
    }

    final origin = _selectedOrigin;
    if (origin == null) return;
    AppHaptics.medium();
    widget.onComplete?.call(origin);
  }

  @override
  Widget build(BuildContext context) {
    final activeAccent = _currentPage < 3
        ? _storySlides[_currentPage].accentColor
        : (_selectedOrigin?.accentColor ?? const Color(0xFFD4AF37));

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D13),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Tam ekran Intro arka plan görseli (eksikse koyu degrade yedek)
          Image.asset(
            'assets/images/intro_bg.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) => Container(
              color: const Color(0xFF0A0D13),
            ),
          ),
          // Yazıların rahat okunması için koyu yarı saydam gradient katmanı
          AnimatedContainer(
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF080B10).withValues(alpha: 0.72),
                  activeAccent.withValues(alpha: 0.16),
                  const Color(0xFF090C12).withValues(alpha: 0.80),
                  const Color(0xFF070A0F).withValues(alpha: 0.94),
                ],
                stops: const [0.0, 0.34, 0.68, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Üst Bar: Logo Etiketi & Atla Butonu
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 14, 6),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                size: 12,
                                color: Color(0xFFD4AF37),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'GÖLGE İMPARATORLUK',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFF3E5AB),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (!_isLastPage || widget.isReplay)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF5EEAD4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            ),
                            onPressed: _handleSkip,
                            icon: Icon(
                              widget.isReplay
                                  ? Icons.close_rounded
                                  : Icons.fast_forward_rounded,
                              size: 16,
                            ),
                            label: Text(
                              widget.isReplay ? 'Kapat' : 'Atla',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Kaydırılabilir PageView (Slayt 1-3 veya 1-4)
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _totalPages,
                      onPageChanged: (index) {
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (context, index) {
                        if (index < 3) {
                          return _buildStorySlide(_storySlides[index], index);
                        }
                        return _buildOriginSlide();
                      },
                    ),
                  ),

                  // Alt Navigasyon: Sayfa Noktaları + İleri / Devral Butonu
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Dots Indicator
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_totalPages, (i) {
                            final isActive = i == _currentPage;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 7,
                              width: isActive ? 26 : 8,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? activeAccent
                                    : Colors.white24,
                                borderRadius: BorderRadius.circular(5),
                                boxShadow: isActive
                                    ? [
                                        BoxShadow(
                                          color: activeAccent
                                              .withValues(alpha: 0.45),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),

                        // Ana Aksiyon Butonu
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: _currentPage == 3 && !widget.isReplay
                              ? ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _selectedOrigin != null
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFF1F2532),
                                    foregroundColor: _selectedOrigin != null
                                        ? Colors.black
                                        : Colors.white38,
                                    disabledBackgroundColor:
                                        const Color(0xFF1F2532),
                                    disabledForegroundColor: Colors.white38,
                                    elevation: _selectedOrigin != null ? 8 : 0,
                                    shadowColor: const Color(0xFFD4AF37)
                                        .withValues(alpha: 0.45),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _selectedOrigin != null
                                      ? _handleNextOrFinish
                                      : null,
                                  icon: Icon(
                                    _selectedOrigin != null
                                        ? Icons.workspace_premium_rounded
                                        : Icons.touch_app_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _selectedOrigin != null
                                        ? 'İMPARATORLUĞU DEVRAL'
                                        : 'DEVAM ETMEK İÇİN KÖKEN SEÇ',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      letterSpacing: 1.0,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                )
                              : ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: activeAccent,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _handleNextOrFinish,
                                  icon: Icon(
                                    _isLastPage
                                        ? Icons.check_circle_rounded
                                        : Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _isLastPage
                                        ? (widget.isReplay
                                            ? 'OYUNA DÖN'
                                            : 'GEÇMİŞİNİ SEÇ')
                                        : 'İLERİ',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      letterSpacing: 1.0,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildStorySlide(_StorySlideData slide, int index) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 32).clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Sinematik İkon Çemberi
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        slide.accentColor.withValues(alpha: 0.28),
                        slide.accentColor.withValues(alpha: 0.06),
                      ],
                    ),
                    border: Border.all(
                      color: slide.accentColor.withValues(alpha: 0.8),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: slide.accentColor.withValues(alpha: 0.24),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                  child: Icon(
                    slide.icon,
                    size: 44,
                    color: slide.accentColor,
                  ),
                ),
                const SizedBox(height: 22),

                // Bölüm Rozeti
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: slide.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: slide.accentColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    slide.tag,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9.5,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w900,
                      color: slide.accentColor,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Başlık
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: Color(0xFFF3E5AB),
                    shadows: [
                      Shadow(color: Colors.black, blurRadius: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Hikâye Kartı
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF121722).withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: slide.accentColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        slide.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.62,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (slide.secondaryNote != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: 48,
                          height: 1,
                          color: slide.accentColor.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.secondaryNote!,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10.5,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.bold,
                            color: slide.accentColor.withValues(alpha: 0.9),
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
      },
    );
  }

  Widget _buildOriginSlide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF2DD4BF).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.55),
                ),
              ),
              child: const Text(
                'BAŞLANGIÇ AVANTAJI • 4 / 4',
                style: TextStyle(
                  fontSize: 9.5,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF5EEAD4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Geçmişini Seç',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: Color(0xFFF3E5AB),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bu sistemsel hatayı nasıl yöneteceksin? Her köken, sıfırları silinmemiş servetini gizlemek ve büyütmek için farklı bir avantaj sağlar.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white60,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),

          for (int i = 0; i < PlayerOrigin.values.length; i++) ...[
            _buildOriginCard(PlayerOrigin.values[i]),
            if (i < PlayerOrigin.values.length - 1) const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }

  Widget _buildOriginCard(PlayerOrigin origin) {
    final isSelected = _selectedOrigin == origin;
    final accent = origin.accentColor;

    return TactileCard(
      onTap: () => setState(() => _selectedOrigin = origin),
      borderRadius: BorderRadius.circular(15),
      splashColor: accent.withValues(alpha: 0.25),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              isSelected
                  ? accent.withValues(alpha: 0.22)
                  : const Color(0xFF161B26),
              const Color(0xFF10141D),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? accent : const Color(0xFF283246),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.24),
                    blurRadius: 14,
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
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: accent.withValues(alpha: 0.65)),
                  ),
                  child: Icon(origin.icon, size: 22, color: accent),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        origin.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: isSelected ? accent : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        origin.shortBonusBadge,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: accent.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: isSelected ? accent : Colors.white24,
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              origin.subtitle,
              style: const TextStyle(
                fontSize: 11.2,
                color: Colors.white70,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            for (final line in origin.bonusLines)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      size: 13,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        line,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
