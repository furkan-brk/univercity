import 'package:get/get.dart';
import 'package:unipp/features/auth/bindings/auth_binding.dart';
import 'package:unipp/features/auth/screens/email_auth_screen.dart';
import 'package:unipp/features/auth/screens/otp_screen.dart';
import 'package:unipp/features/auth/screens/university_link_screen.dart';
import 'package:unipp/features/auth/screens/welcome_screen.dart';
import 'package:unipp/features/blog/screens/blog_home_screen.dart';
import 'package:unipp/features/chat/screens/chat_detail_screen.dart';
import 'package:unipp/features/chat/screens/chat_home_screen.dart';
import 'package:unipp/features/clubs/screens/club_detail_screen.dart';
import 'package:unipp/features/clubs/screens/clubs_screen.dart';
import 'package:unipp/features/clubs/screens/create_club_screen.dart';
import 'package:unipp/features/comments/screens/comments_screen.dart';
import 'package:unipp/features/create/screens/create_screen.dart';
import 'package:unipp/features/events/screens/create_event_screen.dart';
import 'package:unipp/features/events/screens/event_detail_screen.dart';
import 'package:unipp/features/events/screens/events_screen.dart';
import 'package:unipp/features/feed/screens/post_detail_screen.dart';
import 'package:unipp/features/gamification/screens/badges_screen.dart';
import 'package:unipp/features/gamification/screens/leaderboard_screen.dart';
import 'package:unipp/features/profile/screens/edit_profile_screen.dart';
import 'package:unipp/features/profile/screens/profile_screen.dart';
import 'package:unipp/features/profile/screens/user_profile_screen.dart';
import 'package:unipp/features/blog/screens/blog_view_screen.dart';
import 'package:unipp/features/chat/screens/calls_screen.dart';
import 'package:unipp/features/chat/screens/new_message_screen.dart';
import 'package:unipp/features/create/screens/location_picker_screen.dart';
import 'package:unipp/features/settings/screens/settings_screen.dart';
import 'package:unipp/features/story/screens/story_screen.dart';
import 'package:unipp/features/story/screens/create_story_screen.dart';
import 'package:unipp/features/blog/screens/blog_editor_screen.dart';
import 'package:unipp/features/explore/screens/university_detail_screen.dart';
import 'package:unipp/features/settings/widgets/help_center_screen.dart';
import 'package:unipp/nav.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = Routes.welcome;

  static final routes = [
    GetPage(
      name: Routes.welcome,
      page: () => const Welcome(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.emailAuth,
      page: () => const EmailAuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.otp,
      page: () => const OtpScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.universityLink,
      page: () => const UniversityLinkScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.nav,
      page: () => const Nav(),
    ),
    GetPage(
      name: Routes.profile,
      page: () => const Profile(),
    ),
    GetPage(
      name: Routes.editProfile,
      page: () => const EditProfile(),
    ),
    GetPage(
      name: Routes.userProfile,
      page: () => const UserProfileScreen(),
    ),
    GetPage(
      name: Routes.blog,
      page: () => const BlogHome(),
    ),
    GetPage(
      name: Routes.createPost,
      page: () => const Create(),
    ),
    GetPage(
      name: Routes.postDetail,
      page: () => const PostDetailScreen(),
    ),
    GetPage(
      name: Routes.comments,
      page: () => CommentsPage(postId: Get.arguments is String ? Get.arguments as String : ''),
    ),
    GetPage(
      name: Routes.chat,
      page: () => const ChatHome(),
    ),
    GetPage(
      name: Routes.chatDetail,
      page: () => const ChatDetailScreen(),
    ),
    GetPage(
      name: Routes.clubs,
      page: () => const ClubsScreen(),
    ),
    GetPage(
      name: Routes.clubDetail,
      page: () => const ClubDetailScreen(),
    ),
    GetPage(
      name: Routes.createClub,
      page: () => const CreateClubScreen(),
    ),
    GetPage(
      name: Routes.events,
      page: () => const EventsScreen(),
    ),
    GetPage(
      name: Routes.eventDetail,
      page: () => const EventDetailScreen(),
    ),
    GetPage(
      name: Routes.createEvent,
      page: () => const CreateEventScreen(),
    ),
    GetPage(
      name: Routes.leaderboard,
      page: () => const LeaderboardScreen(),
    ),
    GetPage(
      name: Routes.badges,
      page: () => const BadgesScreen(),
    ),
    GetPage(
      name: Routes.settings,
      page: () => const AppSettings(),
    ),
    GetPage(
      name: Routes.story,
      page: () => const StoryPageView(),
    ),
    GetPage(
      name: Routes.createStory,
      page: () => const CreateStoryScreen(),
    ),
    GetPage(
      name: Routes.blogView,
      page: () => const BlogViewScreen(),
    ),
    GetPage(
      name: Routes.blogEditor,
      page: () => const BlogEditorScreen(),
    ),
    GetPage(
      name: Routes.newMessage,
      page: () => const NewMessageChat(),
    ),
    GetPage(
      name: Routes.calls,
      page: () => const CallsChat(),
    ),
    GetPage(
      name: Routes.locationPicker,
      page: () => const LocationPickerScreen(),
    ),
    GetPage(
      name: Routes.helpCenter,
      page: () => const HelpCenterScreen(),
    ),
    GetPage(
      name: Routes.universityDetail,
      page: () => const UniversityDetailScreen(),
    ),
  ];
}
