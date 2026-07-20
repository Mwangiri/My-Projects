import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/savings_provider.dart';
import 'login_screen.dart';

class MyAccountScreen extends StatefulWidget {
  const MyAccountScreen({super.key});

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<SavingsProvider>(context, listen: false)
            .fetchGoals(user.userId!);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _formatKsh(double amount) =>
      'KSh ${NumberFormat('#,##0.00').format(amount)}';

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  Color _employmentColor(String? status) {
    switch (status) {
      case 'Student':
        return Colors.blue;
      case 'Employed':
        return Colors.green;
      case 'Self-Employed':
        return Colors.orange;
      case 'Unemployed':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  IconData _employmentIcon(String? status) {
    switch (status) {
      case 'Student':
        return Icons.school;
      case 'Employed':
        return Icons.business_center;
      case 'Self-Employed':
        return Icons.store;
      case 'Unemployed':
        return Icons.person_off;
      default:
        return Icons.work;
    }
  }

  double _savingsRate(double income, double expense) {
    if (income <= 0) return 0;
    final saved = income - expense;
    return ((saved / income) * 100).clamp(0, 100);
  }

  String _financialHealthLabel(double rate) {
    if (rate >= 50) return 'Excellent 🌟';
    if (rate >= 30) return 'Good 👍';
    if (rate >= 10) return 'Fair ⚠️';
    return 'Needs Work 🔴';
  }

  Color _financialHealthColor(double rate) {
    if (rate >= 50) return Colors.green;
    if (rate >= 30) return Colors.teal;
    if (rate >= 10) return Colors.orange;
    return Colors.red;
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(ctx).pop();
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    final txProv = Provider.of<TransactionProvider>(context);
    final savProv = Provider.of<SavingsProvider>(context);

    if (user == null) return const SizedBox();

    final income = txProv.totalIncome;
    final expense = txProv.totalExpense;
    final balance = txProv.balance;
    final savingsRate = _savingsRate(income, expense);
    final completedGoals = savProv.goals
        .where((g) => g.savedAmount >= g.targetAmount)
        .length;
    final totalGoals = savProv.goals.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: CustomScrollView(
            slivers: [
              // ─── Gradient Header ───────────────────────────────────────
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF00695C), Color(0xFF004D40)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.2),
                              border: Border.all(
                                  color: Colors.white, width: 3),
                            ),
                            child: Center(
                              child: Text(
                                _getInitials(user.name),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            user.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _employmentIcon(user.employmentStatus),
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  user.employmentStatus ?? 'Not specified',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                title: const Text('My Account',
                    style: TextStyle(color: Colors.white)),
                backgroundColor: const Color(0xFF00695C),
                iconTheme: const IconThemeData(color: Colors.white),
              ),

              // ─── Body Content ──────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Financial Health Score
                    _sectionTitle('Financial Health Score'),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _financialHealthLabel(savingsRate),
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: _financialHealthColor(
                                            savingsRate),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${savingsRate.toStringAsFixed(1)}% savings rate',
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 13),
                                    ),
                                  ],
                                ),
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      _financialHealthColor(savingsRate)
                                          .withValues(alpha: 0.15),
                                  child: Icon(
                                    savingsRate >= 30
                                        ? Icons.trending_up
                                        : Icons.trending_down,
                                    color: _financialHealthColor(savingsRate),
                                    size: 30,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: savingsRate / 100,
                                minHeight: 12,
                                backgroundColor: Colors.grey[200],
                                color: _financialHealthColor(savingsRate),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Money Overview
                    _sectionTitle('Money Overview'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _miniStatCard(
                            label: 'Total Income',
                            value: _formatKsh(income),
                            icon: Icons.arrow_downward_rounded,
                            color: Colors.green,
                            bg: Colors.green[50]!,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _miniStatCard(
                            label: 'Total Spent',
                            value: _formatKsh(expense),
                            icon: Icons.arrow_upward_rounded,
                            color: Colors.red,
                            bg: Colors.red[50]!,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: balance >= 0
                                ? [
                                    const Color(0xFF00695C),
                                    const Color(0xFF004D40)
                                  ]
                                : [Colors.red[700]!, Colors.red[900]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                  Icons.account_balance_wallet,
                                  color: Colors.white,
                                  size: 28),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Available Balance',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13)),
                                const SizedBox(height: 4),
                                Text(
                                  _formatKsh(balance),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Goals Summary
                    _sectionTitle('Goals Summary'),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _goalStat(
                                label: 'Total Goals',
                                value: '$totalGoals',
                                icon: Icons.flag,
                                color: Colors.orange),
                            Container(
                                width: 1,
                                height: 50,
                                color: Colors.grey[200]),
                            _goalStat(
                                label: 'Completed',
                                value: '$completedGoals',
                                icon: Icons.check_circle,
                                color: Colors.green),
                            Container(
                                width: 1,
                                height: 50,
                                color: Colors.grey[200]),
                            _goalStat(
                                label: 'In Progress',
                                value: '${totalGoals - completedGoals}',
                                icon: Icons.timelapse,
                                color: Colors.blue),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Account Info
                    _sectionTitle('Account Details'),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: [
                          _infoTile(Icons.person, 'Full Name', user.name,
                              Colors.teal),
                          const Divider(height: 1, indent: 56),
                          _infoTile(Icons.email, 'Email', user.email,
                              Colors.blue),
                          const Divider(height: 1, indent: 56),
                          _infoTile(
                              _employmentIcon(user.employmentStatus),
                              'Status',
                              user.employmentStatus ?? 'Not specified',
                              _employmentColor(user.employmentStatus)),
                          const Divider(height: 1, indent: 56),
                          _infoTile(Icons.receipt_long, 'Transactions',
                              '${txProv.transactions.length} recorded',
                              Colors.purple),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Logout
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.logout, color: Colors.red),
                        label: const Text('Log Out',
                            style: TextStyle(
                                color: Colors.red, fontSize: 16)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _confirmLogout,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF333333),
        ),
      );

  Widget _miniStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _goalStat({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _infoTile(
      IconData icon, String label, String value, Color color) {
    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(label,
          style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87)),
    );
  }
}
