import 'model_helpers.dart';

class EmployeeModel {
  final String employeeId, name, email, phone, department, designation, role, status, profilePhotoUrl;
  final DateTime? joiningDate, createdAt, updatedAt;
  const EmployeeModel({required this.employeeId, required this.name, required this.email, this.phone='', this.department='', this.designation='', this.role='employee', this.joiningDate, this.status='active', this.profilePhotoUrl='', this.createdAt, this.updatedAt});
  factory EmployeeModel.fromMap(Map<String,dynamic> m)=>EmployeeModel(employeeId:m['employeeId']??'',name:m['name']??'',email:m['email']??'',phone:m['phone']??'',department:m['department']??'',designation:m['designation']??'',role:m['role']??'employee',joiningDate:dt(m['joiningDate']),status:m['status']??'active',profilePhotoUrl:m['profilePhotoUrl']??'',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'employeeId':employeeId,'name':name,'email':email,'phone':phone,'department':department,'designation':designation,'role':role,'joiningDate':joiningDate,'status':status,'profilePhotoUrl':profilePhotoUrl,'createdAt':createdAt,'updatedAt':updatedAt};
}


