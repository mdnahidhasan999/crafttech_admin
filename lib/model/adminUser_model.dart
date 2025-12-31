class AdminUser {
  final String phone;
  final String name;
  final String? premiumGmail;
  final bool isPremium;

  AdminUser({
    required this.phone,
    required this.name,
    required this.isPremium,
    this.premiumGmail,
  });

  factory AdminUser.fromFirestore(Map<String, dynamic> data, String id) {
    return AdminUser(
      phone: id,
      name: data['userName'] ?? '',
      premiumGmail: data['premiumGmail'],
      isPremium: data['isPremiumActive'] ?? false,
    );
  }
}
