import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? dt(dynamic value) => value is Timestamp ? value.toDate() : value is DateTime ? value : null;
List<String> stringList(dynamic value) => value is Iterable ? value.map((e) => e.toString()).toList() : <String>[];
double doubleValue(dynamic value) => value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? 0;
int intValue(dynamic value) => value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;


