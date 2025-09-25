import 'dart:io';import 'package:flutter/cupertino.dart';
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
  static final String COLUMN_CATEGORY = 'category';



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
      version: 2,
      onCreate: (db, version) async {
        db.execute(
          " CREATE TABLE $TABLE_NAME("
              "$COLUMN_EXPENSE_ID INTEGER PRIMARY KEY AUTOINCREMENT, "
              "$COLUMN_NAME TEXT, "
              "$COLUMN_AMOUNT REAL, "
              "$COLUMN_DATE TEXT ,"
              "$COLUMN_CATEGORY TEXT"
              ")",
        );

      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
        }
      },
    );

  }

  /* Now All Queries */
  /* 7. Add Expense   */
  Future<bool> addExpense({
    required String name,
    required double amount,
    required String date,
    required String? category, /// this add for the categry
  }) async {

    print("Trying to add expense: $name, $amount, $date, $category"); // ✅
    var db = await getDB();
    int rowEffect = await db.insert(TABLE_NAME, {
      COLUMN_NAME: name,
      COLUMN_AMOUNT: amount,
      /// One change here
      COLUMN_DATE:date,
      COLUMN_CATEGORY:category,
    });
    if (rowEffect > 0) notifyListeners(); //  Auto UI update if using Provider
    return rowEffect > 0;
  }

  /* 8. Read all Expense */
  Future<List<Map<String, dynamic>>> getAllNote() async {
    final db = await getDB();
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

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:path/path.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:sqflite/sqflite.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// /// Firestore helper
// class FirestoreService {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//
//   /// Add Expense
//   Future<DocumentReference> addExpenseToCloud({
//     required String userId,
//     required String name,
//     required double amount,
//     required String dateIso,
//   }) async {
//     final data = {
//       'name': name,
//       'amount': amount,
//       'dateTime': dateIso,
//       'createdAt': FieldValue.serverTimestamp(),
//     };
//     return await _db.collection('user').doc(userId).collection('expense').add(data);
//   }
//
//   /// Update Expense
//   Future<void> updateExpenseInCloud({
//     required String userId,
//     required String docId,
//     required String name,
//     required double amount,
//     required String dateIso,
//   }) async {
//     await _db.collection('user').doc(userId).collection('expense').doc(docId).update({
//       'name': name,
//       'amount': amount,
//       'dateTime': dateIso,
//       'updatedAt': FieldValue.serverTimestamp(),
//     });
//   }
//
//   /// Delete Expense
//   Future<void> deleteExpenseFromCloud({
//     required String userId,
//     required String docId,
//   }) async {
//     await _db.collection('user').doc(userId).collection('expense').doc(docId).delete();
//   }
//
//   /// Fetch all expenses once
//   Future<List<QueryDocumentSnapshot>> fetchAllExpense(String userId) async {
//     final snap = await _db
//         .collection('user')
//         .doc(userId)
//         .collection('expense')
//         .orderBy('createdAt', descending: false)
//         .get();
//     return snap.docs;
//   }
//
//   /// Listen for real-time updates
//   Stream<QuerySnapshot> listenToExpenseStream(String userId) {
//     return _db
//         .collection('user')
//         .doc(userId)
//         .collection('expense')
//         .orderBy('createdAt', descending: true)
//         .snapshots();
//   }
// }
//
// /// SQLite + Firestore combined helper
// class DbHelperExpense extends ChangeNotifier {
//   // Singleton
//   DbHelperExpense._();
//   static final DbHelperExpense getInstance = DbHelperExpense._();
//
//   Database? _db;
//
//   static const String TABLE_NAME = 'expense_new';
//   static const String COLUMN_ID = 'id';
//   static const String COLUMN_NAME = 'name';
//   static const String COLUMN_AMOUNT = 'amount';
//   static const String COLUMN_DATE = 'dateTime';
//   static const String COLUMN_FIRESTORE_ID = 'firestoreId';
//
//   final FirestoreService firestoreService = FirestoreService();
//
//   /// Open or create SQLite DB
//   Future<Database> getDB() async {
//     if (_db != null) return _db!;
//     Directory appDir = await getApplicationDocumentsDirectory();
//     String path = join(appDir.path, 'expenseDBNew.db');
//
//     _db = await openDatabase(path, version: 1, onCreate: (db, version) {
//       db.execute('''
//         CREATE TABLE $TABLE_NAME(
//           $COLUMN_ID INTEGER PRIMARY KEY AUTOINCREMENT,
//           $COLUMN_FIRESTORE_ID TEXT,
//           $COLUMN_NAME TEXT,
//           $COLUMN_AMOUNT REAL,
//           $COLUMN_DATE TEXT
//         )
//       ''');
//     });
//
//     return _db!;
//   }
//
//   /// Add expense (SQLite + Firestore)
//   Future<void> addExpense({
//     required String userId,
//     required String name,
//     required double amount,
//     required String date,
//   }) async {
//     try {
//       final docRef = await firestoreService.addExpenseToCloud(
//         userId: userId,
//         name: name,
//         amount: amount,
//         dateIso: date,
//       );
//
//       final db = await getDB();
//       await db.insert(TABLE_NAME, {
//         COLUMN_FIRESTORE_ID: docRef.id,
//         COLUMN_NAME: name,
//         COLUMN_AMOUNT: amount,
//         COLUMN_DATE: date,
//       });
//
//       notifyListeners();
//     } catch (e) {
//       print('Error adding expense: $e');
//     }
//   }
//
//   /// Update expense
//   Future<void> updateExpense({
//     required String userId,
//     required String firestoreId,
//     required int localId,
//     required String name,
//     required double amount,
//     required String date,
//   }) async {
//     try {
//       await firestoreService.updateExpenseInCloud(
//         userId: userId,
//         docId: firestoreId,
//         name: name,
//         amount: amount,
//         dateIso: date,
//       );
//
//       final db = await getDB();
//       await db.update(
//         TABLE_NAME,
//         {
//           COLUMN_NAME: name,
//           COLUMN_AMOUNT: amount,
//           COLUMN_DATE: date,
//         },
//         where: '$COLUMN_ID = ?',
//         whereArgs: [localId],
//       );
//
//       notifyListeners();
//     } catch (e) {
//       print('Error updating expense: $e');
//     }
//   }
//
//   /// Delete expense
//   Future<void> deleteExpense({
//     required String userId,
//     required String firestoreId,
//     required int localId,
//   }) async {
//     try {
//       await firestoreService.deleteExpenseFromCloud(
//         userId: userId,
//         docId: firestoreId,
//       );
//
//       final db = await getDB();
//       await db.delete(
//         TABLE_NAME,
//         where: '$COLUMN_ID = ?',
//         whereArgs: [localId],
//       );
//
//       notifyListeners();
//     } catch (e) {
//       print('Error deleting expense: $e');
//     }
//   }
//
//   /// Sync Firestore → SQLite
//   Future<void> syncFirestoreToLocal(String userId) async {
//     try {
//       final expenses = await firestoreService.fetchAllExpense(userId);
//       final db = await getDB();
//       final existing = await db.query(TABLE_NAME);
//
//       for (var doc in expenses) {
//         final data = doc.data() as Map<String, dynamic>;
//         final docId = doc.id;
//
//         final isExist = existing.any(
//               (e) => e[COLUMN_FIRESTORE_ID] != null && e[COLUMN_FIRESTORE_ID] == docId,
//         );
//
//         if (!isExist) {
//           await db.insert(TABLE_NAME, {
//             COLUMN_FIRESTORE_ID: docId,
//             COLUMN_NAME: data['name'],
//             COLUMN_AMOUNT: (data['amount'] as num).toDouble(),
//             COLUMN_DATE: data['dateTime'],
//           });
//         }
//       }
//
//       notifyListeners();
//     } catch (e) {
//       print('Error syncing Firestore to local: $e');
//     }
//   }
//
//   /// Real-time Firestore listener
//   void listenToFirestoreStream(String userId) {
//     firestoreService.listenToExpenseStream(userId).listen((snapshot) async {
//       await syncFirestoreToLocal(userId);
//     });
//   }
//
//   /// Fetch all local expenses
//   Future<List<Map<String, dynamic>>> getAllLocalExpenses() async {
//     final db = await getDB();
//     return await db.query(TABLE_NAME);
//   }
//
//   /// Calculations
//   Future<Map<String, dynamic>> calculateMonthlyTotals() async {
//     final db = await getDB();
//     final allExpenses = await db.query(TABLE_NAME);
//
//     Map<int, double> monthlyTotals = {};
//     int? startMonth;
//
//     for (var expense in allExpenses) {
//       final dateStr = expense[COLUMN_DATE] as String;
//       final amount = (expense[COLUMN_AMOUNT] as num).toDouble();
//       final date = DateTime.parse(dateStr);
//       final month = date.month;
//
//       monthlyTotals[month] = (monthlyTotals[month] ?? 0) + amount;
//       startMonth ??= month;
//     }
//
//     return {
//       'monthlyTotals': monthlyTotals,
//       'startMonth': startMonth ?? DateTime.now().month,
//       'allExpenses': allExpenses,
//     };
//   }
//
//   Future<Map<int, Map<int, double>>> calculateYearlyMonthlyTotals() async {
//     final db = await getDB();
//     final allExpenses = await db.query(TABLE_NAME);
//
//     Map<int, Map<int, double>> yearlyMonthlyTotals = {};
//
//     for (var expense in allExpenses) {
//       final dateStr = expense[COLUMN_DATE] as String;
//       final date = DateTime.parse(dateStr);
//       final amount = (expense[COLUMN_AMOUNT] as num).toDouble();
//
//       final year = date.year;
//       final month = date.month;
//
//       yearlyMonthlyTotals.putIfAbsent(year, () => {});
//       yearlyMonthlyTotals[year]![month] =
//           (yearlyMonthlyTotals[year]![month] ?? 0) + amount;
//     }
//
//     return yearlyMonthlyTotals;
//   }
//
//   Future<Map<int, double>> calculateDailyTotals(int year, int month) async {
//     final db = await getDB();
//     final results = await db.rawQuery('''
//       SELECT substr($COLUMN_DATE, 1, 10) as only_date, SUM($COLUMN_AMOUNT) as total
//       FROM $TABLE_NAME
//       WHERE strftime('%Y', substr($COLUMN_DATE, 1, 10)) = ?
//         AND strftime('%m', substr($COLUMN_DATE, 1, 10)) = ?
//       GROUP BY only_date
//       ORDER BY only_date ASC
//     ''', [year.toString(), month.toString().padLeft(2, '0')]);
//
//     Map<int, double> dailyTotals = {};
//     for (var row in results) {
//       try {
//         final parsedDate = DateTime.parse(row['only_date'] as String);
//         final total = (row['total'] as num).toDouble();
//         dailyTotals[parsedDate.day] = total;
//       } catch (e) {
//         print('Error parsing daily total: $e');
//       }
//     }
//
//     return dailyTotals;
//   }
// }

