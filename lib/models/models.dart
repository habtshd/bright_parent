import 'package:flutter/material.dart';

enum UserRole {
  parent('Parent Portal', Icons.family_restroom_outlined),
  therapist('Therapist Portal', Icons.medical_services_outlined);

  final String label;
  final IconData icon;
  const UserRole(this.label, this.icon);
}

enum AppLanguage {
  english('English', 'EN'),
  amharic('አማርኛ', 'AM');

  final String label;
  final String code;
  const AppLanguage(this.label, this.code);
}

enum GoalProgressState {
  notStarted('Not Started', Color(0xFF64748B)),
  inProgress('In Progress', Color(0xFF3B82F6)),
  consistent('Consistent', Color(0xFFF59E0B)),
  achieved('Achieved', Color(0xFF10B981));

  final String label;
  final Color color;
  const GoalProgressState(this.label, this.color);
}

class StudentAvatar {
  final String id;
  final String label;
  final String code;
  final Color badgeColor;

  const StudentAvatar({
    required this.id,
    required this.label,
    required this.code,
    required this.badgeColor,
  });
}

class ProgressPoint {
  final int sessionIndex;
  final String label;
  final double score; // 0 to 100
  final String date;

  const ProgressPoint({
    required this.sessionIndex,
    required this.label,
    required this.score,
    required this.date,
  });
}

class Milestone {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final String date;
  final String category;

  const Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.date,
    this.category = 'General',
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['name']?.toString() ?? 'Developmental Milestone',
      description: json['description']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true || json['awardedAt'] != null || json['achievedAt'] != null,
      date: json['awardedAt']?.toString() ?? json['achievedAt']?.toString() ?? json['date']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
    );
  }
}

/// 4-Category Therapy Breakdown in Distinct Colors
class TherapyBreakdown {
  final double speech;       // 0 - 100 (Speech Therapy)
  final double behavioral;   // 0 - 100 (Behavioral Therapy)
  final double academic;     // 0 - 100 (Academic Therapy)
  final double maintenance;  // 0 - 100 (Maintenance / Occupational Therapy)

  const TherapyBreakdown({
    required this.speech,
    required this.behavioral,
    required this.academic,
    required this.maintenance,
  });

  TherapyBreakdown copyWith({
    double? speech,
    double? behavioral,
    double? academic,
    double? maintenance,
  }) {
    return TherapyBreakdown(
      speech: speech ?? this.speech,
      behavioral: behavioral ?? this.behavioral,
      academic: academic ?? this.academic,
      maintenance: maintenance ?? this.maintenance,
    );
  }
}

class TherapistNote {
  final String id;
  final String author;
  final String date;
  final String content;
  final String category; // 'Speech', 'Behavioral', 'Academic', 'Maintenance', 'General'

  const TherapistNote({
    required this.id,
    required this.author,
    required this.date,
    required this.content,
    required this.category,
  });
}

class SkillTarget {
  final String title;
  final String outcome;
  final bool isTargetMet;
  final String category;

  const SkillTarget({
    required this.title,
    required this.outcome,
    required this.isTargetMet,
    required this.category,
  });
}

class SessionFeedbackItem {
  final String id;
  final String sessionNoteId;
  final String parentName;
  final String sectionKey; // 'Home Recommendations', 'Skill Goals', 'Behavioral Observations', 'Entire Note'
  final String feedbackText;
  final String status; // 'waiting', 'handled'
  final String date;
  final String? responseMessage;
  final String? respondedBy;

  const SessionFeedbackItem({
    required this.id,
    required this.sessionNoteId,
    required this.parentName,
    required this.sectionKey,
    required this.feedbackText,
    required this.status,
    required this.date,
    this.responseMessage,
    this.respondedBy,
  });
}

class SessionNote {
  final String id;
  final String sessionId;
  final String studentId;
  final String date;
  final String time;
  final int durationMinutes;
  final String therapistName;
  final String therapistSpecialization;
  final String discipline; // 'Speech Therapy', 'Behavioral Therapy (ABA)', 'Occupational Therapy', 'Academic'
  final String room;
  final String summary; // Warm narrative overview for parents
  final List<String> activitiesCompleted;
  final String studentResponse;
  final String behaviorObservations;
  final List<String> parentRecommendations; // ⭐️ "What You Can Practice At Home"
  final String nextSessionFocus;
  final String overallProgress; // 'improved', 'stable', 'needs_attention'
  final List<SkillTarget> skillsTargets;
  final String status; // 'approved', 'reviewed', 'draft'
  final bool parentVisible;
  final List<SessionFeedbackItem> feedbackList;

  // Dual-view clinical additions
  final String? clinicalNarrative;
  final Map<String, dynamic>? rawMetrics;

