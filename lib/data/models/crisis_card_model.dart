class CrisisChoice {
  final String label;
  final String stampText; // Mührün üstünde yazacak kısa kelime (Örn: "ONAYLA", "SUSTUR")
  final String resultMessage;
  final double balanceDelta;
  final double radarDelta;
  final double inflationDelta;
  final double networkDelta;
  final double loyaltyDelta;

  const CrisisChoice({
    required this.label,
    required this.stampText,
    required this.resultMessage,
    this.balanceDelta = 0,
    this.radarDelta = 0,
    this.inflationDelta = 0,
    this.networkDelta = 0,
    this.loyaltyDelta = 0,
  });
}

class CrisisCardModel {
  final String id;
  final String source; // "GİZLİ BELGE", "VERGİ DAİRESİ", "MAHALLE DEDİKODUSU", "MERKEZ BANKASI"
  final String title;
  final String description;
  final CrisisChoice optionA;
  final CrisisChoice optionB;

  const CrisisCardModel({
    required this.id,
    required this.source,
    required this.title,
    required this.description,
    required this.optionA,
    required this.optionB,
  });
}