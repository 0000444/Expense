import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';


class DbHelperExpense extends ChangeNotifier {
  // Step by step
  /* 1. Create singleton class and private */
  DbHelperExpense._();

  /* 2. Now use instance of class */
  static final DbHelperExpense getInstance = DbHelperExpense._();

  /* 3. create object of database use every where */
  Database? myExpensenew;

  /* 4. Create Table */
  static final String TABLE_NAME = 'expense_new';
  static final String COLUMN_EXPENSE_ID = 'id';
  static final String COLUMN_NAME = 'name';
  static final String COLUMN_AMOUNT = 'amount';
  static final String COLUMN_DATE = 'dateTime';



  /* 5. Crate Get_DB */
  Future<Database> getDB() async {
    myExpensenew ??= await openDB();
    return myExpensenew!;
  }

  /* 6. Create Open_DB */
  Future<Database> openDB() async {
    /* They have three step */
    //  1. Create directory
    Directory appdir = await getApplicationDocumentsDirectory();

    //  2.join path and create database name
    String dbpath = join(appdir.path, "expenseDBNew.db");

    //  3. open database and this have two data dbpath and crate table which type of data
    return await openDatabase(
      dbpath,
      onCreate: (db, version) {
        db.execute(
          " CREATE TABLE $TABLE_NAME("
              "$COLUMN_EXPENSE_ID INTEGER PRIMARY KEY AUTOINCREMENT, "
              "$COLUMN_NAME TEXT, "
              "$COLUMN_AMOUNT REAL, "
              "$COLUMN_DATE TEXT"
              ")",
        );
      },
      version: 1,
    );
  }

  /* Now All Queries */
  /* 7. Add Expense   */
  Future<bool> addExpense({
    required String name,
    required double amount,
    required String date,
  }) async {
    var db = await getDB();
    int rowEffect = await db.insert(TABLE_NAME, {
      COLUMN_NAME: name,
      COLUMN_AMOUNT: amount,
      /// One change here
      COLUMN_DATE:date,
    });
    if (rowEffect > 0) notifyListeners(); //  Auto UI update if using Provider
    return rowEffect > 0;
  }

  /* 8. Read all Expense */
  Future<List<Map<String, dynamic>>> getAllNote() async {
    var db = await getDB();
    return await db.query(TABLE_NAME);
  }

  /* 9. Update Expense */
  Future<bool> updateExpense({
    required int id,
    required String name,
    required double amount,
    required String datetime,
  }) async {
    var db = await getDB();
    int rowEffect = await db.update(
      TABLE_NAME,
      {COLUMN_NAME: name,
        COLUMN_AMOUNT: amount,
        COLUMN_DATE: datetime.toString()},
      where: "$COLUMN_EXPENSE_ID =? ",
      whereArgs: [id],
    );
    if (rowEffect > 0) notifyListeners(); //  Auto update for Provider
    return rowEffect > 0;
  }

  /* 10. Delete Expense */
  Future<bool> deleteExpense({required int id}) async {
    var db = await getDB();

    int rowEffect = await db.delete(
      TABLE_NAME,
      where: "$COLUMN_EXPENSE_ID = ? ",
      whereArgs: [id],
    );
    if (rowEffect > 0) notifyListeners(); // Auto update for Provider
    return rowEffect > 0;
  }

  /* 11. Monthly calculate graph */
  /// calculate total expense for each month
  Future<Map<String, dynamic>> calculateMonthlyTotals() async {
    final db = await getDB(); // get database instance

    // Get all expenses from the table
    final allExpenses = await db.query(DbHelperExpense.TABLE_NAME);

    Map<int, double> monthlyTotals = {};
    int? startMonth;

    for (var expense in allExpenses) {
      DateTime date = DateTime.parse(expense[DbHelperExpense.COLUMN_DATE].toString());
      int month = date.month;
      monthlyTotals[month] = (monthlyTotals[month] ?? 0) + (expense[DbHelperExpense.COLUMN_AMOUNT] as num).toDouble();
      // Set startMonth to first available month
      startMonth ??= month;
    }

    return {
      'monthlyTotals': monthlyTotals,
      'startMonth': startMonth ?? DateTime.now().month,
      'allExpenses': allExpenses,
    };
  }

  /// This want to create fot the year of expense
  Future<Map<int, Map<int, double>>> calculateYearlyMonthlyTotals() async {
    final db = await getDB();
    final List<Map<String, dynamic>> allExpenses = await db.query(TABLE_NAME);

    Map<int, Map<int, double>> yearlyMonthlyTotals = {};

    for (var expense in allExpenses) {
      DateTime date = DateTime.parse(expense[COLUMN_DATE]);
      double amount = expense[COLUMN_AMOUNT];

      int year = date.year;
      int month = date.month;

      yearlyMonthlyTotals.putIfAbsent(year, () => {});
      yearlyMonthlyTotals[year]![month] = (yearlyMonthlyTotals[year]![month] ?? 0) + amount;
    }
    return yearlyMonthlyTotals;
  }



  //  Calculate daily totals (per month & year)
  Future<Map<int, double>> calculateDailyTotals(int year, int month) async {
    final db = await getDB();

    final results = await db.rawQuery('''
    SELECT substr($COLUMN_DATE, 1, 10) as only_date, SUM($COLUMN_AMOUNT) as total
    FROM $TABLE_NAME
    WHERE strftime('%Y', substr($COLUMN_DATE, 1, 10)) = ? 
      AND strftime('%m', substr($COLUMN_DATE, 1, 10)) = ?
    GROUP BY only_date
    ORDER BY only_date ASC
  ''', [
      year.toString(),
      month.toString().padLeft(2, '0'),
    ]);

    print(" Daily Query Results: $results");

    Map<int, double> dailyTotals = {};
    for (var row in results) {
      try {
        DateTime parsedDate = DateTime.parse(row['only_date'] as String);
        dailyTotals[parsedDate.day] = (row['total'] as num).toDouble();
      } catch (e) {
        print("⚠️ Date parsing error: ${row['only_date']} -> $e");
      }
    }

    print("✅ Daily Totals: $dailyTotals");
    return dailyTotals;
  }

}