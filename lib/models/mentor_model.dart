import 'model_helpers.dart';

class MentorModel {
  final String mentorId, name, email, phone, domain, status;
  final List<String> assignedSprintIds, skills;
  final DateTime? createdAt, updatedAt;
  const MentorModel({required this.mentorId, required this.name, required this.email, this.phone='', this.domain='', this.assignedSprintIds=const [], this.skills=const [], this.status='active', this.createdAt, this.updatedAt});
  factory MentorModel.fromMap(Map<String,dynamic> m)=>MentorModel(mentorId:m['mentorId']??'',name:m['name']??'',email:m['email']??'',phone:m['phone']??'',domain:m['domain']??'',assignedSprintIds:stringList(m['assignedSprintIds']),skills:stringList(m['skills']),status:m['status']??'active',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'mentorId':mentorId,'name':name,'email':email,'phone':phone,'domain':domain,'assignedSprintIds':assignedSprintIds,'skills':skills,'status':status,'createdAt':createdAt,'updatedAt':updatedAt};
}


