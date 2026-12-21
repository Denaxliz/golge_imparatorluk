class PlayerProfileModel {
  final String fullName;
  final String codename;
  final int avatarIndex;

  const PlayerProfileModel({
    required this.fullName,
    required this.codename,
    required this.avatarIndex,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'codename': codename,
        'avatarIndex': avatarIndex,
      };

  factory PlayerProfileModel.fromJson(Map<String, dynamic> json) {
    return PlayerProfileModel(
      fullName: (json['fullName'] as String?)?.trim().isNotEmpty == true
          ? (json['fullName'] as String).trim()
          : 'Sıradan Vatandaş',
      codename: (json['codename'] as String?)?.trim().isNotEmpty == true
          ? (json['codename'] as String).trim()
          : 'Gölge',
      avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
    );
  }
}