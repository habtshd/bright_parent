import 'package:flutter/material.dart';

enum UserRole {
  parent('Parent', Icons.family_restroom_outlined);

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
  final String status; // 'approved', 'reviewed'
  final bool parentVisible;
  final List<SessionFeedbackItem> feedbackList;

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
    );
  }
}

class TherapySession {
  final String id;
  final String studentName;
  final String studentCode;
  final String therapistName;
  final String therapyType;
  final String dayOfWeek;
  final String time;
  final String room;
  final bool isCompleted;
  final String status; // 'scheduled', 'checked_in', 'in_progress', 'completed', 'cancelled'

  const TherapySession({
    required this.id,
    required this.studentName,
    required this.studentCode,
    required this.therapistName,
    required this.therapyType,
    required this.dayOfWeek,
    required this.time,
    required this.room,
    this.isCompleted = false,
    this.status = 'scheduled',
  });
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
}

