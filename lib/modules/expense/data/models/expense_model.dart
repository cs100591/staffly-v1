import 'package:flutter/material.dart';

/// Expense entity
class Expense {
  final String id;
  final String employeeId;
  final String category;
  final double amount;
  final String currency;
  final DateTime date;
  final String? description;
  final String? receiptUrl;
  final String status;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  Expense({
    required this.id,
    required this.employeeId,
    required this.category,
    required this.amount,
    this.currency = 'MYR',
    required this.date,
    this.description,
    this.receiptUrl,
    this.status = 'pending',
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'MYR',
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      status: json['status'] as String? ?? 'pending',
      approvedBy: json['approved_by'] as String?,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'category': category,
      'amount': amount,
      'currency': currency,
      'date': date.toIso8601String().split('T')[0],
      'description': description,
      'receipt_url': receiptUrl,
      'status': status,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Expense copyWith({
    String? id,
    String? employeeId,
    String? category,
    double? amount,
    String? currency,
    DateTime? date,
    String? description,
    String? receiptUrl,
    String? status,
    String? approvedBy,
    DateTime? approvedAt,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      description: description ?? this.description,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Expense category constants
class ExpenseCategories {
  ExpenseCategories._();

  static const String transport = 'transport';
  static const String meal = 'meal';
  static const String accommodation = 'accommodation';
  static const String parking = 'parking';
  static const String toll = 'toll';
  static const String office = 'office';
  static const String client = 'client';
  static const String other = 'other';

  static const Map<String, String> labels = {
    transport: 'Transport',
    meal: 'Meal',
    accommodation: 'Accommodation',
    parking: 'Parking',
    toll: 'Toll',
    office: 'Office Supplies',
    client: 'Client Entertainment',
    other: 'Other',
  };

  static const Map<String, IconData> icons = {
    transport: Icons.directions_car,
    meal: Icons.restaurant,
    accommodation: Icons.hotel,
    parking: Icons.local_parking,
    toll: Icons.toll,
    office: Icons.shopping_bag,
    client: Icons.people,
    other: Icons.category,
  };
}
