import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';

import '../model/adminUser_model.dart';
import '../model/admin_stats.dart';
import '../model/admin_transaction.dart';
import '../constants/app_constants.dart';

class AdminStatusProvider with ChangeNotifier {
  // ─────────────────────────────────────────────
  // 🔐 Firebase
  // ─────────────────────────────────────────────
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _users => _db.collection('users');

  CollectionReference get _transactions => _db.collection('transactions');

  // ─────────────────────────────────────────────
  // 🔑 State
  // ─────────────────────────────────────────────
  bool _isAdmin = false;

  bool get isAdmin => _isAdmin;

  List<AdminTransaction> _pendingTx = [];

  List<AdminTransaction> get adminPendingTransactions => _pendingTx;

  Map<String, AdminPackageStats> _packageStats = {};

  Map<String, AdminPackageStats> get packageStats => _packageStats;
  List<AdminUser> _usersList = [];

  List<AdminUser> get usersList => _usersList;

  StreamSubscription? _authSub;
  StreamSubscription? _pendingSub;
  StreamSubscription? _analyticsSub;

  // ─────────────────────────────────────────────
  // 🔐 Constructor
  // ─────────────────────────────────────────────
  AdminStatusProvider() {
    _listenAuth();
  }

  // ─────────────────────────────────────────────
  // 🔐 Admin Login
  // ─────────────────────────────────────────────
  Future<String?> signInAdmin(String email, String password) async {
    try {
      final res = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (res.user?.uid != ADMIN_UID) {
        await _auth.signOut();
        return "Unauthorized admin";
      }
      return null;
    } catch (_) {
      return "Admin login failed";
    }
  }

  Future<void> signOutAdmin() async {
    await _auth.signOut();
    _clearStreams();
    notifyListeners();
  }

  void _listenAuth() {
    _authSub = _auth.authStateChanges().listen((user) {
      if (user != null && user.uid == ADMIN_UID) {
        _isAdmin = true;

        _listenPendingTransactions();
        _listenAnalytics();

        listenUsers(); // ✅ এখানেই
      } else {
        _isAdmin = false;
        _clearStreams();
        _usersList = [];
      }
      notifyListeners();
    });
  }

  // ─────────────────────────────────────────────
  // 📥 Pending Transactions
  // ─────────────────────────────────────────────
  void _listenPendingTransactions() {
    _pendingSub?.cancel();

    _pendingSub = _transactions
        .where('status', isEqualTo: 'pending')
        .orderBy('purchaseDate', descending: true)
        .snapshots()
        .listen((snap) {
          _pendingTx = snap.docs
              .map(
                (d) => AdminTransaction.fromFirestore(
                  d.data() as Map<String, dynamic>,
                  d.id,
                ),
              )
              .toList();
          notifyListeners();
        });
  }

  // ─────────────────────────────────────────────
  // ✅ Approve Transaction
  // ─────────────────────────────────────────────
  Future<void> approveTransaction(String txId) async {
    if (!_isAdmin) return;

    // 1️⃣ Transaction load
    final txDoc = await _transactions.doc(txId).get();
    if (!txDoc.exists) return;

    final tx = AdminTransaction.fromFirestore(
      txDoc.data() as Map<String, dynamic>,
      txDoc.id,
    );

    // 2️⃣ User load
    final userRef = _users.doc(tx.userId);
    final userSnap = await userRef.get();
    if (!userSnap.exists) return;

    final Map<String, dynamic> userData =
        userSnap.data() as Map<String, dynamic>;

    final String? _ = userData['premiumGmail'];
    final bool isPromo = tx.amount == 0;

    // 3️⃣ Duration decide
    Duration duration;
    if (isPromo) {
      duration = const Duration(days: 365);
    } else if (tx.packageName.contains('1 Month')) {
      duration = const Duration(days: 30);
    } else if (tx.packageName.contains('1 Year')) {
      duration = const Duration(days: 365);
    } else if (tx.packageName.contains('2 Years')) {
      duration = const Duration(days: 730);
    } else {
      duration = const Duration(days: 1825);
    }

    // 4️⃣ Expiry base
    DateTime base = DateTime.now();
    if (userData['premiumExpiryDate'] is Timestamp) {
      final old = (userData['premiumExpiryDate'] as Timestamp).toDate();
      if (old.isAfter(base)) base = old;
    }

    // 5️⃣ Approve transaction
    await _transactions.doc(txId).update({
      'status': 'approved',
      'approvalDate': FieldValue.serverTimestamp(),
      'approvedByUid': ADMIN_UID,
      'isPromo': isPromo,
    });

    // 6️⃣ User update data
    final Map<String, dynamic> updateData = {
      'isPremiumActive': true,
      'subscriptionName': isPromo ? 'Promo Package' : tx.packageName,
      'premiumPurchaseDate': Timestamp.fromDate(DateTime.now()),
      'premiumExpiryDate': Timestamp.fromDate(base.add(duration)),
      'lastUpdateTime': FieldValue.serverTimestamp(),
    };

    // 🔒 Gmail এখানে সেট হবে না
    // Gmail user app থেকেই আগে সেট হবে

    await userRef.set(updateData, SetOptions(merge: true));
  }

  // ❌ Reject / Delete
  Future<void> deleteTransaction(String txId) async {
    if (!_isAdmin) return;
    await _transactions.doc(txId).delete();
  }

  // ─────────────────────────────────────────────
  // 📊 Analytics
  // ─────────────────────────────────────────────
  void _listenAnalytics() {
    _analyticsSub?.cancel();

    _analyticsSub = _transactions
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .listen((snap) {
          final Map<String, AdminPackageStats> stats = {};

          for (final d in snap.docs) {
            final data = d.data() as Map<String, dynamic>;
            final pkg = data['packageName'] ?? 'Unknown';
            final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
            final isPromo = data['isPromo'] == true || amount == 0;

            stats.putIfAbsent(pkg, () => AdminPackageStats(pkg));
            stats[pkg]!.totalSales++;
            if (!isPromo) stats[pkg]!.totalRevenue += amount;
          }

          _packageStats = stats;
          notifyListeners();
        });
  }
  void listenUsers() {
    if (!_isAdmin) return;

    _db.collection('users')
        .orderBy('userPhone')
        .snapshots()
        .listen((snap) {
      _usersList = snap.docs
          .map((d) => AdminUser.fromFirestore(
        d.data(),
        d.id,
      ))
          .toList();
      notifyListeners();
    });
  }
  Future<void> updateUserGmail({
    required String userPhone,
    required String newGmail,
  }) async {
    if (!_isAdmin) return;

    await _db.collection('users').doc(userPhone).update({
      'premiumGmail': newGmail.toLowerCase(),
      'lastUpdateTime': FieldValue.serverTimestamp(),
    });
  }

  void _clearStreams() {
    _pendingSub?.cancel();
    _analyticsSub?.cancel();
    _pendingTx = [];
    _packageStats = {};
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _clearStreams();
    super.dispose();
  }
}
