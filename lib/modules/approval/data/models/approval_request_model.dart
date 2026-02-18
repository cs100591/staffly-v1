import 'package:flutter/material.dart';

/// Approval Request entity - Generic approval workflow
class ApprovalRequest {
  final String id;
  final String workspaceId;
  final String requestType; // 'leave', 'overtime', 'expense', 'attendance_edit'
  final String requestId; // ID of the actual request
  final String requesterId; // Employee ID who submitted
  final int currentLevel;
  final int totalLevels;
  final String status;
  final String? approverId;
  final DateTime? decidedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApprovalRequest({
    required this.id,
    required this.workspaceId,
    required this.requestType,
    required this.requestId,
    required this.requesterId,
    this.currentLevel = 1,
    this.totalLevels = 1,
    this.status = 'pending',
    this.approverId,
    this.decidedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) {
    return ApprovalRequest(
      id: json['id'] as String,
      workspaceId: json['workspace_id'] as String,
      requestType: json['request_type'] as String,
      requestId: json['request_id'] as String,
      requesterId: json['requester_id'] as String,
      currentLevel: json['current_level'] as int? ?? 1,
      totalLevels: json['total_levels'] as int? ?? 1,
      status: json['status'] as String? ?? 'pending',
      approverId: json['approver_id'] as String?,
      decidedAt: json['decided_at'] != null
          ? DateTime.parse(json['decided_at'] as String)
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'request_type': requestType,
      'request_id': requestId,
      'requester_id': requesterId,
      'current_level': currentLevel,
      'total_levels': totalLevels,
      'status': status,
      'approver_id': approverId,
      'decided_at': decidedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ApprovalRequest copyWith({
    String? id,
    String? workspaceId,
    String? requestType,
    String? requestId,
    String? requesterId,
    int? currentLevel,
    int? totalLevels,
    String? status,
    String? approverId,
    DateTime? decidedAt,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ApprovalRequest(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      requestType: requestType ?? this.requestType,
      requestId: requestId ?? this.requestId,
      requesterId: requesterId ?? this.requesterId,
      currentLevel: currentLevel ?? this.currentLevel,
      totalLevels: totalLevels ?? this.totalLevels,
      status: status ?? this.status,
      approverId: approverId ?? this.approverId,
      decidedAt: decidedAt ?? this.decidedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
}

/// Approval status constants
class ApprovalStatus {
  ApprovalStatus._();

  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String cancelled = 'cancelled';
  static const String escalated = 'escalated';

  static const Map<String, String> labels = {
    pending: 'Pending',
    approved: 'Approved',
    rejected: 'Rejected',
    cancelled: 'Cancelled',
    escalated: 'Escalated',
  };

  static const Map<String, int> colors = {
    pending: 0xFFC49A2C, // Soft Amber
    approved: 0xFF2E7D5B, // Muted Green
    rejected: 0xFFB94A48, // Muted Red
    cancelled: 0xFF6B7280, // Gray
    escalated: 0xFF1E2A38, // Deep Navy
  };
}

/// Request type constants
class RequestTypes {
  RequestTypes._();

  static const String leave = 'leave';
  static const String overtime = 'overtime';
  static const String expense = 'expense';
  static const String attendanceEdit = 'attendance_edit';

  static const Map<String, String> labels = {
    leave: 'Leave Request',
    overtime: 'Overtime Request',
    expense: 'Expense Claim',
    attendanceEdit: 'Attendance Edit',
  };

  static const Map<String, IconData> icons = {
    leave: Icons.beach_access,
    overtime: Icons.access_time,
    expense: Icons.receipt,
    attendanceEdit: Icons.edit_calendar,
  };
}
