//
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class FirestoreService {
//
//   /// let's define the firebase firestore
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//
//   /// Add Expense to firestore under user's collection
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
//
//     final ref = await _db
//     .collection("user")
//     .doc(userId)
//     .collection('expense')
//     .add(data);
//
//     return ref;
//   }
//
//   /// this for the update (require uderId)
//   Future<void> updateExpenseInCloud({
//     required String userId,
//     required String docId,
//     required String name,
//     required double amount,
//     required String dateIso,
// })async{
//     await _db
//         .collection('user')
//         .doc(userId)
//         .collection('expense')
//         .doc(docId)
//         .update({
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
// })async {
//     await _db
//         .collection('user')
//         .doc(userId)
//         .collection('expense')
//         .doc(docId)
//         .delete();
//   }
//
//   /// fetch all expense
//   Future<List<QueryDocumentSnapshot>> fetchAllExpense(String userId) async{
//     final snap = await _db
//         .collection('user')
//         .doc(userId)
//         .collection('expense')
//         .orderBy('createdAt' ,descending: false)
//     .get();
//
//     return snap.docs;
//   }
//   /// Listen and sync realtime changes to local DB (see comments in usage)
//   Stream<QuerySnapshot> listenToExpenseStream(String userId){
//     return _db
//         .collection('user')
//         .doc(userId)
//         .collection('expense')
//         .orderBy('createdAt' ,descending: true)
//         .snapshots();
//   }
// }