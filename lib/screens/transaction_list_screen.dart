import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_item.dart';
import '../providers/transaction_provider.dart';
import '../providers/auth_provider.dart';
import 'add_transaction_screen.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final user =
        Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      Provider.of<TransactionProvider>(context, listen: false)
          .searchTransactions(user.userId!, _searchController.text);
    }
  }

  String _formatKsh(double amount) =>
      'KSh ${NumberFormat('#,##0.00').format(amount)}';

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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(txDay).inDays;
    final time = DateFormat('h:mm a').format(date);
    if (diff == 0) return 'Today $time';
    if (diff == 1) return 'Yesterday $time';
    return DateFormat('MMM d, yyyy').format(date);
  }

  void _confirmDelete(TransactionProvider provider, TransactionItem tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Transaction'),
        content: Text('Remove "${tx.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white),
            onPressed: () {
              provider.deleteTransaction(tx.transactionId!);
              Navigator.of(ctx).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('All Transactions'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by title or category...',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                fillColor: Colors.white,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Color(0xFF00695C)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: Color(0xFF9E9E9E)),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00695C)));
          }

          if (provider.transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long_outlined,
                      size: 56, color: Color(0xFFBDBDBD)),
                  const SizedBox(height: 16),
                  const Text('No transactions found',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF616161))),
                  const SizedBox(height: 6),
                  Text(
                    _searchController.text.isNotEmpty
                        ? 'Try a different search term'
                        : 'Tap + to add your first transaction',
                    style: const TextStyle(
                        color: Color(0xFF9E9E9E), fontSize: 13),
                  ),
                ],
              ),
            );
          }

          // Summary bar
          return Column(
            children: [
              // Summary strip
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _summaryChip(
                        '${provider.transactions.length}', 'Total',
                        const Color(0xFF455A64)),
                    const SizedBox(width: 16),
                    _summaryChip(
                        _formatKsh(provider.totalIncome), 'Income',
                        const Color(0xFF388E3C)),
                    const SizedBox(width: 16),
                    _summaryChip(
                        _formatKsh(provider.totalExpense), 'Expense',
                        const Color(0xFFE53935)),
                  ],
                ),
              ),
              // Transaction list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: provider.transactions.length,
                  itemBuilder: (context, index) {
                    final tx = provider.transactions[index];
                    return _buildTransactionTile(tx, provider);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(
                  builder: (_) => const AddTransactionScreen()))
              .then((_) {
            if (!context.mounted) return;
            final user = Provider.of<AuthProvider>(context, listen: false)
                .currentUser;
            if (user != null) {
              Provider.of<TransactionProvider>(context, listen: false)
                  .fetchTransactions(user.userId!);
            }
          });
        },
        backgroundColor: const Color(0xFF00695C),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _summaryChip(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color),
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, color: Color(0xFF9E9E9E))),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(
      TransactionItem tx, TransactionProvider provider) {
    final isIncome = tx.transactionType == 'Income';
    final catColor = _categoryColor(tx.category);

    return Dismissible(
      key: Key('tx_${tx.transactionId}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        _confirmDelete(provider, tx);
        return false;
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => AddTransactionScreen(transaction: tx),
              ));
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                // Category Icon
                CircleAvatar(
                  radius: 22,
                  backgroundColor: catColor.withValues(alpha: 0.12),
                  child: Icon(_categoryIcon(tx.category),
                      color: catColor, size: 20),
                ),
                const SizedBox(width: 14),
                // Title + Category + Date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF212121)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tx.category} • ${_formatDate(tx.date)}',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF9E9E9E)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Amount (right aligned)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isIncome ? '+' : '-'} ${_formatKsh(tx.amount)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isIncome
                            ? const Color(0xFF388E3C)
                            : const Color(0xFFE53935),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isIncome
                            ? const Color(0xFF388E3C)
                                .withValues(alpha: 0.1)
                            : const Color(0xFFE53935)
                                .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tx.transactionType,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: isIncome
                              ? const Color(0xFF388E3C)
                              : const Color(0xFFE53935),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}
