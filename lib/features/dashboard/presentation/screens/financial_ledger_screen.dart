import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_state.dart';
import 'package:chopchain/core/services/storage_service.dart';
import 'package:chopchain/core/widgets/app_header.dart';

class FinancialLedgerScreen extends StatelessWidget {
  final String userRole;
  final String userId;

  const FinancialLedgerScreen({
    super.key,
    required this.userRole,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const AppHeader(
        title: 'MoMo Bookkeeping Ledger',
      ),
      body: BlocBuilder<DriverBloc, DriverState>(
        builder: (context, state) {
          if (state is DriverLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is DriverLoaded) {
            List<Order> relevantOrders = [];
            double totalMetric = 0;
            String metricTitle = 'Total Volume';

            if (userRole == 'chop_bar') {
              relevantOrders = state.activeDeliveries
                  .where((o) => o.chopBarId == userId)
                  .toList();
              totalMetric = relevantOrders.fold(
                0,
                (sum, item) => sum + item.totalPrice,
              );
              metricTitle = 'Total Capital Spent';
            } else if (userRole == 'supplier') {
              relevantOrders = state.activeDeliveries
                  .where((o) => o.supplierId == userId && o.status == 'delivered')
                  .toList();
              totalMetric = relevantOrders.fold(
                0,
                (sum, item) => sum + item.totalPrice,
              );
              metricTitle = 'Settled Revenue Earned';
            } else if (userRole == 'driver') {
              relevantOrders = state.activeDeliveries
                  .where((o) => o.driverId == userId)
                  .toList();
              totalMetric = relevantOrders
                  .where((o) => o.status == 'delivered')
                  .fold(0, (sum, item) => sum + (item.totalPrice * 0.10));
              metricTitle = 'Logistics Wallet Payout';
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. MTN MoMo Branded Summary Wallet Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: Theme.of(context).brightness == Brightness.dark
                            ? [const Color(0xFF1E293B), const Color(0xFF334155)]
                            : [const Color(0xFF1A365D), const Color(0xFF2B6CB0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFCC00),
                        width: 2,
                      ), // MoMo Yellow outline
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              metricTitle.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFCC00),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'MoMo Pay',
                                style: TextStyle(
                                  color: Color(0xFF1A365D),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${totalMetric.toStringAsFixed(2)} GHS',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.security,
                              color: Color(0xFFFFCC00),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Verified via Local MoMo Wallet Ledger',
                              style: TextStyle(
                                color: Color(0xFFE2E8F0),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Transaction Handshake History',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Transaction List view
                  Expanded(
                    child: relevantOrders.isEmpty
                        ? const Center(
                            child: Text(
                              'No payment handshakes compiled yet.',
                              style: TextStyle(color: Color(0xFF64748B)),
                            ),
                          )
                        : ListView.builder(
                            itemCount: relevantOrders.length,
                            itemBuilder: (context, index) {
                              final order = relevantOrders[index];
                              final isDelivered = order.status == 'delivered';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Receipt TXN-${order.id.substring(0, 5)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 4,
                                              backgroundColor: isDelivered
                                                  ? const Color(0xFF2F855A)
                                                  : const Color(0xFFFFCC00),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Status: ${order.status.toUpperCase()}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: isDelivered
                                                    ? const Color(0xFF2F855A)
                                                    : const Color(0xFFDD6B20),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Text(
                                      userRole == 'driver'
                                          ? '+ ${(order.totalPrice * 0.10).toStringAsFixed(2)} GHS'
                                          : userRole == 'chop_bar'
                                          ? '- ${order.totalPrice.toStringAsFixed(2)} GHS'
                                          : '+ ${order.totalPrice.toStringAsFixed(2)} GHS',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: userRole == 'chop_bar'
                                            ? Colors.red[700]
                                            : const Color(0xFF2F855A),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(
              child: Text('Failed to compute financial data.'),
            );
          }
        },
      ),
    );
  }
}
