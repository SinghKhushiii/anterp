import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  static final _date = DateFormat('dd MMM yyyy');
  static final _month = DateFormat('MMM yyyy');
  static String date(DateTime? value) => value == null ? '-' : _date.format(value);
  static String month(DateTime? value) => value == null ? '-' : _month.format(value);
  static DateTime? fromAny(dynamic value) => value is Timestamp ? value.toDate() : value is DateTime ? value : null;
}


