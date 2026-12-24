import 'package:material_ui/material_ui.dart';
import '../../services/alignment_service.dart';

/// Kriz dosyasının ciddiyet seviyesi.
enum CrisisSeverity {
  low,
  medium,
  critical,
}

extension CrisisSeverityExtension on CrisisSeverity {
  String get labelTr {
    switch (this) {
      case CrisisSeverity.low:
        return 'DÜŞÜK • MAHALLE';
      case CrisisSeverity.medium:
        return 'ORTA • BÜROKRATİK';
      case CrisisSeverity.critical:
        return 'KRİTİK • SAVCILIK';
    }
  }

  Color get color {
    switch (this) {
      case CrisisSeverity.low:
        return const Color(0xFFF59E0B);
      case CrisisSeverity.medium:
        return const Color(0xFFFB923C);
      case CrisisSeverity.critical:
        return const Color(0xFFFF4D4F);
    }
  }

  IconData get icon {
    switch (this) {
      case CrisisSeverity.low:
        return Icons.info_outline_rounded;
      case CrisisSeverity.medium:
        return Icons.gavel_rounded;
      case CrisisSeverity.critical:
        return Icons.warning_amber_rounded;
    }
  }
}

class CrisisChoice {
  final String label;
  final String stampText; // Mührün üstünde yazacak kısa kelime (Örn: "ONAYLA", "SUSTUR")
  final String resultMessage;
  final double balanceDelta;
  final double radarDelta;
  final double inflationDelta;
  final double networkDelta;
  final double loyaltyDelta;
  final MoralPathType pathType;
  final int philanthropyDelta;
  final int policeDelta;
  final int rivalSuppressWeeks;

  const CrisisChoice({
    required this.label,
    required this.stampText,
    required this.resultMessage,
    this.balanceDelta = 0,
    this.radarDelta = 0,
    this.inflationDelta = 0,
    this.networkDelta = 0,
    this.loyaltyDelta = 0,
    this.pathType = MoralPathType.neutral,
    this.philanthropyDelta = 0,
    this.policeDelta = 0,
    this.rivalSuppressWeeks = 0,
  });
}

class CrisisCardModel {
  final String id;
  final String source; // "GİZLİ BELGE", "VERGİ DAİRESİ", "MAHALLE DEDİKODUSU", "MERKEZ BANKASI"
  final CrisisSeverity severity;
  final String? helperContactId; // Bağlıysa özel "Kişiyi Devreye Sok" seçeneğini açan kişi
  final String title;
  final String description;
  final CrisisChoice optionA;
  final CrisisChoice optionB;

  const CrisisCardModel({
    required this.id,
    required this.source,
    this.severity = CrisisSeverity.medium,
    this.helperContactId,
    required this.title,
    required this.description,
    required this.optionA,
    required this.optionB,
  });
}

/// Kriz ekranı altındaki son 5 çözülen kriz arşivinde tutulan kayıt.
class ResolvedCrisisRecord {
  final int week;
  final String title;
  final String source;
  final String stampText;
  final String outcomeLabel; // Örn: "DOSYA KAPATILDI" veya "HASAR ALINDI"
  final String resultMessage;
  final bool isCleanClosure;

  const ResolvedCrisisRecord({
    required this.week,
    required this.title,
    required this.source,
    required this.stampText,
    required this.outcomeLabel,
    required this.resultMessage,
    required this.isCleanClosure,
  });

  Map<String, dynamic> toJson() => {
        'week': week,
        'title': title,
        'source': source,
        'stampText': stampText,
        'outcomeLabel': outcomeLabel,
        'resultMessage': resultMessage,
        'isCleanClosure': isCleanClosure,
      };

  factory ResolvedCrisisRecord.fromJson(Map<String, dynamic> json) {
    return ResolvedCrisisRecord(
      week: (json['week'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? 'Kriz Dosyası',
      source: (json['source'] as String?) ?? 'GİZLİ BELGE',
      stampText: (json['stampText'] as String?) ?? 'KARAR',
      outcomeLabel: (json['outcomeLabel'] as String?) ?? 'DOSYA KAPATILDI',
      resultMessage: (json['resultMessage'] as String?) ?? '',
      isCleanClosure: (json['isCleanClosure'] as bool?) ?? true,
    );
  }
}
