import 'model_helpers.dart';

class AppNotificationModel {
  final String notificationId, userId, title, body, type;
  final bool read;
  final DateTime? createdAt;
  const AppNotificationModel({required this.notificationId, required this.userId, required this.title, this.body='', this.type='info', this.read=false, this.createdAt});
  factory AppNotificationModel.fromMap(Map<String,dynamic> m)=>AppNotificationModel(notificationId:m['notificationId']??'',userId:m['userId']??'',title:m['title']??'',body:m['body']??'',type:m['type']??'info',read:m['read']==true,createdAt:dt(m['createdAt']));
  Map<String,dynamic> toMap()=>{'notificationId':notificationId,'userId':userId,'title':title,'body':body,'type':type,'read':read,'createdAt':createdAt};
}