  const SessionNote({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.date,
    required this.time,
    required this.durationMinutes,
    required this.therapistName,
    required this.therapistSpecialization,
    required this.discipline,
    required this.room,
    required this.summary,
    required this.activitiesCompleted,
    required this.studentResponse,
    required this.behaviorObservations,
    required this.parentRecommendations,
    required this.nextSessionFocus,
    required this.overallProgress,
    required this.skillsTargets,
    required this.status,
    this.parentVisible = true,
    this.feedbackList = const [],
    this.clinicalNarrative,
    this.rawMetrics,
  });

  SessionNote copyWith({
    String? id,
    String? sessionId,
    String? studentId,
    String? date,
    String? time,
    int? durationMinutes,
    String? therapistName,
    String? therapistSpecialization,
    String? discipline,
    String? room,
    String? summary,
    List<String>? activitiesCompleted,
    String? studentResponse,
    String? behaviorObservations,
    List<String>? parentRecommendations,
    String? nextSessionFocus,
    String? overallProgress,
    List<SkillTarget>? skillsTargets,
    String? status,
    bool? parentVisible,
    List<SessionFeedbackItem>? feedbackList,
    String? clinicalNarrative,
    Map<String, dynamic>? rawMetrics,
  }) {
    return SessionNote(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      time: time ?? this.time,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      therapistName: therapistName ?? this.therapistName,
      therapistSpecialization: therapistSpecialization ?? this.therapistSpecialization,
      discipline: discipline ?? this.discipline,
      room: room ?? this.room,
      summary: summary ?? this.summary,
      activitiesCompleted: activitiesCompleted ?? this.activitiesCompleted,
      studentResponse: studentResponse ?? this.studentResponse,
      behaviorObservations: behaviorObservations ?? this.behaviorObservations,
      parentRecommendations: parentRecommendations ?? this.parentRecommendations,
      nextSessionFocus: nextSessionFocus ?? this.nextSessionFocus,
      overallProgress: overallProgress ?? this.overallProgress,
      skillsTargets: skillsTargets ?? this.skillsTargets,
      status: status ?? this.status,
      parentVisible: parentVisible ?? this.parentVisible,
      feedbackList: feedbackList ?? this.feedbackList,
      clinicalNarrative: clinicalNarrative ?? this.clinicalNarrative,
      rawMetrics: rawMetrics ?? this.rawMetrics,
    );
  }
}

class StudentRegistrationInfo {
  final String studentCode;
  final String enrollmentDate;
  final String enrollmentStatus;
  final String carePlanCycle;
  final String primaryParentName;
  final String parentRelationship;
  final String parentPhone;
  final String parentEmail;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String leadTherapist;
  final String supervisingDirector;
  final String room;
  final String weeklyFrequency;
  final bool consentFormSigned;
  final bool medicalReleaseSigned;
  final bool photoConsent;

  const StudentRegistrationInfo({
    required this.studentCode,
    required this.enrollmentDate,
    required this.enrollmentStatus,
    required this.carePlanCycle,
    required this.primaryParentName,
    required this.parentRelationship,
    required this.parentPhone,
    required this.parentEmail,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.leadTherapist,
    required this.supervisingDirector,
    required this.room,
    required this.weeklyFrequency,
    this.consentFormSigned = true,
    this.medicalReleaseSigned = true,
    this.photoConsent = false,
  });
}

/// Care Plan Goal Model
class CarePlanGoal {
  final String id;
  final String studentId;
  final String title;
  final String description;
  final String domain; // 'Speech', 'Behavioral', 'Motor', 'Social'
  final GoalProgressState state;
  final double baselineScore;
  final double currentScore;
  final double targetScore;
  final String targetCriteria; // e.g. "80% accuracy across 3 sessions"
  final String lastEvaluatedDate;
  final List<String> taskBreakdown;

  const CarePlanGoal({
    required this.id,
    required this.studentId,
    required this.title,
    required this.description,
    required this.domain,
    required this.state,
    required this.baselineScore,
    required this.currentScore,
    required this.targetScore,
    required this.targetCriteria,
    required this.lastEvaluatedDate,
    required this.taskBreakdown,
  });

  CarePlanGoal copyWith({
    String? id,
    String? studentId,
    String? title,
    String? description,
    String? domain,
    GoalProgressState? state,
    double? baselineScore,
    double? currentScore,
    double? targetScore,
    String? targetCriteria,
    String? lastEvaluatedDate,
    List<String>? taskBreakdown,
  }) {
    return CarePlanGoal(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      title: title ?? this.title,
      description: description ?? this.description,
      domain: domain ?? this.domain,
      state: state ?? this.state,
      baselineScore: baselineScore ?? this.baselineScore,
      currentScore: currentScore ?? this.currentScore,
      targetScore: targetScore ?? this.targetScore,
      targetCriteria: targetCriteria ?? this.targetCriteria,
      lastEvaluatedDate: lastEvaluatedDate ?? this.lastEvaluatedDate,
      taskBreakdown: taskBreakdown ?? this.taskBreakdown,
    );
  }

