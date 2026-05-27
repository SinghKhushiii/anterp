import 'model_helpers.dart';

class CorporateModel {
  final String corporateId, companyName, industry, contactPerson, email, phone, website, paymentStatus, status;
  final int activeSprints, totalApplicants, shortlistedCandidates;
  final DateTime? createdAt, updatedAt;
  const CorporateModel({required this.corporateId, required this.companyName, this.industry='', this.contactPerson='', required this.email, this.phone='', this.website='', this.activeSprints=0, this.totalApplicants=0, this.shortlistedCandidates=0, this.paymentStatus='Pending', this.status='active', this.createdAt, this.updatedAt});
  factory CorporateModel.fromMap(Map<String,dynamic> m)=>CorporateModel(corporateId:m['corporateId']??'',companyName:m['companyName']??'',industry:m['industry']??'',contactPerson:m['contactPerson']??'',email:m['email']??'',phone:m['phone']??'',website:m['website']??'',activeSprints:intValue(m['activeSprints']),totalApplicants:intValue(m['totalApplicants']),shortlistedCandidates:intValue(m['shortlistedCandidates']),paymentStatus:m['paymentStatus']??'Pending',status:m['status']??'active',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'corporateId':corporateId,'companyName':companyName,'industry':industry,'contactPerson':contactPerson,'email':email,'phone':phone,'website':website,'activeSprints':activeSprints,'totalApplicants':totalApplicants,'shortlistedCandidates':shortlistedCandidates,'paymentStatus':paymentStatus,'status':status,'createdAt':createdAt,'updatedAt':updatedAt};
}


