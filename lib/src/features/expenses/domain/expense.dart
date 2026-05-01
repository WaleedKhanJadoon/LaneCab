import 'package:flutter/material.dart';

enum ExpenseCategory {
  fuel('Fuel', Icons.local_gas_station),
  maintenance('Maintenance', Icons.build),
  insurance('Insurance', Icons.shield),
  toll('Toll', Icons.directions_car),
  parking('Parking', Icons.local_parking),
  cleaning('Cleaning', Icons.cleaning_services),
  other('Other', Icons.category);

  final String label;
  final IconData icon;

  const ExpenseCategory(this.label, this.icon);
}

class Expense {
  final String id;
  final ExpenseCategory category;
  final double amount;
  final String description;
  final DateTime date;
  final String? receiptUrl;

  Expense({
    required this.id,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    this.receiptUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
        'receiptUrl': receiptUrl,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        category: ExpenseCategory.values.byName(json['category'] as String),
        amount: json['amount'] as double,
        description: json['description'] as String,
        date: DateTime.parse(json['date'] as String),
        receiptUrl: json['receiptUrl'] as String?,
      );

  Expense copyWith({
    String? id,
    ExpenseCategory? category,
    double? amount,
    String? description,
    DateTime? date,
    String? receiptUrl,
  }) =>
      Expense(
        id: id ?? this.id,
        category: category ?? this.category,
        amount: amount ?? this.amount,
        description: description ?? this.description,
        date: date ?? this.date,
        receiptUrl: receiptUrl ?? this.receiptUrl,
      );
}
