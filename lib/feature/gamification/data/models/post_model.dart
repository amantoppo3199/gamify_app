class CommentModel {
  final String id;
  final String text;

  const CommentModel({required this.id, required this.text});

  CommentModel copyWith({String? id, String? text}) {
    return CommentModel(
      id: id ?? this.id,
      text: text ?? this.text,
    );
  }

  Map<String, dynamic> toMap(String postId) {
    return {
      'id': id,
      'post_id': postId,
      'text': text,
    };
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'] as String,
      text: map['text'] as String,
    );
  }
}

class PostModel {
  final String id;
  final String imageUrl;
  final int likesCount;
  final bool isLiked;
  final List<CommentModel> comments;

  const PostModel({
    required this.id,
    required this.imageUrl,
    this.likesCount = 0,
    this.isLiked = false,
    this.comments = const [],
  });

  PostModel copyWith({
    String? id,
    String? imageUrl,
    int? likesCount,
    bool? isLiked,
    List<CommentModel>? comments,
  }) {
    return PostModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'image_url': imageUrl,
      'likes_count': likesCount,
      'is_liked': isLiked ? 1 : 0,
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map, List<CommentModel> comments) {
    return PostModel(
      id: map['id'] as String,
      imageUrl: map['image_url'] as String,
      likesCount: map['likes_count'] as int,
      isLiked: (map['is_liked'] as int) == 1,
      comments: comments,
    );
  }
}
