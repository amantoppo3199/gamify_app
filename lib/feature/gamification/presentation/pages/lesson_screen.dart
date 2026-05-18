import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/data_sources/local/gamification_local_data_source.dart';
import '../../data/data_sources/local/xp_local_data_source.dart';
import '../../data/repositories/gamification_repository_impl.dart';
import '../../data/repositories/xp_tracking_impl.dart';
import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import '../bloc/post_state.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localDataSource = GamificationLocalDataSourceImpl();
    final repository = GamificationRepositoryImpl(localDataSource: localDataSource);

    final xpLocalDataSource = XpLocalDataSourceImpl();
    final xpTracking = XpTrackingImpl(xpLocalDataSource: xpLocalDataSource);

    return BlocProvider(
      create: (context) => PostBloc(
        repository: repository,
        xpTracking: xpTracking,
      )..add(const LoadPostEvent()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Lesson Post')),
        body: const LessonView(),
      ),
    );
  }
}


class LessonView extends StatefulWidget {
  const LessonView({Key? key}) : super(key: key);

  @override
  State<LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<LessonView> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostBloc, PostState>(
      builder: (context, state) {
        if (state is PostInitial) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is PostLoaded) {
          final post = state.post;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Post Image
                Image.network(
                  post.imageUrl,
                  fit: BoxFit.cover,
                  height: 300,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 300,
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),

                // Actions (Like & Comment stats)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          post.isLiked ? Icons.favorite : Icons.favorite_border,
                          color: post.isLiked ? Colors.red : null,
                          size: 28,
                        ),
                        onPressed: () {
                          context.read<PostBloc>().add(const ToggleLikeEvent());
                        },
                      ),
                      Text(
                        '${post.likesCount} likes',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 24),
                      const Icon(Icons.comment_outlined, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        '${post.comments.length} comments',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Comments list
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: post.comments.map((comment) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.person,
                              size: 20,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                comment.text,
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Add Comment TextField
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 12.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.blueAccent,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white),
                          onPressed: () {
                            if (_commentController.text.trim().isNotEmpty) {
                              context.read<PostBloc>().add(
                                AddCommentEvent(_commentController.text.trim()),
                              );
                              _commentController.clear();
                              FocusScope.of(
                                context,
                              ).unfocus(); // Dismiss keyboard
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }
}
