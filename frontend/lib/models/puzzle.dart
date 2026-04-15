class Puzzle {
  final int id;
  final String title;
  final String description;
  final int difficulty;
  final String category;
  final String mindType;

  Puzzle({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.category,
    required this.mindType,
  });

  factory Puzzle.fromJson(Map<String, dynamic> json) {
    return Puzzle(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      difficulty: json['difficulty'],
      category: json['category'],
      mindType: json['mind_type'],
    );
  }

  String get difficultyLabel {
    return List.generate(difficulty, (_) => '⭐').join();
  }

  String get categoryLabel {
    switch (category) {
      case 'logic': return '逻辑';
      case 'ethics': return '伦理';
      case 'evidence': return '证据';
      case 'problem': return '问题';
      default: return category;
    }
  }
}

class PuzzleDetail extends Puzzle {
  final Map<String, dynamic> content;
  final List<String> hints;
  final int maxScore;

  PuzzleDetail({
    required super.id,
    required super.title,
    required super.description,
    required super.difficulty,
    required super.category,
    required super.mindType,
    required this.content,
    required this.hints,
    required this.maxScore,
  });

  factory PuzzleDetail.fromJson(Map<String, dynamic> json) {
    return PuzzleDetail(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      difficulty: json['difficulty'],
      category: json['category'],
      mindType: json['mind_type'],
      content: json['content'] ?? {},
      hints: List<String>.from(json['hints'] ?? []),
      maxScore: json['max_score'] ?? 100,
    );
  }
}

class AnswerResult {
  final bool correct;
  final int score;
  final String feedback;
  final String? explanation;
  final Map<String, int> mindSpectrumChange;

  AnswerResult({
    required this.correct,
    required this.score,
    required this.feedback,
    this.explanation,
    required this.mindSpectrumChange,
  });

  factory AnswerResult.fromJson(Map<String, dynamic> json) {
    return AnswerResult(
      correct: json['correct'] ?? false,
      score: json['score'] ?? 0,
      feedback: json['feedback'] ?? '',
      explanation: json['explanation'],
      mindSpectrumChange: Map<String, int>.from(json['mind_spectrum_change'] ?? {}),
    );
  }
}
