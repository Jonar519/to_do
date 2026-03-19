import 'package:intl/intl.dart';

class TimeFormat {
  static String badge(DateTime dateTime) {
    final raw = DateFormat('h a').format(dateTime);
    final parts = raw.split(' ');
    if (parts.length != 2) return raw;
    final suffix = parts[1].toUpperCase() == 'AM' ? 'A.M' : 'P.M';
    return '${parts[0]} $suffix';
  }
}
