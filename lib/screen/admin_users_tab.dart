import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/admin_status_provider.dart';
import '../model/adminUser_model.dart';
import '../widgets/custom_snackbar.dart';

class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({super.key});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  String search = '';


  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminStatusProvider>();

    final users = provider.usersList.where((u) {
      return u.phone.contains(search);
    }).toList();

    return Column(
      children: [
        // 🔍 Search box
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              labelText: 'Search by phone',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (v) => setState(() => search = v.trim()),
          ),
        ),

        // 👥 Users list
        Expanded(
          child: users.isEmpty
              ? const Center(
                  child: Text(
                    'No users found',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  itemCount: users.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, thickness: 0.6),
                  itemBuilder: (_, i) {
                    final user = users[i];

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.shade100,
                        child: const Icon(Icons.person, color: Colors.teal),
                      ),
                      title: Text(
                        user.name.isEmpty ? 'Unnamed User' : user.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('📞 ${user.phone}'),
                          Text(
                            '📧 ${user.premiumGmail ?? "Not Set"}',
                            style: TextStyle(
                              color: user.premiumGmail == null
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () =>
                            _showEditGmailDialog(context, provider, user),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // ✏️ Edit Gmail Dialog
  // ─────────────────────────────────────────────
  Future<void> _showEditGmailDialog(
    BuildContext context,
    AdminStatusProvider provider,
    AdminUser user,
  ) async {
    final controller = TextEditingController(text: user.premiumGmail ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Update User Gmail'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'user@gmail.com',
            labelText: 'Premium Gmail',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newGmail = controller.text.trim();

              if (newGmail.isEmpty || !newGmail.contains('@')) {
                AppSnackBar.error(context, 'Enter a valid Gmail address');
                return;
              }

              await provider.updateUserGmail(
                userPhone: user.phone,
                newGmail: newGmail,
              );

              if (mounted) {
                Navigator.pop(context);
                AppSnackBar.success(context, 'Gmail updated successfully');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
