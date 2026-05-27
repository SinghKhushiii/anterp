import 'model_helpers.dart';

class ReadinessScoreModel {
  final String scoreId, studentId, sprintId, evaluationId, level, recommendation;
  final double technicalScore, problemSolvingScore, communicationScore, teamworkScore, creativityScore, overallScore;
  final DateTime? generatedAt;
  const ReadinessScoreModel({required this.scoreId, required this.studentId, this.sprintId='', this.evaluationId='', this.technicalScore=0, this.problemSolvingScore=0, this.communicationScore=0, this.teamworkScore=0, this.creativityScore=0, this.overallScore=0, this.level='Not Ready', this.recommendation='', this.generatedAt});
  static String levelFor(double score)=> score>=90?'Excellent':score>=75?'Job Ready':score>=60?'Needs Improvement':'Not Ready';
  factory ReadinessScoreModel.fromMap(Map<String,dynamic> m)=>ReadinessScoreModel(scoreId:m['scoreId']??'',studentId:m['studentId']??'',sprintId:m['sprintId']??'',evaluationId:m['evaluationId']??'',technicalScore:doubleValue(m['technicalScore']),problemSolvingScore:doubleValue(m['problemSolvingScore']),communicationScore:doubleValue(m['communicationScore']),teamworkScore:doubleValue(m['teamworkScore']),creativityScore:doubleValue(m['creativityScore']),overallScore:doubleValue(m['overallScore']),level:m['level']??'Not Ready',recommendation:m['recommendation']??'',generatedAt:dt(m['generatedAt']));
  Map<String,dynamic> toMap()=>{'scoreId':scoreId,'studentId':studentId,'sprintId':sprintId,'evaluationId':evaluationId,'technicalScore':technicalScore,'problemSolvingScore':problemSolvingScore,'communicationScore':communicationScore,'teamworkScore':teamworkScore,'creativityScore':creativityScore,'overallScore':overallScore,'level':level,'recommendation':recommendation,'generatedAt':generatedAt};
}


