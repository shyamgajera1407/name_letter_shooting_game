/// Player profile data model.
class PlayerProfile {
  final String id;
  final String displayName;
  final String normalizedName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PlayerProfile({
    required this.id,
    required this.displayName,
    required this.normalizedName,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'normalizedName': normalizedName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PlayerProfile.fromMap(Map<dynamic, dynamic> map) {
    return PlayerProfile(
      id: map['id'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      normalizedName: map['normalizedName'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
