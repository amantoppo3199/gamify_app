import '../../domain/repositories/gamification_repository.dart';
import '../data_sources/local/gamification_local_data_source.dart';
import '../models/post_model.dart';

class GamificationRepositoryImpl implements GamificationRepository {
  final GamificationLocalDataSource localDataSource;

  GamificationRepositoryImpl({required this.localDataSource});

  @override
  Future<void> likedPost(PostModel post) async {
    // update local DB first
    // update remote DB
    await localDataSource.savePost(post);
  }

  @override
  Future<void> commentedOnPost(PostModel post) async {
    await localDataSource.savePost(post);
  }

  @override
  Future<PostModel?> getPost(String id) async {
    return await localDataSource.getPost(id);
  }
}
