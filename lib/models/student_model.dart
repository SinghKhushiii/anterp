import 'model_helpers.dart';

class StudentModel {
  final String studentId, name, email, phone, college, branch, year, resumeUrl, linkedinUrl, githubUrl, portfolioUrl, status;
  final List<String> skills;
  final double readinessScore;
  final DateTime? createdAt, updatedAt;
  const StudentModel({required this.studentId, required this.name, required this.email, this.phone='', this.college='', this.branch='', this.year='', this.skills=const [], this.resumeUrl='', this.linkedinUrl='', this.githubUrl='', this.portfolioUrl='', this.readinessScore=0, this.status='active', this.createdAt, this.updatedAt});
  factory StudentModel.fromMap(Map<String,dynamic> m)=>StudentModel(studentId:m['studentId']??'',name:m['name']??'',email:m['email']??'',phone:m['phone']??'',college:m['college']??'',branch:m['branch']??'',year:m['year']?.toString()??'',skills:stringList(m['skills']),resumeUrl:m['resumeUrl']??'',linkedinUrl:m['linkedinUrl']??'',githubUrl:m['githubUrl']??'',portfolioUrl:m['portfolioUrl']??'',readinessScore:doubleValue(m['readinessScore']),status:m['status']??'active',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'studentId':studentId,'name':name,'email':email,'phone':phone,'college':college,'branch':branch,'year':year,'skills':skills,'resumeUrl':resumeUrl,'linkedinUrl':linkedinUrl,'githubUrl':githubUrl,'portfolioUrl':portfolioUrl,'readinessScore':readinessScore,'status':status,'createdAt':createdAt,'updatedAt':updatedAt};
}


