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

  // --- Students Data (Linked children for parent) ---
  late List<Student> _students;
  List<Student> get students => _students;

  late Student _selectedStudent;
  Student get selectedStudent => _selectedStudent;

  // --- Session Notes (Replaces Reports) ---
  late List<SessionNote> _sessionNotes;
  List<SessionNote> get sessionNotes => _sessionNotes;

  // Filtered session notes for selected student (Strictly approved / parent_visible)
  List<SessionNote> get approvedNotesForSelectedChild =>
      _sessionNotes.where((note) => note.studentId == _selectedStudent.id && note.parentVisible).toList();

  // Latest approved session note
  SessionNote? get latestApprovedNote {
    final list = approvedNotesForSelectedChild;
    return list.isNotEmpty ? list.first : null;
  }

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
        status: newStatus,
      );
      notifyListeners();
    }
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
          behavioral: 88.0,
          academic: 70.0,
          maintenance: 85.0,
        ),
        notes: const [
          TherapistNote(
            id: 'n1',
            author: 'Dr. Sarah Mitchell',
            date: 'Oct 15, 2026',
            category: 'Speech',
            content: 'Liam initiated 8 spontaneous requests using 3-word verbal prompts today. Exceptional articulation progress.',
          ),
          TherapistNote(
            id: 'n2',
            author: 'Dr. Sarah Mitchell',
            date: 'Oct 12, 2026',
            category: 'Behavioral',
            content: 'Maintained sustained focus for 22 minutes during tabletop turn-taking with minimal gestural cueing.',
          ),
        ],
        progressHistory: const [
          ProgressPoint(sessionIndex: 1, label: 'S1', score: 38, date: 'Aug 04'),
          ProgressPoint(sessionIndex: 2, label: 'S2', score: 48, date: 'Aug 18'),
          ProgressPoint(sessionIndex: 3, label: 'S3', score: 55, date: 'Sep 01'),
          ProgressPoint(sessionIndex: 4, label: 'S4', score: 62, date: 'Sep 15'),
          ProgressPoint(sessionIndex: 5, label: 'S5', score: 71, date: 'Oct 01'),
          ProgressPoint(sessionIndex: 6, label: 'S6', score: 78, date: 'Oct 15'),
        ],
        milestones: const [
          Milestone(
            id: 'm1',
            title: 'Spontaneous 3-Word Requests',
            description: 'Uses "I want [item] please" across 80%+ of daily therapy opportunities.',
            isCompleted: true,
            date: 'Oct 15, 2026',
            category: 'Speech',
          ),
          Milestone(
            id: 'm2',
            title: 'Sustained Tabletop Attention (20+ min)',
            description: 'Maintained task engagement without task-avoidance behaviors.',
            isCompleted: true,
            date: 'Oct 08, 2026',
            category: 'Behavioral',
          ),
          Milestone(
            id: 'm3',
            title: 'Sensory Self-Regulation in Transitions',
            description: 'Independently puts on noise defenders and uses deep breathing.',
            isCompleted: false,
            date: 'Target: Nov 05, 2026',
            category: 'Sensory',
          ),
          Milestone(
            id: 'm4',
            title: 'Peer Collaborative Play Routine',
            description: 'Participate in shared block-building with peers for 15 uninterrupted minutes.',
            isCompleted: false,
            date: 'Target: Nov 20, 2026',
            category: 'Social',
          ),
        ],
      ),
      Student(
        id: 'std_2',
        code: 'ST-2024-0043',
        name: 'Maya Davies',
        avatar: _availableAvatars[3],
        progressPercent: 0.65,
        totalReports: 6,
        nextSession: 'Fri, Oct 19 • 10:00 - 11:30 AM',
        therapistName: 'Marcus Vance, OTR/L',
        programName: 'Occupational & Fine Motor Skill Program',
        dob: 'October 03, 2019',
        age: '6 yrs 8 mos',
        gender: 'Female',
        primaryDiagnosis: 'Sensory Processing & Fine Motor Dyspraxia',
        secondaryDiagnosis: 'Mild Bilateral Coordination Delay',
        supportLevel: 'Level 1 (Occupational Therapy Support)',
        medicalPrecautions: const [
          'Joint hypermobility caution: Use supportive table height.',
        ],
        allergies: const [
          'No known medical allergies.',
        ],
        sensoryProfile: const [
          'Tactile seeking: Enjoys play-dough, water beads, and textured fabrics.',
          'Responds well to rhythm-based hand clapping drills.',
        ],
        reinforcers: const [
          'Textured squishy balls & coloring pastels',
          'Musical xylophone games',
        ],
        registrationInfo: mayaRegistration,
        therapyBreakdown: const TherapyBreakdown(
          speech: 65.0,
          behavioral: 70.0,
          academic: 85.0,
          maintenance: 90.0,
        ),
        notes: const [
          TherapistNote(
            id: 'mn1',
            author: 'Marcus Vance, OTR/L',
            date: 'Oct 14, 2026',
            category: 'Maintenance',
            content: 'Maya completed tripod grasp pencil tracing with 80% border precision.',
          ),
        ],
        progressHistory: const [
          ProgressPoint(sessionIndex: 1, label: 'S1', score: 40, date: 'Aug 10'),
          ProgressPoint(sessionIndex: 2, label: 'S2', score: 50, date: 'Aug 24'),
          ProgressPoint(sessionIndex: 3, label: 'S3', score: 58, date: 'Sep 10'),
          ProgressPoint(sessionIndex: 4, label: 'S4', score: 65, date: 'Oct 05'),
        ],
        milestones: const [
          Milestone(
            id: 'mm1',
            title: 'Dynamic Tripod Pencil Grasp',
            description: 'Holds writing utensils with mature 3-finger grip for 10 minutes.',
            isCompleted: true,
            date: 'Oct 05, 2026',
            category: 'Motor',
          ),
          Milestone(
            id: 'mm2',
            title: 'Bilateral Scissor Cutting Precision',
            description: 'Cuts along 5cm curved paths without tearing paper.',
            isCompleted: false,
            date: 'Target: Nov 12, 2026',
            category: 'Motor',
          ),
        ],
      ),
    ];

    _selectedStudent = _students[0];

    // --- High Fidelity Session Notes (Strictly Approved / Parent Visible) ---
    _sessionNotes = [
      SessionNote(
        id: 'sn_1',
        sessionId: 'ses_101',
        studentId: 'std_1',
        date: 'Oct 15, 2026',
        time: '08:30 - 09:15 AM',
        durationMinutes: 45,
        therapistName: 'Dr. Sarah Mitchell',
        therapistSpecialization: 'Sensory & Speech Lead',
        discipline: 'Speech Therapy',
        room: 'Therapy Suite 3',
        summary:
            'During today’s session, Liam exhibited extraordinary focus, cheerful demeanor, and rapid communication growth. He spontaneously initiated 8 verbal requests using full 3-word sentences ("I want blue train please"). He engaged with shared tabletop turn-taking for over 22 minutes with minimal gestural prompting.',
        activitiesCompleted: const [
          'Structured turn-taking train track construction',
          'PECS visual requesting and vocal imitation game',
          'Kinetic sensory sand object hunt for calming regulation',
        ],
        studentResponse:
            'Liam was cheerful, energized, and receptive throughout. He successfully regulated transitions between toys using a 2-minute visual countdown timer without frustration.',
        behaviorObservations:
            'Slight auditory startle when classroom door closed firmly; Liam independently placed his hands over his ears and requested his weighted vest to settle within 45 seconds.',
        parentRecommendations: const [
          'Play the 2-choice naming game at dinner: Present two food items and wait for Liam to use a 3-word sentence ("I want apple") before offering the item.',
          'Reinforce the "Stop & Breathe" hand signal whenever switching between screen time and bath time.',
          'Read "Thomas & Friends" bedtime story, encouraging Liam to point to and name colors of the engines.',
        ],
        nextSessionFocus:
            'Expand phonetic clarity on consonant blends (/bl/, /tr/) and introduce peer-to-peer greeting routines with visual token rewards.',
        overallProgress: 'improved',
        skillsTargets: const [
          SkillTarget(
            title: 'Spontaneous 3-Word Verbal Requests',
            outcome: '85% accuracy (17/20 opportunities)',
            isTargetMet: true,
            category: 'Speech',
          ),
          SkillTarget(
            title: 'Shared Turn-Taking Engagement',
            outcome: '22 minutes sustained focus',
            isTargetMet: true,
            category: 'Behavioral',
          ),
          SkillTarget(
            title: 'Self-Regulation During Activity Transitions',
            outcome: '3 of 3 transitions completed smoothly',
            isTargetMet: true,
            category: 'Sensory',
          ),
        ],
        status: 'approved',
        parentVisible: true,
        feedbackList: [
          const SessionFeedbackItem(
            id: 'fb_1',
            sessionNoteId: 'sn_1',
            parentName: 'Eleanor Davies',
            sectionKey: 'Home Recommendations',
            feedbackText:
                'We tried the 2-choice game at dinner with apple and yogurt! He said "Want apple please". Should we prompt him for the word "more" as well?',
            status: 'handled',
            date: 'Oct 15, 2026',
            responseMessage:
                'That is wonderful progress, Eleanor! Yes, feel free to introduce "want more apple please" once he is comfortable with the 3-word base.',
            respondedBy: 'Dr. Sarah Mitchell',
          ),
        ],
      ),
      SessionNote(
        id: 'sn_2',
        sessionId: 'ses_100',
        studentId: 'std_1',
        date: 'Oct 12, 2026',
        time: '09:00 - 09:45 AM',
        durationMinutes: 45,
        therapistName: 'Dr. Sarah Mitchell',
        therapistSpecialization: 'Sensory & Speech Lead',
        discipline: 'Behavioral Therapy (ABA)',
        room: 'Quiet Suite 1',
        summary:
            'Great session centered on sustained tabletop attention. Liam completed 5 progressive matching trials and accepted verbal prompts cheerfully without elopement or resistance.',
        activitiesCompleted: const [
          '5-card color and animal matching sorting boards',
          'Token economy board practice (earning 5 golden stars for puzzle completion)',
          'Gross motor balance ball decompression',
        ],
        studentResponse:
            'Warm, cooperative, and attentive. Showed proud smiles whenever placing stars on his reinforcement board.',
        behaviorObservations:
            'Zero task refusal behaviors recorded. Hand flapping occurred briefly when happy, but did not disrupt task execution.',
        parentRecommendations: const [
          'Practice counting stars together on a 5-token chart when putting toys back into storage bins.',
          'Offer deep-pressure hugs or shoulder squeezes before starting bedtime reading.',
        ],
        nextSessionFocus:
            'Introduce cooperative puzzle completion with clinician sitting alongside.',
        overallProgress: 'stable',
        skillsTargets: const [
          SkillTarget(
            title: 'Tabletop Task Completion (5 stars)',
            outcome: '5/5 tokens achieved',
            isTargetMet: true,
            category: 'Behavioral',
          ),
          SkillTarget(
            title: 'Accepting Directional Prompts',
            outcome: '90% compliance on 1st prompt',
            isTargetMet: true,
            category: 'Compliance',
          ),
        ],
        status: 'approved',
        parentVisible: true,
        feedbackList: const [],
      ),
      SessionNote(
        id: 'sn_3',
        sessionId: 'ses_099',
        studentId: 'std_1',
        date: 'Oct 08, 2026',
        time: '08:30 - 09:15 AM',
        durationMinutes: 45,
        therapistName: 'Marcus Vance, OTR/L',
        therapistSpecialization: 'Occupational Therapy Specialist',
        discipline: 'Occupational Therapy',
        room: 'Sensory Gym B',
        summary:
            'Focused on sensory modulation and tactile integration. Liam explored three different textured bins (foam, water beads, rice) with positive curiosity and good bilateral motor coordination.',
        activitiesCompleted: const [
          'Texture scavenger hunt in kinetic bins',
          'Platform swing rocking with visual targets',
          'Pincer grasp tweezer transfers with fuzzy pom-poms',
        ],
        studentResponse:
            'Initially hesitant around moist water beads, but warmed up after clinician modeled scooping with cup.',
        behaviorObservations:
            'Sensory processing is progressing well. Calming time decreased from 4 minutes to under 1 minute after swing work.',
        parentRecommendations: const [
          'Incorporate sensory bin exploration at home with dried beans or uncooked pasta.',
          'Use child-safe tongs during snack time to pick up pretzel sticks or grapes.',
        ],
        nextSessionFocus:
            'Work on two-handed coordination (holding bowl with one hand while stirring with the other).',
        overallProgress: 'improved',
        skillsTargets: const [
          SkillTarget(
            title: 'Tactile Tolerance to New Textures',
            outcome: 'Explored beads for 8+ continuous minutes',
            isTargetMet: true,
            category: 'Sensory',
          ),
          SkillTarget(
            title: 'Pincer Grasp Pom-Pom Transfers',
            outcome: '12 successful transfers with tongs',
            isTargetMet: true,
            category: 'Motor',
          ),
        ],
        status: 'approved',
        parentVisible: true,
        feedbackList: const [],
      ),
    ];

    _sessions = const [
      TherapySession(
        id: 'ses_1',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Speech Therapy',
        dayOfWeek: 'Monday',
        time: '08:30 - 09:15 AM',
        room: 'Therapy Suite 3',
        isCompleted: true,
        status: 'completed',
      ),
      TherapySession(
        id: 'ses_2',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Behavioral Therapy (ABA)',
        dayOfWeek: 'Wednesday',
        time: '08:30 - 09:15 AM',
        room: 'Quiet Suite 1',
        isCompleted: true,
        status: 'completed',
      ),
      TherapySession(
        id: 'ses_3',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Marcus Vance, OTR/L',
        therapyType: 'Occupational Therapy',
        dayOfWeek: 'Thursday',
        time: '09:00 - 09:45 AM',
        room: 'Sensory Gym B',
        isCompleted: false,
        status: 'in_progress', // Active right now!
      ),
      TherapySession(
        id: 'ses_4',
        studentName: 'Liam Davies',
        studentCode: 'ST-2024-0042',
        therapistName: 'Dr. Sarah Mitchell',
        therapyType: 'Speech & Language',
        dayOfWeek: 'Friday',
        time: '08:30 - 09:15 AM',
        room: 'Therapy Suite 3',
        isCompleted: false,
        status: 'scheduled',
      ),
    ];

    _announcements = const [
      CenterAnnouncement(
        id: 'an_1',
        title: 'Fall Sensory Exploration Fair',
        content:
            'Join us next Saturday from 10:00 AM - 1:00 PM for family sensory play, clinician Q&A, and adaptive social games.',
        date: 'Today, 09:00 AM',
        tag: 'Clinic Event',
      ),
      CenterAnnouncement(
        id: 'an_2',
        title: 'Care Plan Review Reminders',
        content:
            'Quarterly review meetings with clinical supervisors are now open for scheduling through reception.',
        date: 'Yesterday',
        tag: 'Clinical Care',
      ),
    ];
  }
}

