class Game {
  final String id;
  final String title;
  final String executablePath;
  final String? backgroundImagePath;
  final String? description;
  final DateTime addedAt;
  final DateTime? lastPlayed;
  final int playTimeMinutes;
  final int progressPercent;

  Game({
    required this.id,
    required this.title,
    required this.executablePath,
    this.backgroundImagePath,
    this.description,
    DateTime? addedAt,
    this.lastPlayed,
    this.playTimeMinutes = 0,
    this.progressPercent = 0,
  }) : addedAt = addedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'executablePath': executablePath,
    'backgroundImagePath': backgroundImagePath,
    'description': description,
    'addedAt': addedAt.toIso8601String(),
    'lastPlayed': lastPlayed?.toIso8601String(),
    'playTimeMinutes': playTimeMinutes,
    'progressPercent': progressPercent,
  };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['id'] as String,
    title: json['title'] as String,
    executablePath: json['executablePath'] as String,
    backgroundImagePath: json['backgroundImagePath'] as String?,
    description: json['description'] as String?,
    addedAt: json['addedAt'] != null
        ? DateTime.parse(json['addedAt'] as String)
        : null,
    lastPlayed: json['lastPlayed'] != null
        ? DateTime.parse(json['lastPlayed'] as String)
        : null,
    playTimeMinutes: json['playTimeMinutes'] as int? ?? 0,
    progressPercent: json['progressPercent'] as int? ?? 0,
  );

  Game copyWith({
    String? title,
    String? executablePath,
    String? backgroundImagePath,
    String? description,
    DateTime? lastPlayed,
    int? playTimeMinutes,
    int? progressPercent,
  }) => Game(
    id: id,
    title: title ?? this.title,
    executablePath: executablePath ?? this.executablePath,
    backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
    description: description ?? this.description,
    addedAt: addedAt,
    lastPlayed: lastPlayed ?? this.lastPlayed,
    playTimeMinutes: playTimeMinutes ?? this.playTimeMinutes,
    progressPercent: progressPercent ?? this.progressPercent,
  );
}
