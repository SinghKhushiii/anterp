import 'model_helpers.dart';

class PayrollRecordModel {
  final String payrollId, employeeId, employeeName, role, paymentStatus, payslipPdfUrl, notes;
  final int month, year;
  final double baseSalary, allowances, deductions, leaveDeductions, attendanceDeductions, grossSalary, netPayable;
  final DateTime? paidAt, createdAt, updatedAt;
  const PayrollRecordModel({required this.payrollId, required this.employeeId, this.employeeName='', this.role='', this.month=0, this.year=0, this.baseSalary=0, this.allowances=0, this.deductions=0, this.leaveDeductions=0, this.attendanceDeductions=0, this.grossSalary=0, this.netPayable=0, this.paymentStatus='Pending', this.payslipPdfUrl='', this.notes='', this.paidAt, this.createdAt, this.updatedAt});
  factory PayrollRecordModel.fromMap(Map<String,dynamic> m)=>PayrollRecordModel(payrollId:m['payrollId']??'',employeeId:m['employeeId']??'',employeeName:m['employeeName']??'',role:m['role']??'',month:intValue(m['month']),year:intValue(m['year']),baseSalary:doubleValue(m['baseSalary']),allowances:doubleValue(m['allowances']),deductions:doubleValue(m['deductions']),leaveDeductions:doubleValue(m['leaveDeductions']),attendanceDeductions:doubleValue(m['attendanceDeductions']),grossSalary:doubleValue(m['grossSalary']),netPayable:doubleValue(m['netPayable']),paymentStatus:m['paymentStatus']??'Pending',payslipPdfUrl:m['payslipPdfUrl']??'',notes:m['notes']??'',paidAt:dt(m['paidAt']),createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'payrollId':payrollId,'employeeId':employeeId,'employeeName':employeeName,'role':role,'month':month,'year':year,'baseSalary':baseSalary,'allowances':allowances,'deductions':deductions,'leaveDeductions':leaveDeductions,'attendanceDeductions':attendanceDeductions,'grossSalary':grossSalary,'netPayable':netPayable,'paymentStatus':paymentStatus,'payslipPdfUrl':payslipPdfUrl,'notes':notes,'paidAt':paidAt,'createdAt':createdAt,'updatedAt':updatedAt};
}