abstract class XpRules {
  final String taskName;
  final int xpReward;

  const XpRules({required this.taskName, required this.xpReward});
}

class LessonLearnt extends XpRules {
  const LessonLearnt() : super(taskName: 'lesson_learnt', xpReward: 100);
}

class DailyLogin extends XpRules {
  const DailyLogin() : super(taskName: 'daily_login', xpReward: 20);
}

class QuizCompleted extends XpRules {
  const QuizCompleted() : super(taskName: 'quiz_completed', xpReward: 50);
}

class ProfileCompleted extends XpRules {
  const ProfileCompleted()
    : super(taskName: 'profile_completed', xpReward: 200);
}

class StreakMilestone extends XpRules {
  const StreakMilestone() : super(taskName: 'streak_milestone', xpReward: 500);
}

class PostLikeCompleted extends XpRules {
  const PostLikeCompleted() : super(taskName: 'post_liked', xpReward: 500);
}

class PostCommented extends XpRules {
  const PostCommented() : super(taskName: 'post_commented', xpReward: 500);
}

class GamificationRuleEngine {
  static const List<XpRules> _availableRules = [
    LessonLearnt(),
    DailyLogin(),
    QuizCompleted(),
    ProfileCompleted(),
    StreakMilestone(),
    PostLikeCompleted(),
    PostCommented(),
  ];

  /// Returns the XP amount for a given task.
  /// Returns 0 if the task is not found in the rules.
  static int getXpForTask(String taskName) {
    for (var rule in _availableRules) {
      if (rule.taskName == taskName) {
        return rule.xpReward;
      }
    }
    return 0; // Default if not found
  }
}
