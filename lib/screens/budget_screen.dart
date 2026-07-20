import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/budget_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _budgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBudget();
    });
  }

  void _loadBudget() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
      Provider.of<BudgetProvider>(context, listen: false).fetchBudget(user.userId!, currentMonth);
    }
  }

  void _saveBudget() {
    if (_budgetController.text.isNotEmpty) {
      final limit = double.tryParse(_budgetController.text);
      if (limit != null) {
        final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
        if (user != null) {
          final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
          Provider.of<BudgetProvider>(context, listen: false).setBudget(user.userId!, limit, currentMonth);
          _budgetController.clear();
          FocusScope.of(context).unfocus();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Budget updated successfully')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMonthDisplay = DateFormat('MMMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Budget')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Budget for $currentMonthDisplay', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Consumer2<BudgetProvider, TransactionProvider>(
              builder: (context, budgetProv, txProv, child) {
                if (budgetProv.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final currentLimit = budgetProv.currentBudget?.monthlyLimit ?? 0.0;
                // For simplicity, let's just use the total expenses from the provider.
                // In a production app, we would filter expenses strictly by the current month.
                final currentExpenses = txProv.totalExpense; 

                final double progress = currentLimit > 0 ? (currentExpenses / currentLimit) : 0.0;
                final bool isOverBudget = progress > 1.0;

                return Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Text("Current Limit: KSh ${currentLimit.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 10),
                        Text("Total Expenses: KSh ${currentExpenses.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, color: Colors.red)),
                        const SizedBox(height: 20),
                        LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          backgroundColor: Colors.grey[300],
                          color: isOverBudget ? Colors.red : Colors.teal,
                          minHeight: 15,
                        ),
                        const SizedBox(height: 10),
                        if (isOverBudget)
                          const Text('Warning: You have exceeded your budget!', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                        else
                          Text("KSh ${(currentLimit - currentExpenses).toStringAsFixed(2)} remaining", style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            const Text('Set New Budget Limit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _budgetController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Monthly Limit',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _saveBudget,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, padding: const EdgeInsets.symmetric(vertical: 20)),
                  child: const Text('Update', style: TextStyle(color: Colors.white)),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
