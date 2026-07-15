import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_event.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_state.dart';
import 'package:chopchain/features/dashboard/presentation/screens/financial_ledger_screen.dart';
import 'package:chopchain/features/home/presentation/widgets/notification_bell.dart';
import 'package:chopchain/core/widgets/app_header.dart';

class DriverTerminalScreen extends StatelessWidget {
  final String driverId;

  const DriverTerminalScreen({super.key, required this.driverId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppHeader(
        title: 'Logistics Terminal',
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    FinancialLedgerScreen(userRole: 'driver', userId: driverId),
              ),
            ),
          ),
          NotificationBellWidget(
            role: AppUserRole.driver,
            userId: driverId,
          ),
        ],
      ),
      body: BlocBuilder<DriverBloc, DriverState>(
        builder: (context, state) {
          if (state is DriverLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is DriverLoaded) {
            final availableRuns = state.activeDeliveries;

            if (availableRuns.isEmpty) {
              return const Center(
                child: Text(
                  'No dispatch tasks requested yet.',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: availableRuns.length,
              itemBuilder: (context, index) {
                final run = availableRuns[index];
                final bool isPending = run.status == 'pending' || run.status == 'accepted';
                final bool isMyRun =
                    run.driverId == driverId && run.status == 'in_transit';

                Color statusColor = const Color(0xFFDD6B20);
                if (run.status == 'delivered') {
                  statusColor = const Color(0xFF2F855A);
                }

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Invoice ID: #${run.id.substring(0, 6)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              run.status.toUpperCase(),
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24, color: Color(0xFFF1F5F9)),
                        Text(
                          'Est. Value payout: ${run.totalPrice.toStringAsFixed(2)} GHS',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (isPending)
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () =>
                                  BlocProvider.of<DriverBloc>(context).add(
                                    AcceptDeliveryRequested(
                                      orderId: run.id,
                                      driverId: driverId,
                                    ),
                                  ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A365D),
                              ),
                              child: const Text(
                                'Accept Transit Run',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        else if (isMyRun)
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => BlocProvider.of<DriverBloc>(
                                context,
                              ).add(CompleteDeliveryRequested(orderId: run.id)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2F855A),
                              ),
                              child: const Text(
                                'Confirm Drop-off Handshake',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text('Fatal connection log failure.'));
          }
        },
      ),
    );
  }
}
