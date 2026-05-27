import 'model_helpers.dart';

class SprintModel {
  final String sprintId, title, corporateId, corporateName, domain, description, duration, mentorId, status;
  final List<String> skillsRequired;
  final int numberOfSeats;
  final DateTime? startDate, endDate, applicationDeadline, createdAt, updatedAt;
  const SprintModel({required this.sprintId, required this.title, this.corporateId='', this.corporateName='', this.domain='', this.description='', this.skillsRequired=const [], this.duration='', this.startDate, this.endDate, this.applicationDeadline, this.numberOfSeats=0, this.mentorId='', this.status='Draft', this.createdAt, this.updatedAt});
  factory SprintModel.fromMap(Map<String,dynamic> m)=>SprintModel(sprintId:m['sprintId']??'',title:m['title']??'',corporateId:m['corporateId']??'',corporateName:m['corporateName']??'',domain:m['domain']??'',description:m['description']??'',skillsRequired:stringList(m['skillsRequired']),duration:m['duration']??'',startDate:dt(m['startDate']),endDate:dt(m['endDate']),applicationDeadline:dt(m['applicationDeadline']),numberOfSeats:intValue(m['numberOfSeats']),mentorId:m['mentorId']??'',status:m['status']??'Draft',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'sprintId':sprintId,'title':title,'corporateId':corporateId,'corporateName':corporateName,'domain':domain,'description':description,'skillsRequired':skillsRequired,'duration':duration,'startDate':startDate,'endDate':endDate,'applicationDeadline':applicationDeadline,'numberOfSeats':numberOfSeats,'mentorId':mentorId,'status':status,'createdAt':createdAt,'updatedAt':updatedAt};
}


