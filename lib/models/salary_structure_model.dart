import 'model_helpers.dart';

class SalaryStructureModel {
  final String salaryStructureId, employeeId, employeeName, role, status;
  final double baseSalary, allowances, deductions;
  final DateTime? effectiveFrom, createdAt, updatedAt;
  const SalaryStructureModel({required this.salaryStructureId, required this.employeeId, this.employeeName='', this.role='', this.baseSalary=0, this.allowances=0, this.deductions=0, this.effectiveFrom, this.status='Active', this.createdAt, this.updatedAt});
  factory SalaryStructureModel.fromMap(Map<String,dynamic> m)=>SalaryStructureModel(salaryStructureId:m['salaryStructureId']??'',employeeId:m['employeeId']??'',employeeName:m['employeeName']??'',role:m['role']??'',baseSalary:doubleValue(m['baseSalary']),allowances:doubleValue(m['allowances']),deductions:doubleValue(m['deductions']),effectiveFrom:dt(m['effectiveFrom']),status:m['status']??'Active',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'salaryStructureId':salaryStructureId,'employeeId':employeeId,'employeeName':employeeName,'role':role,'baseSalary':baseSalary,'allowances':allowances,'deductions':deductions,'effectiveFrom':effectiveFrom,'status':status,'createdAt':createdAt,'updatedAt':updatedAt};
}