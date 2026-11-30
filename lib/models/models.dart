export 'notification_payload.dart';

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

  factory SessionNote.fromJson(
    Map<String, dynamic> json, {
    String fallbackStudentId = '',
  }) {
    final therapistMap = json['therapist'] is Map ? json['therapist'] as Map : null;
    final rawDate = json['date']?.toString() ??
        json['generatedDate']?.toString() ??
        json['createdAt']?.toString() ??
        '';
    final shortDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

    List<String> recommendations = const [];
    if (json['parentRecommendations'] is List) {
      recommendations = (json['parentRecommendations'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } else {
      final guidance = json['parentGuidance']?.toString() ??
          json['parentRecommendations']?.toString() ??
          json['recommendations']?.toString() ??
          '';
      if (guidance.trim().isNotEmpty) {
        recommendations = guidance
            .split(RegExp(r'\r?\n'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    }

    final activities = json['activitiesCompleted'] is List
        ? (json['activitiesCompleted'] as List)
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList()
        : const ['Clinical Intervention', 'Engagement Exercises'];

    String progress = json['overallProgress']?.toString() ?? '';
    if (progress.isEmpty) {
      final score = (json['progressScore'] as num?)?.toDouble();
      if (score != null) {
        progress = score >= 75
            ? 'improved'
            : score < 50
                ? 'needs_attention'
                : 'stable';
      } else {
        progress = 'improved';
      }
    }

    final statusStr = (json['approvalStatus'] ?? json['status'] ?? 'approved')
        .toString()
        .toLowerCase();
    final isVisible = json['parentVisible'] == false
        ? false
        : !(statusStr == 'draft' ||
            statusStr == 'rejected' ||
            statusStr == 'submitted' ||
            statusStr == 'under_review');

    return SessionNote(
      id: json['id']?.toString() ?? '',
      sessionId: json['sessionId']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? fallbackStudentId,
      date: shortDate.isNotEmpty ? shortDate : 'Recent',
      time: json['time']?.toString() ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 45,
      therapistName: json['authorName']?.toString() ??
          json['therapistName']?.toString() ??
          therapistMap?['fullName']?.toString() ??
          therapistMap?['name']?.toString() ??
          'Clinician',
      therapistSpecialization:
          therapistMap?['specialization']?.toString() ?? 'Pediatric Clinician',
      discipline: json['therapyType']?.toString() ??
          json['discipline']?.toString() ??
          json['type']?.toString() ??
          'Developmental Therapy',
      room: json['room']?.toString() ?? 'Therapy Suite',
      summary: json['parentSafeSummary']?.toString() ??
          json['summary']?.toString() ??
          'Session targets, engagement, and practice notes were completed during this session.',
      activitiesCompleted: activities,
      studentResponse: json['studentResponse']?.toString() ??
          json['strengths']?.toString() ??
          'Active participation during session activities.',
      behaviorObservations: json['behaviorObservations']?.toString() ??
          'Positive engagement and regulation.',
      parentRecommendations: recommendations,
      nextSessionFocus: json['nextSessionFocus']?.toString() ??
          'Continued goal progression',
      overallProgress: progress,
      skillsTargets: const [],
      status: statusStr,
      parentVisible: isVisible,
    );
  }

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
      therapistName: json['therapistName']?.toString() ??
          (json['therapist'] is Map
              ? (json['therapist']['fullName'] ?? json['therapist']['name'])?.toString()
              : null) ??
          'Lead Clinician',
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
      body: json['body']?.toString() ?? json['content']?.toString() ?? json['advice']?.toString() ?? '',
      relatedSkill: json['relatedSkill']?.toString() ?? json['skill']?.toString() ?? 'Therapy Target',
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? '',
      authorName: json['authorName']?.toString() ??
          (json['therapist'] is Map
              ? (json['therapist']['fullName'] ?? json['therapist']['name'])?.toString()
              : null) ??
          'Therapist',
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
  final String therapistSpecialization;
  final String therapyType;
  final String dayOfWeek;
  final String time;
  final String room;
  final DateTime? scheduledAt;
  final int durationMinutes;
  final bool isCompleted;
  final String status; // 'scheduled', 'checked_in', 'in_progress', 'completed', 'postponed', 'cancelled'
  final String parentConfirmationStatus;

  // Therapist execution metadata
  final String preparationStatus; // 'not_started', 'draft', 'prepared'
  final bool hasReport;
  final String? reportId;
  final String? reportSummary;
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
    this.therapistSpecialization = 'Pediatric Specialist',
    required this.therapyType,
    required this.dayOfWeek,
    required this.time,
    required this.room,
    this.scheduledAt,
    this.durationMinutes = 60,
    this.isCompleted = false,
    this.status = 'scheduled',
    this.parentConfirmationStatus = 'PENDING',
    this.preparationStatus = 'not_started',
    this.hasReport = false,
    this.reportId,
    this.reportSummary,
    this.reportStatus = 'none',
    this.actualStartTime,
    this.actualEndTime,
    this.postponementReason,
    this.internalNote,
    this.notifyParent = false,
  });

  factory TherapySession.fromJson(
    Map<String, dynamic> json, {
    String fallbackStudentId = '',
    String fallbackStudentName = 'Child',
    String fallbackStudentCode = 'STU-001',
  }) {
    final studentMap = json['student'] is Map ? json['student'] as Map : null;
    final therapistMap = json['therapist'] is Map ? json['therapist'] as Map : null;
    final noteMap = json['sessionNote'] is Map ? json['sessionNote'] as Map : null;

    final rawDate = json['scheduledAt']?.toString() ??
        json['sessionDate']?.toString() ??
        json['date']?.toString() ??
        '';
    final parsedDate = DateTime.tryParse(rawDate)?.toLocal();

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final resolvedDay = json['dayOfWeek']?.toString() ??
        (parsedDate != null ? weekdays[parsedDate.weekday - 1] : 'Upcoming');

    final rawStatus = (json['status'] ?? json['attendanceStatus'] ?? 'scheduled')
        .toString();
    final normStatus = rawStatus.toLowerCase();

    return TherapySession(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ??
          studentMap?['id']?.toString() ??
          fallbackStudentId,
      studentName: studentMap?['fullName']?.toString() ??
          studentMap?['name']?.toString() ??
          fallbackStudentName,
      studentCode: studentMap?['systemId']?.toString() ?? fallbackStudentCode,
      therapistName: json['therapistName']?.toString() ??
          therapistMap?['fullName']?.toString() ??
          therapistMap?['name']?.toString() ??
          'Assigned Therapist',
      therapistSpecialization:
          therapistMap?['specialization']?.toString() ??
              therapistMap?['specialty']?.toString() ??
              'Pediatric Specialist',
      therapyType: json['serviceName']?.toString() ??
          json['sessionType']?.toString() ??
          json['therapyType']?.toString() ??
          json['type']?.toString() ??
          'Therapy Session',
      dayOfWeek: resolvedDay,
      time: json['formattedTime']?.toString() ??
          json['time']?.toString() ??
          '09:00 AM',
      room: json['location']?.toString() ??
          json['room']?.toString() ??
          'Brightside Therapy Suite',
      scheduledAt: parsedDate,
      durationMinutes: (json['duration'] as num?)?.toInt() ?? 60,
      isCompleted: normStatus == 'completed',
      status: rawStatus,
      parentConfirmationStatus:
          json['parentConfirmationStatus']?.toString() ?? 'PENDING',
      hasReport: noteMap != null || json['hasReport'] == true,
      reportId: noteMap?['id']?.toString() ?? json['reportId']?.toString(),
      reportSummary: noteMap?['parentSafeSummary']?.toString() ??
          noteMap?['summary']?.toString() ??
          json['parentSafeNote']?.toString(),
      reportStatus: noteMap?['status']?.toString() ??
          (noteMap != null ? 'approved' : 'none'),
    );
  }

  TherapySession copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentCode,
    String? therapistName,
    String? therapistSpecialization,
    String? therapyType,
    String? dayOfWeek,
    String? time,
    String? room,
    DateTime? scheduledAt,
    int? durationMinutes,
    bool? isCompleted,
    String? status,
    String? parentConfirmationStatus,
    String? preparationStatus,
    bool? hasReport,
    String? reportId,
    String? reportSummary,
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
      therapistSpecialization:
          therapistSpecialization ?? this.therapistSpecialization,
      therapyType: therapyType ?? this.therapyType,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      time: time ?? this.time,
      room: room ?? this.room,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      status: status ?? this.status,
      parentConfirmationStatus:
          parentConfirmationStatus ?? this.parentConfirmationStatus,
      preparationStatus: preparationStatus ?? this.preparationStatus,
      hasReport: hasReport ?? this.hasReport,
      reportId: reportId ?? this.reportId,
      reportSummary: reportSummary ?? this.reportSummary,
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

  InvoiceItem copyWith({
    String? id,
    String? invoiceNumber,
    String? studentId,
    String? title,
    String? billingPeriod,
    double? amountETB,
    String? status,
    String? dueDate,
    String? paidAt,
    String? receiptNumber,
    String? paymentMethod,
    String? chapaReference,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      studentId: studentId ?? this.studentId,
      title: title ?? this.title,
      billingPeriod: billingPeriod ?? this.billingPeriod,
      amountETB: amountETB ?? this.amountETB,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      paidAt: paidAt ?? this.paidAt,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      chapaReference: chapaReference ?? this.chapaReference,
    );
  }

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
      billingPeriod: json['billingPeriod']?.toString() ?? json['month']?.toString() ?? 'Current Period',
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
    final resolvedFullName =
        json['fullName']?.toString() ?? json['name']?.toString() ?? 'Child';
    final nameParts = resolvedFullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final resolvedFirstName =
        (json['firstName']?.toString().trim().isNotEmpty ?? false)
            ? json['firstName'].toString().trim()
            : (nameParts.isNotEmpty ? nameParts.first : 'Child');
    final resolvedLastName =
        (json['lastName']?.toString().trim().isNotEmpty ?? false)
            ? json['lastName'].toString().trim()
            : (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '');

    return ParentChildSummary(
      id: json['id']?.toString() ?? '',
      fullName: resolvedFullName,
      firstName: resolvedFirstName,
      lastName: resolvedLastName,
      preferredName: json['preferredName']?.toString(),
      age: int.tryParse(json['age']?.toString() ?? '') ?? 4,
      dob: json['dob']?.toString(),
      profilePhotoUrl: json['profilePhotoUrl']?.toString() ??
          json['avatarUrl']?.toString(),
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
  final String studentId;
  final String fileName;
  final String category;
  final String dateFormatted;
  final String? filePath;

  const ParentDocumentViewModel({
    required this.id,
    this.studentId = '',
    required this.fileName,
    required this.category,
    required this.dateFormatted,
    this.filePath,
  });

  factory ParentDocumentViewModel.fromJson(
    Map<String, dynamic> json, {
    String studentId = '',
  }) {
    final rawDate = json['dateFormatted']?.toString() ??
        json['createdAt']?.toString() ??
        json['uploadedAt']?.toString() ??
        '';
    final shortDate =
        rawDate.length >= 10 ? rawDate.substring(0, 10) : (rawDate.isEmpty ? 'Recent' : rawDate);

    return ParentDocumentViewModel(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? studentId,
      fileName: json['fileName']?.toString() ??
          json['title']?.toString() ??
          json['name']?.toString() ??
          'Clinical Document',
      category: json['category']?.toString() ??
          json['type']?.toString() ??
          'Clinical Record',
      dateFormatted: shortDate,
      filePath: json['filePath']?.toString() ?? json['url']?.toString(),
    );
  }
}

class ParentTimelineEvent {
  final String id;
  final String studentId;
  final String dateFormatted;
  final String eventType;
  final String title;
  final String description;
  final String? therapistName;

  const ParentTimelineEvent({
    required this.id,
    this.studentId = '',
    required this.dateFormatted,
    required this.eventType,
    required this.title,
    required this.description,
    this.therapistName,
  });

  factory ParentTimelineEvent.fromJson(
    Map<String, dynamic> json, {
    String studentId = '',
  }) {
    final rawDate = json['dateFormatted']?.toString() ??
        json['date']?.toString() ??
        json['createdAt']?.toString() ??
        '';
    final shortDate =
        rawDate.length >= 10 ? rawDate.substring(0, 10) : (rawDate.isEmpty ? 'Recent' : rawDate);

    return ParentTimelineEvent(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? studentId,
      dateFormatted: shortDate,
      eventType: (json['eventType'] ?? json['type'] ?? json['category'] ?? 'MILESTONE')
          .toString()
          .toUpperCase(),
      title: json['title']?.toString() ?? 'Care Update',
      description: json['description']?.toString() ??
          json['summary']?.toString() ??
          '',
      therapistName: json['therapistName']?.toString() ??
          json['authorName']?.toString(),
    );
  }
}

// ── Messaging Domain Models ──────────────────────────────────────────────────

enum MessageDeliveryStatus {
  sending,
  sent,
  read,
  failed,
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime createdAt;
  final String formattedTime;
  final bool isMe;
  final MessageDeliveryStatus status;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
    required this.formattedTime,
    required this.isMe,
    required this.status,
  });

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? text,
    DateTime? createdAt,
    String? formattedTime,
    bool? isMe,
    MessageDeliveryStatus? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      formattedTime: formattedTime ?? this.formattedTime,
      isMe: isMe ?? this.isMe,
      status: status ?? this.status,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json, {String currentUserId = ''}) {
    final senderId = json['senderId']?.toString() ?? '';
    final isMe = (currentUserId.isNotEmpty && senderId == currentUserId) ||
        json['isMe'] == true ||
        json['type'] == 'sent' ||
        (json['sender']?.toString().toLowerCase() == 'me');

    final rawDate = json['createdAt']?.toString() ?? json['time']?.toString() ?? '';
    DateTime dt;
    try {
      dt = rawDate.isNotEmpty ? DateTime.parse(rawDate).toLocal() : DateTime.now();
    } catch (_) {
      dt = DateTime.now();
    }

    final rawStatus = json['readStatus']?.toString().toUpperCase() ??
        (json['read'] == true ? 'READ' : 'UNREAD');
    MessageDeliveryStatus status = MessageDeliveryStatus.sent;
    if (rawStatus == 'READ') {
      status = MessageDeliveryStatus.read;
    } else if (rawStatus == 'FAILED') {
      status = MessageDeliveryStatus.failed;
    } else if (rawStatus == 'SENDING') {
      status = MessageDeliveryStatus.sending;
    }

    return ChatMessage(
      id: json['id']?.toString() ?? '',
      senderId: senderId,
      senderName: isMe ? 'Me' : (json['sender']?.toString() ?? json['senderName']?.toString() ?? 'Clinician'),
      text: json['content']?.toString() ?? json['body']?.toString() ?? json['text']?.toString() ?? '',
      createdAt: dt,
      formattedTime: _formatTime(dt),
      isMe: isMe,
      status: status,
    );
  }

  static String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $ampm';

    if (isToday) return timeStr;

    final yesterday = now.subtract(const Duration(days: 1));
    if (dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day) {
      return 'Yesterday $timeStr';
    }

    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, $timeStr';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'sender': senderName,
      'text': text,
      'isMe': isMe,
      'time': formattedTime,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class ChatConversation {
  final String id;
  final String name;
  final String role;
  final Color avatarColor;
  final String initial;
  final String lastMessage;
  final String lastMessageTime;
  final DateTime lastMessageDate;
  final int unread;
  final String filterCategory;
  final String otherParticipantId;
  final List<ChatMessage> messages;

  const ChatConversation({
    required this.id,
    required this.name,
    required this.role,
    required this.avatarColor,
    required this.initial,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.lastMessageDate,
    required this.unread,
    required this.filterCategory,
    required this.otherParticipantId,
    this.messages = const [],
  });

  ChatConversation copyWith({
    String? id,
    String? name,
    String? role,
    Color? avatarColor,
    String? initial,
    String? lastMessage,
    String? lastMessageTime,
    DateTime? lastMessageDate,
    int? unread,
    String? filterCategory,
    String? otherParticipantId,
    List<ChatMessage>? messages,
  }) {
    return ChatConversation(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      avatarColor: avatarColor ?? this.avatarColor,
      initial: initial ?? this.initial,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageDate: lastMessageDate ?? this.lastMessageDate,
      unread: unread ?? this.unread,
      filterCategory: filterCategory ?? this.filterCategory,
      otherParticipantId: otherParticipantId ?? this.otherParticipantId,
      messages: messages ?? this.messages,
    );
  }

  factory ChatConversation.fromJson(Map<String, dynamic> json, {String currentUserId = ''}) {
    final convId = json['id']?.toString() ?? '';

    String otherName = json['title']?.toString() ?? '';
    String otherRole = 'Clinical Care';
    String otherId = '';

    if (json['participantDetails'] is List) {
      final details = json['participantDetails'] as List;
      dynamic otherMatch;
      for (final p in details) {
        if (p is Map && p['id']?.toString() != currentUserId) {
          otherMatch = p;
          break;
        }
      }
      otherMatch ??= (details.isNotEmpty ? details.first : null);
      if (otherMatch is Map) {
        otherId = otherMatch['id']?.toString() ?? '';
        otherName = otherMatch['name']?.toString() ?? otherName;
        final rawRole = otherMatch['role']?.toString().toUpperCase() ?? '';
        if (rawRole.contains('THERAPIST')) {
          otherRole = 'Lead Therapist · Pediatric ABA Care';
        } else if (rawRole.contains('DOCTOR') || rawRole.contains('SPEECH')) {
          otherRole = 'Speech & Language Pathologist';
        } else if (rawRole.contains('ADMIN') || rawRole.contains('RECEPTION')) {
          otherRole = 'Clinic Reception & Scheduling';
        } else {
          otherRole = 'Clinical Care Team';
        }
      }
    } else if (json['participants'] is List) {
      final pList = json['participants'] as List;
      if (pList.isNotEmpty) {
        otherName = pList.first.toString();
      }
    }

    if (otherName.isEmpty) otherName = 'Brightside Clinician';

    // Derive initials
    String initial = 'BC';
    final parts = otherName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      initial = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      initial = parts[0][0].toUpperCase();
    }

    // Role-based avatar color
    Color avatarColor = const Color(0xFFF2C955);
    if (otherRole.contains('Therapist') || otherRole.contains('ABA')) {
      avatarColor = const Color(0xFFF2C955);
    } else if (otherRole.contains('Speech') || otherRole.contains('Pathologist') || otherRole.contains('DOCTOR')) {
      avatarColor = const Color(0xFF10B981);
    } else {
      avatarColor = const Color(0xFF3B82F6);
    }

    // Messages
    List<ChatMessage> parsedMessages = [];
    String lastMsgText = json['lastMessagePreview']?.toString() ?? '';
    DateTime lastMsgDate = DateTime.now();
    String lastMsgTime = 'Just now';

    if (json['messages'] is List && (json['messages'] as List).isNotEmpty) {
      final mList = json['messages'] as List;
      parsedMessages = mList
          .map((m) => m is Map<String, dynamic> ? ChatMessage.fromJson(m, currentUserId: currentUserId) : null)
          .whereType<ChatMessage>()
          .toList();

      if (parsedMessages.isNotEmpty) {
        final last = parsedMessages.last;
        lastMsgText = last.text;
        lastMsgDate = last.createdAt;
        lastMsgTime = _formatPreviewTime(last.createdAt);
      }
    }

    return ChatConversation(
      id: convId,
      name: otherName,
      role: otherRole,
      avatarColor: avatarColor,
      initial: initial,
      lastMessage: lastMsgText.isNotEmpty ? lastMsgText : 'Conversation active',
      lastMessageTime: lastMsgTime,
      lastMessageDate: lastMsgDate,
      unread: (json['unreadCount'] as num?)?.toInt() ?? 0,
      filterCategory: otherName.contains('Sara') ? 'Sara (Lead)' : (otherName.contains('Mitchell') ? 'Dr. Mitchell' : (otherRole.contains('Reception') ? 'Reception' : otherName)),
      otherParticipantId: otherId,
      messages: parsedMessages,
    );
  }

  static String _formatPreviewTime(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (isToday) {
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $ampm';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day) {
      return 'Yesterday';
    }
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'avatarColor': avatarColor,
      'initial': initial,
      'lastMessage': lastMessage,
      'time': lastMessageTime,
      'unread': unread,
      'filterCategory': filterCategory,
      'otherParticipantId': otherParticipantId,
      'messages': messages.map((m) => m.toMap()).toList(),
    };
  }
}

