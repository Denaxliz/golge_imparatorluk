enum ContactLayer { official, underground, boss }

class ContactModel {
  final String id;
  final String name;
  final String role;
  final ContactLayer layer;
  final double bribeCost; // Bağlama / Devralma bedeli (Oyun TL)
  final double radarImpact; // Bağlayınca Devlet Radarı'na etkisi (- azaltır, + artırır)
  final double networkGain; // Gölge Ağı'na katkısı
  final String perk; // Sağladığı avantaj
  bool isRecruited;

  ContactModel({
    required this.id,
    required this.name,
    required this.role,
    required this.layer,
    required this.bribeCost,
    required this.radarImpact,
    required this.networkGain,
    required this.perk,
    this.isRecruited = false,
  });
}