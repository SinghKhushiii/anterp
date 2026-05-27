import 'model_helpers.dart';

class InvoiceModel {
  final String invoiceId, corporateId, corporateName, serviceName, paymentStatus, invoicePdfUrl;
  final int numberOfCandidates;
  final double amount, gst, totalAmount;
  final DateTime? dueDate, createdAt, updatedAt;
  const InvoiceModel({required this.invoiceId, required this.corporateId, this.corporateName='', this.serviceName='', this.numberOfCandidates=0, this.amount=0, this.gst=0, this.totalAmount=0, this.dueDate, this.paymentStatus='Pending', this.invoicePdfUrl='', this.createdAt, this.updatedAt});
  factory InvoiceModel.fromMap(Map<String,dynamic> m)=>InvoiceModel(invoiceId:m['invoiceId']??'',corporateId:m['corporateId']??'',corporateName:m['corporateName']??'',serviceName:m['serviceName']??'',numberOfCandidates:intValue(m['numberOfCandidates']),amount:doubleValue(m['amount']),gst:doubleValue(m['gst']),totalAmount:doubleValue(m['totalAmount']),dueDate:dt(m['dueDate']),paymentStatus:m['paymentStatus']??'Pending',invoicePdfUrl:m['invoicePdfUrl']??'',createdAt:dt(m['createdAt']),updatedAt:dt(m['updatedAt']));
  Map<String,dynamic> toMap()=>{'invoiceId':invoiceId,'corporateId':corporateId,'corporateName':corporateName,'serviceName':serviceName,'numberOfCandidates':numberOfCandidates,'amount':amount,'gst':gst,'totalAmount':totalAmount,'dueDate':dueDate,'paymentStatus':paymentStatus,'invoicePdfUrl':invoicePdfUrl,'createdAt':createdAt,'updatedAt':updatedAt};
}


