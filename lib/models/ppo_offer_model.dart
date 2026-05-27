import 'model_helpers.dart';

class PpoOfferModel {
  final String offerId, studentId, studentName, corporateId, companyName, sprintId, roleOffered, package, status, offerLetterUrl;
  final DateTime? joiningDate, generatedAt;
  const PpoOfferModel({required this.offerId, required this.studentId, this.studentName='', required this.corporateId, this.companyName='', this.sprintId='', this.roleOffered='', this.package='', this.joiningDate, this.status='Draft', this.offerLetterUrl='', this.generatedAt});
  factory PpoOfferModel.fromMap(Map<String,dynamic> m)=>PpoOfferModel(offerId:m['offerId']??'',studentId:m['studentId']??'',studentName:m['studentName']??'',corporateId:m['corporateId']??'',companyName:m['companyName']??'',sprintId:m['sprintId']??'',roleOffered:m['roleOffered']??'',package:m['package']?.toString()??'',joiningDate:dt(m['joiningDate']),status:m['status']??'Draft',offerLetterUrl:m['offerLetterUrl']??'',generatedAt:dt(m['generatedAt']));
  Map<String,dynamic> toMap()=>{'offerId':offerId,'studentId':studentId,'studentName':studentName,'corporateId':corporateId,'companyName':companyName,'sprintId':sprintId,'roleOffered':roleOffered,'package':package,'joiningDate':joiningDate,'status':status,'offerLetterUrl':offerLetterUrl,'generatedAt':generatedAt};
}


