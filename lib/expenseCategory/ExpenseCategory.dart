import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ExpenseCategory {
  final String name;
  final IconData icon;

  ExpenseCategory({required this.name, required this.icon});
}

final List<ExpenseCategory> categories = [
  ExpenseCategory(name: "Food", icon: Icons.fastfood),
  ExpenseCategory(name: "Travel", icon: Icons.directions_car),
  ExpenseCategory(name: "Shopping", icon: Icons.shopping_cart),
  ExpenseCategory(name: "Entertainment", icon: Icons.movie),
  ExpenseCategory(name: "Other", icon: Icons.category),
];