  factory CarePlanGoal.fromJson(Map<String, dynamic> json, {String studentId = ''}) {
    final statusStr = (json['status']?.toString() ?? '').toUpperCase();
    GoalProgressState state = GoalProgressState.inProgress;
    if (statusStr == 'COMPLETED' || statusStr == 'ACHIEVED') {
      state = GoalProgressState.achieved;
    } else if (statusStr == 'CONSISTENT') {
      state = GoalProgressState.consistent;
    } else if (statusStr == 'NOT_STARTED') {
      state = GoalProgressState.notStarted;
    }

    return CarePlanGoal(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? studentId,
      title: json['title']?.toString() ?? 'Therapy Target',
      description: json['description']?.toString() ?? json['summary']?.toString() ?? '',
      domain: json['category']?.toString() ?? json['domain']?.toString() ?? 'Speech',
      state: state,
      baselineScore: (json['baselineScore'] as num?)?.toDouble() ?? 20.0,
      currentScore: (json['currentScore'] as num?)?.toDouble() ?? (state == GoalProgressState.achieved ? 100.0 : 65.0),
      targetScore: (json['targetScore'] as num?)?.toDouble() ?? 80.0,
      targetCriteria: json['targetCriteria']?.toString() ?? json['targetDate']?.toString() ?? 'Clinical Target',
      lastEvaluatedDate: json['lastEvaluatedDate']?.toString() ?? json['updatedAt']?.toString() ?? 'Active Cycle',
      taskBreakdown: json['taskBreakdown'] is List
          ? (json['taskBreakdown'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }
}

/// Progress Badge Definition & Student Award
class BadgeDefinition {
  final String key;
  final String name;
  final String iconKey;
  final String description;
  final String category;
  final Color badgeColor;

  const BadgeDefinition({
    required this.key,
    required this.name,
    required this.iconKey,
    required this.description,
    required this.category,
    required this.badgeColor,
  });
}

class StudentBadgeAward {
  final String id;
  final String studentId;
  final String badgeKey;
  final String badgeName;
  final String badgeDescription;
  final String therapistNote;
  final String awardedDate;
  final String weekStartDate;
  final String weekEndDate;
  final String therapistName;
  final bool isCelebrated;

  const StudentBadgeAward({
    required this.id,
    required this.studentId,
    required this.badgeKey,
    required this.badgeName,
    required this.badgeDescription,
    required this.therapistNote,
    required this.awardedDate,
    required this.weekStartDate,
    required this.weekEndDate,
    required this.therapistName,
    this.isCelebrated = false,
  });

  factory StudentBadgeAward.fromJson(Map<String, dynamic> json, {String studentId = ''}) {
    return StudentBadgeAward(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? studentId,
      badgeKey: json['badgeKey']?.toString() ?? json['badge']?['key']?.toString() ?? 'star',
      badgeName: json['badgeName']?.toString() ?? json['badge']?['name']?.toString() ?? json['title']?.toString() ?? 'Weekly Achievement',
      badgeDescription: json['badgeDescription']?.toString() ?? json['badge']?['description']?.toString() ?? json['description']?.toString() ?? '',
      therapistNote: json['therapistNote']?.toString() ?? json['note']?.toString() ?? '',
      awardedDate: json['awardedAt']?.toString() ?? json['date']?.toString() ?? '',
      weekStartDate: json['weekStartDate']?.toString() ?? '',
      weekEndDate: json['weekEndDate']?.toString() ?? '',
      therapistName: json['therapistName']?.toString() ?? json['therapist']?['name']?.toString() ?? 'Lead Clinician',
      isCelebrated: json['isCelebrated'] == true,
    );
  }
}

/// Therapist Advice Item
class TherapistAdviceItem {
  final String id;
  final String studentId;
  final String title;
  final String body;
  final String relatedSkill;
  final String date;
  final String authorName;
  final bool parentVisible;
  final bool isArchived;

  const TherapistAdviceItem({
    required this.id,
    required this.studentId,
    required this.title,
    required this.body,
    required this.relatedSkill,
    required this.date,
    required this.authorName,
    this.parentVisible = true,
    this.isArchived = false,
  });

  factory TherapistAdviceItem.fromJson(Map<String, dynamic> json, {String studentId = ''}) {
    return TherapistAdviceItem(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? studentId,
      title: json['title']?.toString() ?? 'Clinical Guidance',
      body: json['body']?.toString() ?? json['advice']?.toString() ?? '',
      relatedSkill: json['relatedSkill']?.toString() ?? json['skill']?.toString() ?? 'Therapy Target',
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? '',
      authorName: json['authorName']?.toString() ?? json['therapist']?['name']?.toString() ?? 'Therapist',
      parentVisible: json['parentVisible'] != false,
      isArchived: json['isArchived'] == true,
    );
  }
}

/// Home Support Article Item
class HomeSupportArticleItem {
  final String id;
  final String title;
  final String category;
  final String summary;
  final String content;
  final String readTimeMinutes;
  final String? assignedToStudentId;
  final String? therapistCustomNote;
  final String? assignedDate;

  const HomeSupportArticleItem({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.content,
    required this.readTimeMinutes,
    this.assignedToStudentId,
    this.therapistCustomNote,
    this.assignedDate,
  });
}

/// Pre-Session Preparation Data
class SessionPreparationData {
  final String sessionId;
  final String studentId;
  final bool isPrepared;
  final String? preparedAt;
  final List<String> selectedObjectiveIds;
  final List<String> plannedActivities;
  final List<String> selectedReinforcers;
  final List<String> selectedMaterials;
  final List<String> targetedVocabulary;
  final String clinicalNotes;

  const SessionPreparationData({
    required this.sessionId,
    required this.studentId,
    this.isPrepared = false,
    this.preparedAt,
    this.selectedObjectiveIds = const [],
    this.plannedActivities = const [],
    this.selectedReinforcers = const [],
    this.selectedMaterials = const [],
    this.targetedVocabulary = const [],
    this.clinicalNotes = '',
  });

  SessionPreparationData copyWith({
    String? sessionId,
    String? studentId,
    bool? isPrepared,
    String? preparedAt,
    List<String>? selectedObjectiveIds,
    List<String>? plannedActivities,
    List<String>? selectedReinforcers,
    List<String>? selectedMaterials,
    List<String>? targetedVocabulary,
    String? clinicalNotes,
  }) {
    return SessionPreparationData(
      sessionId: sessionId ?? this.sessionId,
      studentId: studentId ?? this.studentId,
      isPrepared: isPrepared ?? this.isPrepared,
      preparedAt: preparedAt ?? this.preparedAt,
      selectedObjectiveIds: selectedObjectiveIds ?? this.selectedObjectiveIds,
      plannedActivities: plannedActivities ?? this.plannedActivities,
      selectedReinforcers: selectedReinforcers ?? this.selectedReinforcers,
      selectedMaterials: selectedMaterials ?? this.selectedMaterials,
      targetedVocabulary: targetedVocabulary ?? this.targetedVocabulary,
      clinicalNotes: clinicalNotes ?? this.clinicalNotes,
    );
  }
}

/// Live Observation Tally Item
class ObservationTally {
  final String id;
  final String label;
  final String category;
  int count;

  ObservationTally({
    required this.id,
    required this.label,
    required this.category,
    this.count = 0,
  });
}

class Student {
  final String id;
  final String code;
  final String name;
  final StudentAvatar avatar;
  final double progressPercent;
  final int totalReports;
  final String nextSession;
  final String therapistName;
  final String programName;
  final List<ProgressPoint> progressHistory;
  final List<Milestone> milestones;
  final TherapyBreakdown therapyBreakdown;
  final List<TherapistNote> notes;

  // Detailed Clinical Dossier
  final String dob;
  final String age;
  final String gender;
  final String primaryDiagnosis;
  final String secondaryDiagnosis;
  final String supportLevel;
  final List<String> medicalPrecautions;
  final List<String> allergies;
  final List<String> sensoryProfile;
  final List<String> reinforcers;

  // Risk Level
  final String riskLevel; // 'Low', 'Medium', 'High'
  final double recentScoreChange; // e.g. +4.2%

  // Registration & Enrollment Info
  final StudentRegistrationInfo registrationInfo;

  const Student({
    required this.id,
    required this.code,
    required this.name,
    required this.avatar,
    required this.progressPercent,
    required this.totalReports,
    required this.nextSession,
    required this.therapistName,
    required this.programName,
    required this.progressHistory,
    required this.milestones,
    required this.therapyBreakdown,
    required this.dob,
    required this.age,
    required this.gender,
    required this.primaryDiagnosis,
    required this.secondaryDiagnosis,
    required this.supportLevel,
    required this.medicalPrecautions,
    required this.allergies,
    required this.sensoryProfile,
    required this.reinforcers,
    required this.registrationInfo,
    this.notes = const [],
    this.riskLevel = 'Low',
    this.recentScoreChange = 4.5,
  });

  Student copyWith({
    String? id,
    String? code,
    String? name,
    StudentAvatar? avatar,
    double? progressPercent,
    int? totalReports,
    String? nextSession,
    String? therapistName,
    String? programName,
    List<ProgressPoint>? progressHistory,
    List<Milestone>? milestones,
    TherapyBreakdown? therapyBreakdown,
    List<TherapistNote>? notes,
    String? dob,
    String? age,
    String? gender,
    String? primaryDiagnosis,
    String? secondaryDiagnosis,
    String? supportLevel,
    List<String>? medicalPrecautions,
    List<String>? allergies,
    List<String>? sensoryProfile,
    List<String>? reinforcers,
    StudentRegistrationInfo? registrationInfo,
    String? riskLevel,
    double? recentScoreChange,
  }) {
    return Student(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      progressPercent: progressPercent ?? this.progressPercent,
      totalReports: totalReports ?? this.totalReports,
      nextSession: nextSession ?? this.nextSession,
      therapistName: therapistName ?? this.therapistName,
      programName: programName ?? this.programName,
      progressHistory: progressHistory ?? this.progressHistory,
      milestones: milestones ?? this.milestones,
      therapyBreakdown: therapyBreakdown ?? this.therapyBreakdown,
      notes: notes ?? this.notes,
      dob: dob ?? this.dob,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      primaryDiagnosis: primaryDiagnosis ?? this.primaryDiagnosis,
      secondaryDiagnosis: secondaryDiagnosis ?? this.secondaryDiagnosis,
      supportLevel: supportLevel ?? this.supportLevel,
      medicalPrecautions: medicalPrecautions ?? this.medicalPrecautions,
      allergies: allergies ?? this.allergies,
      sensoryProfile: sensoryProfile ?? this.sensoryProfile,
      reinforcers: reinforcers ?? this.reinforcers,
      registrationInfo: registrationInfo ?? this.registrationInfo,
      riskLevel: riskLevel ?? this.riskLevel,
      recentScoreChange: recentScoreChange ?? this.recentScoreChange,
    );
  }
}

class TherapySession {
  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String therapistName;
  final String therapyType;
  final String dayOfWeek;
  final String time;
  final String room;
  final bool isCompleted;
  final String status; // 'scheduled', 'checked_in', 'in_progress', 'completed', 'postponed', 'cancelled'
  
  // Therapist execution metadata
  final String preparationStatus; // 'not_started', 'draft', 'prepared'
  final bool hasReport;
  final String reportStatus; // 'none', 'draft', 'submitted', 'approved'
  final String? actualStartTime;
  final String? actualEndTime;
  final String? postponementReason;
  final String? internalNote;
  final bool notifyParent;

  const TherapySession({
    required this.id,
    this.studentId = 'std_1',
    required this.studentName,
    required this.studentCode,
    required this.therapistName,
    required this.therapyType,
    required this.dayOfWeek,
    required this.time,
    required this.room,
    this.isCompleted = false,
    this.status = 'scheduled',
    this.preparationStatus = 'not_started',
    this.hasReport = false,
    this.reportStatus = 'none',
    this.actualStartTime,
    this.actualEndTime,
    this.postponementReason,
    this.internalNote,
    this.notifyParent = false,
  });

  TherapySession copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentCode,
    String? therapistName,
    String? therapyType,
    String? dayOfWeek,
    String? time,
    String? room,
    bool? isCompleted,
    String? status,
    String? preparationStatus,
    bool? hasReport,
    String? reportStatus,
    String? actualStartTime,
    String? actualEndTime,
    String? postponementReason,
    String? internalNote,
    bool? notifyParent,
  }) {
    return TherapySession(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentCode: studentCode ?? this.studentCode,
      therapistName: therapistName ?? this.therapistName,
      therapyType: therapyType ?? this.therapyType,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      time: time ?? this.time,
      room: room ?? this.room,
      isCompleted: isCompleted ?? this.isCompleted,
      status: status ?? this.status,
      preparationStatus: preparationStatus ?? this.preparationStatus,
      hasReport: hasReport ?? this.hasReport,
      reportStatus: reportStatus ?? this.reportStatus,
      actualStartTime: actualStartTime ?? this.actualStartTime,
      actualEndTime: actualEndTime ?? this.actualEndTime,
      postponementReason: postponementReason ?? this.postponementReason,
      internalNote: internalNote ?? this.internalNote,
      notifyParent: notifyParent ?? this.notifyParent,
    );
  }
}

class CenterAnnouncement {
  final String id;
  final String title;
  final String content;
  final String date;
  final String tag;

