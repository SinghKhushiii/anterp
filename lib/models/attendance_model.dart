import 'package:cloud_firestore/cloud_firestore.dart';
import 'model_helpers.dart';

class AttendanceModel {
  final String attendanceId;
  final String personId;
  final String personName;
  final String role;
  final String checkInTime;
  final String checkOutTime;
  final String status;
  final String sprintId;
  final String sprintTitle;
  final String corporateId;
  final String corporateName;
  final String mentorId;
  final String markedByUid;
  final String markedByName;
  final String notes;
  final int month;
  final int year;
  final double totalHours;
  final DateTime? date;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AttendanceModel({
    required this.attendanceId,
    required this.personId,
    this.personName = '',
    this.role = '',
    this.checkInTime = '',
    this.checkOutTime = '',
    this.status = 'Present',
    this.sprintId = '',
    this.sprintTitle = '',
    this.corporateId = '',
    this.corporateName = '',
    this.mentorId = '',
    this.markedByUid = '',
    this.markedByName = '',
    this.notes = '',
    this.month = 0,
    this.year = 0,
    this.totalHours = 0,
    this.date,
    this.createdAt,
    this.updatedAt,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> m) => AttendanceModel(
        attendanceId: m['attendanceId'] ?? '',
        personId: m['personId'] ?? '',
        personName: m['personName'] ?? '',
        role: m['role'] ?? '',
        checkInTime: m['checkInTime'] ?? '',
        checkOutTime: m['checkOutTime'] ?? '',
        status: m['status'] ?? 'Present',
        sprintId: m['sprintId'] ?? '',
        sprintTitle: m['sprintTitle'] ?? '',
        corporateId: m['corporateId'] ?? '',
        corporateName: m['corporateName'] ?? '',
        mentorId: m['mentorId'] ?? '',
        markedByUid: m['markedByUid'] ?? '',
        markedByName: m['markedByName'] ?? '',
        notes: m['notes'] ?? '',
        month: intValue(m['month']),
        year: intValue(m['year']),
        totalHours: doubleValue(m['totalHours']),
        date: dt(m['date']),
        createdAt: dt(m['createdAt']),
        updatedAt: dt(m['updatedAt']),
      );

  Map<String, dynamic> toMap() => {
        'attendanceId': attendanceId,
        'personId': personId,
        'personName': personName,
        'role': role,
        'date': date == null ? null : Timestamp.fromDate(date!),
        'month': month,
        'year': year,
        'checkInTime': checkInTime,
        'checkOutTime': checkOutTime,
        'totalHours': totalHours,
        'status': status,
        'sprintId': sprintId,
        'sprintTitle': sprintTitle,
        'corporateId': corporateId,
        'corporateName': corporateName,
        'mentorId': mentorId,
        'markedByUid': markedByUid,
        'markedByName': markedByName,
        'notes': notes,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
