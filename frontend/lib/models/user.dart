class User {
  final int id;
  final String username;
  final String email;
  final String? nickname;
  final String? avatarUrl;
  final MindSpectrum mindSpectrum;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.nickname,
    this.avatarUrl,
    required this.mindSpectrum,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      nickname: json['nickname'],
      avatarUrl: json['avatar_url'],
      mindSpectrum: MindSpectrum.fromJson(json['mind_spectrum'] ?? {}),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class MindSpectrum {
  final int logic;       // 逻辑力
  final int empathy;     // 同理心
  final int creativity;  // 创造力
  final int critical;    // 批判力
  final int aesthetic;    // 审美力

  MindSpectrum({
    this.logic = 0,
    this.empathy = 0,
    this.creativity = 0,
    this.critical = 0,
    this.aesthetic = 0,
  });

  factory MindSpectrum.fromJson(Map<String, dynamic> json) {
    return MindSpectrum(
      logic: json['logic'] ?? 0,
      empathy: json['empathy'] ?? 0,
      creativity: json['creativity'] ?? 0,
      critical: json['critical'] ?? 0,
      aesthetic: json['aesthetic'] ?? 0,
    );
  }

  int get total => logic + empathy + creativity + critical + aesthetic;

  String getDimensionLabel(String key) {
    switch (key) {
      case 'logic': return '逻辑力';
      case 'empathy': return '同理心';
      case 'creativity': return '创造力';
      case 'critical': return '批判力';
      case 'aesthetic': return '审美力';
      default: return key;
    }
  }

  Map<String, int> toMap() => {
    'logic': logic,
    'empathy': empathy,
    'creativity': creativity,
    'critical': critical,
    'aesthetic': aesthetic,
  };
}