// ── Payment & Transaction Domain Models ──────────────────────────────────────

enum PaymentStatus {
  pending,
  success,
  failed,
  cancelled,
}

class PaymentVerificationResult {
  final PaymentStatus status;
  final String txRef;
  final double amount;
  final String currency;
  final String paymentMethod;
  final String? receiptNumber;
  final String? invoiceId;
  final String? invoiceNumber;
  final String? invoiceStatus;
  final DateTime? paidAt;
  final String message;

  const PaymentVerificationResult({
    required this.status,
    required this.txRef,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    this.receiptNumber,
    this.invoiceId,
    this.invoiceNumber,
    this.invoiceStatus,
    this.paidAt,
    this.message = '',
  });

  bool get isSuccess => status == PaymentStatus.success;
  bool get isPending => status == PaymentStatus.pending;
  bool get isFailed => status == PaymentStatus.failed;
  bool get isCancelled => status == PaymentStatus.cancelled;

  factory PaymentVerificationResult.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status']?.toString() ?? 'PENDING').toUpperCase();
    PaymentStatus status;
    if (rawStatus == 'SUCCESS' || rawStatus == 'COMPLETED' || rawStatus == 'PAID') {
      status = PaymentStatus.success;
    } else if (rawStatus == 'PENDING' || rawStatus == 'PROCESSING') {
      status = PaymentStatus.pending;
    } else if (rawStatus == 'CANCELLED' || rawStatus == 'CANCELED') {
      status = PaymentStatus.cancelled;
    } else {
      status = PaymentStatus.failed;
    }

    final inv = json['invoice'] is Map ? json['invoice'] as Map : null;
    final double amount = (json['amount'] is num)
        ? (json['amount'] as num).toDouble()
        : (double.tryParse(json['amount']?.toString() ?? '') ?? 0.0);

    DateTime? paidAt;
    final rawPaidAt = inv?['paidAt']?.toString() ?? json['updatedAt']?.toString();
    if (rawPaidAt != null && rawPaidAt.isNotEmpty) {
      paidAt = DateTime.tryParse(rawPaidAt)?.toLocal();
    }

    return PaymentVerificationResult(
      status: status,
      txRef: json['txRef']?.toString() ?? '',
      amount: amount,
      currency: json['currency']?.toString() ?? 'ETB',
      paymentMethod: json['paymentMethod']?.toString() ?? 'Telebirr via Chapa',
      receiptNumber: json['receiptNumber']?.toString(),
      invoiceId: inv?['id']?.toString(),
      invoiceNumber: inv?['invoiceNumber']?.toString(),
      invoiceStatus: inv?['status']?.toString(),
      paidAt: paidAt,
      message: json['message']?.toString() ?? '',
    );
  }
}



