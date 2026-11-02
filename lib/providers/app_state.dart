import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  // --- Theme Mode ---
  ThemeMode _themeMode = ThemeMode.light;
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

  // --- Students Data ---
  late List<Student> _students;
  List<Student> get students => _students;

  late Student _selectedStudent;
  Student get selectedStudent => _selectedStudent;

  // --- Session Notes ---
  late List<SessionNote> _sessionNotes;
  List<SessionNote> get sessionNotes => _sessionNotes;

  List<SessionNote> get approvedNotesForSelectedChild =>
      _sessionNotes.where((note) => note.studentId == _selectedStudent.id && note.parentVisible).toList();

  SessionNote? get latestApprovedNote {
    final list = approvedNotesForSelectedChild;
    return list.isNotEmpty ? list.first : null;
  }

  // --- Therapy Sessions ---
  late List<TherapySession> _sessions;
  List<TherapySession> get sessions => _sessions;

  // --- Care Plan Goals ---
  late List<CarePlanGoal> _carePlanGoals;
  List<CarePlanGoal> get carePlanGoals => _carePlanGoals;

  List<CarePlanGoal> get goalsForSelectedStudent =>
      _carePlanGoals.where((g) => g.studentId == _selectedStudent.id).toList();
  List<CarePlanGoal> get carePlanGoalsForSelectedChild => goalsForSelectedStudent;

  // --- Badges ---
  late List<BadgeDefinition> _badgeDefinitions;
  List<BadgeDefinition> get badgeDefinitions => _badgeDefinitions;

  late List<StudentBadgeAward> _badgeAwards;
  List<StudentBadgeAward> get badgeAwards => _badgeAwards;

  StudentBadgeAward? get latestBadgeForSelectedStudent {
    final list = _badgeAwards.where((b) => b.studentId == _selectedStudent.id).toList();
    return list.isNotEmpty ? list.first : null;
  }

  // --- Therapist Advice ---
  late List<TherapistAdviceItem> _adviceList;
  List<TherapistAdviceItem> get adviceList => _adviceList;

  List<TherapistAdviceItem> get adviceForSelectedStudent =>
      _adviceList.where((a) => a.studentId == _selectedStudent.id && !a.isArchived).toList();

  // --- Home Support Articles ---
  late List<HomeSupportArticleItem> _homeSupportArticles;
  List<HomeSupportArticleItem> get homeSupportArticles => _homeSupportArticles;

  List<HomeSupportArticleItem> get assignedArticlesForSelectedStudent =>
      _homeSupportArticles.where((a) => a.assignedToStudentId == _selectedStudent.id).toList();

  // --- Session Preparation Data Store ---
  final Map<String, SessionPreparationData> _sessionPreparations = {};
  Map<String, SessionPreparationData> get sessionPreparations => _sessionPreparations;

  SessionPreparationData getPreparationForSession(String sessionId, String studentId) {
    return _sessionPreparations[sessionId] ??
        SessionPreparationData(sessionId: sessionId, studentId: studentId);
  }

  // --- Announcements ---
  late List<CenterAnnouncement> _announcements;
  List<CenterAnnouncement> get announcements => _announcements;

  // --- Tuition & Billing Statements ---
  late List<InvoiceItem> _invoices;
  List<InvoiceItem> get invoices => _invoices;
  List<InvoiceItem> get invoicesForSelectedChild =>
      _invoices.where((inv) => inv.studentId == _selectedStudent.id).toList();

  // --- Notifications State ---
  late List<ParentNotificationItem> _notifications;
  List<ParentNotificationItem> get notifications => _notifications;
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  void markNotificationAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  void payInvoice(String invoiceId) {
    final idx = _invoices.indexWhere((i) => i.id == invoiceId);
    if (idx != -1) {
      final current = _invoices[idx];
      _invoices[idx] = InvoiceItem(
        id: current.id,
        invoiceNumber: current.invoiceNumber,
        studentId: current.studentId,
        title: current.title,
        billingPeriod: current.billingPeriod,
        amountETB: current.amountETB,
        status: 'PAID',
        dueDate: current.dueDate,
        paidAt: 'Just now (Telebirr)',
        receiptNumber: 'RCT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        paymentMethod: 'Telebirr via Chapa Gateway',
        chapaReference: 'CHP_TXN_${DateTime.now().millisecondsSinceEpoch}',
      );
      notifyListeners();
    }
  }

  // --- Therapist Workload Metrics ---
  int get todaySessionsCount => _sessions.length;
  int get completedSessionsCount => _sessions.where((s) => s.isCompleted || s.status == 'completed').length;
  int get upcomingSessionsCount => _sessions.where((s) => !s.isCompleted && s.status == 'scheduled').length;
  int get pendingReportsCount => _sessions.where((s) => s.isCompleted && !s.hasReport).length;

  // --- Authentication State ---
  bool _isAuthenticated = true;
  bool get isAuthenticated => _isAuthenticated;

  String _parentName = 'Eleanor Davies';
  String get parentName => _parentName;

  String _parentEmail = 'eleanor.davies@brightside.org';
  String get parentEmail => _parentEmail;

  Future<bool> login(String identifier, String password) async {
    final result = await ApiService().login(identifier: identifier, password: password);
    if (result != null) {
      _isAuthenticated = true;
      if (result['user'] != null && result['user']['name'] != null) {
        _parentName = result['user']['name'] as String;
      }
      if (result['user'] != null && result['user']['email'] != null) {
        _parentEmail = result['user']['email'] as String;
      }
      _savePrefs();
      notifyListeners();
      return true;
    }
    if (identifier.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      _parentEmail = identifier;
      _savePrefs();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> quickDemoLogin() async {
    final result = await ApiService().quickParentLogin();
    if (result != null) {
      _isAuthenticated = true;
      if (result['user'] != null && result['user']['name'] != null) {
        _parentName = result['user']['name'] as String;
      }
      if (result['user'] != null && result['user']['email'] != null) {
        _parentEmail = result['user']['email'] as String;
      }
    } else {
      _isAuthenticated = true;
      _parentName = 'Eleanor Davies';
      _parentEmail = 'eleanor.davies@brightside.org';
    }
    _savePrefs();
    notifyListeners();
    return true;
  }

  void logout() {
    _isAuthenticated = false;
    ApiService().setAuthToken(null);
    _savePrefs();
    notifyListeners();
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
      final savedToken = prefs.getString('auth_token');
      if (savedToken != null && savedToken.isNotEmpty) {
        ApiService().setAuthToken(savedToken);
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
      if (ApiService().authToken != null) {
        await prefs.setString('auth_token', ApiService().authToken!);
      } else {
        await prefs.remove('auth_token');
      }
    } catch (e) {
      debugPrint('[AppState] _savePrefs error: $e');
    }
  }

  AppState() {
    _initializeData();
    _loadPrefs();
  }

  void selectStudent(Student student) {
    _selectedStudent = student;
    notifyListeners();
  }

  void updateStudentAvatar(String studentId, StudentAvatar avatar) {
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      _students[index] = _students[index].copyWith(avatar: avatar);
      if (_selectedStudent.id == studentId) {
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
        parentName: _selectedStudent.registrationInfo.primaryParentName,
        sectionKey: sectionKey,
        feedbackText: feedbackText,
        status: 'waiting',
        date: 'Just now',
      );

      final updatedList = [newFeedback, ...note.feedbackList];
      _sessionNotes[index] = note.copyWith(feedbackList: updatedList);
      notifyListeners();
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
    // Child 1: Liam Davies
    final liamRegistration = const StudentRegistrationInfo(
      studentCode: 'ST-2024-0042',
      enrollmentDate: 'September 15, 2024',
      enrollmentStatus: 'Active Enrolled',
      carePlanCycle: 'Cycle 3 (Oct 2026 - Mar 2027)',
      primaryParentName: 'Eleanor Davies',
      parentRelationship: 'Mother',
      parentPhone: '+1 (555) 234-8901',
      parentEmail: 'eleanor.davies@brightside.org',
      emergencyContactName: 'Robert Davies (Father)',
      emergencyContactPhone: '+1 (555) 234-8902',
      leadTherapist: 'Dr. Sarah Mitchell, Ph.D., CCC-SLP',
      supervisingDirector: 'Dr. Alan Richardson, BCBA-D',
      room: 'Therapy Suite 3',
      weeklyFrequency: '3 sessions / week (4.5 hrs total)',
      consentFormSigned: true,
      medicalReleaseSigned: true,
      photoConsent: false,
    );

    // Child 2: Maya Davies (Sibling)
    final mayaRegistration = const StudentRegistrationInfo(
      studentCode: 'ST-2024-0043',
      enrollmentDate: 'October 01, 2024',
      enrollmentStatus: 'Active Enrolled',
      carePlanCycle: 'Cycle 1 (Oct 2026 - Mar 2027)',
      primaryParentName: 'Eleanor Davies',
      parentRelationship: 'Mother',
      parentPhone: '+1 (555) 234-8901',
      parentEmail: 'eleanor.davies@brightside.org',
      emergencyContactName: 'Robert Davies (Father)',
      emergencyContactPhone: '+1 (555) 234-8902',
      leadTherapist: 'Marcus Vance, OTR/L',
      supervisingDirector: 'Dr. Alan Richardson, BCBA-D',
      room: 'Sensory Gym B',
      weeklyFrequency: '2 sessions / week (3.0 hrs total)',
      consentFormSigned: true,
      medicalReleaseSigned: true,
      photoConsent: true,
    );

    _students = [
      Student(
        id: 'std_1',
        code: 'ST-2024-0042',
        name: 'Liam Davies',
        avatar: _availableAvatars[0],
        progressPercent: 0.78,
        totalReports: 12,
        nextSession: 'Thu, Oct 18 • 08:30 - 10:00 AM',
        therapistName: 'Dr. Sarah Mitchell',
        programName: 'Behavioral & Sensory Integration Program',
        dob: 'April 12, 2022',
        age: '4 yrs 2 mos',
        gender: 'Male',
        primaryDiagnosis: 'Autism Spectrum Disorder (Level 1)',
        secondaryDiagnosis: 'Expressive Language Delay',
        supportLevel: 'Level 1 (Requiring Structured Support)',
        riskLevel: 'Low',
        recentScoreChange: 4.8,
        medicalPrecautions: const [
          'Rescue inhaler protocol kept for weather-induced asthma.',
          'Seizure precaution monitoring on file (No events past 18 months).',
          'Fall safety: Requires supervision on balance beams and climbing foam blocks.',
        ],
        allergies: const [
          'Severe Peanut Allergy (EpiPen kept in clinic emergency cabinet).',
          'Moderate artificial dye sensitivity.',
        ],
        sensoryProfile: const [
          'Auditory sensitivity: Dislikes sudden bells/alarms; uses noise-canceling ear defenders during drills.',
          'Proprioceptive seeker: Calms quickly with 10-minute weighted lap blanket during seated work.',
          'Visual processing strength: Highly motivated by PECS cards and pictorial timers.',
        ],
        reinforcers: const [
          'Wooden train tracks & magnetic locomotives',
          'Bubble blowing wand & kinetic sensory sand',
          'Token star board with high-five celebration',
        ],
        registrationInfo: liamRegistration,
        therapyBreakdown: const TherapyBreakdown(
          speech: 82.0,
          behavioral: 74.0,
          academic: 68.0,
          maintenance: 88.0,
        ),
        progressHistory: const [
          ProgressPoint(sessionIndex: 1, label: 'Wk 1', score: 45, date: 'Sep 05'),
          ProgressPoint(sessionIndex: 2, label: 'Wk 2', score: 52, date: 'Sep 12'),
          ProgressPoint(sessionIndex: 3, label: 'Wk 3', score: 58, date: 'Sep 19'),
          ProgressPoint(sessionIndex: 4, label: 'Wk 4', score: 64, date: 'Sep 26'),
          ProgressPoint(sessionIndex: 5, label: 'Wk 5', score: 71, date: 'Oct 03'),
          ProgressPoint(sessionIndex: 6, label: 'Wk 6', score: 78, date: 'Oct 10'),
        ],
        milestones: const [
          Milestone(
            id: 'm1',
            title: 'Uses 2-3 Word Combinations Spontaneously',
            description: 'Independently expresses desires ("more bubbles", "go outside") across 4 clinical trials.',
            isCompleted: true,
            date: 'Oct 08, 2026',
            category: 'Speech Therapy',
          ),
          Milestone(
            id: 'm2',
            title: 'Sustained Focus on Structured Tabletop Tasks',
            description: 'Participates in sorting and counting puzzles for 12 continuous minutes without self-soothing stimming.',
            isCompleted: true,
            date: 'Sep 28, 2026',
            category: 'Academic & Cognitive',
          ),
          Milestone(
            id: 'm3',
            title: 'Smooth Transitions with Visual Countdown Timer',
            description: 'Transitions from preferred activity to clean-up routine within 60 seconds with zero resistance.',
            isCompleted: false,
            date: 'Target: Nov 15',
            category: 'Behavioral Therapy (ABA)',
          ),
          Milestone(
            id: 'm4',
            title: 'Bilateral Coordination: Scissor Snips Along Line',
            description: 'Holds paper with non-dominant hand while cutting 4 inches on thick line.',
            isCompleted: false,
            date: 'Target: Dec 01',
            category: 'Occupational Therapy',
          ),
        ],
      ),
      Student(
        id: 'std_2',
        code: 'ST-2024-0043',
        name: 'Maya Davies',
        avatar: _availableAvatars[3],
        progressPercent: 0.85,
        totalReports: 8,
        nextSession: 'Fri, Oct 19 • 10:15 - 11:30 AM',
        therapistName: 'Marcus Vance, OTR/L',
        programName: 'Occupational & Fine Motor Skill Program',
        dob: 'June 20, 2023',
        age: '3 yrs 0 mos',
        gender: 'Female',
        primaryDiagnosis: 'Developmental Coordination Disorder (DCD)',
        secondaryDiagnosis: 'Sensory Processing Sensitivity',
        supportLevel: 'Level 1 (Fine Motor & Vestibular Focus)',
        riskLevel: 'Low',
        recentScoreChange: 6.1,
        medicalPrecautions: const [
          'Joint hypermobility monitoring on wrists and ankles during gymnastic tasks.',
        ],
        allergies: const [
          'No known food or drug allergies.',
        ],
        sensoryProfile: const [
          'Vestibular seeker: Enjoys tire swings and suspended hammock platform.',
          'Tactile defensive: Dislikes wet glue or shaving cream; warms up when using paint brushes.',
        ],
        reinforcers: const [
          'Musical chime bells & xylophone',
          'Animal puzzle pegboards',
          'Sparkly star stickers',
        ],
        registrationInfo: mayaRegistration,
        therapyBreakdown: const TherapyBreakdown(
          speech: 75.0,
          behavioral: 80.0,
          academic: 85.0,
          maintenance: 90.0,
        ),
        progressHistory: const [
          ProgressPoint(sessionIndex: 1, label: 'Wk 1', score: 60, date: 'Sep 10'),
          ProgressPoint(sessionIndex: 2, label: 'Wk 2', score: 68, date: 'Sep 17'),
          ProgressPoint(sessionIndex: 3, label: 'Wk 3', score: 75, date: 'Sep 24'),
          ProgressPoint(sessionIndex: 4, label: 'Wk 4', score: 85, date: 'Oct 01'),
        ],
        milestones: const [
          Milestone(
            id: 'm_maya_1',
            title: 'Dynamic Pincer Grasp with Jumbo Crayons',
            description: 'Maintains functional 3-finger tripod grip without thumb wrap.',
            isCompleted: true,
            date: 'Oct 02, 2026',
            category: 'Occupational Therapy',
          ),
          Milestone(
            id: 'm_maya_2',
            title: 'Two-Footed Jump from 6-Inch Step',
            description: 'Lands with balanced bent knees on crash mat safely.',
            isCompleted: false,
            date: 'Target: Nov 10',
            category: 'Occupational Therapy',
          ),
        ],
      ),
    ];

    _selectedStudent = _students.first;

    // Initialize Sessions
    _sessions = [
      const TherapySession(
        id: 'sess_1',
        studentId: 'std_1',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Speech & Language Therapy',
        dayOfWeek: 'Thursday',
        time: '08:30 - 10:00 AM',
        room: 'Therapy Suite 3',
        status: 'scheduled',
        preparationStatus: 'prepared',
        hasReport: false,
      ),
      const TherapySession(
        id: 'sess_2',
        studentId: 'std_1',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Marcus Vance, OTR/L',
        therapyType: 'Occupational & Sensory Gym',
        dayOfWeek: 'Friday',
        time: '10:15 - 11:30 AM',
        room: 'Sensory Gym B',
        status: 'scheduled',
        preparationStatus: 'draft',
        hasReport: false,
      ),
      const TherapySession(
        id: 'sess_3',
        studentId: 'std_2',
        studentName: 'Maya Davies',
        studentCode: 'ST-2024-0043',
        therapistName: 'Marcus Vance, OTR/L',
        therapyType: 'Fine Motor Coordination',
        dayOfWeek: 'Friday',
        time: '01:30 - 02:45 PM',
        room: 'Fine Motor Studio',
        status: 'scheduled',
        preparationStatus: 'not_started',
        hasReport: false,
      ),
      const TherapySession(
        id: 'sess_prev',
        studentId: 'std_1',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Speech & Language Therapy',
        dayOfWeek: 'Tuesday',
        time: '08:30 - 10:00 AM',
        room: 'Therapy Suite 3',
        isCompleted: true,
        status: 'completed',
        preparationStatus: 'prepared',
        hasReport: true,
        reportStatus: 'approved',
      ),
      const TherapySession(
        id: 'sess_postponed',
        studentId: 'std_1',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Daniel Hayes',
        therapyType: 'Occupational Therapy',
        dayOfWeek: 'Wednesday',
        time: '02:00 - 03:00 PM',
        room: 'Sensory Gym B',
        status: 'postponed',
        preparationStatus: 'prepared',
        hasReport: false,
        postponementReason: 'Therapist clinical seminar on Sensory Integration. Rescheduled to Friday at 03:00 PM.',
        notifyParent: true,
      ),
    ];

    // Initialize Care Plan Goals
    _carePlanGoals = [
      const CarePlanGoal(
        id: 'cpg_1',
        studentId: 'std_1',
        title: 'Spontaneous 2-3 Word Requests',
        description: 'Student will independently use 2-3 word verbal combinations (e.g. "want blue block") to request preferred reinforcers.',
        domain: 'Speech Therapy',
        state: GoalProgressState.consistent,
        baselineScore: 35.0,
        currentScore: 82.0,
        targetScore: 85.0,
        targetCriteria: '80% spontaneous usage across 3 consecutive sessions',
        lastEvaluatedDate: 'Oct 14, 2026',
        taskBreakdown: ['PECS Phase IV integration', 'Verbal vocal imitation', 'Carrier phrase prompting'],
      ),
      const CarePlanGoal(
        id: 'cpg_2',
        studentId: 'std_1',
        title: 'Transition Regulation with Visual Schedule',
        description: 'Student will transition between tabletop work and sensory gym within 60 seconds with 1 verbal cue or less.',
        domain: 'Behavioral Therapy (ABA)',
        state: GoalProgressState.inProgress,
        baselineScore: 40.0,
        currentScore: 68.0,
        targetScore: 90.0,
        targetCriteria: '90% of transitions completed without maladaptive protest',
        lastEvaluatedDate: 'Oct 14, 2026',
        taskBreakdown: ['Visual sand timer cue', 'First/Then token board', 'Calm breath routine'],
      ),
      const CarePlanGoal(
        id: 'cpg_3',
        studentId: 'std_1',
        title: 'Bilateral Scissor & Tweezer Dexterity',
        description: 'Student will hold child-safe scissors with functional grasp to snip foam strips along straight paths.',
        domain: 'Occupational Therapy',
        state: GoalProgressState.inProgress,
        baselineScore: 25.0,
        currentScore: 54.0,
        targetScore: 80.0,
        targetCriteria: 'Snip within 0.5 inch of guidelines on 4 of 5 trials',
        lastEvaluatedDate: 'Oct 12, 2026',
        taskBreakdown: ['Hand-over-hand shaping', 'Therapy putty tweezer hunt', 'Line tracking scissors'],
      ),
      const CarePlanGoal(
        id: 'cpg_4',
        studentId: 'std_2',
        title: 'Tripod Pincer Grasp with Jumbo Crayons',
        description: 'Maya will hold markers using a dynamic 3-jaw chuck tripod grip during coloring tasks.',
        domain: 'Occupational Therapy',
        state: GoalProgressState.achieved,
        baselineScore: 50.0,
        currentScore: 92.0,
        targetScore: 85.0,
        targetCriteria: 'Demonstrated in 9 of 10 coloring attempts',
        lastEvaluatedDate: 'Oct 10, 2026',
        taskBreakdown: ['Broken crayon warm-up', 'Vertical easel painting', 'Pegboard pinches'],
      ),
    ];

    // Initialize Badge Definitions
    _badgeDefinitions = const [
      BadgeDefinition(
        key: 'star_communicator',
        name: 'Star Communicator',
        iconKey: 'sparkles',
        description: 'Recognizes exceptional breakthroughs in verbal requests, PECS usage, or spontaneous vocal imitation.',
        category: 'Communication',
        badgeColor: Color(0xFF10B981),
      ),
      BadgeDefinition(
        key: 'focus_champion',
        name: 'Focus Champion',
        iconKey: 'award',
        description: 'Celebrates sustained attention during structured learning drills and quiet tabletop exploration.',
        category: 'Focus & Engagement',
        badgeColor: Color(0xFFF59E0B),
      ),
      BadgeDefinition(
        key: 'regulation_hero',
        name: 'Regulation Hero',
        iconKey: 'shield',
        description: 'Honors emotional self-regulation, smooth transitions, and peaceful calming strategies.',
        category: 'Behavioral Regulation',
        badgeColor: Color(0xFF3B82F6),
      ),
      BadgeDefinition(
        key: 'motor_master',
        name: 'Fine Motor Master',
        iconKey: 'trophy',
        description: 'Awarded for fine coordination, pincer grasps, scissor cutting, and dexterity accomplishments.',
        category: 'Motor & Sensory',
        badgeColor: Color(0xFF8B5CF6),
      ),
    ];

    // Initialize Badge Awards
    _badgeAwards = [
      const StudentBadgeAward(
        id: 'award_1',
        studentId: 'std_1',
        badgeKey: 'star_communicator',
        badgeName: 'Star Communicator',
        badgeDescription: 'Liam used spontaneous two-word phrases ("more train", "help please") across all therapy routines!',
        therapistNote: 'Liam blew us away today with his spontaneous words! He didn\'t wait for prompts and asked for the train set with a big smile.',
        awardedDate: 'Oct 14, 2026',
        weekStartDate: 'Oct 12, 2026',
        weekEndDate: 'Oct 18, 2026',
        therapistName: 'Dr. Sarah Mitchell, CCC-SLP',
        isCelebrated: true,
      ),
    ];

    // Initialize Therapist Advice
    _adviceList = [
      const TherapistAdviceItem(
        id: 'adv_1',
        studentId: 'std_1',
        title: 'Praise High-Five Routine During Transitions',
        body: 'Whenever leaving the playground or cleaning up toys at home, use a 3-2-1 countdown followed by a celebratory high-five. Liam responds wonderfully to enthusiastic physical praise!',
        relatedSkill: 'Transitions & ABA',
        date: 'Oct 14, 2026',
        authorName: 'Dr. Sarah Mitchell',
      ),
      const TherapistAdviceItem(
        id: 'adv_2',
        studentId: 'std_1',
        title: 'Calming Weighted Blanket at Bedtime',
        body: '10 minutes of weighted lap blanket pressure while reading picture books significantly calms Liam\'s proprioceptive sensory engine before sleep.',
        relatedSkill: 'Sensory Regulation',
        date: 'Oct 10, 2026',
        authorName: 'Marcus Vance, OTR/L',
      ),
    ];

    // Initialize Home Support Articles
    _homeSupportArticles = [
      const HomeSupportArticleItem(
        id: 'art_1',
        title: 'Visual Schedules: Building Daily Predictability',
        category: 'Behavioral Strategies',
        summary: 'How simple visual picture cards eliminate morning meltdowns and support toddler autonomy.',
        content: 'Children with sensory processing sensitivities thrive when their day is predictable. Using a simple 4-card sequence (Wake up -> Breakfast -> Shoes -> School) gives a clear roadmap.',
        readTimeMinutes: '4 min',
        assignedToStudentId: 'std_1',
        therapistCustomNote: 'Recommended for Eleanor & Robert: Try placing this 4-step card on the kitchen fridge!',
        assignedDate: 'Oct 12, 2026',
      ),
      const HomeSupportArticleItem(
        id: 'art_2',
        title: 'Sensory Play Ideas Using Everyday Kitchen Items',
        category: 'Sensory & Motor',
        summary: 'Engage tactile and proprioceptive senses with rice trays, bubble foam, and playdough.',
        content: 'You don\'t need expensive sensory equipment. A shallow baking pan filled with uncooked dried beans or rice creates an enriching calming tactile bin for your child.',
        readTimeMinutes: '5 min',
        assignedToStudentId: 'std_1',
        therapistCustomNote: 'Great for weekend play when Liam seeks tactile stimulation.',
        assignedDate: 'Oct 08, 2026',
      ),
      const HomeSupportArticleItem(
        id: 'art_3',
        title: 'Encouraging First Words Through Play & Pause',
        category: 'Speech & Language',
        summary: 'Why waiting 5 seconds before giving a preferred toy encourages vocal requests.',
        content: 'When a child reaches for a favorite toy, pause gently for 5 seconds with an expectant smile. Often this small delay provides the gentle space needed for vocalization.',
        readTimeMinutes: '3 min',
        assignedToStudentId: null,
      ),
    ];

    // Initialize Pre-session Preparation Mock
    _sessionPreparations['sess_1'] = const SessionPreparationData(
      sessionId: 'sess_1',
      studentId: 'std_1',
      isPrepared: true,
      preparedAt: 'Today at 08:00 AM',
      selectedObjectiveIds: ['cpg_1', 'cpg_2'],
      plannedActivities: [
        'Wooden locomotive sorting track',
        'PECS Phase IV 2-word requesting drill',
        'Visual timer clean-up challenge',
      ],
      selectedReinforcers: [
        'Magnetic train engine',
        'Bubble blowing bottle',
        'High-five star stickers',
      ],
      selectedMaterials: [
        'Speech PECS communication binder',
        'Visual sand timer',
        'Soft foam mats',
      ],
      targetedVocabulary: ['Train', 'Go', 'More', 'Help', 'Stop'],
      clinicalNotes: 'Ensure noise-canceling headphones are on desk prior to bell ring.',
    );

    // Initialize Session Notes (with dual-view details)
    _sessionNotes = [
      SessionNote(
        id: 'sn_1',
        sessionId: 'sess_prev',
        studentId: 'std_1',
        date: 'Tuesday, Oct 14, 2026',
        time: '08:30 - 10:00 AM',
        durationMinutes: 90,
        therapistName: 'Dr. Sarah Mitchell',
        therapistSpecialization: 'Ph.D., CCC-SLP (Lead Speech Therapist)',
        discipline: 'Speech & Language Therapy',
        room: 'Therapy Suite 3',
        summary:
            'Liam had a vibrant and communicative morning! He showed spontaneous motivation to initiate dialogue using his preferred wooden train set, producing 8 clear 2-word combinations without prompting.',
        activitiesCompleted: const [
          'Interactive railway construction & functional requesting drill',
          'Vocal turn-taking using color animal flashcards ("I see blue bird")',
          'Visual sequence puzzle: 3-step sequence completion',
          'Sensory regulation break with heavy-work floor scooter',
        ],
        studentResponse:
            'Liam was joyful and eager throughout the 90 minutes. He exhibited strong eye contact when requesting additional track pieces and laughed enthusiastically during the bubble reward intervals.',
        behaviorObservations:
            'Zero instances of sensory overstimulation. Liam demonstrated calm self-regulation during two minor frustration triggers (when a tower tumbled) by taking deep belly breaths.',
        parentRecommendations: const [
          'Encourage Liam to use "more [item]" during evening dinner instead of pointing.',
          'Practice 3-minute waiting intervals using a physical hourglass timer before handing over iPad or bedtime books.',
          'Replicate the "high-five" celebration whenever he completes a self-directed clean up.',
        ],
        nextSessionFocus:
            'Expanding requests to 3-word sentences ("I want track") and practicing peer greeting during transition.',
        overallProgress: 'improved',
        status: 'approved',
        parentVisible: true,
        clinicalNarrative:
            'Client engaged in structured manding trials (FR1 schedule). 8/10 trials met mastery threshold (80%). Baseline prompting faded from partial physical to independent point/verbal response.',
        rawMetrics: const {
          'trialsCount': 24,
          'independentPercentage': 80,
          'promptedPercentage': 20,
          'latencySeconds': 3.2,
          'reinforcerValue': 'High (Magnetic Trains)',
          'clinicalSignOff': 'Approved by Dr. Almaz Bekele (BCBA-D, Clinical Director)',
        },
        skillsTargets: const [
          SkillTarget(
            title: 'Expressive Manding ("More train")',
            outcome: 'Achieved 8 independent requests (Target: 5)',
            isTargetMet: true,
            category: 'Speech Therapy',
          ),
          SkillTarget(
            title: 'Transition Regulation with Sand Timer',
            outcome: 'Transition completed in 45 sec (Target: <60 sec)',
            isTargetMet: true,
            category: 'Behavioral Therapy (ABA)',
          ),
          SkillTarget(
            title: 'Sustained Tabletop Joint Attention',
            outcome: 'Maintained 14 minutes continuous focus (Target: 10 min)',
            isTargetMet: true,
            category: 'Academic & Cognitive',
          ),
        ],
        feedbackList: const [
          SessionFeedbackItem(
            id: 'fb_1',
            sessionNoteId: 'sn_1',
            parentName: 'Eleanor Davies',
            sectionKey: 'Home Practice',
            feedbackText:
                'We tried the hourglass timer at dinner and it worked wonderfully! He waited for his juice without crying. Thank you Dr. Sarah!',
            status: 'handled',
            date: 'Oct 14, 2026 at 6:45 PM',
            responseMessage:
                'That is incredible news Eleanor! Consistency at home is why Liam is making such swift progress. Keep up the great work!',
            respondedBy: 'Dr. Sarah Mitchell',
          ),
        ],
      ),
      SessionNote(
        id: 'sn_2',
        sessionId: 'sess_prev_2',
        studentId: 'std_1',
        date: 'Friday, Oct 10, 2026',
        time: '10:30 - 11:30 AM',
        durationMinutes: 60,
        therapistName: 'Daniel Hayes',
        therapistSpecialization: 'MS, OTR/L (Occupational Therapist)',
        discipline: 'Occupational Therapy',
        room: 'Sensory Gym B',
        summary:
            'Liam engaged in dynamic vestibular regulation and fine motor strengthening today. He enthusiastically navigated the foam obstacle beam and practiced pincer grasp bead stringing.',
        activitiesCompleted: const [
          'Proprioceptive obstacle course with balance beanbags',
          'Fine motor tweezer sorting of soft pom-poms into colored cups',
          'Sensory swing swinging with target beanbag toss',
          'Cool-down weighted blanket deep pressure relaxation',
        ],
        studentResponse:
            'High enthusiasm! He sought vestibular movement eagerly and tolerated 12 minutes of tabletop bead threading without frustration.',
        behaviorObservations:
            'Great bilateral hand coordination. Self-calmed after sensory swing using rhythmic rocking before transitioning to shoes.',
        parentRecommendations: const [
          'Try dough squeezing or peeling clementines at snack time to build finger strength.',
          'Play "animal walks" (bear crawl, crab walk) on living room carpet before bedtime.',
          'Allow Liam to zip up his backpack jacket using a large ring key fob for easy grip.',
        ],
        nextSessionFocus:
            'Scissor cutting along curved lines and shoe-tying preparatory lacing.',
        overallProgress: 'improved',
        status: 'approved',
        parentVisible: true,
        clinicalNarrative:
            'Fine motor pincer grasp assessed via 10 bead stringing trials. Achieved 7/10 trials with mature pad-to-pad grasp. Sensory seeking behaviors self-regulated through swinging protocol.',
        rawMetrics: const {
          'trialsCount': 18,
          'independentPercentage': 72,
          'promptedPercentage': 28,
          'latencySeconds': 4.1,
          'reinforcerValue': 'High (Suspended Hammock Swing)',
          'clinicalSignOff': 'Approved by Daniel Hayes (OTR/L)',
        },
        skillsTargets: const [
          SkillTarget(
            title: 'Dynamic Balance on Textured Beam',
            outcome: 'Traversed 8 ft unassisted (Target: 6 ft)',
            isTargetMet: true,
            category: 'Occupational Therapy',
          ),
          SkillTarget(
            title: 'Mature Pincer Grasp Bead Stringing',
            outcome: 'Strung 7 beads with pad-to-pad grasp (Target: 5 beads)',
            isTargetMet: true,
            category: 'Occupational Therapy',
          ),
        ],
        feedbackList: const [],
      ),
      SessionNote(
        id: 'sn_3',
        sessionId: 'sess_prev_3',
        studentId: 'std_1',
        date: 'Monday, Oct 06, 2026',
        time: '01:00 - 02:30 PM',
        durationMinutes: 90,
        therapistName: 'Rachel Green',
        therapistSpecialization: 'M.Ed., BCBA (Behavior Analyst)',
        discipline: 'Behavioral Therapy (ABA)',
        room: 'Classroom Readiness Suite',
        summary:
            'Liam completed discrete trial instruction focusing on social receptive identification and compliance during task switching. He demonstrated strong resilience during unexpected routine shifts.',
        activitiesCompleted: const [
          'Receptive identification of everyday classroom objects',
          'Visual schedule token board reward system (5-token economy)',
          'Cooperative play: Building wooden block castles in pairs',
          'Independent transition to circle time mat',
        ],
        studentResponse:
            'Liam earned all 5 tokens smoothly and took great pride in handing his token card to the therapist for train free play time.',
        behaviorObservations:
            'Protest behaviors decreased from 4 instances last week to 1 instance today. He accepted the timer prompt immediately.',
        parentRecommendations: const [
          'Use a simple 3-star sticker chart at home when packing toys away.',
          'Praise specific compliant behaviors immediately ("Great job putting shoes away right away!").',
        ],
        nextSessionFocus:
            'Generalizing token economy across novel peer play situations.',
        overallProgress: 'improved',
        status: 'approved',
        parentVisible: true,
        clinicalNarrative:
            'Differential Reinforcement of Alternative behavior (DRA) implemented for task transitions. Latency to transition reduced to 18 seconds (mastery criteria <30 sec). Receptive identification at 88% accuracy across 25 trials.',
        rawMetrics: const {
          'trialsCount': 25,
          'independentPercentage': 88,
          'promptedPercentage': 12,
          'latencySeconds': 2.8,
          'reinforcerValue': 'High (Token Economy -> Locomotive Toy)',
          'clinicalSignOff': 'Approved by Rachel Green (BCBA)',
        },
        skillsTargets: const [
          SkillTarget(
            title: 'Receptive Object Identification',
            outcome: '22/25 correct trials without prompting (Target: 80%)',
            isTargetMet: true,
            category: 'Behavioral Therapy (ABA)',
          ),
          SkillTarget(
            title: 'Token Economy Compliance',
            outcome: 'Earned 5/5 tokens across 3 work blocks (Target: 5 tokens)',
            isTargetMet: true,
            category: 'Behavioral Therapy (ABA)',
          ),
        ],
        feedbackList: const [],
      ),
    ];

    // Initialize Center Announcements
    _announcements = const [
      CenterAnnouncement(
        id: 'ann_1',
        title: 'Fall Sensory Exploration Workshop for Families',
        content: 'Join our clinical team this Saturday at 10:00 AM for hands-on sensory diet techniques at home. Refreshments and supervised sensory play provided.',
        date: 'Oct 15, 2026',
        tag: 'Parent Workshop',
      ),
      CenterAnnouncement(
        id: 'ann_2',
        title: 'New AAC Device Lending Library Opened',
        content: 'Brightside has expanded our high-tech and low-tech communication board trial kits for registered families. Ask your lead therapist for checkout details.',
        date: 'Oct 01, 2026',
        tag: 'Clinic Resource',
      ),
    ];

    // Initialize Tuition & Fee Invoices
    _invoices = const [
      InvoiceItem(
        id: 'inv_1',
        invoiceNumber: 'BSE-INV-2026-104',
        studentId: 'std_1',
        title: 'October 2026 Comprehensive Therapy Tuition',
        billingPeriod: 'Oct 01 - Oct 31, 2026',
        amountETB: 8500.0,
        status: 'PAID',
        dueDate: 'Oct 05, 2026',
        paidAt: 'Oct 03, 2026 at 11:20 AM',
        receiptNumber: 'RCT-2026-8941',
        paymentMethod: 'Telebirr via Chapa Gateway',
        chapaReference: 'CHP_TXN_98412498',
      ),
      InvoiceItem(
        id: 'inv_2',
        invoiceNumber: 'BSE-INV-2026-092',
        studentId: 'std_1',
        title: 'Sensory Gym & Fine Motor Equipment Fee',
        billingPeriod: 'Semester 1 (2026/2027)',
        amountETB: 2400.0,
        status: 'PAID',
        dueDate: 'Sep 25, 2026',
        paidAt: 'Sep 22, 2026 at 04:15 PM',
        receiptNumber: 'RCT-2026-7832',
        paymentMethod: 'CBE Birr via Chapa Gateway',
        chapaReference: 'CHP_TXN_78321045',
      ),
      InvoiceItem(
        id: 'inv_3',
        invoiceNumber: 'BSE-INV-2026-118',
        studentId: 'std_1',
        title: 'November 2026 Comprehensive Therapy Tuition',
        billingPeriod: 'Nov 01 - Nov 30, 2026',
        amountETB: 8500.0,
        status: 'PENDING',
        dueDate: 'Nov 05, 2026',
      ),
    ];

    // Initialize Parent Notifications
    _notifications = [
      const ParentNotificationItem(
        id: 'notif_1',
        title: 'New Session Note Published',
        message: 'Dr. Sarah Mitchell posted today\'s Speech & Language therapy note for Liam.',
        timeAgo: '2h ago',
        category: 'note',
        isRead: false,
        targetId: 'sn_1',
      ),
      const ParentNotificationItem(
        id: 'notif_2',
        title: 'Schedule Notice: Session Postponed',
        message: 'Wednesday Occupational Therapy session with Daniel Hayes rescheduled to Friday 03:00 PM.',
        timeAgo: '5h ago',
        category: 'schedule',
        isRead: false,
        targetId: 'sess_postponed',
      ),
      const ParentNotificationItem(
        id: 'notif_3',
        title: 'Weekly Award Celebrated! 🏆',
        message: 'Liam was awarded the "Star Communicator Badge" with a personal note from his therapist.',
        timeAgo: '1d ago',
        category: 'award',
        isRead: false,
      ),
      const ParentNotificationItem(
        id: 'notif_4',
        title: 'Care Team Question Answered',
        message: 'Dr. Sarah Mitchell replied to your inquiry regarding home hourglass timer routines.',
        timeAgo: '2d ago',
        category: 'message',
        isRead: true,
        targetId: 'sn_1',
      ),
      const ParentNotificationItem(
        id: 'notif_5',
        title: 'Tuition Payment Receipt Ready',
        message: 'Settlement receipt #RCT-2026-8941 for October 2026 tuition is available to download.',
        timeAgo: '3d ago',
        category: 'billing',
        isRead: true,
        targetId: 'inv_1',
      ),
    ];
  }
}