  const CenterAnnouncement({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.tag,
  });

  factory CenterAnnouncement.fromJson(Map<String, dynamic> json) {
    return CenterAnnouncement(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Announcement',
      content: json['body']?.toString() ?? json['content']?.toString() ?? '',
      date: json['createdAt']?.toString() ?? json['date']?.toString() ?? '',
      tag: json['priority']?.toString() ?? json['tag']?.toString() ?? 'General',
    );
  }
}

class InvoiceItem {
  final String id;
  final String invoiceNumber;
  final String studentId;
  final String title;
  final String billingPeriod;
  final double amountETB;
  final String status; // 'PAID', 'PENDING', 'OVERDUE'
  final String dueDate;
  final String? paidAt;
  final String? receiptNumber;
  final String? paymentMethod;
  final String? chapaReference;

  const InvoiceItem({
    required this.id,
    required this.invoiceNumber,
    required this.studentId,
    required this.title,
    required this.billingPeriod,
    required this.amountETB,
    required this.status,
    required this.dueDate,
    this.paidAt,
    this.receiptNumber,
    this.paymentMethod,
    this.chapaReference,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    String? paidAtStr = json['paidAt']?.toString();
    String? receipt;
    String? method;
    String? chapaRef;

    if (json['payments'] is List && (json['payments'] as List).isNotEmpty) {
      final p = (json['payments'] as List).first;
      if (p is Map<String, dynamic>) {
        paidAtStr ??= p['createdAt']?.toString();
        receipt = p['receiptNumber']?.toString() ?? p['id']?.toString();
        method = p['paymentMethod']?.toString() ?? 'Telebirr via Chapa';
        chapaRef = p['txRef']?.toString() ?? p['chapaReference']?.toString();
      }
    }

    final double amount = (json['amount'] is num)
        ? (json['amount'] as num).toDouble()
        : (double.tryParse(json['amount']?.toString() ?? '') ??
            (json['amountETB'] is num ? (json['amountETB'] as num).toDouble() : 0.0));

    final String rawStatus = (json['status']?.toString() ?? 'PENDING').toUpperCase();

    return InvoiceItem(
      id: json['id']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? 'INV-${(json['id']?.toString() ?? '000000').substring(0, 6)}',
      studentId: json['studentId']?.toString() ?? '',
      title: json['title']?.toString() ?? json['description']?.toString() ?? 'Monthly Tuition & Therapy',
      billingPeriod: json['billingPeriod']?.toString() ?? 'Current Period',
      amountETB: amount,
      status: rawStatus == 'COMPLETED' ? 'PAID' : rawStatus,
      dueDate: json['dueDate']?.toString() ?? 'Due upon receipt',
      paidAt: paidAtStr,
      receiptNumber: receipt,
      paymentMethod: method,
      chapaReference: chapaRef,
    );
  }
}

class ParentNotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final String category; // 'note', 'schedule', 'award', 'billing', 'message'
  final bool isRead;
  final String? targetId;

