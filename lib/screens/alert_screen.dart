import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/alert.dart';
import '../providers/alert_provider.dart';
import '../providers/auth_provider.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<AlertProvider>(context, listen: false)
            .fetchAlerts(user.userId!);
      }
    });
  }

  // Determine alert type from message content
  _AlertInfo _getAlertInfo(String message) {
    final m = message.toLowerCase();
    if (m.contains('insufficient') || m.contains('failed to save')) {
      return _AlertInfo(
        icon: Icons.money_off_rounded,
        color: const Color(0xFFE53935),
        label: 'Insufficient Funds',
        emoji: '💸',
      );
    }
    if (m.contains('budget') || m.contains('exceed')) {
      return _AlertInfo(
        icon: Icons.bar_chart_rounded,
        color: const Color(0xFFF57C00),
        label: 'Budget Exceeded',
        emoji: '⚠️',
      );
    }
    return _AlertInfo(
      icon: Icons.warning_amber_rounded,
      color: const Color(0xFFEF6C00),
      label: 'Warning',
      emoji: '🔔',
    );
  }

  String _formatAlertDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final alertDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(alertDay).inDays;
    final time = DateFormat('h:mm a').format(date);

    if (diff == 0) return 'Today at $time';
    if (diff == 1) return 'Yesterday at $time';
    if (diff < 7) return '${diff}d ago at $time';
    return DateFormat('MMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Alerts'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<AlertProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00695C)));
          }

          if (provider.alerts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF388E3C).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('✅', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No alerts!',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF388E3C)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You\'re managing your finances well.\nKeep it up!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 14),
                  ),
                ],
              ),
            );
          }

          // Group alerts by date
          final grouped = <String, List<AppAlert>>{};
          for (final alert in provider.alerts) {
            final key = _formatGroupDate(alert.date);
            grouped.putIfAbsent(key, () => []);
            grouped[key]!.add(alert);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: grouped.length,
            itemBuilder: (context, groupIndex) {
              final dateLabel = grouped.keys.elementAt(groupIndex);
              final alerts = grouped[dateLabel]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (groupIndex > 0) const SizedBox(height: 8),
                  // Date header
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      dateLabel,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9E9E9E)),
                    ),
                  ),
                  // Alert cards for this date
                  ...alerts.map((alert) => _buildAlertCard(alert)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  String _formatGroupDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final alertDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(alertDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat('EEEE').format(date); // Day name
    return DateFormat('MMMM d, yyyy').format(date);
  }

  Widget _buildAlertCard(AppAlert alert) {
    final info = _getAlertInfo(alert.message);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: info.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(
                child: Text(info.emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: info.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          info.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: info.color,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatAlertDate(alert.date),
                        style: const TextStyle(
                            fontSize: 10, color: Color(0xFFBDBDBD)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    alert.message,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF424242),
                        height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper class for alert visual info
class _AlertInfo {
  final IconData icon;
  final Color color;
  final String label;
  final String emoji;

  _AlertInfo({
    required this.icon,
    required this.color,
    required this.label,
    required this.emoji,
  });
}
