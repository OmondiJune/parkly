// lib/views/profile/payment_history_screen.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../providers/app_providers.dart';


class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider).asData?.value;

    if (user == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final paymentsStream =
    ref.read(mpesaServiceProvider).streamPaymentHistory(user.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: paymentsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final payments = snapshot.data ?? [];

          if (payments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 80, color: theme.textTheme.bodySmall?.color),
                  const SizedBox(height: 16),
                  Text('No payments yet', style: theme.textTheme.titleLarge),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final payment = payments[i];
              final amount = (payment['amount'] as num?)?.toDouble() ?? 0;
              final status = payment['status'] ?? 'pending';
              final timestamp = payment['timestamp'];
              final date = timestamp != null
                  ? (timestamp as dynamic).toDate()
                  : DateTime.now();
              final receipt = payment['mpesa_receipt_number'];

              final statusColor = status == 'success'
                  ? AppTheme.availableColor
                  : status == 'failed'
                  ? AppTheme.errorRed
                  : AppTheme.reservedColor;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha:0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        status == 'success'
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        color: statusColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('M-Pesa Payment',
                              style: theme.textTheme.titleSmall),
                          if (receipt != null)
                            Text(receipt,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.accentBlue,
                                    fontWeight: FontWeight.w600)),
                          Text(
                            '${date.day}/${date.month}/${date.year}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'KES ${amount.toInt()}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha:0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: TextStyle(
                                color: statusColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}