  const ParentNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.category,
    this.isRead = false,
    this.targetId,
  });

  factory ParentNotificationItem.fromJson(Map<String, dynamic> json) {
    String cat = 'note';
    final type = (json['type']?.toString() ?? json['category']?.toString() ?? '').toLowerCase();
    if (type.contains('sched') || type.contains('session')) {
      cat = 'schedule';
    } else if (type.contains('award') || type.contains('badge') || type.contains('milestone')) {
      cat = 'award';
    } else if (type.contains('bill') || type.contains('pay') || type.contains('invoice')) {
      cat = 'billing';
    } else if (type.contains('msg') || type.contains('message') || type.contains('chat')) {
      cat = 'message';
    }

    return ParentNotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notification',
      message: json['text']?.toString() ?? json['message']?.toString() ?? json['body']?.toString() ?? '',
      timeAgo: json['createdAt']?.toString() ?? json['timeAgo']?.toString() ?? 'Recently',
      category: cat,
      isRead: json['read'] == true || json['isRead'] == true,
      targetId: json['sessionId']?.toString() ?? json['reportId']?.toString() ?? json['targetId']?.toString(),
    );
  }

  ParentNotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? timeAgo,
    String? category,
    bool? isRead,
    String? targetId,
  }) {
    return ParentNotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timeAgo: timeAgo ?? this.timeAgo,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      targetId: targetId ?? this.targetId,
    );
  }
}

