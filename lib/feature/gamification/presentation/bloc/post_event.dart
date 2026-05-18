abstract class PostEvent {
  const PostEvent();
}

class LoadPostEvent extends PostEvent {
  const LoadPostEvent();
}

class ToggleLikeEvent extends PostEvent {
  const ToggleLikeEvent();
}

class AddCommentEvent extends PostEvent {
  final String text;

  const AddCommentEvent(this.text);
}
