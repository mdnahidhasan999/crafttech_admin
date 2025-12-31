import 'package:cloud_firestore/cloud_firestore.dart';

class AdminTransaction {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String packageName;
  final double amount;
  final bool isPromo;
  final DateTime purchaseDate;
  final String transactionId;

  final String status; // 👉 "pending", "approved", "rejected"

  final DateTime? approvalDate;

  AdminTransaction({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.packageName,
    required this.amount,
    required this.purchaseDate,
    required this.transactionId,
    required this.status,
    this.isPromo = false,
    this.approvalDate,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'packageName': packageName,
      'amount': amount,
      'transactionId': transactionId,
      'status': status,
      'isPromo': isPromo,

      'purchaseDate': Timestamp.fromDate(purchaseDate),
      'approvalDate': approvalDate != null
          ? Timestamp.fromDate(approvalDate!)
          : null,
    };
  }

  factory AdminTransaction.fromFirestore(Map<String, dynamic> data, String docId) {
    return AdminTransaction(
      id: docId,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'N/A',
      userPhone: data['userPhone'] ?? 'N/A',
      packageName: data['packageName'] ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: (data['purchaseDate'] as Timestamp).toDate(),
      transactionId: data['transactionId'] ?? '',
      status: data['status'] ?? 'pending',
      isPromo: data['isPromo'] ?? false,
      approvalDate: data['approvalDate'] != null
          ? (data['approvalDate'] as Timestamp).toDate()
          : null,
    );
  }
}
