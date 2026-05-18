import 'package:flutter_bloc/flutter_bloc.dart';
import 'post_event.dart';
import 'post_state.dart';
import '../../data/models/post_model.dart';
import '../../data/repositories/xp_tracking_impl.dart';
import '../../domain/gamification_rules.dart';
import '../../domain/repositories/gamification_repository.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final GamificationRepository repository;
  final XpTrackingRepository xpTracking;

  PostBloc({required this.repository, required this.xpTracking})
    : super(const PostInitial()) {
    on<LoadPostEvent>(_onLoadPost);
    on<ToggleLikeEvent>(_onToggleLike);
    on<AddCommentEvent>(_onAddComment);
  }

  Future<void> _onLoadPost(LoadPostEvent event, Emitter<PostState> emit) async {
    // Attempt to load from local SQLite DB first
    PostModel? post = await repository.getPost('1');

    // If not found in DB, initialize with mock data and save it
    if (post == null) {
      post = const PostModel(
        id: '1',
        imageUrl: 'https://picsum.photos/400/300',
        likesCount: 120,
        isLiked: false,
        comments: [CommentModel(id: 'c1', text: 'Great lesson!')],
      );
      await repository.likedPost(post); // Save initial state
    }
    emit(PostLoaded(post: post));
  }

  Future<void> _onToggleLike(
    ToggleLikeEvent event,
    Emitter<PostState> emit,
  ) async {
    final currentState = state;
    if (currentState is PostLoaded) {
      final post = currentState.post;
      final newIsLiked = !post.isLiked;
      final newLikesCount = newIsLiked
          ? post.likesCount + 1
          : post.likesCount - 1;

      final updatedPost = post.copyWith(
        isLiked: newIsLiked,
        likesCount: newLikesCount,
      );

      // Save to database
      await repository.likedPost(updatedPost);

      if (newIsLiked) {
        final alreadyEarned = await xpTracking.hasEarnedXp('post_liked', post.id);
        if (alreadyEarned) {
          print('[XP] Skipped: post_liked XP already earned for post ${post.id}');
        } else {
          final xp = GamificationRuleEngine.getXpForTask('post_liked');
          print('Gamification rule triggered! Task: post_liked, XP Earned: $xp');
          await xpTracking.updateXp(const PostLikeCompleted(), post.id);
        }
      }

      emit(PostLoaded(post: updatedPost));
    }
  }

  Future<void> _onAddComment(
    AddCommentEvent event,
    Emitter<PostState> emit,
  ) async {
    final currentState = state;
    if (currentState is PostLoaded && event.text.isNotEmpty) {
      final post = currentState.post;
      final newComment = CommentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: event.text,
      );

      final updatedPost = post.copyWith(
        comments: List.from(post.comments)..add(newComment),
      );

      // Save to database
      await repository.commentedOnPost(updatedPost);

      final alreadyEarned = await xpTracking.hasEarnedXp('post_commented', post.id);
      if (alreadyEarned) {
        print('[XP] Skipped: post_commented XP already earned for post ${post.id}');
      } else {
        final xp = GamificationRuleEngine.getXpForTask('post_commented');
        print(
          'Gamification rule triggered! Task: post_commented, XP Earned: $xp',
        );
        await xpTracking.updateXp(const PostCommented(), post.id);
      }

      emit(PostLoaded(post: updatedPost));
    }
  }
}
