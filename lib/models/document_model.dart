import 'model_helpers.dart';

class DocumentModel {
  final String documentId, type, linkedEntityId, studentId, employeeId, corporateId, sprintId, title, pdfUrl, status;
  final DateTime? generatedAt;
  const DocumentModel({required this.documentId, required this.type, this.linkedEntityId='', this.studentId='', this.employeeId='', this.corporateId='', this.sprintId='', required this.title, this.pdfUrl='', this.status='Generated', this.generatedAt});
  factory DocumentModel.fromMap(Map<String,dynamic> m)=>DocumentModel(documentId:m['documentId']??'',type:m['type']??'',linkedEntityId:m['linkedEntityId']??'',studentId:m['studentId']??'',employeeId:m['employeeId']??'',corporateId:m['corporateId']??'',sprintId:m['sprintId']??'',title:m['title']??'',pdfUrl:m['pdfUrl']??'',status:m['status']??'Generated',generatedAt:dt(m['generatedAt']));
  Map<String,dynamic> toMap()=>{'documentId':documentId,'type':type,'linkedEntityId':linkedEntityId,'studentId':studentId,'employeeId':employeeId,'corporateId':corporateId,'sprintId':sprintId,'title':title,'pdfUrl':pdfUrl,'status':status,'generatedAt':generatedAt};
}


