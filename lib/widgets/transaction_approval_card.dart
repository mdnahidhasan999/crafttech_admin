// lib/widgets/transaction_approval_card.dart

import 'package:flutter/material.dart';

import '../model/admin_transaction.dart';
import '../provider/admin_status_provider.dart';
import 'custom_snackbar.dart';

class TransactionApprovalCard extends StatefulWidget {
  final AdminTransaction tx;
  final AdminStatusProvider provider;

  const TransactionApprovalCard({
    super.key,
    required this.tx,
    required this.provider,
  });

  @override
  State<TransactionApprovalCard> createState() =>
      _TransactionApprovalCardState();
}

class _TransactionApprovalCardState extends State<TransactionApprovalCard> {
  Duration _getPackageDuration(String packageName) {
    if (packageName.contains('মাসিক')) return const Duration(days: 30);
    if (packageName.contains('বার্ষিক')) return const Duration(days: 365);
    if (packageName.contains('দ্বি-বার্ষিক')) {
      return const Duration(days: 365 * 2);
    }
    if (packageName.contains('আজীবন')) {
      return const Duration(days: 365 * 5);
    }
    return const Duration(days: 0);
  }

  @override
  Widget build(BuildContext context) {
    final tx = widget.tx;
    final provider = widget.provider;

    final bool isPromo = (tx.amount == 0);

    final expiryDate = tx.purchaseDate.add(_getPackageDuration(tx.packageName));
    final formattedExpiryDate = expiryDate.toString().substring(0, 10);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: isPromo ? Colors.purple.shade50 : Colors.yellow.shade50,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Package + Amount ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'প্যাকেজ: ${tx.packageName}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    if (isPromo)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'PROMO',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
                Text(
                  isPromo ? 'FREE' : '৳${tx.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isPromo ? Colors.green : Colors.purple,
                  ),
                ),
              ],
            ),

            const Divider(height: 10),

            // ── User Info ──
            Text(
              'ব্যবসায়ী: ${tx.userName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('ফোন: ${tx.userPhone}'),
            Text(
              'ইউজার ID: ${tx.userId}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),

            const SizedBox(height: 10),

            // ── Transaction ID ──
            Container(
              padding: const EdgeInsets.all(8),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TxID',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(
                    tx.transactionId,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'মেয়াদ শেষ হবে: $formattedExpiryDate',
              style: const TextStyle(color: Colors.green),
            ),

            // ── Buttons (ONLY non-promo) ──
            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await provider.approveTransaction(tx.id);
                  if (mounted) {
                    AppSnackBar.success(
                      context,
                      isPromo
                          ? '🎁 Promo অনুমোদন করা হয়েছে'
                          : '✅ ${tx.userName}-এর প্যাকেজ অনুমোদিত',
                    );
                  }
                },
                icon: const Icon(Icons.check, color: Colors.white),
                label: Text(isPromo ? 'Promo Approve' : 'প্যাকেজ অনুমোদন করুন',
                    style: const TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPromo ? Colors.purple : Colors.green,
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await provider.deleteTransaction(tx.id);
                  if (mounted) {
                    AppSnackBar.error(
                      context,
                      isPromo
                          ? '❌ Fake Promo বাতিল করা হয়েছে'
                          : '❌ Fake Payment বাতিল করা হয়েছে',
                    );
                  }
                },
                icon: const Icon(Icons.close, color: Colors.red),
                label: const Text(
                  'ট্রানজাকশন বাতিল করুন',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
