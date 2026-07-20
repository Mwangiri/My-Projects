import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/api_service.dart';
import 'transaction_list_screen.dart';
import 'add_transaction_screen.dart';
import 'history_screen.dart';
import 'budget_screen.dart';
import 'alert_screen.dart';
import 'savings_goal_screen.dart';
import 'my_account_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _rates = {};
  String _selectedCurrency = 'KES';
  bool _ratesLoading = true;
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    if (authProv.currentUser != null) {
      await Provider.of<TransactionProvider>(context, listen: false)
          .fetchTransactions(authProv.currentUser!.userId!);
    }
    final rates = await _apiService.fetchExchangeRates();
    if (mounted) {
      setState(() {
        if (rates != null && rates.containsKey('rates')) {
          _rates = rates['rates'];
        }
        _ratesLoading = false;
      });
    }
  }

  String _formatKsh(double amount) =>
      'KSh ${NumberFormat('#,##0.00').format(amount)}';

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  void _onNavTap(int index) {
    setState(() => _selectedNavIndex = index);
    switch (index) {
      case 0:
        break; // Already on Home
      case 1:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const BudgetScreen()))
            .then((_) => setState(() => _selectedNavIndex = 0));
        break;
      case 2:
        Navigator.of(context)
            .push(MaterialPageRoute(
                builder: (_) => const TransactionListScreen()))
            .then((_) => setState(() => _selectedNavIndex = 0));
        break;
      case 3:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const MyAccountScreen()))
            .then((_) => setState(() => _selectedNavIndex = 0));
        break;
    }
  }

  // ─── Category Icon helper ──────────────────────────────────────────────────
  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'groceries':
        return Icons.shopping_basket_rounded;
      case 'salary':
      case 'income':
        return Icons.account_balance_wallet_rounded;
      case 'transport':
        return Icons.directions_car_rounded;
      case 'rent':
        return Icons.home_rounded;
      case 'utilities':
        return Icons.bolt_rounded;
      case 'entertainment':
      case 'subscriptions':
        return Icons.movie_rounded;
      case 'health':
        return Icons.local_hospital_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'groceries':
        return const Color(0xFF00897B);
      case 'salary':
      case 'income':
        return const Color(0xFF1976D2);
      case 'transport':
        return const Color(0xFF7B1FA2);
      case 'rent':
        return const Color(0xFFF57C00);
      case 'utilities':
        return const Color(0xFF0097A7);
      case 'entertainment':
      case 'subscriptions':
        return const Color(0xFFE53935);
      case 'health':
        return const Color(0xFF388E3C);
      default:
        return const Color(0xFF455A64);
    }
  }

  String _formatTransactionDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(txDay).inDays;
    final time = DateFormat('h:mm a').format(date);
    if (diff == 0) return 'Today $time';
    if (diff == 1) return 'Yesterday $time';
    return DateFormat('MMM d, y').format(date);
  }

  // ─── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    final txProvider = Provider.of<TransactionProvider>(context);
    final name = user?.name ?? 'User';
    final firstName = name.split(' ').first;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      // ─── App Bar ────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF00695C),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.savings_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            const Text(
              'Financely',
              style: TextStyle(
                color: Color(0xFF00695C),
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Color(0xFF455A64)),
            onPressed: () {
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TransactionListScreen()));
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyAccountScreen()));
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF00695C),
                child: Text(
                  _getInitials(name),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),

      // ─── Body ───────────────────────────────────────────────────────────
      body: RefreshIndicator(
        color: const Color(0xFF00695C),
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 18),

                // ─── Greeting ──────────────────────────────────────────
                Text(
                  'Welcome $firstName, trust me with your\nbudget & expenses!',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),

                // ─── Balance Card ──────────────────────────────────────
                _buildBalanceCard(txProvider),
                const SizedBox(height: 24),

                // ─── Quick Actions ─────────────────────────────────────
                _buildQuickActions(context),
                const SizedBox(height: 24),

                // ─── Recent Transactions ───────────────────────────────
                _buildRecentTransactions(txProvider),
                const SizedBox(height: 24),

                // ─── More Features ─────────────────────────────────────
                _buildMoreFeatures(context),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      // ─── FAB ────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(
                  builder: (_) => const AddTransactionScreen()))
              .then((_) => _loadData());
        },
        backgroundColor: const Color(0xFF00695C),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),

      // ─── Bottom Nav Bar ──────────────────────────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedNavIndex,
        onTap: _onNavTap,
        selectedItemColor: const Color(0xFF00695C),
        unselectedItemColor: const Color(0xFF9E9E9E),
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        backgroundColor: Colors.white,
        elevation: 12,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz_rounded),
            label: 'Payments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ─── Balance Card Widget ─────────────────────────────────────────────────
  Widget _buildBalanceCard(TransactionProvider txProvider) {
    final rate = (_rates[_selectedCurrency] as num?)?.toDouble() ?? 0.0;
    final popularCurrencies = ['KES', 'EUR', 'GBP', 'JPY', 'CAD', 'TZS', 'UGX', 'ZAR', 'INR'];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF00897B), Color(0xFF004D40)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00695C).withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Balance',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            _formatKsh(txProvider.balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 18),

          // Inflow & Outflow Row
          Row(
            children: [
              // Inflow
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_downward_rounded,
                          color: Colors.greenAccent, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Inflow',
                            style: TextStyle(color: Colors.white70, fontSize: 10),
                          ),
                          Text(
                            _formatKsh(txProvider.totalIncome),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Vertical divider line
              Container(
                height: 28,
                width: 1,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              const SizedBox(width: 16),

              // Outflow
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_upward_rounded,
                          color: Colors.redAccent, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Outflow',
                            style: TextStyle(color: Colors.white70, fontSize: 10),
                          ),
                          Text(
                            _formatKsh(txProvider.totalExpense),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 10),

          // Live Exchange Rates Row
          Row(
            children: [
              const Icon(Icons.public_rounded, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Live Rates:',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 8),
              if (_ratesLoading)
                const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                  ),
                )
              else if (_rates.isNotEmpty)
                Text(
                  '1 USD = ${rate.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              const Spacer(),
              Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: const Color(0xFF004D40),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: popularCurrencies.contains(_selectedCurrency)
                        ? _selectedCurrency
                        : popularCurrencies.first,
                    icon: const Icon(Icons.arrow_drop_down_rounded,
                        color: Colors.white, size: 20),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedCurrency = val);
                      }
                    },
                    items: popularCurrencies
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ))
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Quick Actions Widget ────────────────────────────────────────────────
  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {
        'label': 'Send Money',
        'icon': Icons.arrow_upward_rounded,
        'color': const Color(0xFF00897B),
      },
      {
        'label': 'Add Funds',
        'icon': Icons.add_rounded,
        'color': const Color(0xFF1976D2),
      },
      {
        'label': 'Pay Bills',
        'icon': Icons.receipt_long_rounded,
        'color': const Color(0xFFF57C00),
      },
      {
        'label': 'Budget',
        'icon': Icons.bar_chart_rounded,
        'color': const Color(0xFF388E3C),
      },
    ];

    void Function() tapAction(int i) {
      switch (i) {
        case 0: // Send Money → Transaction List
          return () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()));
        case 1: // Add Funds → Add Transaction
          return () => Navigator.of(context)
              .push(MaterialPageRoute(
                  builder: (_) => const AddTransactionScreen()))
              .then((_) => _loadData());
        case 2: // Pay Bills → Add Transaction (expense)
          return () => Navigator.of(context)
              .push(MaterialPageRoute(
                  builder: (_) => const AddTransactionScreen()))
              .then((_) => _loadData());
        case 3: // Budget
          return () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BudgetScreen()));
        default:
          return () {};
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121)),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(actions.length, (i) {
            final action = actions[i];
            return GestureDetector(
              onTap: tapAction(i),
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: (action['color'] as Color).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      action['icon'] as IconData,
                      color: action['color'] as Color,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    action['label'] as String,
                    style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF616161),
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  // ─── Recent Transactions Widget ──────────────────────────────────────────
  Widget _buildRecentTransactions(TransactionProvider txProvider) {
    final recent = txProvider.transactions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF212121)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const TransactionListScreen())),
              child: const Text('See All',
                  style: TextStyle(
                      color: Color(0xFF00695C),
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (txProvider.isLoading)
          const Center(
              child: CircularProgressIndicator(color: Color(0xFF00695C)))
        else if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined,
                      color: Color(0xFFBDBDBD), size: 40),
                  SizedBox(height: 8),
                  Text('No transactions yet',
                      style: TextStyle(color: Color(0xFF9E9E9E))),
                ],
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recent.length,
              separatorBuilder: (_, idx) => const Divider(
                  height: 1, indent: 68, endIndent: 16),
              itemBuilder: (_, i) {
                final tx = recent[i];
                final isIncome = tx.transactionType == 'Income';
                final color = _categoryColor(tx.category);

                return Material(
                  color: Colors.transparent,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(_categoryIcon(tx.category),
                          color: color, size: 20),
                    ),
                    title: Text(
                      tx.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF212121)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${_formatKsh(tx.amount)} | ${_formatTransactionDate(tx.date)}',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF9E9E9E)),
                    ),
                    trailing: Text(
                      '${isIncome ? '+' : '-'} ${_formatKsh(tx.amount)}',
                      style: TextStyle(
                        color:
                            isIncome ? const Color(0xFF388E3C) : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // ─── More Features Widget ────────────────────────────────────────────────
  Widget _buildMoreFeatures(BuildContext context) {
    final features = [
      {
        'label': 'Savings Goals',
        'subtitle': 'Track & fund your financial goals',
        'icon': Icons.flag_rounded,
        'color': const Color(0xFFF57C00),
        'builder': (BuildContext ctx) => const SavingsGoalScreen(),
      },
      {
        'label': 'Alerts',
        'subtitle': 'View budget exceeded warnings',
        'icon': Icons.warning_amber_rounded,
        'color': const Color(0xFFE53935),
        'builder': (BuildContext ctx) => const AlertScreen(),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'More Features',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121)),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: List.generate(features.length, (i) {
              final f = features[i];
              return Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor:
                            (f['color'] as Color).withValues(alpha: 0.12),
                        child: Icon(f['icon'] as IconData,
                            color: f['color'] as Color, size: 22),
                      ),
                      title: Text(
                        f['label'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(0xFF212121)),
                      ),
                      subtitle: Text(
                        f['subtitle'] as String,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF9E9E9E)),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: Color(0xFF9E9E9E)),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: f['builder'] as WidgetBuilder)),
                    ),
                  ),
                  if (i < features.length - 1)
                    const Divider(height: 1, indent: 68, endIndent: 16),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
