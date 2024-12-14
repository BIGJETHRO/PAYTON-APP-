import 'package:intl/intl.dart';

class DateTimeUtils {
  /// Formats the current date and time to 'dd/MM/yy . hh:mma'
  static String getCurrentFormattedDateTime() {
    DateTime now = DateTime.now();
    return DateFormat("dd/MM/yy . hh:mma").format(now);
  }
}
