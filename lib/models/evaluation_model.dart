import 'model_helpers.dart';

class EvaluationModel {
  final String evaluationId, studentId, sprintId, mentorId, feedback, recommendation;
  final double technicalScore, problemSolvingScore, communicationScore, teamworkScore, creativityScore, overallScore;
  final DateTime? createdAt, updatedAt;
  const EvaluationModel({required this.evaluationId, required this.studentId, required this.sprintId, this.mentorId='', this.technicalScore=0, this.problemSolvingScore=0, this.communicationScore=0, this.teamworkScore=0, this.creativityScore=0, this.feedback='', this.recommendation='', this.overallScore=0, this.createdAt, this.updatedAt});
  static double calculateOverall({required double technicalScore, required double problemSolvingScore, required double communicationScore, required double teamworkScore, required double creativityScore}) => technicalScore*.40 + problemSolvingScore*.25 + communicationScore*.15 + teamworkScore*.10 + creativityScore*.10;
  factory EvaluationModel.fromMap(Map<String,dynamic> m)=>EvaluationModel(evaluationId:m['evaluationId']??'',studentId:m['studentId']??'',sprintId:m['sprintId']??'',mentorId:m['mentorId']??'',technicalScore:doubleValue(m['technicalScore']),problemSolvingScore:doubleValue(m['problemSolvingScore']),communicationScore:doubleValue(m['communicationScore']),teamworkScore:doubleValue(m['teamworkScore']),creativityScore:doubleValue(m['creativityScore']),feedback:m['feedback']??'',recommendation:m['recommendation']??'',overallScore:doubleValue(m['overallScore']),createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'evaluationId':evaluationId,'studentId':studentId,'sprintId':sprintId,'mentorId':mentorId,'technicalScore':technicalScore,'problemSolvingScore':problemSolvingScore,'communicationScore':communicationScore,'teamworkScore':teamworkScore,'creativityScore':creativityScore,'feedback':feedback,'recommendation':recommendation,'overallScore':overallScore,'createdAt':createdAt,'updatedAt':updatedAt};
}


