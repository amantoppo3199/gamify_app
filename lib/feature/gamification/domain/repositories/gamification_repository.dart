import 'package:gamify_app/feature/gamification/data/models/post_model.dart';

abstract class GamificationRepository {
  // Future<void> processEvent(GamificationRuleEngine event);
  Future<void> likedPost(PostModel post);
  Future<void> commentedOnPost(PostModel post);
  Future<PostModel?> getPost(String id);
}
