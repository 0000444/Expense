import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../components/list_tile.dart';
import '../db_helper/local/dbhelper_expense.dart';



/* What this file does*/
// This file is a StatefulWidget called ExpenseListView that:
//
// 1.Takes month and year as inputs.
//
// 2.Loads expenses from the local DB (DbHelperExpense) using Provider.
//
// 3.Filters only the expenses that belong to the given month & year.
//
// 4.Displays them in a list view (MyListTile).
//
// 5.Allows edit and delete operations with dialogs.
//
// 6.So this file = UI + DB Integration + CRUD operations (Read, Update, Delete).

class ExpenseListView extends StatefulWidget {
  final int month;
  final int year;

  ExpenseListView({
    Key? key,
    required this.month,
    required this.year})
      : super(key: key);

  @override
  State<ExpenseListView> createState() => _ExpenseListViewState();
}

class _ExpenseListViewState extends State<ExpenseListView> {
  List<Map<String, dynamic>> expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  /* Loading Data */
  Future<void> _loadExpenses() async {
    final dbProvider = Provider.of<DbHelperExpense>(context, listen: false);
    final allExpenses = await dbProvider.getAllNote();
    final filtered = allExpenses.where((expense) {
      final d = DateTime.parse(expense[DbHelperExpense.COLUMN_DATE]);
      return d.month == widget.month && d.year == widget.year;
    }).toList();

    setState(() {
      expenses = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dbProvider = Provider.of<DbHelperExpense>(context, listen: false);

    /* . Building the UI */
    return expenses.isEmpty
        ? const Center(child: Text("No expenses for this month"))
        : ListView.builder(
      itemCount: expenses.length,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        DateTime parsedDate = DateTime.parse(
          expense[DbHelperExpense.COLUMN_DATE],
        );
        String formattedDate = DateFormat(
          'dd-MM-yyyy hh:mm a',
        ).format(parsedDate);

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: MyListTile(
            index: index + 1,
            name: expense[DbHelperExpense.COLUMN_NAME],
            amount: expense[DbHelperExpense.COLUMN_AMOUNT].toString(),
            datetime: formattedDate,
            onEditPressed: (ctx) {
              _openEditDialog(context, dbProvider, expense);
            },
            onDeletePressed: (ctx) {
              _openDeleteDialog(
                context,
                dbProvider,
                expense[DbHelperExpense.COLUMN_EXPENSE_ID],
              );
            },
          ),
        );
      },
    );
  }

 /* Delete Expense */
  Future<void> _openDeleteDialog(
      BuildContext context,
      DbHelperExpense dbProvider,
      int expenseId,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Expense?"),
        content: const Text("Are you sure you want to delete this expense?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    bool deleted = await dbProvider.deleteExpense(id: expenseId);

    if (deleted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ Expense deleted")));
      _loadExpenses(); // 🔥 refresh immediately
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to delete expense")),
      );
    }
  }

  /* Edit Expense */
  void _openEditDialog(
      BuildContext context,
      DbHelperExpense dbProvider,
      Map<String, dynamic> expense,
      ) {
    final nameController = TextEditingController(
      text: expense[DbHelperExpense.COLUMN_NAME],
    );
    final amountController = TextEditingController(
      text: expense[DbHelperExpense.COLUMN_AMOUNT].toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Expense Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final amount = double.tryParse(amountController.text.trim()) ?? 0;

              if (name.isEmpty || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("⚠️ Please enter valid name and amount"),
                  ),
                );
                return;
              }

              bool updated = await dbProvider.updateExpense(
                id: expense[DbHelperExpense.COLUMN_EXPENSE_ID],
                name: name,
                   amount: amount,
                datetime:
                expense[DbHelperExpense.COLUMN_DATE], // keep original date
              );

              if (updated) {
                Navigator.pop(context);
                _loadExpenses(); // 🔥 refresh immediately
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ Expense updated")),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("❌ Update failed")),
                );
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}