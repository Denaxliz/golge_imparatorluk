import 'package:flutter/material.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/region_model.dart';

class MapScreen extends StatelessWidget {
  final List<RegionModel> regions;
  final double currentNetwork;
  final void Function(RegionModel region, PropertyModel property) onBuyProperty;

  const MapScreen({
    super.key,
    required this.regions,
    required this.currentNetwork,
    required this.onBuyProperty,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: regions.length,
      itemBuilder: (context, rIndex) {
        final region = regions[rIndex];
        final isLocked = currentNetwork < region.requiredNetwork;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF141820),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: region.isConquered
                  ? const Color(0xFFD4AF37)
                  : (isLocked ? const Color(0xFF222733) : const Color(0xFF343C4F)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${region.stageLabel}: ${region.name.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.white38 : const Color(0xFFD4AF37),
                    ),
                  ),
                  if (region.isConquered)
                    const Text(
                      'ELE GEÇİRİLDİ',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4ADE80),
                      ),
                    )
                  else if (isLocked)
                    Text(
                      'AĞ %${(region.requiredNetwork * 100).round()} GEREKLİ',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE74C3C),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ...region.properties.map((prop) {
                return Card(
                  color: const Color(0xFF1A1F29),
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: prop.isOwned
                          ? const Color(0xFF4ADE80).withValues(alpha: 0.5)
                          : const Color(0xFF262C3A),
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(
                      prop.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isLocked ? Colors.white38 : Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      prop.subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isLocked ? Colors.white24 : Colors.white60,
                      ),
                    ),
                    trailing: prop.isOwned
                        ? const Chip(
                            label: Text(
                              'SENİN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            backgroundColor: Color(0xFF4ADE80),
                            visualDensity: VisualDensity.compact,
                          )
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isLocked ? Colors.grey.shade800 : const Color(0xFFD4AF37),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: isLocked ? null : () => onBuyProperty(region, prop),
                            child: Text(
                              MoneyFormatter.format(prop.price),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}