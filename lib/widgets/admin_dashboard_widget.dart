// lib/widgets/admin_dashboard_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/admin_stats.dart';
import '../provider/admin_status_provider.dart';

class AdminDashboardWidget extends StatelessWidget {
  const AdminDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminStatusProvider>();
    final stats = provider.packageStats;

    // টোটাল স্ট্যাটস গণনা
    int totalApproved = stats.values.fold(
      0,
          (sum, item) => sum + item.totalSales,
    );
    double totalRevenue = stats.values.fold(
      0.0,
          (sum, item) => sum + item.totalRevenue,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ গ্লোবাল সামারি কার্ড
        _buildSummaryCard(
          totalApproved: totalApproved,
          totalRevenue: totalRevenue,
          totalPending: provider.adminPendingTransactions.length,
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'প্যাকেজ অনুযায়ী বিক্রয় ও আয়:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),

        // ✅ প্যাকেজ ওয়াইজ স্ট্যাটস
        if (stats.isNotEmpty)
          ...stats.entries.map((entry) {
            final pkgStats = entry.value;
            return _buildPackageStatTile(pkgStats);
          }).toList()
        else
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('এখনও কোনো সফল ট্রানজাকশন পাওয়া যায়নি।'),
            ),
          ),
      ],
    );
  }

  // গ্লোবাল সামারি কার্ড
  Widget _buildSummaryCard({
    required int totalApproved,
    required double totalRevenue,
    required int totalPending,
  }) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      color: Colors.purple.shade50,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildStatRow(
              'মোট অনুমোদিত বিক্রয়:',
              totalApproved.toString(),
              Colors.green.shade700,
            ),
            _buildStatRow(
              'মোট আয় (৳):',
              totalRevenue.toStringAsFixed(0),
              Colors.green.shade700,
            ),
            const Divider(height: 15),
            _buildStatRow(
              'অপেক্ষমাণ অনুমোদন:',
              totalPending.toString(),
              Colors.orange.shade700,
            ),
          ],
        ),
      ),
    );
  }

  // প্রতিটি প্যাকেজের জন্য টাইল
  Widget _buildPackageStatTile(AdminPackageStats stats) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📦 ${stats.packageName}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'বিক্রয় সংখ্যা: ${stats.totalSales}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'আয়: ৳${stats.totalRevenue.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}