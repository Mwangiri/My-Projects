import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/transaction_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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

  String _formatKsh(double amount) =>
      'KSh ${NumberFormat('#,##0.00').format(amount)}';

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

  Future<void> _generateAndSharePDF(BuildContext context) async {
    final transactions = Provider.of<TransactionProvider>(context, listen: false).transactions;
    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transactions to export'), backgroundColor: Colors.red),
      );
      return;
    }

    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Smart Saving Circle', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.teal)),
              pw.SizedBox(height: 10),
              pw.Text('Complete Transaction History', style: pw.TextStyle(fontSize: 18)),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.teal),
                cellAlignment: pw.Alignment.centerLeft,
                headers: ['Date', 'Title', 'Category', 'Type', 'Amount (KSh)'],
                data: transactions.map((t) => [
                  DateFormat.yMMMd().format(t.date),
                  t.title,
                  t.category,
                  t.transactionType,
                  t.amount.toStringAsFixed(2),
                ]).toList(),
              ),
            ],
          );
        }
      )
    );

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/Transaction_History.pdf');
      await file.writeAsBytes(await pdf.save());

      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'Here is my transaction history from Smart Saving Circle!'),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('History & Export'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Export & Share PDF',
            onPressed: () => _generateAndSharePDF(context),
          )
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00695C)));
          }

          if (provider.transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.history_rounded, size: 56, color: Color(0xFFBDBDBD)),
                  SizedBox(height: 16),
                  Text('No history records found',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF616161))),
                ],
              ),
            );
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF00695C), size: 36),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Export statement',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF212121))),
                          SizedBox(height: 2),
                          Text('Share PDF statement via WhatsApp',
                              style: TextStyle(fontSize: 11, color: Color(0xFF9E9E9E))),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _generateAndSharePDF(context),
                      icon: const Icon(Icons.share_rounded, size: 14, color: Colors.white),
                      label: const Text('Share', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: provider.transactions.length,
                  itemBuilder: (context, index) {
                    final tx = provider.transactions[index];
                    final isIncome = tx.transactionType == 'Income';
                    final catColor = _categoryColor(tx.category);

                    return Container(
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
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: catColor.withValues(alpha: 0.12),
                              child: Icon(_categoryIcon(tx.category), color: catColor, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF212121)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${tx.category} • ${_formatDate(tx.date)}',
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "${isIncome ? '+' : '-'} ${_formatKsh(tx.amount)}",
                                  style: TextStyle(
                                    color: isIncome ? const Color(0xFF388E3C) : const Color(0xFFE53935),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isIncome
                                        ? const Color(0xFF388E3C).withValues(alpha: 0.1)
                                        : const Color(0xFFE53935).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tx.transactionType,
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: isIncome ? const Color(0xFF388E3C) : const Color(0xFFE53935),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
