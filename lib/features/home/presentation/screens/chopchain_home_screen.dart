import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_event.dart';
import 'package:chopchain/features/home/presentation/screens/chopbar_marketplace_screen.dart';
import 'package:chopchain/features/home/presentation/screens/supplier_stock_screen.dart';
import 'package:chopchain/features/home/presentation/screens/driver_terminal_screen.dart';
import 'package:chopchain/features/dashboard/presentation/screens/deliveries_screen.dart';
import 'package:chopchain/features/dashboard/presentation/screens/financial_ledger_screen.dart';
import 'package:chopchain/core/theme/theme_cubit.dart';
import 'package:chopchain/core/widgets/app_header.dart';

class ChopChainHomeScreen extends StatefulWidget {
  final String role;
  final String userId;

  const ChopChainHomeScreen({
    super.key,
    required this.role,
    required this.userId,
  });

  @override
  State<ChopChainHomeScreen> createState() => _ChopChainHomeScreenState();
}

class _ChopChainHomeScreenState extends State<ChopChainHomeScreen> {
  int _currentIndex = 0;
  String _selectedLanguage = 'English'; // Initial language state
  bool _hasCustomAvatar = false; // Mock profile picture upload

  Widget _getMainHubScreen() {
    if (widget.role == 'supplier') {
      return SupplierStockScreen(supplierId: widget.userId);
    } else if (widget.role == 'driver') {
      return DriverTerminalScreen(driverId: widget.userId);
    }
    return ChopBarMarketplaceScreen(vendorId: widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      _getMainHubScreen(),
      DeliveriesScreen(userRole: widget.role, userId: widget.userId),
      FinancialLedgerScreen(userRole: widget.role, userId: widget.userId),
      _buildProfileSettingsTab(context),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF1A365D),
        unselectedItemColor: const Color(0xFF94A3B8),
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.storefront_outlined),
            activeIcon: const Icon(Icons.storefront),
            label: widget.role == 'supplier' ? 'Stock Hub' : 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            activeIcon: Icon(Icons.local_shipping),
            label: 'Deliveries',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'MoMo Ledger',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSettingsTab(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const AppHeader(
        title: 'Settings Hub',
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          // Dynamic Profile Details & Profile Picture
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF334155)]
                    : [const Color(0xFF1A365D), const Color(0xFF2B6CB0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1A365D).withValues(alpha: isDark ? 0.2 : 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _hasCustomAvatar = !_hasCustomAvatar;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _hasCustomAvatar
                              ? 'Profile Photo Uploaded!'
                              : 'Profile Photo Removed',
                        ),
                        backgroundColor: const Color(0xFF1A365D),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: isDark ? const Color(0xFF475569) : const Color(0xFFE2E8F0),
                        backgroundImage: _hasCustomAvatar
                            ? const NetworkImage(
                                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=150&q=80',
                              )
                            : null,
                        child: !_hasCustomAvatar
                            ? Text(
                                widget.role[0].toUpperCase(),
                                style: TextStyle(
                                  color: isDark ? Colors.white : const Color(0xFF1A365D),
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: const Color(0xFFFFCC00),
                          child: Icon(
                            _hasCustomAvatar ? Icons.delete : Icons.camera_alt,
                            size: 13,
                            color: const Color(0xFF1A365D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ID: #${widget.userId.length >= 8 ? widget.userId.substring(0, 8) : widget.userId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Workspace: ${widget.role.toUpperCase()}',
                          style: const TextStyle(
                            color: Color(0xFFFFCC00),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Preference Section header
          const Text(
            'PREFERENCES',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Color(0xFF64748B),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),

          // Preference Options Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                // Language Changer
                ListTile(
                  leading: const Icon(Icons.language, color: Color(0xFF3182CE)),
                  title: const Text(
                    'Change Language',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Current language: $_selectedLanguage'),
                  trailing: DropdownButton<String>(
                    value: _selectedLanguage,
                    underline: const SizedBox(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedLanguage = newValue;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Language switched to $_selectedLanguage'),
                            backgroundColor: const Color(0xFF1A365D),
                          ),
                        );
                      }
                    },
                    items: <String>['English', 'Twi (Akan)', 'Ga', 'Ewe', 'French']
                        .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                Divider(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                // Theme Switcher Toggle
                ListTile(
                  leading: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: const Color(0xFFFFCC00),
                  ),
                  title: const Text(
                    'Dark Theme Mode',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Switch(
                    value: isDark,
                    activeThumbColor: const Color(0xFFFFCC00),
                    activeTrackColor: const Color(0xFF1A365D),
                    onChanged: (val) => context.read<ThemeCubit>().toggleTheme(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Security & Session header
          const Text(
            'ACCOUNT & SESSION',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Color(0xFF64748B),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),

          // Account Options Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                // Switch Account Option
                ListTile(
                  leading: const Icon(Icons.swap_horiz, color: Color(0xFF3182CE)),
                  title: const Text(
                    'Switch Account',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3182CE),
                    ),
                  ),
                  subtitle: const Text('Log out and log in to a different profile'),
                  trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                  onTap: () {
                    BlocProvider.of<AuthBloc>(context).add(SignOutRequested());
                  },
                ),
                Divider(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                // Logout Option
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text(
                    'Log Out',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                    ),
                  ),
                  subtitle: const Text('Sign out of your active session'),
                  trailing: const Icon(Icons.chevron_right, color: Colors.redAccent),
                  onTap: () {
                    BlocProvider.of<AuthBloc>(context).add(SignOutRequested());
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
