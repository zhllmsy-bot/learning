import 'package:intl/intl.dart';
import '../models/learning_status.dart';

class Ebbinghaus {
  // 艾宾浩斯复习间隔（天）
  static const List<int> _reviewIntervals = [1, 2, 4, 7, 15, 30];

  // 根据学习状态计算下次复习时间
  static DateTime calculateNextReviewTime(LearningStatus status) {
    final now = DateTime.now();
    final reviewCount = status.reviewCount;

    // 根据复习次数确定复习间隔
    int intervalDays;
    if (reviewCount < _reviewIntervals.length) {
      intervalDays = _reviewIntervals[reviewCount];
    } else {
      // 超过最大复习次数后，保持30天的复习间隔
      intervalDays = _reviewIntervals.last;
    }

    // 计算下次复习时间
    return now.add(Duration(days: intervalDays));
  }

  // 更新学习状态
  static LearningStatus updateLearningStatus(
    LearningStatus status,
    bool isMemorized,
    bool isReviewed,
  ) {
    final now = DateTime.now();
    int reviewCount = status.reviewCount;
    double masteryLevel = status.masteryLevel;
    LearningState newState = status.state;

    // 更新复习次数
    if (isReviewed) {
      reviewCount++;
    }

    // 更新掌握程度
    if (isMemorized) {
      masteryLevel = (masteryLevel + 0.2).clamp(0.0, 1.0);
      newState = LearningState.completed;
    } else if (isReviewed) {
      masteryLevel = (masteryLevel + 0.1).clamp(0.0, 1.0);
      newState = LearningState.inProgress;
    } else {
      masteryLevel = (masteryLevel - 0.1).clamp(0.0, 1.0);
      newState = LearningState.inProgress;
    }

    // 计算下次复习时间
    final nextReviewTime = calculateNextReviewTime(
      status.copyWith(reviewCount: reviewCount),
    );

    // 创建新的学习状态
    return LearningStatus(
      id: status.id,
      articleId: status.articleId,
      state: newState,
      isMemorized: isMemorized || status.isMemorized,
      reviewCount: reviewCount,
      lastStudyTime: now,
      nextReviewTime: nextReviewTime,
      masteryLevel: masteryLevel,
    );
  }

  // 检查是否需要复习
  static bool isNeedReview(LearningStatus status) {
    final now = DateTime.now();
    return now.isAfter(status.nextReviewTime);
  }

  // 格式化日期时间
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }

  // 获取复习状态文本
  static String getReviewStatusText(LearningStatus status) {
    if (status.isMemorized) {
      return '已背诵';
    }

    final now = DateTime.now();
    if (now.isAfter(status.nextReviewTime)) {
      return '需要复习';
    }

    final difference = status.nextReviewTime.difference(now);
    if (difference.inDays > 0) {
      return '${difference.inDays}天后复习';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}小时后复习';
    } else {
      return '${difference.inMinutes}分钟后复习';
    }
  }

  // 获取学习状态文本
  static String getLearningStateText(LearningState state) {
    switch (state) {
      case LearningState.notStarted:
        return '未学习';
      case LearningState.inProgress:
        return '学习中';
      case LearningState.completed:
        return '已学习';
    }
  }

  // 获取掌握程度文本
  static String getMasteryLevelText(double masteryLevel) {
    if (masteryLevel >= 0.9) {
      return '完全掌握';
    } else if (masteryLevel >= 0.7) {
      return '熟练掌握';
    } else if (masteryLevel >= 0.5) {
      return '基本掌握';
    } else if (masteryLevel >= 0.3) {
      return '初步掌握';
    } else {
      return '未掌握';
    }
  }
}

// 扩展LearningStatus类，添加copyWith方法
extension LearningStatusCopyWith on LearningStatus {
  LearningStatus copyWith({
    int? id,
    int? articleId,
    LearningState? state,
    bool? isMemorized,
    int? reviewCount,
    DateTime? lastStudyTime,
    DateTime? nextReviewTime,
    double? masteryLevel,
  }) {
    return LearningStatus(
      id: id ?? this.id,
      articleId: articleId ?? this.articleId,
      state: state ?? this.state,
      isMemorized: isMemorized ?? this.isMemorized,
      reviewCount: reviewCount ?? this.reviewCount,
      lastStudyTime: lastStudyTime ?? this.lastStudyTime,
      nextReviewTime: nextReviewTime ?? this.nextReviewTime,
      masteryLevel: masteryLevel ?? this.masteryLevel,
    );
  }
}
