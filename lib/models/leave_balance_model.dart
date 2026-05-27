import 'model_helpers.dart';

class LeaveBalanceModel {
  final String employeeId, employeeName;
  final int currentMonth, currentYear, cycleMonthCount;
  final double availableLeaves, usedLeaves, carriedForwardLeaves;
  final DateTime? lastCycleResetAt, lastUpdatedAt;
  const LeaveBalanceModel({required this.employeeId, this.employeeName='', this.currentMonth=0, this.currentYear=0, this.availableLeaves=0, this.usedLeaves=0, this.carriedForwardLeaves=0, this.cycleMonthCount=0, this.lastCycleResetAt, this.lastUpdatedAt});
  factory LeaveBalanceModel.fromMap(Map<String,dynamic> m)=>LeaveBalanceModel(employeeId:m['employeeId']??'',employeeName:m['employeeName']??'',currentMonth:intValue(m['currentMonth']),currentYear:intValue(m['currentYear']),availableLeaves:doubleValue(m['availableLeaves']),usedLeaves:doubleValue(m['usedLeaves']),carriedForwardLeaves:doubleValue(m['carriedForwardLeaves']),cycleMonthCount:intValue(m['cycleMonthCount']),lastCycleResetAt:dt(m['lastCycleResetAt']),lastUpdatedAt:dt(m['lastUpdatedAt']));
  Map<String,dynamic> toMap()=>{'employeeId':employeeId,'employeeName':employeeName,'currentMonth':currentMonth,'currentYear':currentYear,'availableLeaves':availableLeaves,'usedLeaves':usedLeaves,'carriedForwardLeaves':carriedForwardLeaves,'cycleMonthCount':cycleMonthCount,'lastCycleResetAt':lastCycleResetAt,'lastUpdatedAt':lastUpdatedAt};
}


