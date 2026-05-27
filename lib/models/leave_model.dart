import 'model_helpers.dart';

class LeaveModel {
  final String leaveId, employeeId, employeeName, role, leaveType, reason, status, approvedBy, rejectionReason;
  final int month, year;
  final double numberOfDays;
  final DateTime? startDate, endDate, appliedAt, approvedAt, createdAt, updatedAt;
  const LeaveModel({required this.leaveId, required this.employeeId, this.employeeName='', this.role='', this.month=0, this.year=0, this.leaveType='Casual Leave', this.startDate, this.endDate, this.numberOfDays=0, this.reason='', this.status='Pending', this.appliedAt, this.approvedBy='', this.approvedAt, this.rejectionReason='', this.createdAt, this.updatedAt});
  factory LeaveModel.fromMap(Map<String,dynamic> m)=>LeaveModel(leaveId:m['leaveId']??'',employeeId:m['employeeId']??'',employeeName:m['employeeName']??'',role:m['role']??'',month:intValue(m['month']),year:intValue(m['year']),leaveType:m['leaveType']??'Casual Leave',startDate:dt(m['startDate']),endDate:dt(m['endDate']),numberOfDays:doubleValue(m['numberOfDays']),reason:m['reason']??'',status:m['status']??'Pending',appliedAt:dt(m['appliedAt']),approvedBy:m['approvedBy']??'',approvedAt:dt(m['approvedAt']),rejectionReason:m['rejectionReason']??'',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'leaveId':leaveId,'employeeId':employeeId,'employeeName':employeeName,'role':role,'month':month,'year':year,'leaveType':leaveType,'startDate':startDate,'endDate':endDate,'numberOfDays':numberOfDays,'reason':reason,'status':status,'appliedAt':appliedAt,'approvedBy':approvedBy,'approvedAt':approvedAt,'rejectionReason':rejectionReason,'createdAt':createdAt,'updatedAt':updatedAt};
}


