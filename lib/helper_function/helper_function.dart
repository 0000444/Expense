
/*
 These are some helpful utility functions
 Used for:
   - Converting string to number
   - Formatting currency values
   - Calculating month differences
   - Generating daily expense summaries
*/
import 'package:intl/intl.dart';

double convertStringToDouble(String string) {
  double? amount = double.tryParse(string);
  return amount ?? 0;
}

//Format it nicely
String formateAmount(double amount) {
  final formate = NumberFormat.currency(
    locale: "India",
    symbol: "\₹",
    decimalDigits: 2,
  );
  return formate.format(amount);
}

/// calculate the number of the month since first month
int calculatedMonthCount(
    int startMonth,
    startYear,
    currentMonth,
    currentYear,
    ) {
  int monthCount = (currentYear - startYear) * 12 + currentMonth - startMonth + 1 ;
  return monthCount;
}


int calculatedMonthCount1(
    int startMonth,
    int startYear,
    int endMonth,
    int endYear) {
  return (endYear - startYear) * 12 + (endMonth - startMonth) + 1; // +1 to include start month

}

/// This is the data of daily chart
Map<int, double> getDailySummary(
    List<Map<String, dynamic>> expenses, int year, int month) {
  final daily = <int, double>{};
  for (var item in expenses) {
    final date = DateTime.parse(item['date']);
    if (date.year == year && date.month == month) {
      daily[date.day] =
          (daily[date.day] ?? 0.0) + (item['amount'] as num).toDouble();
    }
  }
  return daily;
}



