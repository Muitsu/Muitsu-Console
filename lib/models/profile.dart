class Profile {
  final String id;
  final String name;
  final String avatarColor;
  final String? avatarImagePath;
  final DateTime createdAt;

  Profile({
    required this.id,
    required this.name,
    this.avatarColor = '#0070D1',
    this.avatarImagePath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatarColor': avatarColor,
    'avatarImagePath': avatarImagePath,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    id: json['id'] as String,
    name: json['name'] as String,
    avatarColor: json['avatarColor'] as String? ?? '#0070D1',
    avatarImagePath: json['avatarImagePath'] as String?,
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'] as String)
        : null,
  );

  Profile copyWith({
    String? name,
    String? avatarColor,
    String? avatarImagePath,
  }) => Profile(
    id: id,
    name: name ?? this.name,
    avatarColor: avatarColor ?? this.avatarColor,
    avatarImagePath: avatarImagePath ?? this.avatarImagePath,
    createdAt: createdAt,
  );
}
