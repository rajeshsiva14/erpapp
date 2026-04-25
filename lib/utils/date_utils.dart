import 'package:intl/intl.dart';

class AppDateUtils {
  /// Returns a list of week ranges for a given year.
  /// Each map contains 'week': int, 'start': DateTime, 'end': DateTime, 'label': String
  static List<Map<String, dynamic>> getWeeksForYear(int year) {
    List<Map<String, dynamic>> weeks = [];
    
    // Find the first Monday of the year
    DateTime firstDayOfYear = DateTime(year, 1, 1);
    int daysToMonday = (DateTime.monday - firstDayOfYear.weekday + 7) % 7;
    DateTime currentStart = firstDayOfYear.add(Duration(days: daysToMonday));
    
    // If firstDayOfYear is not Monday, the days before that are technically in the last week of previous year
    // or Week 1 of this year if we want to be simple. 
    // Garment standard usually starts from the first Monday or include the partial week as Week 1.
    if (daysToMonday > 0) {
      currentStart = firstDayOfYear.subtract(Duration(days: firstDayOfYear.weekday - 1));
    }

    int weekNum = 1;
    while (currentStart.year <= year) {
      DateTime currentEnd = currentStart.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
      
      // Stop if the entire week is in the next year
      if (currentStart.year > year) break;

      String label = "Week ${weekNum.toString().padLeft(2, '0')} (${DateFormat('dd/MM').format(currentStart)} - ${DateFormat('dd/MM').format(currentEnd)})";
      
      weeks.add({
        'week': weekNum,
        'year': year,
        'start': currentStart,
        'end': currentEnd,
        'label': label,
      });
      
      currentStart = currentStart.add(const Duration(days: 7));
      weekNum++;
      if (weekNum > 53) break; // Safety
    }
    
    return weeks;
  }

  static Map<String, dynamic> getCurrentWeek() {
    final now = DateTime.now();
    final weeks = getWeeksForYear(now.year);
    
    return weeks.firstWhere(
      (w) => now.isAfter(w['start']) && now.isBefore(w['end']),
      orElse: () => weeks.first,
    );
  }

  static String formatWeekRange(DateTime start, DateTime end) {
    return "${DateFormat('dd/MM/yyyy').format(start)} - ${DateFormat('dd/MM/yyyy').format(end)}";
  }

  static int getWeekNumber(DateTime date) {
    final weeks = getWeeksForYear(date.year);
    final w = weeks.firstWhere(
      (w) => date.isAfter(w['start']) && date.isBefore(w['end']),
      orElse: () => {'week': 1},
    );
    return w['week'];
  }
}
