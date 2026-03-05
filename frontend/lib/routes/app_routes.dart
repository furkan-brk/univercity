abstract class Routes {
  static const welcome = '/welcome';
  static const emailAuth = '/email-auth';
  static const otp = '/otp';
  static const universityLink = '/university-link';
  static const nav = '/nav';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const userProfile = '/user-profile';
  static const blog = '/blog';
  static const createPost = '/create-post';
  static const postDetail = '/post-detail';
  static const comments = '/comments';
  static const chat = '/chat';
  static const chatDetail = '/chat-detail';
  static const clubs = '/clubs';
  static const clubDetail = '/club-detail';
  static const events = '/events';
  static const eventDetail = '/event-detail';
}

// Convenience alias — Dart doesn't inherit static members,
// so we redeclare them here explicitly.
abstract class AppRoutes {
  static const welcome = Routes.welcome;
  static const emailAuth = Routes.emailAuth;
  static const otp = Routes.otp;
  static const universityLink = Routes.universityLink;
  static const nav = Routes.nav;
  static const profile = Routes.profile;
  static const editProfile = Routes.editProfile;
  static const userProfile = Routes.userProfile;
  static const blog = Routes.blog;
  static const createPost = Routes.createPost;
  static const postDetail = Routes.postDetail;
  static const comments = Routes.comments;
  static const chat = Routes.chat;
  static const chatDetail = Routes.chatDetail;
  static const clubs = Routes.clubs;
  static const clubDetail = Routes.clubDetail;
  static const events = Routes.events;
  static const eventDetail = Routes.eventDetail;
}
