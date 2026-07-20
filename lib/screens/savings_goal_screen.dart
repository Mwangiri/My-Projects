import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import '../models/savings_goal.dart';
import '../providers/savings_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/alert_provider.dart';

class SavingsGoalScreen extends StatefulWidget {
  const SavingsGoalScreen({super.key});

  @override
  State<SavingsGoalScreen> createState() => _SavingsGoalScreenState();
}

class _SavingsGoalScreenState extends State<SavingsGoalScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<SavingsProvider>(context, listen: false)
            .fetchGoals(user.userId!);
      }
      _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String _formatKsh(double amount) =>
      'KSh ${NumberFormat('#,##0.00').format(amount)}';

  // ─── Goal Category Presets ─────────────────────────────────────────────
  static const List<Map<String, dynamic>> _goalPresets = [
    {
      'label': 'Vacation',
      'icon': Icons.flight_takeoff_rounded,
      'emoji': '🏖️',
      'color': Color(0xFF0097A7),
    },
    {
      'label': 'New Car',
      'icon': Icons.directions_car_rounded,
      'emoji': '🚗',
      'color': Color(0xFF7B1FA2),
    },
    {
      'label': 'Emergency Fund',
      'icon': Icons.shield_rounded,
      'emoji': '🛡️',
      'color': Color(0xFFE53935),
    },
    {
      'label': 'New House',
      'icon': Icons.home_rounded,
      'emoji': '🏠',
      'color': Color(0xFF2E7D32),
    },
    {
      'label': 'Education',
      'icon': Icons.school_rounded,
      'emoji': '🎓',
      'color': Color(0xFF1565C0),
    },
    {
      'label': 'Gadget',
      'icon': Icons.phone_iphone_rounded,
      'emoji': '📱',
      'color': Color(0xFFEF6C00),
    },
    {
      'label': 'Wedding',
      'icon': Icons.favorite_rounded,
      'emoji': '💍',
      'color': Color(0xFFD81B60),
    },
    {
      'label': 'Other',
      'icon': Icons.savings_rounded,
      'emoji': '💰',
      'color': Color(0xFF00695C),
    },
  ];

  Map<String, dynamic> _getPresetForGoal(String title) {
    final t = title.toLowerCase();
    for (final preset in _goalPresets) {
      final label = (preset['label'] as String).toLowerCase();
      if (t.contains(label) || label.contains(t)) return preset;
    }
    // Keyword matching
    if (t.contains('travel') || t.contains('trip') || t.contains('holiday')) {
      return _goalPresets[0]; // Vacation
    }
    if (t.contains('car') || t.contains('vehicle') || t.contains('auto')) {
      return _goalPresets[1]; // New Car
    }
    if (t.contains('emergency') || t.contains('health') || t.contains('medical')) {
      return _goalPresets[2]; // Emergency Fund
    }
    if (t.contains('house') || t.contains('home') || t.contains('apartment')) {
      return _goalPresets[3]; // New House
    }
    if (t.contains('school') || t.contains('college') || t.contains('university')) {
      return _goalPresets[4]; // Education
    }
    if (t.contains('phone') || t.contains('laptop') || t.contains('tech')) {
      return _goalPresets[5]; // Gadget
    }
    if (t.contains('wedding') || t.contains('marriage')) {
      return _goalPresets[6]; // Wedding
    }
    return _goalPresets[7]; // Other
  }

  // ─── Add Goal Dialog ──────────────────────────────────────────────────
  void _showAddGoalDialog() {
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 90));
    int selectedPresetIndex = -1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '🎯 Create New Goal',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Choose a category and set your target',
                      style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                    ),
                    const SizedBox(height: 20),

                    // ─── Category Grid ──────────────────────────────
                    const Text('Select Category',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF616161))),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: _goalPresets.length,
                      itemBuilder: (_, i) {
                        final preset = _goalPresets[i];
                        final isSelected = selectedPresetIndex == i;
                        final color = preset['color'] as Color;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedPresetIndex = i;
                              titleController.text =
                                  preset['label'] as String;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withValues(alpha: 0.12)
                                  : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? color
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  preset['emoji'] as String,
                                  style: const TextStyle(fontSize: 24),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  preset['label'] as String,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? color
                                        : const Color(0xFF616161),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // ─── Goal Title ─────────────────────────────────
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Goal Name',
                        hintText: 'e.g., Beach Vacation 2027',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.edit_rounded,
                            color: Color(0xFF00695C)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ─── Target Amount ──────────────────────────────
                    TextField(
                      controller: targetController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Target Amount (KSh)',
                        hintText: 'e.g., 250000',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.attach_money_rounded,
                            color: Color(0xFF00695C)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ─── Deadline Picker ────────────────────────────
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setModalState(() => selectedDate = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_rounded,
                                color: Color(0xFF00695C), size: 22),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Target Deadline',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF9E9E9E))),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('MMMM d, yyyy')
                                      .format(selectedDate),
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down_rounded,
                                color: Color(0xFF9E9E9E)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ─── Save Button ────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00695C),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                        ),
                        onPressed: () {
                          if (titleController.text.isNotEmpty &&
                              targetController.text.isNotEmpty) {
                            final user = Provider.of<AuthProvider>(context,
                                    listen: false)
                                .currentUser;
                            if (user != null) {
                              final goal = SavingsGoal(
                                userId: user.userId!,
                                title: titleController.text,
                                targetAmount:
                                    double.parse(targetController.text),
                                savedAmount: 0.0,
                                deadline: selectedDate,
                              );
                              Provider.of<SavingsProvider>(context,
                                      listen: false)
                                  .addGoal(goal);
                              Navigator.of(ctx).pop();
                            }
                          }
                        },
                        child: const Text('Create Goal',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ─── Add Funds Dialog ─────────────────────────────────────────────────
  void _addFundsDialog(SavingsGoal goal) {
    final amountController = TextEditingController();
    final preset = _getPresetForGoal(goal.title);
    final color = preset['color'] as Color;
    final pct = goal.targetAmount > 0
        ? (goal.savedAmount / goal.targetAmount * 100)
        : 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                // Goal info header
                CircleAvatar(
                  radius: 30,
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Text(preset['emoji'] as String,
                      style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 12),
                Text(goal.title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  '${pct.toStringAsFixed(1)}% saved • ${_formatKsh(goal.savedAmount)} / ${_formatKsh(goal.targetAmount)}',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Amount to add (KSh)',
                    hintText: 'e.g., 5000',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.add_rounded,
                        color: Color(0xFF00695C)),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      if (amountController.text.isNotEmpty) {
                        final amount =
                            double.tryParse(amountController.text) ?? 0.0;
                        final balance =
                            Provider.of<TransactionProvider>(context,
                                    listen: false)
                                .balance;

                        if (amount > balance) {
                          final user = Provider.of<AuthProvider>(context,
                                  listen: false)
                              .currentUser;
                          if (user != null) {
                            final alertMsg =
                                'Failed to save ${_formatKsh(amount)} for "${goal.title}": Insufficient funds (Balance: ${_formatKsh(balance)})';
                            Provider.of<AlertProvider>(context, listen: false)
                                .addAlert(user.userId!, alertMsg);
                          }
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Insufficient balance! Available: ${_formatKsh(balance)}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final updatedGoal = SavingsGoal(
                          goalId: goal.goalId,
                          userId: goal.userId,
                          title: goal.title,
                          targetAmount: goal.targetAmount,
                          savedAmount: goal.savedAmount + amount,
                          deadline: goal.deadline,
                        );
                        Provider.of<SavingsProvider>(context, listen: false)
                            .updateGoal(updatedGoal);
                        Navigator.of(ctx).pop();

                        final newPct = updatedGoal.savedAmount /
                            updatedGoal.targetAmount *
                            100;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                '${_formatKsh(amount)} added! Goal now at ${newPct.toStringAsFixed(1)}%'),
                            backgroundColor: const Color(0xFF00695C),
                          ),
                        );
                      }
                    },
                    child: const Text('Add Funds',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── BUILD ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Savings Goals'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<SavingsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00695C)));
          }

          if (provider.goals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🎯', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  const Text(
                    'No savings goals yet',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF616161)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap + to start saving towards\nsomething awesome!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9E9E9E)),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showAddGoalDialog,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create First Goal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00695C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                    ),
                  ),
                ],
              ),
            );
          }

          return FadeTransition(
            opacity: CurvedAnimation(
                parent: _animController, curve: Curves.easeIn),
            child: ListView.builder(
              itemCount: provider.goals.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) =>
                  _buildGoalCard(provider.goals[index], provider),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddGoalDialog,
        backgroundColor: const Color(0xFF00695C),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Goal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ─── Goal Card Widget ─────────────────────────────────────────────────
  Widget _buildGoalCard(SavingsGoal goal, SavingsProvider provider) {
    final preset = _getPresetForGoal(goal.title);
    final color = preset['color'] as Color;
    final emoji = preset['emoji'] as String;
    final progress =
        goal.targetAmount > 0 ? goal.savedAmount / goal.targetAmount : 0.0;
    final pct = (progress * 100).clamp(0.0, 100.0);
    final isComplete = progress >= 1.0;
    final daysLeft = goal.deadline.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header Row ──────────────────────────────────────
            Row(
              children: [
                // Circular Percentage Indicator
                SizedBox(
                  width: 62,
                  height: 62,
                  child: CustomPaint(
                    painter: _CircularProgressPainter(
                      progress: progress.clamp(0.0, 1.0),
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.12),
                      strokeWidth: 5,
                    ),
                    child: Center(
                      child: Text(emoji,
                          style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF212121)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isComplete
                                  ? const Color(0xFF388E3C)
                                      .withValues(alpha: 0.12)
                                  : color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isComplete
                                  ? '✅ Goal Reached!'
                                  : '${pct.toStringAsFixed(1)}% saved',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isComplete
                                    ? const Color(0xFF388E3C)
                                    : color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!isComplete)
                            Text(
                              daysLeft > 0
                                  ? '$daysLeft days left'
                                  : 'Overdue',
                              style: TextStyle(
                                fontSize: 11,
                                color: daysLeft > 0
                                    ? const Color(0xFF9E9E9E)
                                    : Colors.red,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded,
                      color: Color(0xFF9E9E9E)),
                  onSelected: (val) {
                    if (val == 'delete') {
                      provider.deleteGoal(goal.goalId!);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_rounded,
                                color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Text('Delete Goal',
                                style: TextStyle(color: Colors.red)),
                          ],
                        )),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ─── Progress Bar ────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.1),
                color: isComplete ? const Color(0xFF388E3C) : color,
              ),
            ),
            const SizedBox(height: 10),

            // ─── Amounts Row ─────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatKsh(goal.savedAmount),
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color),
                ),
                Text(
                  'of ${_formatKsh(goal.targetAmount)}',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Deadline: ${DateFormat('MMM d, yyyy').format(goal.deadline)}',
              style: const TextStyle(fontSize: 11, color: Color(0xFFBDBDBD)),
            ),
            const SizedBox(height: 14),

            // ─── Add Funds Button ────────────────────────────────
            if (!isComplete)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(Icons.add_rounded, color: color, size: 18),
                  label: Text('Add Funds',
                      style: TextStyle(
                          color: color, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: color.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => _addFundsDialog(goal),
                ),
              ),
            if (isComplete)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF388E3C).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Color(0xFF388E3C), size: 18),
                    SizedBox(width: 6),
                    Text('Congratulations! 🎉',
                        style: TextStyle(
                            color: Color(0xFF388E3C),
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom Circular Progress Painter ───────────────────────────────────
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
