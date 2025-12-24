class LearningStatus {
  final int? id;
  final int articleId;
  final LearningState state;
  final bool isMemorized;
  final int reviewCount;
  final DateTime lastStudyTime;
  final DateTime nextReviewTime;
  final double masteryLevel;

  LearningStatus({
    this.id,
    required this.articleId,
    required this.state,
    required this.isMemorized,
    required this.reviewCount,
    required this.lastStudyTime,
    required this.nextReviewTime,
    required this.masteryLevel,
  });

  // 从Map转换为LearningStatus对象
  factory LearningStatus.fromMap(Map<String, dynamic> map) {
    return LearningStatus(
      id: map['id'] as int?,
      articleId: map['article_id'],
      state: LearningState.values[map['state']],
      isMemorized: map['is_memorized'] == 1,
      reviewCount: map['review_count'],
      lastStudyTime: DateTime.fromMillisecondsSinceEpoch(
        map['last_study_time'],
      ),
      nextReviewTime: DateTime.fromMillisecondsSinceEpoch(
        map['next_review_time'],
      ),
      masteryLevel: map['mastery_level'] is int
          ? (map['mastery_level'] as int).toDouble()
          : map['mastery_level'],
    );
  }

  // 从LearningStatus对象转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'article_id': articleId,
      'state': state.index,
      'is_memorized': isMemorized ? 1 : 0,
      'review_count': reviewCount,
      'last_study_time': lastStudyTime.millisecondsSinceEpoch,
      'next_review_time': nextReviewTime.millisecondsSinceEpoch,
      'mastery_level': masteryLevel,
    };
  }

  // 创建一个新的LearningStatus对象，用于初始状态
  factory LearningStatus.initial(int articleId) {
    final now = DateTime.now();
    return LearningStatus(
      articleId: articleId,
      state: LearningState.notStarted,
      isMemorized: false,
      reviewCount: 0,
      lastStudyTime: now,
      nextReviewTime: now,
      masteryLevel: 0.0,
    );
  }
}

// 学习状态枚举
enum LearningState {
  notStarted, // 未学习
  inProgress, // 学习中
  completed, // 已学习
}
