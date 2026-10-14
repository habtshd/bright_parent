import 'package:flutter/material.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  // --- Theme Mode ---
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // --- Language State (English / Amharic) ---
  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;

  void setLanguage(AppLanguage lang) {
    _language = lang;
    notifyListeners();
  }

  String t(String key) {
    final isAmharic = _language == AppLanguage.amharic;
    final dict = isAmharic ? _amharicDict : _englishDict;
    return dict[key] ?? key;
  }

  static const Map<String, String> _englishDict = {
    'welcome_title': 'Welcome to Brightside',
    'welcome_sub': 'Nurturing your child’s developmental journey through dedicated therapy and care.',
    'get_started': 'Get Started',
    'choose_lang': 'Choose Your Language',
    'choose_lang_sub': 'Select your preferred language to continue.',
    'continue_btn': 'Continue to App',
    'milestones': 'Child Milestones',
    'milestones_sub': 'Key developmental progress and achievements',
    'notes': 'Therapist Notes & Comments',
    'notes_sub': 'Direct feedback and session observations',
    'therapy_breakdown': 'Therapy Performance Breakdown',
    'therapy_breakdown_sub': 'Category distribution across therapy domains',
    'speech': 'Speech Therapy',
    'behavioral': 'Behavioral Therapy',
    'academic': 'Academic Therapy',
    'maintenance': 'Maintenance Therapy',
    'completed': 'Completed',
    'in_progress': 'In Progress',
    'next_session': 'Next Session',
    'privacy_avatar': 'Privacy Avatar',
    'child_tag': 'Linked Child',
    'nav_home': 'Home',
    'nav_milestones': 'Milestones',
    'nav_schedule': 'Schedule',
    'nav_settings': 'Settings',
  };

  static const Map<String, String> _amharicDict = {
    'welcome_title': 'እንኳን ወደ ብራይትሳይድ በደህና መጡ',
    'welcome_sub': 'የልጅዎን እድገት በተሟላ ቴራፒ እና እንክብካቤ አብረን እናሳድጋለን።',
    'get_started': 'ይጀምሩ',
    'choose_lang': 'ቋንቋዎን ይምረጡ',
    'choose_lang_sub': 'ለመቀጠል የሚመርጡትን ቋንቋ ይምረጡ።',
    'continue_btn': 'ወደ መተግበሪያው ይቀጥሉ',
    'milestones': 'የልጅዎ ምዕራፎች',
    'milestones_sub': 'ዋና ዋና የእድገት ደረጃዎች እና ስኬቶች',
    'notes': 'የቴራፒስት ማስታወሻዎች እና አስተያየቶች',
    'notes_sub': 'የክፍለ ጊዜ ምልከታዎች እና ክሊኒካዊ አስተያየቶች',
    'therapy_breakdown': 'የቴራፒ ውጤት ዝርዝር',
    'therapy_breakdown_sub': 'በአራቱ የቴራፒ ዘርፎች የተገኘ ውጤት',
    'speech': 'የንግግር ቴራፒ (Speech)',
    'behavioral': 'የባህሪ ቴራፒ (Behavioral)',
    'academic': 'የትምህርት ቴራፒ (Academic)',
    'maintenance': 'የድጋፍ ቴራፒ (Maintenance)',
    'completed': 'ተጠናቋል',
    'in_progress': 'በሂደት ላይ',
    'next_session': 'ቀጣይ ቀጠሮ',
    'privacy_avatar': 'የግል አምሳያ',
    'child_tag': 'የእርስዎ ልጅ',
    'nav_home': 'መነሻ',
    'nav_milestones': 'ምዕራፎች',
    'nav_schedule': 'መርሐግብር',
    'nav_settings': 'ቅንብሮች',
  };

  // --- Current Role ---
  final UserRole _currentRole = UserRole.parent;
  UserRole get currentRole => _currentRole;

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

  // --- Students Data (Linked child for parent) ---
  late List<Student> _students;
  List<Student> get students => _students;

  late Student _selectedStudent;
  Student get selectedStudent => _selectedStudent;

  // --- Weekly Schedule Sessions ---
  late List<TherapySession> _sessions;
  List<TherapySession> get sessions => _sessions;

  // --- Announcements ---
  late List<CenterAnnouncement> _announcements;
  List<CenterAnnouncement> get announcements => _announcements;

  AppState() {
    _initializeData();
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

  void toggleSessionStatus(String sessionId) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final current = _sessions[index];
      _sessions[index] = TherapySession(
        id: current.id,
        studentName: current.studentName,
        studentCode: current.studentCode,
        therapistName: current.therapistName,
        therapyType: current.therapyType,
        dayOfWeek: current.dayOfWeek,
        time: current.time,
        room: current.room,
        isCompleted: !current.isCompleted,
      );
      notifyListeners();
    }
  }

  void _initializeData() {
    _students = [
      Student(
        id: 'std_1',
        code: 'ST_0001',
        name: 'Liam Davies',
        avatar: _availableAvatars[0],
        progressPercent: 0.70,
        totalReports: 5,
        nextSession: 'Jun 4 /26 • 8:00 - 10:00 AM',
        therapistName: 'Dr. Sarah Mitchell',
        programName: 'Behavioral & Sensory Integration Program',
        therapyBreakdown: const TherapyBreakdown(
          speech: 78.0,
          behavioral: 88.0,
          academic: 65.0,
          maintenance: 82.0,
        ),
        notes: const [
          TherapistNote(
            id: 'n1',
            author: 'Dr. Sarah Mitchell',
            date: 'Oct 14, 2026',
            category: 'Behavioral',
            content: 'Liam maintained sustained focus for 18 minutes during transition activities. Self-regulated using weighted vest techniques effectively.',
          ),
          TherapistNote(
            id: 'n2',
            author: 'Dr. Sarah Mitchell',
            date: 'Oct 10, 2026',
            category: 'Speech',
            content: 'Pronunciation of /s/ sound clusters showed noticeable clarity today. Liam responded eagerly to positive praise.',
          ),
          TherapistNote(
            id: 'n3',
            author: 'Marcus Vance, OTR/L',
            date: 'Oct 04, 2026',
            category: 'Academic',
            content: 'Stabilized grasp when cutting curves and holding adaptive pencil tools. Great coordination.',
          ),
        ],
        progressHistory: const [
          ProgressPoint(sessionIndex: 1, label: 'S1', score: 32, date: 'May 02'),
          ProgressPoint(sessionIndex: 2, label: 'S2', score: 45, date: 'May 09'),
          ProgressPoint(sessionIndex: 3, label: 'S3', score: 41, date: 'May 16'),
          ProgressPoint(sessionIndex: 4, label: 'S4', score: 68, date: 'May 23'),
          ProgressPoint(sessionIndex: 5, label: 'S5', score: 58, date: 'May 30'),
          ProgressPoint(sessionIndex: 6, label: 'S6', score: 70, date: 'Jun 04'),
        ],
        milestones: const [
          Milestone(
            id: 'm1',
            title: 'Visual Focus & Attention Span',
            description: 'Maintained sustained attention during structured task for 15+ minutes.',
            isCompleted: true,
            date: 'May 16, 2026',
          ),
          Milestone(
            id: 'm2',
            title: 'Verbal Prompt Response',
            description: 'Responded to two-step verbal directions without repetitive cueing.',
            isCompleted: true,
            date: 'May 23, 2026',
          ),
          Milestone(
            id: 'm3',
            title: 'Sensory Balance Regulation',
            description: 'Self-regulated sensory changes during transition exercise.',
            isCompleted: false,
            date: 'Target: Jun 11',
          ),
          Milestone(
            id: 'm4',
            title: 'Peer Collaborative Activity',
            description: 'Participate in shared group interaction for 10 minutes.',
            isCompleted: false,
            date: 'Target: Jun 18',
          ),
        ],
      ),
    ];

    _selectedStudent = _students[0];

    _sessions = const [
      TherapySession(
        id: 'ses_1',
        studentName: 'Liam Davies',
        studentCode: 'ST_0001',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Sensory Integration',
        dayOfWeek: 'Monday',
        time: '08:00 - 10:00 AM',
        room: 'Therapy Room 3',
        isCompleted: true,
      ),
      TherapySession(
        id: 'ses_4',
        studentName: 'Liam Davies',
        studentCode: 'ST_0001',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Behavioral Focus',
        dayOfWeek: 'Thursday',
        time: '09:00 - 10:30 AM',
        room: 'Quiet Suite 1',
        isCompleted: false,
      ),
    ];

    _announcements = const [
      CenterAnnouncement(
        id: 'an_1',
        title: 'Center Holiday Schedule Update',
        content: 'Therapy sessions on July 4th will be rescheduled. Families will receive personalized updates.',
        date: 'Today, 9:00 AM',
        tag: 'Center Notice',
      ),
    ];
  }
}
