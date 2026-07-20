import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_item.dart';
import '../providers/transaction_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/alert_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionItem? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();

  String _transactionType = 'Expense';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _titleController.text = widget.transaction!.title;
      _amountController.text = widget.transaction!.amount.toString();
      _categoryController.text = widget.transaction!.category;
      _transactionType = widget.transaction!.transactionType;
      _selectedDate = widget.transaction!.date;
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user == null) return;

      final parsedAmount = double.parse(_amountController.text);

      final newTransaction = TransactionItem(
        transactionId: widget.transaction?.transactionId,
        userId: user.userId!,
        title: _titleController.text,
        amount: parsedAmount,
        category: _categoryController.text,
        transactionType: _transactionType,
        date: _selectedDate,
      );

      final txProvider = Provider.of<TransactionProvider>(context, listen: false);
      final currentBalance = txProvider.balance;

      double availableBalance = currentBalance;
      if (widget.transaction != null) {
        if (widget.transaction!.transactionType == 'Expense') {
          availableBalance += widget.transaction!.amount;
        } else {
          availableBalance -= widget.transaction!.amount;
        }
      }

      if (_transactionType == 'Expense' && parsedAmount > availableBalance) {
        final alertMsg = 'Failed to add expense "${_titleController.text}" of KSh ${NumberFormat('#,##0.00').format(parsedAmount)}: Insufficient balance (Balance: KSh ${NumberFormat('#,##0.00').format(availableBalance)})';
        Provider.of<AlertProvider>(context, listen: false).addAlert(user.userId!, alertMsg);

        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Transaction Declined'),
              content: Text('Error: Insufficient balance to cover this expense.\n\nAvailable Balance: KSh ${NumberFormat('#,##0.00').format(availableBalance)}\nRequested Amount: KSh ${NumberFormat('#,##0.00').format(parsedAmount)}'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        return;
      }

      if (widget.transaction == null) {
        await txProvider.addTransaction(newTransaction);

        if (!mounted) return;
        if (_transactionType == 'Expense') {
          final currentMonth = DateFormat('yyyy-MM').format(_selectedDate);
          final budgetProv = Provider.of<BudgetProvider>(context, listen: false);

          if (!mounted) return;
          if (budgetProv.currentBudget == null || budgetProv.currentBudget!.month != currentMonth) {
            await budgetProv.fetchBudget(user.userId!, currentMonth);
          }

          if (!mounted) return;
          final limit = budgetProv.currentBudget?.monthlyLimit ?? 0.0;
          if (limit > 0) {
            final totalExpense = txProvider.totalExpense;
            if (totalExpense > limit) {
              final alertMsg = 'Budget exceeded! Limit: KSh ${NumberFormat('#,##0.00').format(limit)}, Total Expenses: KSh ${NumberFormat('#,##0.00').format(totalExpense)}';
              Provider.of<AlertProvider>(context, listen: false).addAlert(user.userId!, alertMsg);

              if (mounted) {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Budget Exceeded!'),
                    content: Text('Warning: Your expenses have exceeded your monthly budget limit of KSh ${NumberFormat('#,##0.00').format(limit)}.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))
                    ],
                  ),
                ).then((_) {
                  if (mounted) Navigator.of(context).pop();
                });
                return;
              }
            }
          }
        }
      } else {
        await txProvider.updateTransaction(newTransaction);
      }

      if (mounted) Navigator.of(context).pop();
    }
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('MMMM d, yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'Add Transaction' : 'Edit Transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Income', label: Text('Income'), icon: Icon(Icons.arrow_downward)),
                  ButtonSegment(value: 'Expense', label: Text('Expense'), icon: Icon(Icons.arrow_upward)),
                ],
                selected: {_transactionType},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _transactionType = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount (KSh)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value!.isEmpty) return 'Enter amount';
                  if (double.tryParse(value) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category (e.g., Food, Salary)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                validator: (value) => value!.isEmpty ? 'Enter a category' : null,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.teal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Date', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 2),
                          Text(
                            formattedDate,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _presentDatePicker,
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _submit,
                child: Text(
                  widget.transaction == null ? 'Add Transaction' : 'Save Changes',
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
