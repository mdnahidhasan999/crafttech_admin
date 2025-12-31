// lib/screens/admin_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ নতুন উইজেট ইম্পোর্ট
import '../provider/admin_status_provider.dart';

// ড্যাশবোর্ডের পরিসংখ্যান
import 'admin_transactions_tab.dart';
import 'admin_users_tab.dart'; // প্রতিটি ট্রানজাকশন কার্ড

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // 🔥 লগইন ফর্মের জন্য কন্ট্রোলার এবং কী
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _loginError;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 🔥 লগইন লজিক
  Future<void> _handleLogin(AdminStatusProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _loginError = null;
    });

    final error = await provider.signInAdmin(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _loginError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🔥 Admin স্ট্যাটাস চেক করা
    final statusProvider = context.watch<AdminStatusProvider>();

    if (!statusProvider.isAdmin) {
      return _buildLoginScreen(context, statusProvider); // লগইন না হলে
    } else {
      return _buildAdminPanel(context, statusProvider); // লগইন হলে
    }
  }

  // MARK: - Admin Login Screen

  Widget _buildLoginScreen(BuildContext context, AdminStatusProvider provider) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              // Logo / Admin Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.teal.shade100,
                  boxShadow: [
                    BoxShadow(color: Colors.teal.shade200, blurRadius: 10),
                  ],
                ),
                child: const Icon(
                  Icons.admin_panel_settings,
                  size: 80,
                  color: Colors.teal,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "Admin Login",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),

              const SizedBox(height: 25),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Email
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: "Admin Email",
                        prefixIcon: Icon(
                          Icons.email,
                          color: Colors.teal.shade700,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => v!.isEmpty ? "Email required" : null,
                    ),
                    const SizedBox(height: 15),

                    // Password
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(
                          Icons.lock,
                          color: Colors.teal.shade700,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      obscureText: true,
                      validator: (v) => v!.isEmpty ? "Password required" : null,
                    ),
                    const SizedBox(height: 20),

                    if (_loginError != null)
                      Text(
                        _loginError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    const SizedBox(height: 10),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () => _handleLogin(provider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 6,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Log In",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminPanel(
    BuildContext context,
    AdminStatusProvider statusProvider,
  ) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.teal.shade50,

        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          backgroundColor: Colors.teal.shade600,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              onPressed: statusProvider.signOutAdmin,
              icon: const Icon(Icons.logout),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Transactions', ),
              Tab(text: 'Users'), // ✅ এখানেই Gmail edit tab
            ],
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,

          ),

        ),

        body: const TabBarView(
          children: [
            AdminTransactionsTab(), // 👇 আগের Pending TX UI
            AdminUsersTab(), // 👇 User list + Gmail edit
          ],
        ),
      ),
    );
  }
}
