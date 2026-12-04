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
import 'package:lupus_app/features/awareness/data/models/drug_info_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/awareness_article_details_view.dart';
import 'package:lupus_app/features/awareness/presentation/views/awareness_drug_details_view.dart';
import 'package:lupus_app/features/awareness/presentation/views/awareness_symptom_details_view.dart';
import 'package:lupus_app/features/awareness/presentation/views/awareness_view.dart';
import 'package:lupus_app/features/care_store/presentation/views/care_product_details_view.dart';
import 'package:lupus_app/features/care_store/presentation/views/care_store_view.dart';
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
import 'package:lupus_app/features/doctors/presentation/views/doctor_details_view.dart';
import 'package:lupus_app/features/doctors/presentation/views/doctors_view.dart';
import 'package:lupus_app/features/home/presentation/views/all_services_view.dart';
import 'package:lupus_app/features/home/presentation/views/role_home_view.dart';
import 'package:lupus_app/features/labs/presentation/views/lab_details_view.dart';
import 'package:lupus_app/features/labs/presentation/views/labs_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_main_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_new_test_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_old_test_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_test_details_view.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/views/add_medication_view.dart';
import 'package:lupus_app/features/medications/presentation/views/medication_details_view.dart';
import 'package:lupus_app/features/medications/presentation/views/my_medications_view.dart';
import 'package:lupus_app/features/nutrition/data/models/nutrition_models.dart';
import 'package:lupus_app/features/nutrition/presentation/views/healthy_dessert_details_view.dart';
import 'package:lupus_app/features/nutrition/presentation/views/nutrition_view.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/pharmacies_view.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/pharmacy_chat_view.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/pharmacy_details_view.dart';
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
import 'package:lupus_app/features/religion/presentation/views/adhkar_category_view.dart';
import 'package:lupus_app/features/religion/presentation/views/floating_tasbih_view.dart';
import 'package:lupus_app/features/religion/presentation/views/hijri_events_view.dart';
import 'package:lupus_app/features/religion/presentation/views/listen_and_rest_assured_view.dart';
import 'package:lupus_app/features/religion/presentation/views/religion_view.dart';
import 'package:lupus_app/features/religion/presentation/views/scholar_talks_all_view.dart';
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
        return MaterialPageRoute(builder: (_) => const RoleHomeView());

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

      case Routes.pharmacies:
        return MaterialPageRoute(builder: (_) => const PharmaciesView());

      case Routes.pharmacyDetails:
        final pharmacyId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => PharmacyDetailsView(pharmacyId: pharmacyId),
        );

      case Routes.pharmacyChat:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PharmacyChatView(
            pharmacyId: args['pharmacyId'] as String,
            initialMedicine: args['medicine'] as PharmacyMedicineModel?,
          ),
        );

      case Routes.doctors:
        return MaterialPageRoute(builder: (_) => const DoctorsView());

      case Routes.doctorDetails:
        final doctorId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => DoctorDetailsView(doctorId: doctorId),
        );

      case Routes.awareness:
        final tabIndex =
            settings.arguments is int ? settings.arguments as int : 0;
        return MaterialPageRoute(
          builder: (_) => AwarenessView(initialTabIndex: tabIndex),
        );

      case Routes.awarenessSymptomDetails:
        final symptomId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => AwarenessSymptomDetailsView(symptomId: symptomId),
        );

      case Routes.awarenessArticleDetails:
        final articleId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => AwarenessArticleDetailsView(articleId: articleId),
        );

      case Routes.awarenessDrugDetails:
        final drug = settings.arguments as DrugInfoModel;
        return MaterialPageRoute(
          builder: (_) => AwarenessDrugDetailsView(drug: drug),
        );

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

      case Routes.adhkarCategory:
        final categoryId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => AdhkarCategoryView(categoryId: categoryId),
        );

      case Routes.floatingTasbih:
        return MaterialPageRoute(builder: (_) => const FloatingTasbihView());

      case Routes.hijriEvents:
        return MaterialPageRoute(builder: (_) => const HijriEventsView());

      case Routes.scholarTalksAll:
        return MaterialPageRoute(builder: (_) => const ScholarTalksAllView());

      case Routes.nutrition:
        return MaterialPageRoute(builder: (_) => const NutritionView());

      case Routes.healthyDessertDetails:
        final recipe = settings.arguments as HealthyDessertModel;
        return MaterialPageRoute(
          builder: (_) => HealthyDessertDetailsView(recipe: recipe),
        );

      case Routes.labs:
        return MaterialPageRoute(builder: (_) => const LabsView());

      case Routes.labDetails:
        final labId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => LabDetailsView(labId: labId),
        );

      case Routes.careStore:
        return MaterialPageRoute(builder: (_) => const CareStoreView());

      case Routes.careProductDetails:
        final productId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CareProductDetailsView(productId: productId),
        );
      case Routes.communitySupport:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => CommunitiesSupportView(
            initialMainTab: (args?['initialMainTab'] as int?) ?? 0,
            initialDonationsSubTab:
                (args?['initialDonationsSubTab'] as int?) ?? 0,
          ),
        );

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
        final contribute = settings.arguments as ContributionItem;
        return MaterialPageRoute(
          builder: (_) => ContributeDetailsView(
            contribute: contribute,
          ),
        );

      case Routes.medicineDetails:
        final medicine = settings.arguments as MedicalNeedCase;
        return MaterialPageRoute(
          builder: (_) => MedicineDetailsView(
            medicine: medicine,
          ),
        );

      case Routes.addDonation:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddDonationView(
            communityId: args?['communityId'] as String?,
            isCharityContext: (args?['isCharityContext'] as bool?) ?? false,
            initialSubTab: (args?['initialSubTab'] as int?) ?? 0,
          ),
        );

      case Routes.charityChat:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CharityChatView(
            threadId: (args['threadId'] ?? args['communityId']) as String,
            peerName: (args['peerName'] as String?) ?? 'جمعية دعم أمراض المناعة الذاتية',
            peerAvatar:
                (args['peerAvatar'] as String?) ?? 'assets/images/chat6.png',
            peerSubtitle: args['peerSubtitle'] as String?,
            isCharityChat: (args['isCharityChat'] as bool?) ?? true,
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
