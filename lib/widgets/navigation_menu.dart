import 'package:material_ui/material_ui.dart';

/// Alt gezinme çubuğundaki tek bir görselli menü sekmesini tanımlar.
class NavigationMenuItem {
  final String label;
  final String imagePath;
  final IconData fallbackIcon;
  final Color neonColor;

  const NavigationMenuItem({
    required this.label,
    required this.imagePath,
    required this.fallbackIcon,
    required this.neonColor,
  });
}

/// Üstte hafif parlayan yuvarlatılmış görsel, altta Türkçe başlık gösteren;
/// aktif sekmede belirgin neon parlamalı alt gezinme çubuğu.
class NavigationMenu extends StatelessWidget {
  final List<NavigationMenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const NavigationMenu({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0C1018),
        border: const Border(
          top: BorderSide(color: Color(0xFF232B3A), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == selectedIndex;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _NavigationMenuCard(
                    item: item,
                    isSelected: isSelected,
                    onTap: () => onItemSelected(index),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavigationMenuCard extends StatelessWidget {
  final NavigationMenuItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavigationMenuCard({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final neon = item.neonColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: neon.withValues(alpha: 0.18),
        highlightColor: neon.withValues(alpha: 0.08),
        child: AnimatedScale(
          scale: isSelected ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.fromLTRB(5, 6, 5, 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? neon.withValues(alpha: 0.15)
                  : const Color(0xFF141923),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? neon
                    : neon.withValues(alpha: 0.22),
                width: isSelected ? 1.6 : 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: neon.withValues(alpha: 0.45),
                        blurRadius: 14,
                        spreadRadius: 0.5,
                      ),
                      BoxShadow(
                        color: neon.withValues(alpha: 0.22),
                        blurRadius: 24,
                        spreadRadius: 1.0,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: neon.withValues(alpha: 0.10),
                        blurRadius: 6,
                      ),
                    ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Üstte hafif parlayan yuvarlatılmış görsel
                Container(
                  height: 38,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? neon.withValues(alpha: 0.95)
                          : neon.withValues(alpha: 0.35),
                      width: isSelected ? 1.4 : 0.9,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: neon.withValues(alpha: isSelected ? 0.55 : 0.18),
                        blurRadius: isSelected ? 12 : 6,
                        spreadRadius: isSelected ? 0.5 : 0.0,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (item.imagePath.isNotEmpty)
                          Image.asset(
                            item.imagePath,
                            fit: BoxFit.cover,
                            cacheWidth: 180,
                            errorBuilder: (_, _, _) => _buildFallbackVisual(),
                          )
                        else
                          _buildFallbackVisual(),
                        // Görselin koyu temayla uyumlu ve okunaklı kalması için hafif katman
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                neon.withValues(alpha: isSelected ? 0.08 : 0.03),
                                Colors.black.withValues(
                                  alpha: isSelected ? 0.15 : 0.38,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                // Altta Türkçe başlık
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    letterSpacing: 0.3,
                    color: isSelected ? Colors.white : Colors.white70,
                    shadows: isSelected
                        ? [
                            Shadow(
                              color: neon.withValues(alpha: 0.9),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                // Aktif sekme neon alt şeridi
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 2.5,
                  width: isSelected ? 24 : 0,
                  decoration: BoxDecoration(
                    color: neon,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: neon.withValues(alpha: 0.85),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackVisual() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            item.neonColor.withValues(alpha: isSelected ? 0.38 : 0.16),
            const Color(0xFF10151F),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          item.fallbackIcon,
          size: 20,
          color: isSelected ? item.neonColor : Colors.white70,
        ),
      ),
    );
  }
}
