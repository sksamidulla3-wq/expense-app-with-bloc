import 'package:intl/intl.dart';

class DateTimeUtils {
  static final dateFormat = DateFormat.yMd();
  static final monthFormat = DateFormat.yM();

  /// for date filter
  static String getFormattedDateFromMilli(int milliseconds) {
    var date = DateTime.fromMicrosecondsSinceEpoch(milliseconds);
    return getFormattedTimeFromDateTime(date);
  }

  static String getFormattedTimeFromDateTime(DateTime datetime) {
    var formatedTime = dateFormat.format(datetime);

    return formatedTime;
  }

  ///for month filter
  static String getFormattedMonthFromMilli(int milliseconds) {
    var month = DateTime.fromMicrosecondsSinceEpoch(milliseconds);
    return getFormattedMonthFromDateTime(month);
  }

  static String getFormattedMonthFromDateTime(DateTime datetime) {
    var formatedMonth = dateFormat.format(datetime);

    return formatedMonth;
  }
}
