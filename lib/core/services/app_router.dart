import 'package:flutter/material.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/features/auth/presentation/views/charity_signup_view.dart';
import 'package:lupus_app/features/auth/presentation/views/doctor_signup_view.dart';
import 'package:lupus_app/features/auth/presentation/views/forget_password_view.dart';
import 'package:lupus_app/features/auth/presentation/views/login_view.dart';
import 'package:lupus_app/features/auth/presentation/views/patient_member_signup_view.dart';
import 'package:lupus_app/features/auth/presentation/views/patient_signup_view.dart';
import 'package:lupus_app/features/auth/presentation/views/pharmacy_signup_view.dart';
import 'package:lupus_app/features/auth/presentation/views/users_view.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/views/activities_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/add_donation_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/charity_chat_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/communities_support_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/community_details_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/contribution_details_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/donation_methods_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/financial_support_details_view.dart';
import 'package:lupus_app/features/community_support/presentation/views/medicine_details_view.dart';
import 'package:lupus_app/features/diary/data/models/diary_entry_model.dart';
import 'package:lupus_app/features/diary/presentation/views/add_diary_entry_view.dart';
import 'package:lupus_app/features/diary/presentation/views/diary_view.dart';
import 'package:lupus_app/features/home/presentation/views/all_services_view.dart';
import 'package:lupus_app/features/home/presentation/views/bottom_nav_bar_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_main_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_new_test_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_old_test_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_test_details_view.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/views/add_medication_view.dart';
import 'package:lupus_app/features/medications/presentation/views/medication_details_view.dart';
import 'package:lupus_app/features/medications/presentation/views/my_medications_view.dart';
import 'package:lupus_app/features/settings/presentation/views/settings_view.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/add_therapy_session_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/add_voice_session_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/discussion_chat_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/discussions_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/friend_chat_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/friends_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/group_chat_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/create_content_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/live_session_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/member_profile_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/posts_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/psychological_support_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/volunteer_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/new_post_config.dart';
import 'package:lupus_app/features/religion/presentation/views/listen_and_rest_assured_view.dart';
import 'package:lupus_app/features/religion/presentation/views/religion_view.dart';
import 'package:lupus_app/features/religion/presentation/views/watch_and_reflect_view.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/add_symptom_log_view.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/symptom_doctor_report_view.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/symptom_tracker_view.dart';

class AppRouter {
  static Route generateRoute(RouteSettings settings) {
    // if (settings.name == Routes.bottomNavBar) return MaterialPageRoute(builder: (_) => const BottomNavBarView());

    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginView());

      case Routes.users:
        return MaterialPageRoute(builder: (_) => const UsersView());

      case Routes.forgetPassword:
        return MaterialPageRoute(builder: (_) => const ForgetPasswordView());

      case Routes.bottomNavBar:
        return MaterialPageRoute(builder: (_) => const BottomNavBarView());

      case Routes.patientRegister:
        return MaterialPageRoute(builder: (_) => const PatientSignupView());

      case Routes.doctorRegister:
        return MaterialPageRoute(builder: (_) => const DoctorSignupView());

      case Routes.medicalTest:
        return MaterialPageRoute(builder: (_) => const MedicalMainView());

      case Routes.medicalOldTest:
        return MaterialPageRoute(builder: (_) => const MedicalOldTestView());

      case Routes.medicalNewTest:
        return MaterialPageRoute(builder: (_) => const MedicalNewTestView());

