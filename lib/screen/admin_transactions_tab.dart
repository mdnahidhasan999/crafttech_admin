import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/admin_status_provider.dart';
import '../widgets/admin_dashboard_widget.dart';
import '../widgets/transaction_approval_card.dart';

class AdminTransactionsTab extends StatelessWidget {
  const AdminTransactionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminStatusProvider>();
    final pendingTx = provider.adminPendingTransactions;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade600, Colors.teal.shade300],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
            child: const AdminDashboardWidget(),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              pendingTx.isEmpty
                  ? "🎉 No Pending Approvals"
                  : "Pending Approvals (${pendingTx.length})",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final tx = pendingTx[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TransactionApprovalCard(tx: tx, provider: provider),
            );
          }, childCount: pendingTx.length),
        ),
      ],
    );
  }
}