/// Exact Miniapp Domain Models matching Brightside-Miniapp types/parent.ts
class ParentChildSummary {
  final String id;
  final String fullName;
  final String firstName;
  final String lastName;
  final String? preferredName;
  final int age;
  final String? dob;
  final String? profilePhotoUrl;
  final String status;
  final String progressMessage;
  final List<String> therapyFocus;

  const ParentChildSummary({
    required this.id,
    required this.fullName,
    required this.firstName,
    required this.lastName,
    this.preferredName,
    required this.age,
    this.dob,
    this.profilePhotoUrl,
    required this.status,
    required this.progressMessage,
    required this.therapyFocus,
  });

  factory ParentChildSummary.fromJson(Map<String, dynamic> json) {
    final focusList = <String>[];
    if (json['therapyFocus'] is List) {
      for (final item in json['therapyFocus']) {
        if (item is Map && item['label'] != null) {
          focusList.add(item['label'].toString());
        } else if (item is String) {
          focusList.add(item);
        }
      }
    }
    return ParentChildSummary(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? 'Child',
      firstName: json['firstName']?.toString() ?? 'Child',
      lastName: json['lastName']?.toString() ?? '',
      preferredName: json['preferredName']?.toString(),
      age: int.tryParse(json['age']?.toString() ?? '') ?? 4,
      dob: json['dob']?.toString(),
      profilePhotoUrl: json['profilePhotoUrl']?.toString(),
      status: json['status']?.toString() ?? 'Active Therapy',
      progressMessage: json['progressMessage']?.toString() ?? 'Making steady progress 🌱',
      therapyFocus: focusList.isNotEmpty ? focusList : const ['Speech Therapy', 'ABA Support'],
    );
  }
}