      case Routes.medicalTestDetails:
        final testId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => MedicalTestDetailsView(testId: testId),
        );

      case Routes.myMedications:
        return MaterialPageRoute(builder: (_) => const MyMedicationsView());

      case Routes.addMedication:
        final existing = settings.arguments as MedicationModel?;
        return MaterialPageRoute(
          builder: (_) => AddMedicationView(existingMedication: existing),
        );

      case Routes.myMedicationDetails:
        final medId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => MedicationDetailsView(medicationId: medId),
        );

      case Routes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsView());

      case Routes.allServices:
        return MaterialPageRoute(builder: (_) => const AllServicesView());

      case Routes.diary:
        return MaterialPageRoute(builder: (_) => const DiaryView());
      case Routes.addDiaryEntry:
        final diaryArgs = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => AddDiaryEntryView(
            existing: diaryArgs is DiaryEntryModel ? diaryArgs : null,
          ),
        );
      case Routes.symptomTracker:
        return MaterialPageRoute(builder: (_) => const SymptomTrackerView());

      case Routes.addSymptomLog:
        final args = settings.arguments;
        if (args is SymptomLogModel) {
          return MaterialPageRoute(
            builder: (_) => AddSymptomLogView(existingLog: args),
          );
        }
        if (args is DateTime) {
          return MaterialPageRoute(
            builder: (_) => AddSymptomLogView(initialDate: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const AddSymptomLogView());

      case Routes.symptomDoctorReport:
        return MaterialPageRoute(
          builder: (_) => const SymptomDoctorReportView(),
        );

      case Routes.charityRegister:
        return MaterialPageRoute(builder: (_) => const CharitySignupView());

      case Routes.patientMemberRegister:
        return MaterialPageRoute(builder: (_) => const PatientMemberSignupView());

      case Routes.pharmacyRegister:
        return MaterialPageRoute(builder: (_) => const PharmacySignupView());

      case Routes.psychologicalSupport:
        return MaterialPageRoute(builder: (_) => const PsychologicalSupportView());

      case Routes.posts:
        return MaterialPageRoute(builder: (_) => const PostsView());
      case Routes.createContent:
        final config = settings.arguments as NewPostConfig;
        return MaterialPageRoute(builder: (_) => CreateContentView(config: config));
      case Routes.discussions:
        return MaterialPageRoute(builder: (_) => const DiscussionsView());
      case Routes.friends:
        return MaterialPageRoute(builder: (_) => const FriendsView());
      case Routes.friendChat:
        final member = settings.arguments as SupportMember?;
        return MaterialPageRoute(builder: (_) => FriendChatView(member: member));
      case Routes.groupChat:
        return MaterialPageRoute(builder: (_) => const GroupChatView());
      case Routes.liveSession:
        final session = settings.arguments as ActiveTherapySession?;
        return MaterialPageRoute(
            builder: (_) => LiveSessionView(session: session));
      case Routes.memberProfile:
        final member = settings.arguments as SupportMember;
        return MaterialPageRoute(
            builder: (_) => MemberProfileView(member: member));
      case Routes.discussionChat:
        final discussionId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) => DiscussionChatView(discussionId: discussionId));
      case Routes.volunteer:
        return MaterialPageRoute(builder: (_) => const VolunteerView());
      case Routes.addTherapySession:
        return MaterialPageRoute(builder: (_) => const AddTherapySessionView());
      case Routes.addVoiceSession:
        return MaterialPageRoute(builder: (_) => const AddVoiceSessionView());

      case Routes.religion:
        return MaterialPageRoute(builder: (_) => const ReligionView());
      case Routes.communitySupport:
        return MaterialPageRoute(builder: (_) => const CommunitiesSupportView());

      case Routes.communityDetails:
        final communityId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CommunityDetailsView(communityId: communityId),
        );

      case Routes.activities:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ActivitiesView(
            communityId: args['communityId'] as String,
            initialTabIndex: (args['initialTabIndex'] as int?) ?? 0,
          ),
        );

      case Routes.financialSupportDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => FinancialSupportDetailsView(
            communityId: args['communityId'] as String,
            caseId: args['caseId'] as String,
          ),
        );

      case Routes.donationMethods:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DonationMethodsView(
            communityId: args['communityId'] as String,
            caseId: args['caseId'] as String,
          ),
        );

      case Routes.contributeDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ContributeDetailsView(
            communityId: args['communityId'] as String,
            contribute: args['contribution'] as ContributionItem,
          ),
        );

      case Routes.medicineDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => MedicineDetailsView(
            communityId: args['communityId'] as String,
            medicine: args['medicine'] as MedicalNeedCase,
          ),
        );

      case Routes.addDonation:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => AddDonationView(
            communityId: args['communityId'] as String,
            initialTabIndex: (args['initialTabIndex'] as int?) ?? 1,
          ),
        );

      case Routes.charityChat:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CharityChatView(
            communityId: args['communityId'] as String,
            initialMessage: args['initialMessage'] as String?,
          ),
        );

      case Routes.listenAndRelax:
        final listenAndRest = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => ListenAndRelaxView(listenAndRest));

      case Routes.watchAndReflect:
        final watchAndReflect = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => WatchAndReflectView(watchAndReflect));
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text("No Route Found"))),
        );
    }
  }
}
