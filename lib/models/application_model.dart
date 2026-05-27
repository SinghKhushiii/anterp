import 'model_helpers.dart';

class ApplicationModel {
  final String applicationId, studentId, studentName, sprintId, sprintTitle, corporateId, resumeUrl, portfolioUrl, screeningStatus, shortlistStatus, finalStatus;
  final DateTime? applicationDate, createdAt, updatedAt;
  const ApplicationModel({required this.applicationId, required this.studentId, this.studentName='', required this.sprintId, this.sprintTitle='', this.corporateId='', this.resumeUrl='', this.portfolioUrl='', this.applicationDate, this.screeningStatus='Applied', this.shortlistStatus='Applied', this.finalStatus='Applied', this.createdAt, this.updatedAt});
  factory ApplicationModel.fromMap(Map<String,dynamic> m)=>ApplicationModel(applicationId:m['applicationId']??'',studentId:m['studentId']??'',studentName:m['studentName']??'',sprintId:m['sprintId']??'',sprintTitle:m['sprintTitle']??'',corporateId:m['corporateId']??'',resumeUrl:m['resumeUrl']??'',portfolioUrl:m['portfolioUrl']??'',applicationDate:dt(m['applicationDate']),screeningStatus:m['screeningStatus']??'Applied',shortlistStatus:m['shortlistStatus']??'Applied',finalStatus:m['finalStatus']??'Applied',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'applicationId':applicationId,'studentId':studentId,'studentName':studentName,'sprintId':sprintId,'sprintTitle':sprintTitle,'corporateId':corporateId,'resumeUrl':resumeUrl,'portfolioUrl':portfolioUrl,'applicationDate':applicationDate,'screeningStatus':screeningStatus,'shortlistStatus':shortlistStatus,'finalStatus':finalStatus,'createdAt':createdAt,'updatedAt':updatedAt};
}


