class Article {
  final int? id;
  final String title;
  final String content;
  final String author;
  final ArticleType type;
  final int difficulty;
  final AgeGroup ageGroup;
  final DateTime createdAt;

  Article({
    this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.type,
    required this.difficulty,
    required this.ageGroup,
    required this.createdAt,
  });

  // 从Map转换为Article对象
  factory Article.fromMap(Map<String, dynamic> map) {
    return Article(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      author: map['author'],
      type: ArticleType.values[map['type']],
      difficulty: map['difficulty'],
      ageGroup: AgeGroup.values[map['age_group']],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
    );
  }

  // 从JSON转换为Article对象
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      author: json['author'],
      type: ArticleType.values[json['type']],
      difficulty: json['difficulty'],
      ageGroup: AgeGroup.values[json['age_group']],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // 从Article对象转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'type': type.index,
      'difficulty': difficulty,
      'age_group': ageGroup.index,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  // 从Article对象转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'type': type.index,
      'difficulty': difficulty,
      'age_group': ageGroup.index,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// 文章类型枚举
enum ArticleType {
  poem, // 古诗
  prose, // 散文
  diary, // 日记
  novel, // 小说
  biography, // 传记
}

// 年龄阶段枚举
enum AgeGroup {
  primary, // 小学
  junior, // 初中
  senior, // 高中
}
