/// App Constants including Local Storage Keys, Statuses, Priorities, and Roles
/// synchronized with OrbiTask API Schema & Postman Collection.
library;

import 'package:projectchat/core/config/api_endpoints.dart';

/// Core Application Branding & Global Configuration Constants
class AppConstants {
  AppConstants._();

  /// Default App Name
  static const String defaultAppName = 'OrbiTask';

  /// Dynamic App Name (modifiable at runtime if needed)
  static String appName = defaultAppName;

  /// App Tagline & Metadata
  static const String appTagline = 'Workspace & Project Management';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String companyName = 'OrbiTask';
  static const String supportEmail = 'support@orbitask.abraca-dabra.com';

  /// Website domain dynamically sourced from ApiConfig (Single Source of Truth)
  static String get websiteUrl => ApiConfig.domain;

  /// Active Color Theme Choice:
  /// - 'current': Existing application colors (unchanged)
  /// - 'logo': Professional color palette derived from the app logo
  static const String themeChoice = 'logo';
}

class AppStorageKeys {
  AppStorageKeys._();

  static const String authToken = 'auth_token';
  static const String currentUser = 'current_user';
  static const String activeWorkspaceId = 'active_workspace_id';
  static const String activeProjectId = 'active_project_id';
  static const String userPreferences = 'user_preferences';
  static const String themeMode = 'theme_mode';
  static const String isDarkMode = 'is_dark_mode';
  static const String rememberedEmail = 'remembered_email';
  static const String unreadNotificationsCount = 'unread_notifications_count';
}

/// Task Statuses
class TaskStatus {
  TaskStatus._();

  static const String todo = 'todo';
  static const String inProgress = 'in_progress';
  static const String review = 'review';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';

  static const List<String> all = [
    todo,
    inProgress,
    review,
    completed,
    cancelled
  ];

  static String label(String status) {
    switch (status.toLowerCase()) {
      case todo:
        return 'To Do';
      case inProgress:
        return 'In Progress';
      case review:
        return 'In Review';
      case completed:
        return 'Completed';
      case cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}

/// Issue Statuses
class IssueStatus {
  IssueStatus._();

  static const String open = 'open';
  static const String inProgress = 'in_progress';
  static const String resolved = 'resolved';
  static const String closed = 'closed';

  static const List<String> all = [open, inProgress, resolved, closed];

  static String label(String status) {
    switch (status.toLowerCase()) {
      case open:
        return 'Open';
      case inProgress:
        return 'In Progress';
      case resolved:
        return 'Resolved';
      case closed:
        return 'Closed';
      default:
        return status;
    }
  }
}

/// Task & Issue Priorities
class PriorityLevel {
  PriorityLevel._();

  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
  static const String urgent = 'urgent';
  static const String critical = 'critical';

  static const List<String> all = [low, medium, high, urgent, critical];

  static String label(String priority) {
    switch (priority.toLowerCase()) {
      case low:
        return 'Low';
      case medium:
        return 'Medium';
      case high:
        return 'High';
      case urgent:
        return 'Urgent';
      case critical:
        return 'Critical';
      default:
        return priority;
    }
  }
}

/// User Roles (API String Constants)
class ApiUserRole {
  ApiUserRole._();

  static const String admin = 'admin';
  static const String manager = 'manager';
  static const String employee = 'employee';
  static const String client = 'client';

  static const List<String> all = [admin, manager, employee, client];

  static String label(String role) {
    switch (role.toLowerCase()) {
      case admin:
        return 'Administrator';
      case manager:
        return 'Manager';
      case employee:
        return 'Employee';
      case client:
        return 'Client';
      default:
        return role;
    }
  }
}

/// Message Types for Chat & DMs
class MessageType {
  MessageType._();

  static const String text = 'text';
  static const String poll = 'poll';
  static const String voice = 'voice';
  static const String file = 'file';
  static const String image = 'image';
}

/// Calendar Event Types
class CalendarEventType {
  CalendarEventType._();

  static const String meeting = 'meeting';
  static const String milestone = 'milestone';
  static const String deadline = 'deadline';
  static const String reminder = 'reminder';

  static const List<String> all = [meeting, milestone, deadline, reminder];
}

/// Project Status
class ProjectStatus {
  ProjectStatus._();

  static const String active = 'active';
  static const String archived = 'archived';
  static const String completed = 'completed';
  static const String onHold = 'on_hold';

  static const List<String> all = [active, archived, completed, onHold];
}

/// Invitation Status
class InvitationStatus {
  InvitationStatus._();

  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String expired = 'expired';
  static const String revoked = 'revoked';

  static const List<String> all = [pending, accepted, expired, revoked];
}