class ParentUpcomingSession {
  final String id;
  final String serviceName;
  final String sessionDate;
  final String formattedTime;
  final String therapistName;
  final String? location;
  final String status;

  const ParentUpcomingSession({
    required this.id,
    required this.serviceName,
    required this.sessionDate,
    required this.formattedTime,
    required this.therapistName,
    this.location,
    required this.status,
  });

  factory ParentUpcomingSession.fromJson(Map<String, dynamic> json) {
    String clinician = 'Clinical Therapist';
    if (json['therapistName'] != null) {
      clinician = json['therapistName'].toString();
    } else if (json['therapist'] is Map) {
      final t = json['therapist'] as Map;
      clinician = t['fullName']?.toString() ?? t['name']?.toString() ?? 'Clinical Therapist';
    }

    return ParentUpcomingSession(
      id: json['id']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ??
          json['sessionType']?.toString() ??
          json['type']?.toString() ??
          'Therapy Session',
      sessionDate: json['sessionDate']?.toString() ?? json['date']?.toString() ?? '',
      formattedTime: json['formattedTime']?.toString() ?? json['time']?.toString() ?? '09:00 AM',
      therapistName: clinician,
      location: json['location']?.toString() ?? 'Therapy Suite',
      status: json['status']?.toString() ?? 'upcoming',
    );
  }
}

class ParentProgressHighlight {
  final String id;
  final String dateStr;
  final String domainTitle;
  final String statusText;
  final String achievementText;
  final String? therapistName;

  const ParentProgressHighlight({
    required this.id,
    required this.dateStr,
    required this.domainTitle,
    required this.statusText,
    required this.achievementText,
    this.therapistName,
  });

  factory ParentProgressHighlight.fromJson(Map<String, dynamic> json) {
    return ParentProgressHighlight(
      id: json['id']?.toString() ?? '',
      dateStr: json['dateStr']?.toString() ?? 'This Week',
      domainTitle: json['domainTitle']?.toString() ?? 'Developmental Progress',
      statusText: json['statusText']?.toString() ?? 'Mastered',
      achievementText: json['achievementText']?.toString() ?? 'Demonstrated spontaneous vocal requests across therapy routines.',
      therapistName: json['therapistName']?.toString(),
    );
  }
}

class ParentReportPreview {
  final String id;
  final String title;
  final String generatedDate;
  final String summary;
  final String authorName;

  const ParentReportPreview({
    required this.id,
    required this.title,
    required this.generatedDate,
    required this.summary,
    required this.authorName,
  });

  factory ParentReportPreview.fromJson(Map<String, dynamic> json) {
    return ParentReportPreview(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Clinical Progress Report',
      generatedDate: json['generatedDate']?.toString() ?? 'Recent',
      summary: json['summary']?.toString() ?? 'Child showed active engagement and reached communication targets.',
      authorName: json['authorName']?.toString() ?? 'Lead Therapist',
    );
  }
}

class ParentDashboardData {
  final String parentName;
  final String? parentAvatarUrl;
  final ParentChildSummary? child;
  final ParentUpcomingSession? upcomingSession;
  final List<ParentProgressHighlight> recentProgress;
  final ParentReportPreview? latestReport;
  final int attendanceRate;
  final int upcomingSessionsCount;
  final int unreadMessagesCount;
  final int recentReportsCount;

  const ParentDashboardData({
    required this.parentName,
    this.parentAvatarUrl,
    this.child,
    this.upcomingSession,
    this.recentProgress = const [],
    this.latestReport,
    this.attendanceRate = 20,
    this.upcomingSessionsCount = 0,
    this.unreadMessagesCount = 0,
    this.recentReportsCount = 0,
  });

