
class Expense {

  final int? id;
  final String name;
  final double amount;
  final DateTime dateTime;
  final String category; // i want to add this section for user
  Expense({
    required this.id,
    required this.name,
    required this.amount,
    required this.dateTime,
    required this.category,});

  /* When we insert and update the data to user data will in Map<String , dynamic >*/
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'amount': amount,
    'dateTime': dateTime.toIso8601String(),
    'category': category,
  };

  /* And when we fetch the data from the */
  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'],
    name: map['name'],
    amount: map['amount'],
    dateTime: DateTime.parse(map['dateTime']),
    category: map['category'],
  );
}