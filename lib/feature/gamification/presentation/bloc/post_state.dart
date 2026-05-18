import '../../data/models/post_model.dart';

abstract class PostState {
  const PostState();
}

class PostInitial extends PostState {
  const PostInitial();
}

class PostLoaded extends PostState {
  final PostModel post;

  const PostLoaded({required this.post});
}