  factory ParentDashboardData.fromJson(Map<String, dynamic> json) {
    final progressList = <ParentProgressHighlight>[];
    if (json['recentProgress'] is List) {
      for (final item in json['recentProgress']) {
        if (item is Map<String, dynamic>) {
          progressList.add(ParentProgressHighlight.fromJson(item));
        }
      }
    }

    final summaryMap = json['summary'] is Map<String, dynamic> ? json['summary'] as Map<String, dynamic> : null;

    // Resolve parent name
    String parentName = 'Parent';
    if (json['parentName'] != null) {
      parentName = json['parentName'].toString();
    } else if (json['parent'] is Map) {
      final p = json['parent'] as Map;
      parentName = p['fullName']?.toString() ?? p['name']?.toString() ?? 'Parent';
    }

    // Resolve child map
    Map<String, dynamic>? childMap;
    if (json['child'] is Map<String, dynamic>) {
      childMap = json['child'] as Map<String, dynamic>;
    } else if (json['primaryChild'] is Map<String, dynamic>) {
      childMap = json['primaryChild'] as Map<String, dynamic>;
    } else if (json['children'] is List && (json['children'] as List).isNotEmpty) {
      final first = (json['children'] as List).first;
      if (first is Map<String, dynamic>) {
        childMap = first;
      }
    }

    // Resolve upcoming session map
    Map<String, dynamic>? sessionMap;
    if (json['upcomingSession'] is Map<String, dynamic>) {
      sessionMap = json['upcomingSession'] as Map<String, dynamic>;
    } else if (json['upcomingSessions'] is List && (json['upcomingSessions'] as List).isNotEmpty) {
      final first = (json['upcomingSessions'] as List).first;
      if (first is Map<String, dynamic>) {
        sessionMap = first;
      }
    }

    // Resolve latest report preview map
    Map<String, dynamic>? reportMap;
    if (json['latestReport'] is Map<String, dynamic>) {
      reportMap = json['latestReport'] as Map<String, dynamic>;
    } else if (json['recentReports'] is List && (json['recentReports'] as List).isNotEmpty) {
      final first = (json['recentReports'] as List).first;
      if (first is Map<String, dynamic>) {
        reportMap = first;
      }
    } else if (json['reports'] is List && (json['reports'] as List).isNotEmpty) {
      final first = (json['reports'] as List).first;
      if (first is Map<String, dynamic>) {
        reportMap = first;
      }
    }

    // Resolve unread messages
    int unreadMessages = 0;
    if (summaryMap?['unreadMessagesCount'] != null) {
      unreadMessages = (summaryMap!['unreadMessagesCount'] as num).toInt();
    } else if (json['messages'] is Map && json['messages']['unreadCount'] != null) {
      unreadMessages = (json['messages']['unreadCount'] as num).toInt();
    } else if (json['unreadMessagesCount'] != null) {
      unreadMessages = (json['unreadMessagesCount'] as num).toInt();
    }

    return ParentDashboardData(
      parentName: parentName,
      parentAvatarUrl: json['parentAvatarUrl']?.toString() ??
          (json['parent'] is Map ? (json['parent'] as Map)['avatarUrl']?.toString() : null),
      child: childMap != null ? ParentChildSummary.fromJson(childMap) : null,
      upcomingSession: sessionMap != null ? ParentUpcomingSession.fromJson(sessionMap) : null,
      recentProgress: progressList,
      latestReport: reportMap != null ? ParentReportPreview.fromJson(reportMap) : null,
      attendanceRate: (summaryMap?['attendanceRate'] as num?)?.toInt() ??
          (json['attendanceRate'] as num?)?.toInt() ??
          20,
      upcomingSessionsCount: (summaryMap?['upcomingSessionsCount'] as num?)?.toInt() ??
          (json['upcomingSessions'] is List ? (json['upcomingSessions'] as List).length : null) ??
          (json['upcomingSessionsCount'] as num?)?.toInt() ??
          0,
      unreadMessagesCount: unreadMessages,
      recentReportsCount: (summaryMap?['recentReportsCount'] as num?)?.toInt() ??
          (json['recentReports'] is List ? (json['recentReports'] as List).length : null) ??
          (json['recentReportsCount'] as num?)?.toInt() ??
          0,
    );
  }
}

class ParentDocumentViewModel {
  final String id;
  final String fileName;
  final String category;
  final String dateFormatted;
  final String? filePath;

  const ParentDocumentViewModel({
    required this.id,
    required this.fileName,
    required this.category,
    required this.dateFormatted,
    this.filePath,
  });
}

