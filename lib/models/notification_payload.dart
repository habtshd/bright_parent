import 'package:flutter/foundation.dart';

/// Supported categories for Brightside push notifications
enum NotificationCategory {
  message,
  schedule,
  report,
  announcement,
  payment,
  systemTest,
  unknown,
}

/// Navigation destination resolved from a notification payload
enum NotificationTarget {
  messages,
  schedule,
  sessionNotes,
  announcements,
  billing,
  none,
}

/// Model representing a Brightside push notification payload received from FCM.
///
/// Designed with privacy protection: provides sanitized representations that
/// avoid leaking child diagnoses, therapy notes, or sensitive medical history
/// onto the system lock screen or insecure device logs.
@immutable
class BrightsideNotification {
  final String id;
  final String type;
  final String rawTitle;
  final String rawBody;
  final String? conversationId;
  final String? sessionId;
  final String? reportId;
  final String? announcementId;
  final String? invoiceId;
  final String? txRef;
  final String? relatedObjectId;
  final String? url;
  final DateTime receivedAt;
  final bool isRead;

  const BrightsideNotification({
    required this.id,
    required this.type,
    required this.rawTitle,
    required this.rawBody,
    this.conversationId,
    this.sessionId,
    this.reportId,
    this.announcementId,
    this.invoiceId,
    this.txRef,
    this.relatedObjectId,
    this.url,
    required this.receivedAt,
    this.isRead = false,
  });

  /// Resolves the semantic category of the notification
  NotificationCategory get category {
    final upper = type.toUpperCase().trim();
    if (upper == 'MESSAGE' || upper.contains('CHAT') || conversationId != null) {
      return NotificationCategory.message;
    }
    if (upper == 'SESSION' || upper == 'SCHEDULE' || upper.contains('APPOINTMENT') || sessionId != null) {
      return NotificationCategory.schedule;
    }
    if (upper == 'REPORT' || upper.contains('PROGRESS') || upper.contains('NOTE') || reportId != null) {
      return NotificationCategory.report;
    }
    if (upper == 'ANNOUNCEMENT' || announcementId != null) {
      return NotificationCategory.announcement;
    }
    if (upper == 'PAYMENT' || upper == 'INVOICE' || invoiceId != null || txRef != null) {
      return NotificationCategory.payment;
    }
    if (upper == 'SYSTEM_TEST') {
      return NotificationCategory.systemTest;
    }
    return NotificationCategory.unknown;
  }

  /// Resolves the appropriate in-app navigation target
  NotificationTarget get target {
    switch (category) {
      case NotificationCategory.message:
        return NotificationTarget.messages;
      case NotificationCategory.schedule:
        return NotificationTarget.schedule;
      case NotificationCategory.report:
        return NotificationTarget.sessionNotes;
      case NotificationCategory.announcement:
        return NotificationTarget.announcements;
      case NotificationCategory.payment:
        return NotificationTarget.billing;
      case NotificationCategory.systemTest:
      case NotificationCategory.unknown:
        return NotificationTarget.none;
    }
  }

  /// Sanitized Title suitable for public lock-screen presentation
  ///
  /// Guarantees that sensitive clinical diagnosis, therapist notes, or child details
  /// are not visible to bystanders when notifications appear on the device lock screen.
  String get lockScreenTitle {
    switch (category) {
      case NotificationCategory.message:
        return 'Brightside Care Team';
      case NotificationCategory.schedule:
        return 'Brightside Schedule';
      case NotificationCategory.report:
        return 'Brightside Progress Update';
      case NotificationCategory.announcement:
        return 'Brightside Announcement';
      case NotificationCategory.payment:
        return 'Brightside Billing';
      case NotificationCategory.systemTest:
        return 'Brightside System Test';
      case NotificationCategory.unknown:
        return 'Brightside Educational Center';
    }
  }

  /// Sanitized Body suitable for public lock-screen presentation
  String get lockScreenBody {
    switch (category) {
      case NotificationCategory.message:
        return 'You have a new message from the care team.';
      case NotificationCategory.schedule:
        return 'An upcoming therapy appointment or schedule update is available.';
      case NotificationCategory.report:
        return 'A clinical session note or progress summary has been published.';
      case NotificationCategory.announcement:
        return rawBody.isNotEmpty ? rawBody : 'A new center announcement has been posted.';
      case NotificationCategory.payment:
        return 'Your payment or invoice status has been updated.';
      case NotificationCategory.systemTest:
        return 'Push notification delivery verified successfully.';
      case NotificationCategory.unknown:
        return 'Tap to view new updates in your parent portal.';
    }
  }

  /// Returns title for in-app display (allows more detail once user has unlocked app)
  String get displayTitle => rawTitle.isNotEmpty ? rawTitle : lockScreenTitle;

  /// Returns body for in-app display
  String get displayBody => rawBody.isNotEmpty ? rawBody : lockScreenBody;

  /// Creates a BrightsideNotification from FCM RemoteMessage data and notification map
  factory BrightsideNotification.fromFcmPayload({
    required Map<String, dynamic> data,
    String? notificationTitle,
    String? notificationBody,
  }) {
    final typeStr = (data['type'] ?? data['category'] ?? 'SYSTEM').toString();
    final convId = data['conversationId']?.toString();
    final sessId = data['sessionId']?.toString();
    final repId = data['reportId']?.toString();
    final annId = data['announcementId']?.toString();
    final invId = data['invoiceId']?.toString() ?? data['id']?.toString();
    final ref = data['txRef']?.toString();
    final relatedObjId = data['relatedObjectId']?.toString();
    final urlStr = data['url']?.toString();
    final notifId = data['notificationId']?.toString() ??
        data['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();

    final title = (notificationTitle ?? data['title'] ?? '').toString();
    final body = (notificationBody ?? data['body'] ?? data['text'] ?? '').toString();

    return BrightsideNotification(
      id: notifId,
      type: typeStr,
      rawTitle: title,
      rawBody: body,
      conversationId: convId,
      sessionId: sessId,
      reportId: repId,
      announcementId: annId,
      invoiceId: invId,
      txRef: ref,
      relatedObjectId: relatedObjId,
      url: urlStr,
      receivedAt: DateTime.now(),
    );
  }

  BrightsideNotification copyWith({
    String? id,
    String? type,
    String? rawTitle,
    String? rawBody,
    String? conversationId,
    String? sessionId,
    String? reportId,
    String? announcementId,
    String? invoiceId,
    String? txRef,
    String? relatedObjectId,
    String? url,
    DateTime? receivedAt,
    bool? isRead,
  }) {
    return BrightsideNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      rawTitle: rawTitle ?? this.rawTitle,
      rawBody: rawBody ?? this.rawBody,
      conversationId: conversationId ?? this.conversationId,
      sessionId: sessionId ?? this.sessionId,
      reportId: reportId ?? this.reportId,
      announcementId: announcementId ?? this.announcementId,
      invoiceId: invoiceId ?? this.invoiceId,
      txRef: txRef ?? this.txRef,
      relatedObjectId: relatedObjectId ?? this.relatedObjectId,
      url: url ?? this.url,
      receivedAt: receivedAt ?? this.receivedAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

