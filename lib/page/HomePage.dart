// =============================================================
// HomePage.dart — Annotated (Expense Tracker)
// What this file does:
// • Shows charts (daily & monthly-by-year)
// • Lists expenses with edit/delete actions
// • Lets user add a new expense via a dialog
// • Provides logout and year filter (all years / current year)
// Technologies used:
// • Provider (DbHelperExpense) for local DB operations
// • Firebase Auth for logout & auth state
// • intl for date formatting
// • Custom widgets: DailyLineChart, MyBarGraph1, MyListTile, ExpenseListView
// =============================================================

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../bar_graphs/daily_line_chart.dart';
import '../bar_graphs/montly_yearly_chart.dart';
import '../components/list_tile.dart';
import '../db_helper/local/dbhelper_expense.dart';
import '../expense_list_view/expense_view.dart';
import '../helper_function/helper_function.dart';
import '../log_in/login.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  /// This are the controller
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();


  /// Local cache placeholder
  List<Map<String, dynamic>> expenses = [];
  /// Placeholder for monthly summery
  Map<String, double> monthlySummary = {};

  bool _showDaily = false;     ///  toggle state this for the daily to monthly chart
  bool _onlyCurrentYear = false; /// this for the year to current year

  @override
  Widget build(BuildContext context) {
    final dbProvider = Provider.of<DbHelperExpense>(context);

    return Scaffold(
      /// Floating Add Button
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewExpenseDialog(context, dbProvider),
        backgroundColor: const Color(0xFF7E57C2),
        // soft purple
        child: const Icon(Icons.add, color: Colors.white),
        elevation: 6,
        shape: const CircleBorder(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      ///Bottom Navigation Bar
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFFF3E5F5), // light lavender
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Monthly button
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _showDaily = false);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bar_chart,
                        color: !_showDaily
                            ? const Color(0xFF7E57C2)
                            : Colors.grey,
                      ),
                      Text(
                        "Monthly",
                        style: TextStyle(
                          color: !_showDaily
                              ? const Color(0xFF7E57C2)
                              : Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 60),

              /// Daily button
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _showDaily = true);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: _showDaily
                            ? const Color(0xFF7E57C2)
                            : Colors.grey,
                      ),
                      Text(
                        "Daily",
                        style: TextStyle(
                          color: _showDaily
                              ? const Color(0xFF7E57C2)
                              : Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      /// AppBar with Smooth Gradient
      appBar: AppBar(
        title: const Text(
          "Expense Tracker",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2D0378), Color(0xFF8E81AA)],
              // soft lilac & lavender
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black87),
            tooltip: "Logout",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              }
            },
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                if (value == 'only_current') {
                  _onlyCurrentYear = true;
                } else {
                  _onlyCurrentYear = false;
                }
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_view_month,
                      color: !_onlyCurrentYear
                          ? const Color(0xFF7E57C2)
                          : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('All Years'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'only_current',
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: _onlyCurrentYear
                          ? const Color(0xFF7E57C2)
                          : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('Only Current Year'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.filter_list, color: Colors.black87),
          ),
        ],
      ),

      /// Smooth Gradient Background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF3E5F5), // soft lavender
              Color(0xFFEDE7F6), // very light purple
              Color(0xFFFFFFFF), // white fade
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        /// This load all the data from the local expense from the db
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: dbProvider.getAllNote(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final allExpenses = snapshot.data!; /// raw list form db
            final int currentYear = DateTime.now().year; /// this line for filtering

            final filteredExpenses = _onlyCurrentYear
                ? allExpenses.where((e) {
                    final d = DateTime.parse(e[DbHelperExpense.COLUMN_DATE]);
                    return d.year == currentYear;
                  }).toList()
                : allExpenses;

            return SafeArea(
              child: Column(
                children: [

                  /// this for the chart charts
                  _showDaily
                  /// ---- Daily line chart for current month ----
                      ? FutureBuilder<Map<int, double>>(
                          future: dbProvider.calculateDailyTotals(
                            currentYear,
                            DateTime.now().month,
                          ),
                          builder: (context, dailySnapshot) {
                            if (!dailySnapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            final dailyTotals = dailySnapshot.data!;
                            if (dailyTotals.isEmpty) {
                              return const Center(
                                child: Text("No data available for this month"),
                              );
                            }
                            return SizedBox(
                              height: 250,
                              child: DailyLineChart(dailyTotals: dailyTotals),
                            );
                          },
                        )

                  /// this for the future builder across the year
                      : FutureBuilder<Map<int, Map<int, double>>>(
                          future: dbProvider.calculateYearlyMonthlyTotals(),
                          builder: (context, graphSnapshot) {
                            if (!graphSnapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            final yearlyData = graphSnapshot.data!;
                            final sortedYears = yearlyData.keys.toList()
                              ..sort();

                            if (_onlyCurrentYear) {
                              final ym = yearlyData[currentYear] ?? {};
                              if (ym.isEmpty) {
                                return const SizedBox(
                                  height: 250,
                                  child: Center(
                                    child: Text("No data for current year"),
                                  ),
                                );
                              }
                              return SizedBox(
                                height: 250,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Center(
                                        child: Text(
                                          'Expenses in $currentYear',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors
                                                .black87, // visible on light bg
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Expanded(
                                        child: SizedBox(
                                          width: MediaQuery.of(
                                            context,
                                          ).size.width,
                                          child: MyBarGraph1(
                                            monthlySummary: ym, /// this for the total
                                            startMonth: 1,  /// this for the start from the jan
                                            onBarTap: (month) {

                                              /// this for tapping the bar to open the expense of this month
                                              showModalBottomSheet(
                                                context: context,
                                                builder: (_) => ExpenseListView(
                                                  year: currentYear,
                                                  month: month,
                                                ),
                                              );
                                            },
                                            displayYear: currentYear, /// this for the label of chart
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            return SizedBox(
                              height: 250,
                              child: PageView.builder(
                                itemCount: sortedYears.length,
                                controller: PageController(
                                  viewportFraction: 0.9,
                                ),
                                itemBuilder: (context, index) {
                                  final year = sortedYears[index];
                                  final monthlyTotals = yearlyData[year]!;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Center(
                                          child: Text(
                                            'Expenses in $year',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors
                                                  .black87, // ✅ readable text
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Expanded(
                                          child: SizedBox(
                                            width: MediaQuery.of(
                                              context,
                                            ).size.width,
                                            child: MyBarGraph1(
                                              monthlySummary: monthlyTotals,
                                              startMonth: 1,
                                              onBarTap: (month) {
                                                showModalBottomSheet(
                                                  context: context,
                                                  builder: (_) =>
                                                      ExpenseListView(
                                                        year: year,
                                                        month: month,
                                                      ),
                                                );
                                              },
                                              displayYear: year,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),

                  const Divider(),

                  /// Expense list UI
                  Expanded(
                    child: filteredExpenses.isEmpty
                        ? const Center(child: Text("No expenses to show"))
                        : ListView.builder(
                            itemCount: filteredExpenses.length,
                            itemBuilder: (context, index) {

                              /// this line for the user enter new data show on the first
                              final expense =
                                  filteredExpenses[filteredExpenses.length -
                                      1 -
                                      index];

                              /// this for the date time shoe on ui
                              DateTime parsedDateTime = DateTime.parse(
                                expense[DbHelperExpense.COLUMN_DATE],
                              );
                              String formattedDateTime = DateFormat(
                                'dd-MM-yyyy hh:mm a',
                              ).format(parsedDateTime);

                              return MyListTile(
                                index: index + 1,
                                name: expense['name'],
                                amount: expense['amount'].toString(),
                                datetime: formattedDateTime,
                                onEditPressed: (context) {
                                  _openEditBox(context, dbProvider, expense);
                                },
                                onDeletePressed: (context) {
                                  _openEditDelete(
                                    context,
                                    dbProvider,
                                    expense[DbHelperExpense.COLUMN_EXPENSE_ID],
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// --- Dialogs & Buttons ---
  /// this open the box for add new expense
  void _openNewExpenseDialog(BuildContext context, DbHelperExpense dbProvider) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Add Expense",
      barrierColor: Colors.black54,
      // dim background
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Center(
              child: Text(
                "Add New Expense",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade700,
                ),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "Expense Name",
                    hintText: "Enter expense name",
                    prefixIcon: const Icon(Icons.edit, color: Colors.indigo),
                    filled: true,
                    fillColor: Colors.indigo.shade50.withOpacity(0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Amount",
                    hintText: "Enter expense amount",
                    prefixIcon: const Icon(
                      Icons.attach_money,
                      color: Colors.green,
                    ),
                    filled: true,
                    fillColor: Colors.indigo.shade50.withOpacity(0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),

            ///  Keep your existing logic buttons
            actions: [
              _cancelButton(context), // your cancel logic
              _saveButton(context, dbProvider), // your save logic
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  /// this is edit box for the update the data
  void _openEditBox(BuildContext context, DbHelperExpense dbProvider, Map<String, dynamic> expense,) {
    /// this is pre-fill values
    nameController.text = expense[DbHelperExpense.COLUMN_NAME];
    amountController.text = expense[DbHelperExpense.COLUMN_AMOUNT].toString();
    int expenseId = expense[DbHelperExpense.COLUMN_EXPENSE_ID];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Expense Name",
                hintText: nameController.text,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Amount",
                hintText: amountController.text,
              ),
            ),
          ],
        ),
        actions: [
          _cancelButton(context),
          _editExpanseButton(context, dbProvider, expenseId),
        ],
      ),
    );
  }

  /// this is button for the cancel button
  Widget _cancelButton(BuildContext context) {
    return TextButton(
      onPressed: () {
        nameController.clear();
        amountController.clear();
        Navigator.pop(context);
      },
      child: const Text("Cancel", style: TextStyle(color: Colors.red)),
    );
  }

  /// this for the save button
  Widget _saveButton(BuildContext context, DbHelperExpense dbProvider) {
    return TextButton(
      onPressed: () async {
        final name = nameController.text.trim();
        final amountText = amountController.text.trim();

        if (name.isEmpty || amountText.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("⚠️ Please fill all fields!")),
          );
          return;
        }

        final amount = convertStringToDouble(amountController.text);

        bool check = await dbProvider.addExpense(
          name: name,
          amount: amount,
          date: DateTime.now().toString(),
        );

        if (check) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Expense saved successfully!")),
          );
          nameController.clear();
          amountController.clear();
          Navigator.pop(context);
          setState(() {});
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ Failed to save expense!")),
          );
        }
      },
      child: const Text("Save"),
    );
  }

  /// this for the edit expense
  Widget _editExpanseButton(BuildContext context, DbHelperExpense dbProvider, int id,) {
    return TextButton(
      onPressed: () async {
        final name = nameController.text;
        final amountText = amountController.text;

        if (name.isEmpty || amountText.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("⚠️ Please fill all fields!")),
          );
          return;
        }

        final amount = convertStringToDouble(amountController.text);

        bool check = await dbProvider.updateExpense(
          id: id,
          name: name,
          amount: amount,
          datetime: DateTime.now().toString(),
        );

        if (check) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Expense updated successfully!")),
          );
          nameController.clear();
          amountController.clear();
          Navigator.pop(context);
          setState(() {});
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ Failed to update expense!")),
          );
        }
      },
      child: const Text("Update"),
    );
  }

  /// this for thr delete the data form
  Future<void> _openEditDelete(BuildContext context, DbHelperExpense dbProvider, int expenseId,) async {final confirm = await showDialog<bool>(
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to delete expense")),
      );
    }
  }
}
