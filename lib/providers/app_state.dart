import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_result.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../services/secure_storage_service.dart';

class AppState extends ChangeNotifier {
  // --- Theme Mode ---
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _savePrefs();
    notifyListeners();
  }

  // --- Language State (English / Amharic) ---
  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;

  void setLanguage(AppLanguage lang) {
    _language = lang;
    _savePrefs();
    notifyListeners();
  }

  String t(String key) {
    final isAmharic = _language == AppLanguage.amharic;
    final dict = isAmharic ? _amharicDict : _englishDict;
    return dict[key] ?? key;
  }

  String translate(String en, String am) {
    return _language == AppLanguage.amharic ? am : en;
  }

  static const Map<String, String> _englishDict = {
    'welcome_title': 'Welcome to Brightside',
    'welcome_sub': 'Nurturing your child’s developmental journey through dedicated therapy and care.',
    'get_started': 'Get Started',
    'choose_lang': 'Choose Your Language',
    'choose_lang_sub': 'Select your preferred language to continue.',
    'continue_btn': 'Continue to App',
    'session_notes': 'Session Notes',
    'session_notes_sub': 'Clinical observations & home practice guidance',
    'student_progress': 'Student Progress',
    'student_progress_sub': 'Developmental metrics & skill mastery',
    'student_detail': 'Student Profile & Dossier',
    'student_detail_sub': 'Clinical diagnosis, precautions & sensory profile',
    'registration_info': 'Registration Info',
    'registration_info_sub': 'Official enrollment, care team & clinic policies',
    'home_practice': 'What You Can Practice At Home',
    'what_worked_on': 'What We Worked On',
    'how_responded': 'How Your Child Responded',
    'skills_targets': 'Skills & Progress Targets',
    'next_focus': 'What We\'ll Focus On Next',
    'ask_question': 'Ask a Question / Send Note',
    'overall_progress': 'Overall Progress',
    'making_good_progress': 'Making good progress',
    'steady_progress': 'Steady progress',
    'needs_support': 'Needs extra support',
    'speech': 'Speech Therapy',
    'behavioral': 'Behavioral Therapy (ABA)',
    'academic': 'Academic & Cognitive',
    'maintenance': 'Occupational Therapy',
    'completed': 'Completed',
    'in_progress': 'In Progress',
    'next_session': 'Next Session',
    'privacy_avatar': 'Privacy Avatar',
    'child_tag': 'Linked Child',
    'nav_home': 'Home',
    'nav_notes': 'Notes',
    'nav_progress': 'Progress',
    'nav_student': 'Student',
    'nav_schedule': 'Schedule',
    'nav_settings': 'Settings',

    // Therapist Portal translations
    'therapist_portal': 'Therapist Portal',
    'parent_portal': 'Parent Portal',
    'switch_to_therapist': 'Switch to Therapist View',
    'switch_to_parent': 'Switch to Parent View',
    'therapist_workload': 'Workload Summary',
    'today_sessions': 'Today\'s Sessions',
    'completed_sessions': 'Completed',
    'upcoming_sessions': 'Upcoming',
    'pending_reports': 'Pending Reports',
    'nav_agenda': 'Agenda',
    'nav_students': 'Students',
    'nav_rapid_notes': 'Clinical Notes',
    'nav_care_plans': 'Care Plans',
    'start_prep': 'Session Prep',
    'rapid_builder': 'Rapid Builder',
    'award_badge': 'Award Badge',
    'weekly_award': 'Weekly Progress Award',
    'postpone_cancel': 'Postpone / Cancel',
    'clinical_view': 'Clinical View',
    'family_view': 'Family View',
  };

  static const Map<String, String> _amharicDict = {
    'welcome_title': 'እንኳን ወደ ብራይትሳይድ በደህና መጡ',
    'welcome_sub': 'የልጅዎን እድገት በተሟላ ቴራፒ እና እንክብካቤ አብረን እናሳድጋለን።',
    'get_started': 'ይጀምሩ',
    'choose_lang': 'ቋንቋዎን ይምረጡ',
    'choose_lang_sub': 'ለመቀጠል የሚመርጡትን ቋንቋ ይምረጡ።',
    'continue_btn': 'ወደ መተግበሪያው ይቀጥሉ',
    'session_notes': 'የክፍለ ጊዜ ማስታወሻዎች',
    'session_notes_sub': 'ክሊኒካዊ ምልከታዎች እና የቤት ውስጥ ልምምድ መመሪያዎች',
    'student_progress': 'የተማሪው እድገት',
    'student_progress_sub': 'የዕድገት ደረጃዎች እና የክህሎት ውጤቶች',
    'student_detail': 'የተማሪው ሙሉ መረጃ',
    'student_detail_sub': 'ክሊኒካዊ ምርመራ፣ ጥንቃቄዎች እና የስሜት ህዋሳት ባህሪ',
    'registration_info': 'የምዝገባ መረጃ',
    'registration_info_sub': 'የተማሪ ምዝገባ፣ የህክምና ቡድን እና ስምምነቶች',
    'home_practice': 'በቤት ውስጥ ሊተገበሩ የሚችሉ ልምምዶች',
    'what_worked_on': 'የሰራንባቸው ተግባራት',
    'how_responded': 'የልጁ ምላሽ እና ተሳትፎ',
    'skills_targets': 'የክህሎት እና የእድገት ግቦች',
    'next_focus': 'የቀጣይ ክፍለ ጊዜ ትኩረት',
    'ask_question': 'ጥያቄ ይጠይቁ / ማስታወሻ ይላኩ',
    'overall_progress': 'አጠቃላይ እድገት',
    'making_good_progress': 'ጥሩ እድገት እያሳየ ነው',
    'steady_progress': 'የተረጋጋ እድገት',
    'needs_support': 'ተጨማሪ ድጋፍ ያስፈልገዋል',
    'speech': 'የንግግር ቴራፒ (Speech)',
    'behavioral': 'የባህሪ ቴራፒ (ABA)',
    'academic': 'የትምህርት ቴራፒ (Academic)',
    'maintenance': 'የሙያ ቴራፒ (Occupational)',
    'completed': 'ተጠናቋል',
    'in_progress': 'በሂደት ላይ',
    'next_session': 'ቀጣይ ቀጠሮ',
    'privacy_avatar': 'የግል አምሳያ',
    'child_tag': 'የእርስዎ ልጅ',
    'nav_home': 'መነሻ',
    'nav_notes': 'ማስታወሻዎች',
    'nav_progress': 'እድገት',
    'nav_student': 'ተማሪ',
    'nav_schedule': 'መርሐግብር',
    'nav_settings': 'ቅንብሮች',

    // Therapist Portal translations in Amharic
    'therapist_portal': 'የቴራፒስት ፖርታል',
    'parent_portal': 'የወላጅ ፖርታል',
    'switch_to_therapist': 'ወደ ቴራፒስት እይታ ቀይር',
    'switch_to_parent': 'ወደ ወላጅ እይታ ቀይር',
    'therapist_workload': 'የስራ ጫና ማጠቃለያ',
    'today_sessions': 'የዛሬ ቀጠሮዎች',
    'completed_sessions': 'የተጠናቀቁ',
    'upcoming_sessions': 'ቀጣይ ቀጠሮዎች',
    'pending_reports': 'ያልተጠናቀቁ ሪፖርቶች',
    'nav_agenda': 'አጀንዳ',
    'nav_students': 'ተማሪዎች',
    'nav_rapid_notes': 'ክሊኒካዊ ማስታወሻዎች',
    'nav_care_plans': 'የእንክብካቤ እቅዶች',
    'start_prep': 'ቅድመ ዝግጅት',
    'rapid_builder': 'ፈጣን ጽሁፍ',
    'award_badge': 'ባጅ ሸልም',
    'weekly_award': 'የሳምንቱ የእድገት ሽልማት',
    'postpone_cancel': 'አስተላልፍ / ሰርዝ',
    'clinical_view': 'ክሊኒካዊ እይታ',
    'family_view': 'የቤተሰብ እይታ',
  };

  // --- Current Role & Role Switching ---
  UserRole _currentRole = UserRole.parent;
  UserRole get currentRole => _currentRole;

  void setRole(UserRole role) {
    if (_currentRole != role) {
      _currentRole = role;
      notifyListeners();
    }
  }

  void toggleRole() {
    _currentRole = _currentRole == UserRole.parent ? UserRole.therapist : UserRole.parent;
    notifyListeners();
  }

  // --- Avatars (Privacy Compliant) ---
  final List<StudentAvatar> _availableAvatars = const [
    StudentAvatar(id: 'av_1', label: 'Male 01', code: 'M1', badgeColor: Color(0xFF64748B)),
    StudentAvatar(id: 'av_2', label: 'Male 02', code: 'M2', badgeColor: Color(0xFF475569)),
    StudentAvatar(id: 'av_3', label: 'Male 03', code: 'M3', badgeColor: Color(0xFF334155)),
    StudentAvatar(id: 'av_4', label: 'Female 01', code: 'F1', badgeColor: Color(0xFF0F766E)),
    StudentAvatar(id: 'av_5', label: 'Female 02', code: 'F2', badgeColor: Color(0xFF0D9488)),
    StudentAvatar(id: 'av_6', label: 'Neutral 01', code: 'N1', badgeColor: Color(0xFFD97706)),
  ];
  List<StudentAvatar> get availableAvatars => _availableAvatars;

  static const _emptyStudent = Student(
    id: '',
    code: '',
    name: 'No Child Linked',
    avatar: StudentAvatar(id: 'av_1', label: 'Child', code: '--', badgeColor: Color(0xFF64748B)),
    progressPercent: 0.0,
    totalReports: 0,
    nextSession: 'None Scheduled',
    therapistName: 'Not Assigned',
    programName: 'Brightside Therapy',
    dob: '',
    age: '',
    gender: '',
    primaryDiagnosis: 'Awaiting Assessment',
    secondaryDiagnosis: '',
    supportLevel: 'Pending Clinical Review',
    riskLevel: 'None',
    recentScoreChange: 0.0,
    medicalPrecautions: [],
    allergies: [],
    sensoryProfile: [],
    reinforcers: [],
    registrationInfo: StudentRegistrationInfo(
      studentCode: '',
      enrollmentDate: '',
      enrollmentStatus: 'Pending',
      carePlanCycle: '',
      primaryParentName: 'Guardian',
      parentRelationship: 'Parent',
      parentPhone: '',
      parentEmail: '',
      emergencyContactName: '',
      emergencyContactPhone: '',
      leadTherapist: '',
      supervisingDirector: '',
      room: '',
      weeklyFrequency: '',
    ),
    therapyBreakdown: TherapyBreakdown(speech: 0, behavioral: 0, academic: 0, maintenance: 0),
    progressHistory: [],
    milestones: [],
    notes: [],
  );

  // --- Students Data (Real Backend API Flow) ---
  List<Student> _students = [];
  List<Student> get students => _students;

  Student? _selectedStudent;
  Student get selectedStudent => _selectedStudent ?? _emptyStudent;
  bool get hasChild => _selectedStudent != null && _selectedStudent!.id.isNotEmpty;

  // --- Session Notes ---
  List<SessionNote> _sessionNotes = [];
  List<SessionNote> get sessionNotes => _sessionNotes;

  List<SessionNote> get approvedNotesForSelectedChild =>
      !hasChild ? const [] : _sessionNotes.where((note) => note.studentId == selectedStudent.id && note.parentVisible).toList();

  SessionNote? get latestApprovedNote {
    final list = approvedNotesForSelectedChild;
    return list.isNotEmpty ? list.first : null;
  }

  // --- Therapy Sessions ---
  List<TherapySession> _sessions = [];
  List<TherapySession> get sessions => _sessions;

  // --- Care Plan Goals ---
  List<CarePlanGoal> _carePlanGoals = [];
  List<CarePlanGoal> get carePlanGoals => _carePlanGoals;

  List<CarePlanGoal> get goalsForSelectedStudent =>
      !hasChild ? const [] : _carePlanGoals.where((g) => g.studentId == selectedStudent.id).toList();
  List<CarePlanGoal> get carePlanGoalsForSelectedChild => goalsForSelectedStudent;

  // --- Badges ---
  final List<BadgeDefinition> _badgeDefinitions = [];
  List<BadgeDefinition> get badgeDefinitions => _badgeDefinitions;

  List<StudentBadgeAward> _badgeAwards = [];
  List<StudentBadgeAward> get badgeAwards => _badgeAwards;

  StudentBadgeAward? get latestBadgeForSelectedStudent {
    if (!hasChild) return null;
    final list = _badgeAwards.where((b) => b.studentId == selectedStudent.id).toList();
    return list.isNotEmpty ? list.first : null;
  }

  // --- Therapist Advice ---
  List<TherapistAdviceItem> _adviceList = [];
  List<TherapistAdviceItem> get adviceList => _adviceList;

  List<TherapistAdviceItem> get adviceForSelectedStudent =>
      !hasChild ? const [] : _adviceList.where((a) => a.studentId == selectedStudent.id && !a.isArchived).toList();

  // --- Home Support Articles ---
  List<HomeSupportArticleItem> _homeSupportArticles = [];
  List<HomeSupportArticleItem> get homeSupportArticles => _homeSupportArticles;

  List<HomeSupportArticleItem> get assignedArticlesForSelectedStudent =>
      !hasChild ? const [] : _homeSupportArticles.where((a) => a.assignedToStudentId == selectedStudent.id).toList();

  // --- Session Preparation Data Store ---
  final Map<String, SessionPreparationData> _sessionPreparations = {};
  Map<String, SessionPreparationData> get sessionPreparations => _sessionPreparations;

  SessionPreparationData getPreparationForSession(String sessionId, String studentId) {
    return _sessionPreparations[sessionId] ??
        SessionPreparationData(sessionId: sessionId, studentId: studentId);
  }

  // --- Announcements ---
  final List<CenterAnnouncement> _announcements = [];
  List<CenterAnnouncement> get announcements => _announcements;

  // --- Tuition & Billing Statements ---
  List<InvoiceItem> _invoices = [];
  List<InvoiceItem> get invoices => _invoices;
  List<InvoiceItem> get invoicesForSelectedChild =>
      !hasChild ? const [] : _invoices.where((inv) => inv.studentId == selectedStudent.id).toList();

  // --- Notifications State ---
  List<ParentNotificationItem> _notifications = [];
  List<ParentNotificationItem> get notifications => _notifications;
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  // --- Miniapp Live Dashboard State ---
  ParentDashboardData? _dashboardData;
  ParentDashboardData? get dashboardData => _dashboardData;

  List<ParentTimelineEvent> _timelineEvents = [];
  List<ParentTimelineEvent> get timelineEvents => _timelineEvents;
  List<ParentTimelineEvent> get timelineEventsForSelectedChild => !hasChild
      ? const []
      : _timelineEvents
          .where((e) => e.studentId.isEmpty || e.studentId == selectedStudent.id)
          .toList();

  List<ParentDocumentViewModel> _childDocuments = [];
  List<ParentDocumentViewModel> get childDocuments => _childDocuments;
  List<ParentDocumentViewModel> get documentsForSelectedChild => !hasChild
      ? const []
      : _childDocuments
          .where((d) => d.studentId.isEmpty || d.studentId == selectedStudent.id)
          .toList();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _apiError;
  String? get apiError => _apiError;

  NetworkState _networkState = NetworkState.idle;
  NetworkState get networkState => _networkState;

  ApiErrorType? _lastErrorType;
  ApiErrorType? get lastErrorType => _lastErrorType;

  bool get hasNetworkError => _networkState.hasError;

  Future<void> markNotificationAsRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
    await ApiService().markNotificationAsRead(id);
  }

  Future<void> markAllNotificationsAsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
    await ApiService().markAllNotificationsAsRead();
  }

  bool _isLoadingInvoices = false;
  bool get isLoadingInvoices => _isLoadingInvoices;
  String? _invoicesError;
  String? get invoicesError => _invoicesError;
  bool _isInitializingPayment = false;
  bool get isInitializingPayment => _isInitializingPayment;

  Future<void> loadInvoices({bool silent = false}) async {
    if (!silent) {
      _isLoadingInvoices = true;
      _invoicesError = null;
      notifyListeners();
    }
    final invResult = await ApiService().getParentInvoices();
    _isLoadingInvoices = false;
    if (invResult.isSuccess && invResult.data != null) {
      _invoices = invResult.data!.map((inv) {
        if (inv is Map<String, dynamic>) {
          return InvoiceItem.fromJson(inv);
        }
        return null;
      }).whereType<InvoiceItem>().toList();
      _invoicesError = null;
    } else {
      if (!silent) {
        _invoicesError = invResult.errorMessage ?? invResult.errorType.userSafeMessage;
      }
    }
    notifyListeners();
  }

  Future<ApiResult<Map<String, dynamic>>> initializeInvoicePayment(String invoiceId, {String? returnUrl}) async {
    _isInitializingPayment = true;
    notifyListeners();
    final result = await ApiService().initializePayment(
      invoiceId: invoiceId,
      returnUrl: returnUrl,
    );
    _isInitializingPayment = false;
    notifyListeners();
    return result;
  }

  Future<ApiResult<PaymentVerificationResult>> verifyInvoicePayment(String txRef) async {
    final result = await ApiService().verifyPayment(txRef);
    if (result.isSuccess && result.data != null) {
      final verification = result.data!;
      if (verification.isSuccess) {
        final invId = verification.invoiceId;
        final idx = _invoices.indexWhere((i) => i.id == invId || i.chapaReference == txRef);
        if (idx != -1) {
          final existing = _invoices[idx];
          _invoices[idx] = existing.copyWith(
            status: 'PAID',
            receiptNumber: verification.receiptNumber ?? existing.receiptNumber,
            paidAt: verification.paidAt != null
                ? '${verification.paidAt!.day}/${verification.paidAt!.month}/${verification.paidAt!.year}'
                : 'Confirmed',
            paymentMethod: verification.paymentMethod,
            chapaReference: verification.txRef,
          );
        }
        // Refresh invoices in background
        loadInvoices(silent: true);
        notifyListeners();
      }
    }
    return result;
  }

  // --- Therapist Workload Metrics ---
  int get todaySessionsCount => _sessions.length;
  int get completedSessionsCount => _sessions.where((s) => s.isCompleted || s.status == 'completed').length;
  int get upcomingSessionsCount => _sessions.where((s) => !s.isCompleted && s.status == 'scheduled').length;
  int get pendingReportsCount => _sessions.where((s) => s.isCompleted && !s.hasReport).length;

  // --- Authentication State ---
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;
  String? get token => ApiService().authToken;

  String _userId = '';
  String get userId => _userId;

  String _parentName = '';
  String get parentName => _parentName;

  String _parentEmail = '';
  String get parentEmail => _parentEmail;

  String _parentPhone = '';
  String get parentPhone => _parentPhone;

  Future<bool> login(String identifier, String password) async {
    _networkState = NetworkState.loading;
    _isLoading = true;
    _apiError = null;
    notifyListeners();

    // Clear any residual data from previous session
    _clearPrivateSessionState();

    final result = await ApiService().login(identifier: identifier, password: password);
    _isLoading = false;

    if (result.isSuccess && result.data != null) {
      _isAuthenticated = true;
      _networkState = NetworkState.success;
      _lastErrorType = null;
      _apiError = null;

      final user = result.data!['user'];
      if (user != null && user is Map) {
        if (user['id'] != null) {
          _userId = user['id'].toString();
        }
        if (user['name'] != null || user['fullName'] != null) {
          _parentName = (user['fullName'] ?? user['name']).toString();
        }
        if (user['email'] != null) {
          _parentEmail = user['email'].toString();
        }
        SecureStorageService().saveParentProfile(
          id: _userId,
          name: _parentName,
          email: _parentEmail,
        );
      }
      _savePrefs();
      await loadParentData();
      NotificationService().registerDeviceToken();
      notifyListeners();
      return true;
    }

    _isAuthenticated = false;
    _networkState = _mapErrorTypeToNetworkState(result.errorType);
    _lastErrorType = result.errorType;
    _apiError = result.errorMessage ?? result.errorType.userSafeMessage;
    notifyListeners();
    return false;
  }

  Future<bool> quickDemoLogin() async {
    _networkState = NetworkState.loading;
    _isLoading = true;
    _apiError = null;
    notifyListeners();

    // Clear any residual data from previous session
    _clearPrivateSessionState();

    final result = await ApiService().quickParentLogin();
    _isLoading = false;

    if (result.isSuccess && result.data != null) {
      _isAuthenticated = true;
      _networkState = NetworkState.success;
      _lastErrorType = null;
      _apiError = null;

      final user = result.data!['user'];
      if (user != null && user is Map) {
        if (user['id'] != null) {
          _userId = user['id'].toString();
        }
        if (user['name'] != null || user['fullName'] != null) {
          _parentName = (user['fullName'] ?? user['name']).toString();
        }
        if (user['email'] != null) {
          _parentEmail = user['email'].toString();
        }
        SecureStorageService().saveParentProfile(
          id: _userId,
          name: _parentName,
          email: _parentEmail,
        );
      }
      _savePrefs();
      await loadParentData();
      NotificationService().registerDeviceToken();
      notifyListeners();
      return true;
    }

    _isAuthenticated = false;
    _networkState = _mapErrorTypeToNetworkState(result.errorType);
    _lastErrorType = result.errorType;
    _apiError = result.errorMessage ?? result.errorType.userSafeMessage;
    notifyListeners();
    return false;
  }

  NetworkState _mapErrorTypeToNetworkState(ApiErrorType type) {
    switch (type) {
      case ApiErrorType.noInternet:
        return NetworkState.noInternet;
      case ApiErrorType.timeout:
        return NetworkState.timeout;
      case ApiErrorType.serverUnavailable:
        return NetworkState.serverUnavailable;
      case ApiErrorType.unauthorized:
        return NetworkState.unauthorized;
      default:
        return NetworkState.error;
    }
  }

  /// Wipes all in-memory private clinical and family state
  void _clearPrivateSessionState() {
    _userId = '';
    _students = [];
    _selectedStudent = null;
    _sessionNotes = [];
    _sessions = [];
    _carePlanGoals = [];
    _badgeAwards = [];
    _adviceList = [];
    _homeSupportArticles = [];
    _invoices = [];
    _isLoadingInvoices = false;
    _invoicesError = null;
    _isInitializingPayment = false;
    _notifications = [];
    _conversations = [];
    _isLoadingConversations = false;
    _conversationsError = null;
    _announcements.clear();
    _dashboardData = null;
    _timelineEvents = [];
    _childDocuments = [];
    _checkedHomePractice.clear();
    _lastNotification = null;
    _practicedSpeechWordIds.clear();
    _practicedVideoGuideIds.clear();
    _bookmarkedVideoGuideIds.clear();
  }

  /// Safe Session Restoration from Hardware-Backed Secure Storage
  Future<bool> restoreSession() async {
    try {
      // 1. One-time migration: purge any legacy plaintext tokens from SharedPreferences
      await SecureStorageService().migrateLegacyTokensFromSharedPreferences();

      // 2. Read tokens from Secure Storage (Android Keystore / iOS Keychain)
      final storedToken = await SecureStorageService().getAuthToken();
      final storedRefreshToken = await SecureStorageService().getRefreshToken();

      if (storedToken == null || storedToken.isEmpty) {
        _isAuthenticated = false;
        notifyListeners();
        return false;
      }

      // 3. Expiration Check
      final isExpired = ApiService.isTokenExpired(storedToken);
      if (isExpired) {
        if (storedRefreshToken != null && storedRefreshToken.isNotEmpty) {
          ApiService().setRefreshToken(storedRefreshToken);
          final refreshRes = await ApiService().refreshAuthSession();
          if (refreshRes.isSuccess && ApiService().authToken != null) {
            _isAuthenticated = true;
            await _restoreCachedProfile();
            await loadParentData();
            NotificationService().registerDeviceToken();
            notifyListeners();
            return true;
          }
        }

        // Expired and cannot be renewed: wipe session
        await logout();
        return false;
      }

      // 4. Token is valid: restore authenticated state
      ApiService().setAuthToken(storedToken);
      ApiService().setRefreshToken(storedRefreshToken);
      _isAuthenticated = true;
      await _restoreCachedProfile();
      await loadParentData();
      NotificationService().registerDeviceToken();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[AppState] restoreSession error: $e');
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _restoreCachedProfile() async {
    final profile = await SecureStorageService().getParentProfile();
    if (profile != null) {
      if (profile['id'] != null && profile['id']!.isNotEmpty) {
        _userId = profile['id']!;
      }
      if (profile['name'] != null && profile['name']!.isNotEmpty) {
        _parentName = profile['name']!;
      }
      if (profile['email'] != null && profile['email']!.isNotEmpty) {
        _parentEmail = profile['email']!;
      }
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _networkState = NetworkState.idle;
    _apiError = null;
    _lastErrorType = null;
    _userId = '';
    _parentName = '';
    _parentEmail = '';
    _parentPhone = '';

    await NotificationService().unregisterDeviceOnLogout();
    ApiService().clearSession();
    await SecureStorageService().clearAuthSession();
    _clearPrivateSessionState();

    _savePrefs();
    notifyListeners();
  }

  // ── Conversation & Messaging State ──────────────────────────────────────────
  List<ChatConversation> _conversations = [];
  List<ChatConversation> get conversations => _conversations;
  bool _isLoadingConversations = false;
  bool get isLoadingConversations => _isLoadingConversations;
  String? _conversationsError;
  String? get conversationsError => _conversationsError;

  Future<void> loadConversations({bool silent = false}) async {
    if (!silent) {
      _isLoadingConversations = true;
      _conversationsError = null;
      notifyListeners();
    }
    final result = await ApiService().getConversations();
    _isLoadingConversations = false;
    if (result.isSuccess && result.data != null) {
      _conversations = (result.data as List)
          .whereType<Map<String, dynamic>>()
          .map((c) => ChatConversation.fromJson(c, currentUserId: _userId))
          .toList();
      _conversations.sort((a, b) => b.lastMessageDate.compareTo(a.lastMessageDate));
      _conversationsError = null;
    } else {
      if (!silent) {
        _conversationsError = result.errorMessage ?? result.errorType.userSafeMessage;
      }
    }
    notifyListeners();
  }

  void updateConversationLastMessage(String conversationId, ChatMessage msg) {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      final existing = _conversations[index];
      _conversations[index] = existing.copyWith(
        lastMessage: msg.text,
        lastMessageTime: msg.formattedTime,
        lastMessageDate: msg.createdAt,
      );
      final conv = _conversations.removeAt(index);
      _conversations.insert(0, conv);
      notifyListeners();
    }
  }

  Future<void> markConversationRead(String conversationId) async {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      _conversations[index] = _conversations[index].copyWith(unread: 0);
      notifyListeners();
    }
    await ApiService().markConversationAsRead(conversationId);
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool('is_dark_mode');
      if (isDark != null) {
        _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      }
      final langStr = prefs.getString('language');
      if (langStr == 'amharic') {
        _language = AppLanguage.amharic;
      } else if (langStr == 'english') {
        _language = AppLanguage.english;
      }
      final savedPracticed = prefs.getStringList('checked_home_practice');
      if (savedPracticed != null) {
        _checkedHomePractice.addAll(savedPracticed);
      }
      final savedSpeech = prefs.getStringList('practiced_speech_words');
      if (savedSpeech != null) {
        _practicedSpeechWordIds.addAll(savedSpeech);
      }
      final savedGuides = prefs.getStringList('practiced_video_guides');
      if (savedGuides != null) {
        _practicedVideoGuideIds.addAll(savedGuides);
      }
      final savedBookmarks = prefs.getStringList('bookmarked_video_guides');
      if (savedBookmarks != null) {
        _bookmarkedVideoGuideIds.addAll(savedBookmarks);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('[AppState] _loadPrefs error: $e');
    }
  }

  Future<void> _savePrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_dark_mode', _themeMode == ThemeMode.dark);
      await prefs.setString('language', _language == AppLanguage.amharic ? 'amharic' : 'english');
      await prefs.setStringList('checked_home_practice', _checkedHomePractice.toList());
      await prefs.setStringList('practiced_speech_words', _practicedSpeechWordIds.toList());
      await prefs.setStringList('practiced_video_guides', _practicedVideoGuideIds.toList());
      await prefs.setStringList('bookmarked_video_guides', _bookmarkedVideoGuideIds.toList());
      // Explicitly remove plaintext auth_token from SharedPreferences
      await prefs.remove('auth_token');
    } catch (e) {
      debugPrint('[AppState] _savePrefs error: $e');
    }
  }

  AppState() {
    _initializeData();
    _loadPrefs();

    // Auto-logout when API receives 401 and refresh token fails
    ApiService().onSessionExpired = () {
      logout();
    };

    // Listen to incoming push notifications dispatched while the app is active
    NotificationService().onNotificationReceived.listen((notif) {
      _lastNotification = notif;
      final item = ParentNotificationItem(
        id: notif.id,
        title: notif.displayTitle,
        message: notif.displayBody,
        timeAgo: 'Just now',
        category: notif.category.name,
        isRead: false,
        targetId: notif.conversationId ?? notif.sessionId ?? notif.reportId ?? notif.announcementId ?? notif.invoiceId,
      );
      _notifications.insert(0, item);
      notifyListeners();
    });

    restoreSession();
  }

  void selectStudent(Student student) {
    _selectedStudent = student;
    notifyListeners();
    loadChildReview(student.id);
  }

  Future<void> loadChildReview(String studentId) async {
    try {
      final revResult = await ApiService().getChildReview(studentId);
      if (revResult.isSuccess && revResult.data != null) {
        _applyChildReview(studentId, revResult.data!);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[AppState] loadChildReview error: $e');
    }
  }

  void updateStudentAvatar(String studentId, StudentAvatar avatar) {
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      _students[index] = _students[index].copyWith(avatar: avatar);
      if (_selectedStudent?.id == studentId) {
        _selectedStudent = _students[index];
      }
      notifyListeners();
    }
  }

  // --- Home Practice Checklist Tracking ---
  final Set<String> _checkedHomePractice = {};

  bool isHomePracticeChecked(String noteId, String recommendation) {
    return _checkedHomePractice.contains('${noteId}___$recommendation');
  }

  void toggleHomePracticeChecked(String noteId, String recommendation) {
    final key = '${noteId}___$recommendation';
    if (_checkedHomePractice.contains(key)) {
      _checkedHomePractice.remove(key);
    } else {
      _checkedHomePractice.add(key);
    }
    _savePrefs();
    notifyListeners();
  }

  int getCompletedHomePracticeCount(String noteId, List<String> recommendations) {
    return recommendations.where((r) => isHomePracticeChecked(noteId, r)).length;
  }

  // --- Clinical Speech Practice Tracking ---
  final Set<String> _practicedSpeechWordIds = {};
  Set<String> get practicedSpeechWordIds => Set.unmodifiable(_practicedSpeechWordIds);

  bool isSpeechWordPracticed(String wordId) => _practicedSpeechWordIds.contains(wordId);

  void toggleSpeechWordPracticed(String wordId) {
    if (_practicedSpeechWordIds.contains(wordId)) {
      _practicedSpeechWordIds.remove(wordId);
    } else {
      _practicedSpeechWordIds.add(wordId);
    }
    _savePrefs();
    notifyListeners();
  }

  // --- Clinical Video Modeling Tracking ---
  final Set<String> _practicedVideoGuideIds = {};
  final Set<String> _bookmarkedVideoGuideIds = {};

  Set<String> get practicedVideoGuideIds => Set.unmodifiable(_practicedVideoGuideIds);
  Set<String> get bookmarkedVideoGuideIds => Set.unmodifiable(_bookmarkedVideoGuideIds);

  bool isVideoGuidePracticed(String guideId) => _practicedVideoGuideIds.contains(guideId);

  void toggleVideoGuidePracticed(String guideId) {
    if (_practicedVideoGuideIds.contains(guideId)) {
      _practicedVideoGuideIds.remove(guideId);
    } else {
      _practicedVideoGuideIds.add(guideId);
    }
    _savePrefs();
    notifyListeners();
  }

  bool isVideoGuideBookmarked(String guideId) => _bookmarkedVideoGuideIds.contains(guideId);

  void toggleVideoGuideBookmarked(String guideId) {
    if (_bookmarkedVideoGuideIds.contains(guideId)) {
      _bookmarkedVideoGuideIds.remove(guideId);
    } else {
      _bookmarkedVideoGuideIds.add(guideId);
    }
    _savePrefs();
    notifyListeners();
  }

  void addSessionFeedback({
    required String sessionNoteId,
    required String sectionKey,
    required String feedbackText,
  }) {
    final index = _sessionNotes.indexWhere((n) => n.id == sessionNoteId);
    if (index != -1) {
      final note = _sessionNotes[index];
      final newFeedback = SessionFeedbackItem(
        id: 'fb_${DateTime.now().millisecondsSinceEpoch}',
        sessionNoteId: sessionNoteId,
        parentName: selectedStudent.registrationInfo.primaryParentName,
        sectionKey: sectionKey,
        feedbackText: feedbackText,
        status: 'waiting',
        date: 'Just now',
      );

      final updatedList = [newFeedback, ...note.feedbackList];
      _sessionNotes[index] = note.copyWith(feedbackList: updatedList);
      notifyListeners();

      // Submit feedback asynchronously to backend if online
      ApiService().submitSessionNoteComment(
        noteId: sessionNoteId,
        comment: feedbackText,
      ).catchError((e) {
        debugPrint('[AppState] Failed to sync session note comment: $e');
        return ApiResult<bool>.failure(errorType: ApiErrorType.unknown);
      });
    }
  }

  void toggleSessionStatus(String sessionId) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final current = _sessions[index];
      final newStatus = current.isCompleted ? 'scheduled' : 'completed';
      _sessions[index] = current.copyWith(
        isCompleted: !current.isCompleted,
        status: newStatus,
      );
      notifyListeners();
    }
  }

  void updateSessionStatus(String sessionId, String status) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final current = _sessions[index];
      _sessions[index] = current.copyWith(
        status: status,
        isCompleted: status == 'completed',
      );
      notifyListeners();
    }
  }

  void postponeOrCancelSession(
    String sessionId, {
    required String status,
    required String reason,
    String? internalNote,
    required bool notifyParent,
  }) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final current = _sessions[index];
      _sessions[index] = current.copyWith(
        status: status,
        postponementReason: reason,
        internalNote: internalNote,
        notifyParent: notifyParent,
        isCompleted: false,
      );
      notifyListeners();
    }
  }

  void saveSessionPreparation(SessionPreparationData prep) {
    _sessionPreparations[prep.sessionId] = prep;
    // Mark session prep status
    final index = _sessions.indexWhere((s) => s.id == prep.sessionId);
    if (index != -1) {
      _sessions[index] = _sessions[index].copyWith(
        preparationStatus: prep.isPrepared ? 'prepared' : 'draft',
      );
    }
    notifyListeners();
  }

  void updateGoalProgress(String goalId, GoalProgressState state, double newScore) {
    final index = _carePlanGoals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      _carePlanGoals[index] = _carePlanGoals[index].copyWith(
        state: state,
        currentScore: newScore,
        lastEvaluatedDate: 'Today',
      );
      notifyListeners();
    }
  }

  void awardWeeklyBadge(StudentBadgeAward award) {
    _badgeAwards.removeWhere((b) => b.studentId == award.studentId && b.weekStartDate == award.weekStartDate);
    _badgeAwards.insert(0, award);
    notifyListeners();
  }

  void removeWeeklyBadge(String awardId) {
    _badgeAwards.removeWhere((b) => b.id == awardId);
    notifyListeners();
  }

  void addTherapistAdvice(TherapistAdviceItem advice) {
    _adviceList.insert(0, advice);
    notifyListeners();
  }

  void archiveTherapistAdvice(String adviceId) {
    final index = _adviceList.indexWhere((a) => a.id == adviceId);
    if (index != -1) {
      _adviceList[index] = TherapistAdviceItem(
        id: _adviceList[index].id,
        studentId: _adviceList[index].studentId,
        title: _adviceList[index].title,
        body: _adviceList[index].body,
        relatedSkill: _adviceList[index].relatedSkill,
        date: _adviceList[index].date,
        authorName: _adviceList[index].authorName,
        parentVisible: false,
        isArchived: true,
      );
      notifyListeners();
    }
  }

  void assignHomeSupportArticle({
    required String articleId,
    required String studentId,
    required String customNote,
  }) {
    final index = _homeSupportArticles.indexWhere((a) => a.id == articleId);
    if (index != -1) {
      final art = _homeSupportArticles[index];
      _homeSupportArticles[index] = HomeSupportArticleItem(
        id: art.id,
        title: art.title,
        category: art.category,
        summary: art.summary,
        content: art.content,
        readTimeMinutes: art.readTimeMinutes,
        assignedToStudentId: studentId,
        therapistCustomNote: customNote,
        assignedDate: 'Just now',
      );
      notifyListeners();
    }
  }

  void saveRapidSessionNote(SessionNote note) {
    final existingIdx = _sessionNotes.indexWhere((n) => n.id == note.id);
    if (existingIdx != -1) {
      _sessionNotes[existingIdx] = note;
    } else {
      _sessionNotes.insert(0, note);
    }
    // Update matching session's report state
    final sessionIdx = _sessions.indexWhere((s) => s.id == note.sessionId);
    if (sessionIdx != -1) {
      _sessions[sessionIdx] = _sessions[sessionIdx].copyWith(
        hasReport: true,
        reportStatus: note.status,
      );
    }
    notifyListeners();
  }

  void _initializeData() {
    // 100% Mock Data Removed: Initialized in clean, unlinked state
    _students = [];
    _selectedStudent = null;
    _sessionNotes = [];
    _sessions = [];
    _carePlanGoals = [];
    _badgeAwards = [];
    _adviceList = [];
    _homeSupportArticles = [];
    _invoices = [];
    _isLoadingInvoices = false;
    _invoicesError = null;
    _isInitializingPayment = false;
    _notifications = [];
  }

  Student _mapChildJsonToStudent(Map<String, dynamic> c) {
    final avatarIndex = (_students.length % _availableAvatars.length);
    final avatar = _availableAvatars[avatarIndex];
    final childId = c['id']?.toString() ?? 'STU-001';
    final childName = c['fullName']?.toString() ?? c['name']?.toString() ?? 'Child';
    final diagnosis = c['primaryDiagnosis']?.toString() ?? 'Autism Spectrum Support';

    String clinician = 'Assigned Clinician';
    if (c['assignedTherapist'] is Map) {
      final t = c['assignedTherapist'] as Map;
      clinician = t['fullName']?.toString() ?? t['name']?.toString() ?? 'Assigned Clinician';
    }

    return Student(
      id: childId,
      code: c['systemId']?.toString() ?? 'STU-$childId',
      name: childName,
      avatar: avatar,
      progressPercent: 0.75,
      totalReports: 1,
      nextSession: 'Upcoming Session',
      therapistName: clinician,
      programName: diagnosis,
      dob: c['dob']?.toString() ?? '',
      age: c['age'] != null ? 'Age ${c['age']}' : 'Child',
      gender: c['gender']?.toString() ?? 'Child',
      primaryDiagnosis: diagnosis,
      secondaryDiagnosis: c['diagnosisLevel']?.toString() ?? 'Clinical Support',
      supportLevel: 'Active Therapy',
      riskLevel: 'Low',
      recentScoreChange: 4.5,
      medicalPrecautions: const [],
      allergies: const [],
      sensoryProfile: const [],
      reinforcers: const [],
      registrationInfo: StudentRegistrationInfo(
        studentCode: c['systemId']?.toString() ?? 'STU-$childId',
        enrollmentDate: c['enrolledDate']?.toString() ?? 'Current Cycle',
        enrollmentStatus: c['status']?.toString() ?? 'Active',
        carePlanCycle: '2026-2027',
        primaryParentName: _parentName,
        parentRelationship: 'Parent/Guardian',
        parentPhone: '',
        parentEmail: _parentEmail,
        emergencyContactName: '',
        emergencyContactPhone: '',
        leadTherapist: clinician,
        supervisingDirector: 'Brightside Clinical Director',
        room: 'Therapy Suite',
        weeklyFrequency: 'Regular Sessions',
      ),
      therapyBreakdown: const TherapyBreakdown(speech: 75, behavioral: 70, academic: 65, maintenance: 80),
      progressHistory: const [],
      milestones: const [],
    );
  }

  /// Live Backend API Sync for Parent Portal
  Future<void> loadParentData() async {
    _networkState = NetworkState.loading;
    _isLoading = true;
    _apiError = null;
    notifyListeners();

    try {
      final dashResult = await ApiService().getParentDashboard();
      if (dashResult.isSuccess && dashResult.data != null) {
        final dashJson = dashResult.data!;
        _dashboardData = ParentDashboardData.fromJson(dashJson);

        final childrenList = dashJson['children'];
        if (childrenList is List && childrenList.isNotEmpty) {
          _students = childrenList.map((cJson) {
            if (cJson is Map<String, dynamic>) {
              return _mapChildJsonToStudent(cJson);
            }
            return null;
          }).whereType<Student>().toList();

          if (_students.isNotEmpty) {
            _selectedStudent = _students.first;
          }
        } else if (_dashboardData?.child != null) {
          final c = _dashboardData!.child!;
          final st = Student(
            id: c.id,
            code: 'STU-${c.id}',
            name: c.fullName,
            avatar: _availableAvatars[0],
            progressPercent: 0.75,
            totalReports: 1,
            nextSession: _dashboardData?.upcomingSession?.formattedTime ?? 'Upcoming Session',
            therapistName: _dashboardData?.upcomingSession?.therapistName ?? 'Assigned Therapist',
            programName: c.therapyFocus.isNotEmpty ? c.therapyFocus.join(' & ') : 'Pediatric Therapy Program',
            dob: c.dob ?? '2022',
            age: 'Age ${c.age}',
            gender: 'Child',
            primaryDiagnosis: c.status,
            secondaryDiagnosis: 'Clinical Support',
            supportLevel: 'Active Therapy',
            riskLevel: 'Low',
            recentScoreChange: 4.5,
            medicalPrecautions: const [],
            allergies: const [],
            sensoryProfile: const [],
            reinforcers: const [],
            registrationInfo: StudentRegistrationInfo(
              studentCode: 'STU-${c.id}',
              enrollmentDate: 'Current Cycle',
              enrollmentStatus: c.status,
              carePlanCycle: '2026-2027',
              primaryParentName: _dashboardData?.parentName ?? 'Guardian',
              parentRelationship: 'Parent/Guardian',
              parentPhone: '',
              parentEmail: '',
              emergencyContactName: '',
              emergencyContactPhone: '',
              leadTherapist: _dashboardData?.upcomingSession?.therapistName ?? 'Lead Clinician',
              supervisingDirector: 'Brightside Clinical Director',
              room: _dashboardData?.upcomingSession?.location ?? 'Therapy Suite',
              weeklyFrequency: 'Regular Sessions',
            ),
            therapyBreakdown: const TherapyBreakdown(speech: 75, behavioral: 70, academic: 65, maintenance: 80),
            progressHistory: const [],
            milestones: const [],
          );
          _students = [st];
          _selectedStudent = st;
        }

        // Hydrate notifications & announcements already returned inside dashboard payload
        if (dashJson['notifications'] is List) {
          _notifications = (dashJson['notifications'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ParentNotificationItem.fromJson)
              .toList();
        }
        if (dashJson['announcements'] is List) {
          _announcements
            ..clear()
            ..addAll(
              (dashJson['announcements'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(CenterAnnouncement.fromJson),
            );
        }
        if (dashJson['timeline'] is List) {
          _timelineEvents = (dashJson['timeline'] as List)
              .whereType<Map<String, dynamic>>()
              .map((t) => ParentTimelineEvent.fromJson(
                    t,
                    studentId: t['studentId']?.toString() ?? '',
                  ))
              .toList();
        }
        if (dashJson['documents'] is List) {
          _childDocuments = (dashJson['documents'] as List)
              .whereType<Map<String, dynamic>>()
              .map((d) => ParentDocumentViewModel.fromJson(
                    d,
                    studentId: d['studentId']?.toString() ?? '',
                  ))
              .toList();
        }

        // Dashboard is ready: render immediately while secondary datasets load in parallel
        _networkState = NetworkState.success;
        _apiError = null;
        _lastErrorType = null;
        _isLoading = false;
        notifyListeners();

        // Fetch secondary datasets concurrently in the background
        await Future.wait([
          ApiService().getParentSessions().then((sessResult) {
            if (sessResult.isSuccess &&
                sessResult.data != null &&
                sessResult.data!.isNotEmpty) {
              _sessions = sessResult.data!.map((s) {
                if (s is Map<String, dynamic>) {
                  return TherapySession(
                    id: s['id']?.toString() ?? '',
                    studentId:
                        s['studentId']?.toString() ?? _selectedStudent?.id ?? '',
                    studentName: _selectedStudent?.name ?? 'Child',
                    studentCode: _selectedStudent?.code ?? 'STU-001',
                    therapistName: s['therapistName']?.toString() ??
                        (s['therapist'] is Map
                            ? (s['therapist']['fullName'] ??
                                    s['therapist']['name'])
                                ?.toString()
                            : null) ??
                        'Therapist',
                    therapyType: s['serviceName']?.toString() ??
                        s['therapyType']?.toString() ??
                        s['sessionType']?.toString() ??
                        'Therapy Session',
                    room: s['location']?.toString() ?? 'Suite',
                    dayOfWeek: s['dayOfWeek']?.toString() ?? 'Monday',
                    time: s['formattedTime']?.toString() ??
                        s['time']?.toString() ??
                        '09:00 AM',
                    status: s['status']?.toString() ?? 'scheduled',
                  );
                }
                return null;
              }).whereType<TherapySession>().toList();
            }
          }),
          ApiService().getParentReports().then((repResult) {
            if (repResult.isSuccess &&
                repResult.data != null &&
                repResult.data!.isNotEmpty) {
              _sessionNotes = repResult.data!.map((r) {
                if (r is Map<String, dynamic>) {
                  return SessionNote(
                    id: r['id']?.toString() ?? '',
                    sessionId: r['sessionId']?.toString() ?? '',
                    studentId:
                        r['studentId']?.toString() ?? _selectedStudent?.id ?? '',
                    date: r['date']?.toString() ??
                        r['generatedDate']?.toString() ??
                        '',
                    time: r['time']?.toString() ?? '',
                    durationMinutes: 45,
                    therapistName: r['authorName']?.toString() ??
                        r['therapistName']?.toString() ??
                        (r['therapist'] is Map
                            ? (r['therapist']['fullName'] ??
                                    r['therapist']['name'])
                                ?.toString()
                            : null) ??
                        'Clinician',
                    therapistSpecialization: 'Pediatric Clinician',
                    discipline: r['therapyType']?.toString() ??
                        r['type']?.toString() ??
                        'Developmental Therapy',
                    room: 'Therapy Suite',
                    summary: r['summary']?.toString() ??
                        r['parentSafeSummary']?.toString() ??
                        '',
                    activitiesCompleted: const [
                      'Clinical Intervention',
                      'Engagement Exercises'
                    ],
                    studentResponse:
                        r['studentResponse']?.toString() ?? 'Active participation',
                    behaviorObservations:
                        r['behaviorObservations']?.toString() ??
                            'Positive engagement',
                    parentRecommendations: (r['parentRecommendations'] is List)
                        ? (r['parentRecommendations'] as List)
                            .map((e) => e.toString())
                            .toList()
                        : const ['Practice recommended routine at home.'],
                    nextSessionFocus: r['nextSessionFocus']?.toString() ??
                        'Continued goal progression',
                    overallProgress:
                        r['overallProgress']?.toString() ?? 'improved',
                    skillsTargets: const [],
                    status: r['status']?.toString() ?? 'approved',
                  );
                }
                return null;
              }).whereType<SessionNote>().toList();
            }
          }),
          ApiService().getHomeSupportArticles().then((artResult) {
            if (artResult.isSuccess &&
                artResult.data != null &&
                artResult.data!.isNotEmpty) {
              _homeSupportArticles = artResult.data!.map((a) {
                if (a is Map<String, dynamic>) {
                  return HomeSupportArticleItem(
                    id: a['id']?.toString() ?? '',
                    title: a['title']?.toString() ?? 'Therapy Guide',
                    category: a['category']?.toString() ?? 'Home Practice',
                    summary: a['summary']?.toString() ?? '',
                    content: a['content']?.toString() ?? '',
                    readTimeMinutes: a['readTimeMinutes']?.toString() ?? '4 min',
                    assignedToStudentId: _selectedStudent?.id,
                  );
                }
                return null;
              }).whereType<HomeSupportArticleItem>().toList();
            }
          }),
          if (_selectedStudent != null)
            ApiService().getChildReview(_selectedStudent!.id).then((revResult) {
              if (revResult.isSuccess && revResult.data != null) {
                _applyChildReview(_selectedStudent!.id, revResult.data!);
              }
            }),
          ApiService().getParentInvoices().then((invResult) {
            if (invResult.isSuccess &&
                invResult.data != null &&
                invResult.data!.isNotEmpty) {
              _invoices = invResult.data!.map((inv) {
                if (inv is Map<String, dynamic>) {
                  return InvoiceItem.fromJson(inv);
                }
                return null;
              }).whereType<InvoiceItem>().toList();
            }
          }),
          ApiService().getNotifications().then((notifResult) {
            if (notifResult.isSuccess &&
                notifResult.data != null &&
                notifResult.data!.isNotEmpty) {
              _notifications = notifResult.data!.map((n) {
                if (n is Map<String, dynamic>) {
                  return ParentNotificationItem.fromJson(n);
                }
                return null;
              }).whereType<ParentNotificationItem>().toList();
            }
          }),
          ApiService().getAnnouncements().then((annResult) {
            if (annResult.isSuccess &&
                annResult.data != null &&
                annResult.data!.isNotEmpty) {
              _announcements.clear();
              _announcements.addAll(annResult.data!.map((a) {
                if (a is Map<String, dynamic>) {
                  return CenterAnnouncement.fromJson(a);
                }
                return null;
              }).whereType<CenterAnnouncement>());
            }
          }),
          ApiService().getParentSettings().then((setRes) {
            if (setRes.isSuccess && setRes.data != null) {
              final settings = setRes.data!;
              if (settings['fullName'] != null &&
                  settings['fullName'].toString().isNotEmpty) {
                _parentName = settings['fullName'].toString();
              }
              if (settings['email'] != null &&
                  settings['email'].toString().isNotEmpty) {
                _parentEmail = settings['email'].toString();
              }
              if (settings['phone'] != null &&
                  settings['phone'].toString().isNotEmpty) {
                _parentPhone = settings['phone'].toString();
              }
            }
          }),
          loadConversations(silent: true),
        ]);
      } else {
        // Failed network request: record the exact error state and do NOT replace with mock data
        _networkState = _mapErrorTypeToNetworkState(dashResult.errorType);
        _lastErrorType = dashResult.errorType;
        _apiError = dashResult.errorMessage ?? dashResult.errorType.userSafeMessage;
      }
    } catch (e) {
      _networkState = NetworkState.error;
      _lastErrorType = ApiErrorType.unknown;
      _apiError = 'Error loading clinical records: $e';
      debugPrint('[AppState] loadParentData error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Apply parsed child review dossier to local state
  void _applyChildReview(String studentId, Map<String, dynamic> review) {
    // 1. Therapy Plan & Care Plan Goals
    if (review['therapyPlan'] is Map && (review['therapyPlan'] as Map)['goals'] is List) {
      final goalsList = (review['therapyPlan'] as Map)['goals'] as List;
      _carePlanGoals = goalsList.map((g) {
        if (g is Map<String, dynamic>) {
          return CarePlanGoal.fromJson(g, studentId: studentId);
        }
        return null;
      }).whereType<CarePlanGoal>().toList();
    }

    // 2. Badges
    if (review['latestBadge'] is Map<String, dynamic>) {
      final b = StudentBadgeAward.fromJson(review['latestBadge'] as Map<String, dynamic>, studentId: studentId);
      _badgeAwards = [b];
    }

    // 3. Therapist Advice
    if (review['therapistAdvice'] is List) {
      final advList = review['therapistAdvice'] as List;
      _adviceList = advList.map((a) {
        if (a is Map<String, dynamic>) {
          return TherapistAdviceItem.fromJson(a, studentId: studentId);
        }
        return null;
      }).whereType<TherapistAdviceItem>().toList();
    }

    // 3.5 Timeline Events & Documents (if provided by child review)
    if (review['timeline'] is List) {
      final tList = (review['timeline'] as List)
          .whereType<Map<String, dynamic>>()
          .map((t) => ParentTimelineEvent.fromJson(t, studentId: studentId))
          .toList();
      if (tList.isNotEmpty) {
        _timelineEvents = [
          ..._timelineEvents.where((e) => e.studentId != studentId),
          ...tList,
        ];
      }
    }
    if (review['documents'] is List) {
      final dList = (review['documents'] as List)
          .whereType<Map<String, dynamic>>()
          .map((d) => ParentDocumentViewModel.fromJson(d, studentId: studentId))
          .toList();
      if (dList.isNotEmpty) {
        _childDocuments = [
          ..._childDocuments.where((d) => d.studentId != studentId),
          ...dList,
        ];
      }
    }

    // 4. Detailed Student Dossier Enrichment
    final sMap = review['student'] is Map<String, dynamic> ? review['student'] as Map<String, dynamic> : null;
    final milestonesList = review['milestones'] is List ? review['milestones'] as List : null;

    final studentIndex = _students.indexWhere((s) => s.id == studentId);
    if (studentIndex != -1) {
      var current = _students[studentIndex];

      List<Milestone> parsedMilestones = current.milestones;
      if (milestonesList != null) {
        parsedMilestones = milestonesList.map((m) {
          if (m is Map<String, dynamic>) return Milestone.fromJson(m);
          return null;
        }).whereType<Milestone>().toList();
      }

      TherapyBreakdown breakdown = current.therapyBreakdown;
      if (review['progress'] is Map<String, dynamic>) {
        final prog = review['progress'] as Map<String, dynamic>;
        breakdown = TherapyBreakdown(
          speech: (prog['speechScore'] as num?)?.toDouble() ?? breakdown.speech,
          behavioral: (prog['behavioralScore'] as num?)?.toDouble() ?? breakdown.behavioral,
          academic: (prog['academicScore'] as num?)?.toDouble() ?? breakdown.academic,
          maintenance: (prog['maintenanceScore'] as num?)?.toDouble() ?? breakdown.maintenance,
        );
      }

      final precautions = sMap?['medicalPrecautions'] is List
          ? (sMap!['medicalPrecautions'] as List).map((e) => e.toString()).toList()
          : current.medicalPrecautions;
      final allergies = sMap?['allergies'] is List
          ? (sMap!['allergies'] as List).map((e) => e.toString()).toList()
          : current.allergies;
      final sensory = sMap?['sensoryProfile'] is List
          ? (sMap!['sensoryProfile'] as List).map((e) => e.toString()).toList()
          : current.sensoryProfile;
      final reinforcers = sMap?['reinforcers'] is List
          ? (sMap!['reinforcers'] as List).map((e) => e.toString()).toList()
          : current.reinforcers;

      current = current.copyWith(
        dob: sMap?['dob']?.toString() ?? current.dob,
        gender: sMap?['gender']?.toString() ?? current.gender,
        primaryDiagnosis: sMap?['primaryDiagnosis']?.toString() ?? current.primaryDiagnosis,
        supportLevel: sMap?['supportLevel']?.toString() ?? current.supportLevel,
        milestones: parsedMilestones,
        therapyBreakdown: breakdown,
        medicalPrecautions: precautions,
        allergies: allergies,
        sensoryProfile: sensory,
        reinforcers: reinforcers,
      );

      _students[studentIndex] = current;
      if (_selectedStudent?.id == studentId) {
        _selectedStudent = current;
      }
    }
  }

  /// Confirm or decline a session with backend sync
  Future<ApiResult<bool>> confirmSession(String sessionId, String status, {String? comment}) async {
    final res = await ApiService().confirmSession(sessionId, confirmationStatus: status, comment: comment);
    if (res.isSuccess) {
      final idx = _sessions.indexWhere((s) => s.id == sessionId);
      if (idx != -1) {
        _sessions[idx] = _sessions[idx].copyWith(status: status);
        notifyListeners();
      }
    }
    return res;
  }

  /// Explicitly Load Demo Clinic Profile for Offline Testing
  void loadDemoFamily() {
    final demoRegistration = const StudentRegistrationInfo(
      studentCode: 'ST-2024-0042',
      enrollmentDate: 'September 15, 2024',
      enrollmentStatus: 'Inactive',
      carePlanCycle: 'Cycle 3 (2026 - 2027)',
      primaryParentName: 'habte',
      parentRelationship: 'Parent',
      parentPhone: '+1 (555) 234-8901',
      parentEmail: 'habte@brightside.org',
      emergencyContactName: 'Family Contact',
      emergencyContactPhone: '+1 (555) 234-8902',
      leadTherapist: 'Sara',
      supervisingDirector: 'Dr. Alan Richardson, BCBA-D',
      room: 'Therapy Suite 3',
      weeklyFrequency: '3 sessions / week (4.5 hrs total)',
      consentFormSigned: true,
      medicalReleaseSigned: true,
      photoConsent: false,
    );

    final demoStudent = Student(
      id: 'std_demo',
      code: 'ST_0001',
      name: 'habtemariam delelew',
      avatar: _availableAvatars[0],
      progressPercent: 0.20,
      totalReports: 0,
      nextSession: 'Not scheduled',
      therapistName: 'Sara',
      programName: 'Pediatric Care Program',
      dob: 'April 12, 2013',
      age: '13',
      gender: 'Male',
      primaryDiagnosis: 'Autism spectrum disorder',
      secondaryDiagnosis: '',
      supportLevel: 'Inactive',
      riskLevel: 'Low',
      recentScoreChange: 0.0,
      medicalPrecautions: const [],
      allergies: const [],
      sensoryProfile: const [],
      reinforcers: const [],
      registrationInfo: demoRegistration,
      therapyBreakdown: const TherapyBreakdown(
        speech: 20.0,
        behavioral: 20.0,
        academic: 20.0,
        maintenance: 20.0,
      ),
      progressHistory: const [
        ProgressPoint(sessionIndex: 1, label: 'Wk 1', score: 20, date: 'Sep 05'),
      ],
      milestones: const [],
    );

    final simeonStudent = Student(
      id: 'std_simeon',
      code: 'ST_0002',
      name: 'Simeon',
      avatar: _availableAvatars[1],
      progressPercent: 0.65,
      totalReports: 4,
      nextSession: 'Wed, 10:00 AM',
      therapistName: 'Sara',
      programName: 'Speech & Communication',
      dob: 'July 19, 2017',
      age: '9',
      gender: 'Male',
      primaryDiagnosis: 'Speech & Language Delay',
      secondaryDiagnosis: '',
      supportLevel: 'Active',
      riskLevel: 'Low',
      recentScoreChange: 5.0,
      medicalPrecautions: const [],
      allergies: const [],
      sensoryProfile: const [],
      reinforcers: const [],
      registrationInfo: demoRegistration,
      therapyBreakdown: const TherapyBreakdown(
        speech: 75.0,
        behavioral: 60.0,
        academic: 60.0,
        maintenance: 80.0,
      ),
      progressHistory: const [
        ProgressPoint(sessionIndex: 1, label: 'Wk 1', score: 65, date: 'Aug 10'),
      ],
      milestones: const [],
    );

    _students = [demoStudent, simeonStudent];
    _selectedStudent = demoStudent;
    _parentName = 'habte';

    _dashboardData = const ParentDashboardData(
      parentName: 'habte',
      child: ParentChildSummary(
        id: 'std_demo',
        fullName: 'habtemariam delelew',
        firstName: 'habtemariam',
        lastName: 'delelew',
        age: 13,
        status: 'Inactive',
        progressMessage: 'Care plan on file',
        therapyFocus: ['Autism spectrum Support'],
      ),
      upcomingSession: null,
      attendanceRate: 20,
      upcomingSessionsCount: 0,
      unreadMessagesCount: 0,
      recentReportsCount: 0,
      latestReport: ParentReportPreview(
        id: 'sn_1',
        title: 'Weekly Speech & Manding Progress',
        generatedDate: 'Oct 14, 2026',
        summary: 'Liam showed excellent engagement with 2-word combinations and wooden train prompts.',
        authorName: 'Dr. Sarah Mitchell',
      ),
      recentProgress: [
        ParentProgressHighlight(
          id: 'p_1',
          dateStr: 'This Week',
          domainTitle: 'Speech & Language',
          statusText: 'Mastered',
          achievementText: 'Independently vocalized Train and More across 6 discrete tabletop trials.',
          therapistName: 'Dr. Sarah Mitchell',
        ),
        ParentProgressHighlight(
          id: 'p_2',
          dateStr: 'Oct 10',
          domainTitle: 'Sensory & Motor',
          statusText: 'In Progress',
          achievementText: 'Completed 10-minute balance beam activity with minimal adult guidance.',
          therapistName: 'Marcus Vance, OTR/L',
        ),
      ],
    );

    _sessionNotes = [
      SessionNote(
        id: 'sn_demo_sara',
        sessionId: 'sess_aug_11',
        studentId: 'std_demo',
        date: 'Aug 11, 2026',
        time: '09:00 AM - 10:00 AM',
        durationMinutes: 60,
        therapistName: 'Sara',
        therapistSpecialization: 'Clinical Pediatric Specialist',
        discipline: 'Speech & Communication Therapy',
        room: 'Therapy Suite 2',
        summary: 'Had a great session today! We focused on requesting preferred items and taking turns during play.',
        activitiesCompleted: const [
          'Requesting preferred items and toys',
          'Turn taking games during structured floor play',
          'Sensory tactile exploration and cooperative interaction',
        ],
        studentResponse: 'High engagement and clear verbal intent.',
        behaviorObservations: 'Calm, cooperative, and attentive throughout activities.',
        parentRecommendations: const [
          'Continue encouraging vocal manding for snack and play items.',
          'Practice turn-taking routines at dinner time.',
        ],
        nextSessionFocus: 'Further spontaneous phrase expansion.',
        overallProgress: 'improved',
        status: 'approved',
        parentVisible: true,
        skillsTargets: const [
          SkillTarget(
            title: 'Expressive language & requesting items',
            outcome: 'Target met across 5 discrete trials',
            isTargetMet: true,
            category: 'Speech',
          ),
          SkillTarget(
            title: 'Following multi-step verbal prompts',
            outcome: '80% consistency during playtime',
            isTargetMet: true,
            category: 'Speech',
          ),
        ],
      ),
      SessionNote(
        id: 'sn_1',
        sessionId: 'sess_1',
        studentId: 'std_demo',
        date: 'Oct 14, 2026',
        time: '08:30 AM - 10:00 AM',
        durationMinutes: 90,
        therapistName: 'Dr. Sarah Mitchell, Ph.D., CCC-SLP',
        therapistSpecialization: 'Clinical Speech-Language Pathologist',
        discipline: 'Speech Therapy',
        room: 'Therapy Suite 3',
        summary: 'Liam exhibited outstanding communicative intent today. He enthusiastically explored tabletop picture cards and initiated vocal requests without prompting during sensory sand play.',
        activitiesCompleted: const [
          'PECS Phase III discrimination between high and low preference snacks',
          'Interactive storybook labeling with animal phonetics',
          'Kinetic sensory sand play while practicing vocal manding for toy shovels',
          'Tabletop 4-piece jigsaw puzzle completion with peer turn-taking',
        ],
        studentResponse: 'Liam demonstrated high enthusiasm, smiling brightly when successful with the train toys.',
        behaviorObservations: 'Very calm throughout the entire 90 minutes. Self-regulated gracefully when shown his visual hourglass timer.',
        parentRecommendations: const [
          'Hold his preferred wooden locomotive at eye level and wait 5 seconds for a spontaneous verbal request before handing it over.',
          'Model the two-word phrase More bubbles during outdoor or bath time play.',
          'Use the 3-minute visual timer when shifting from tablet play to dinner.',
        ],
        nextSessionFocus: 'Expanding spontaneous requesting from single words to 2-word carrier phrases using picture exchange binder.',
        overallProgress: 'improved',
        status: 'approved',
        parentVisible: true,
        skillsTargets: const [
          SkillTarget(
            title: 'Spontaneous Vocal Manding',
            outcome: '8 out of 10 independent trials achieved',
            isTargetMet: true,
            category: 'Speech',
          ),
        ],
      ),
    ];

    _invoices = [
      const InvoiceItem(
        id: 'inv_1',
        invoiceNumber: 'INV-787785-136',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'October 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '10/16/2026',
        paidAt: '10/2/2026',
        receiptNumber: 'REC-2026-0091',
        paymentMethod: 'Chapa (Telebirr)',
      ),
      const InvoiceItem(
        id: 'inv_2',
        invoiceNumber: 'INV-542660-641',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'September 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '10/16/2026',
        paidAt: '10/2/2026',
        receiptNumber: 'REC-2026-0082',
        paymentMethod: 'Chapa (Telebirr)',
      ),
      const InvoiceItem(
        id: 'inv_3',
        invoiceNumber: 'INV-459570-992',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'August 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '9/20/2026',
        paidAt: '9/6/2026',
        receiptNumber: 'REC-2026-0071',
        paymentMethod: 'Chapa (CBEBirr)',
      ),
      const InvoiceItem(
        id: 'inv_4',
        invoiceNumber: 'INV-384729-105',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'July 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '8/20/2026',
        paidAt: '8/5/2026',
        receiptNumber: 'REC-2026-0060',
        paymentMethod: 'Chapa (Telebirr)',
      ),
      const InvoiceItem(
        id: 'inv_5',
        invoiceNumber: 'INV-293810-449',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'June 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '7/20/2026',
        paidAt: '7/4/2026',
        receiptNumber: 'REC-2026-0048',
        paymentMethod: 'Chapa (Cards)',
      ),
      const InvoiceItem(
        id: 'inv_6',
        invoiceNumber: 'INV-184920-332',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'May 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '6/20/2026',
        paidAt: '6/3/2026',
        receiptNumber: 'REC-2026-0036',
        paymentMethod: 'Chapa (Telebirr)',
      ),
      const InvoiceItem(
        id: 'inv_7',
        invoiceNumber: 'INV-098321-220',
        studentId: 'std_demo',
        title: 'Monthly tuition & therapy',
        billingPeriod: 'April 2026',
        amountETB: 4500.0,
        status: 'PAID',
        dueDate: '5/20/2026',
        paidAt: '5/2/2026',
        receiptNumber: 'REC-2026-0024',
        paymentMethod: 'Chapa (CBEBirr)',
      ),
    ];

    notifyListeners();
  }

  // ── Push Notification State (Firebase Cloud Messaging) ──────────────────────

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  BrightsideNotification? _lastNotification;
  BrightsideNotification? get lastNotification => _lastNotification;

  bool get isFirebaseConfigured => NotificationService().isFirebaseConfigured;
  String get firebaseConfigStatus => NotificationService().configStatus;
  String? get deviceFcmToken => NotificationService().currentDeviceToken;

  void clearUnreadNotifications() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void toggleNotifications(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  Future<bool> registerDevicePushToken({String? explicitToken}) async {
    final success = await NotificationService().registerDeviceToken(explicitToken: explicitToken);
    notifyListeners();
    return success;
  }

  Future<bool> requestPushPermissions() async {
    final granted = await NotificationService().requestNotificationPermissions();
    if (granted) {
      _notificationsEnabled = true;
      await registerDevicePushToken();
    }
    notifyListeners();
    return granted;
  }

  Future<ApiResult<Map<String, dynamic>>> sendTestPushNotification() async {
    return await ApiService().sendTestPushNotification();
  }
}