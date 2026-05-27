import 'model_helpers.dart';

class ReceiptModel {
  final String receiptId, invoiceId, corporateId, corporateName, paymentMode, receiptPdfUrl, status;
  final double amountPaid;
  final DateTime? paidAt, generatedAt;
  const ReceiptModel({required this.receiptId, required this.invoiceId, this.corporateId='', this.corporateName='', this.amountPaid=0, this.paymentMode='', this.receiptPdfUrl='', this.status='Generated', this.paidAt, this.generatedAt});
  factory ReceiptModel.fromMap(Map<String,dynamic> m)=>ReceiptModel(receiptId:m['receiptId']??'',invoiceId:m['invoiceId']??'',corporateId:m['corporateId']??'',corporateName:m['corporateName']??'',amountPaid:doubleValue(m['amountPaid']),paymentMode:m['paymentMode']??'',receiptPdfUrl:m['receiptPdfUrl']??'',status:m['status']??'Generated',paidAt:dt(m['paidAt']),generatedAt:dt(m['generatedAt']));
  Map<String,dynamic> toMap()=>{'receiptId':receiptId,'invoiceId':invoiceId,'corporateId':corporateId,'corporateName':corporateName,'amountPaid':amountPaid,'paymentMode':paymentMode,'receiptPdfUrl':receiptPdfUrl,'status':status,'paidAt':paidAt,'generatedAt':generatedAt};
}


