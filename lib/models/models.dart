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

  const Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.date,
  });
}

/// 4-Category Therapy Breakdown in Distinct Colors
class TherapyBreakdown {
  final double speech;       // 0 - 100 (Speech Therapy)
  final double behavioral;   // 0 - 100 (Behavioral Therapy)
  final double academic;     // 0 - 100 (Academic Therapy)
  final double maintenance;  // 0 - 100 (Maintenance Therapy)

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
