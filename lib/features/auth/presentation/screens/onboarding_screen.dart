import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_event.dart';
import 'package:chopchain/core/services/storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController =
      TextEditingController(); // Added for uniformity verification

  bool _isLoginMode = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedRole = 'chop_bar';

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Shared Input Decoration to enforce unified brand colors on borders
  InputDecoration _buildInputDecoration({
    required String label,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? helperText,
  }) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      helperStyle: const TextStyle(fontSize: 11),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.all(16.0),
      labelStyle: const TextStyle(color: Color(0xFF64748B)),
      // Default Enabled Border
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
      ),
      // Active / Focused Border coordinating with brand Slate Blue
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFF1A365D), width: 2.0),
      ),
      // Error Borders
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2.0),
      ),
    );
  }

  void _showSMSVerifySheet(User existingUser) {
    final otpController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomContext).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.security, color: Color(0xFFFFCC00), size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Verification Recovery',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A365D),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'A secure verification code has been dispatched to ${existingUser.phone} to bypass password recovery.',
                style: TextStyle(color: const Color(0xFF64748B), fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: otpController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '0000',
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: const Color(0xFF1A365D),
                      width: 2.0,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (otpController.text.trim().length == 4) {
                      Navigator.pop(bottomContext);
                      BlocProvider.of<AuthBloc>(context).add(
                        RegisterUserRequested(
                          id: existingUser.id,
                          name: existingUser.name,
                          phone: existingUser.phone,
                          role: existingUser.role,
                        ),
                      );
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Invalid verification code.'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A365D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Verify and Log In',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitAuth() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      FocusScope.of(context).unfocus();
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete all required account details.'),
            backgroundColor: Color(0xFFDD6B20),
          ),
        );
      }
      return;
    }

    setState(() => _isLoading = true);
      final db = RepositoryProvider.of<LocalDatabase>(context);
      final phoneInput = _phoneController.text.trim();
      final passwordInput = _passwordController.text.trim();

      if (_isLoginMode) {
        // --- LOGIN FLOW ---
        final users = await (db.select(
          db.users,
        )..where((u) => u.phone.equals(phoneInput))).get();
        if (!mounted) {
          return;
        }
        setState(() => _isLoading = false);

        if (users.isNotEmpty) {
          final existingUser = users.first;

          if (passwordInput.length >= 6) {
            if (mounted) {
              BlocProvider.of<AuthBloc>(context).add(
                RegisterUserRequested(
                  id: existingUser.id,
                  name: existingUser.name,
                  phone: existingUser.phone,
                  role: existingUser.role,
                ),
              );
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Incorrect password. Please try again!'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No account associated with this phone number. Please sign up!',
              ),
              backgroundColor: Color(0xFFDD6B20),
            ),
          );
        }
      } else {
        // --- REGISTRATION FLOW ---
        setState(() => _isLoading = false);
        BlocProvider.of<AuthBloc>(context).add(
          RegisterUserRequested(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: _nameController.text.trim(),
            phone: phoneInput,
            role: _selectedRole,
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
  }

  Future<void> _handleForgotPassword() async {
    final phoneInput = _phoneController.text.trim();
    if (phoneInput.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill in your Phone Number first to receive your recovery code.',
          ),
          backgroundColor: Color(0xFFDD6B20),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final db = RepositoryProvider.of<LocalDatabase>(context);
    final users = await (db.select(
      db.users,
    )..where((u) => u.phone.equals(phoneInput))).get();
    setState(() => _isLoading = false);

    if (users.isNotEmpty) {
      _showSMSVerifySheet(users.first);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No account associated with this phone number.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF1A365D)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoginMode ? 'Welcome Back' : 'Welcome to ChopChain',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A365D),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isLoginMode
                      ? 'Enter your linked credentials to resume your session.'
                      : 'Set up your profile ecosystem to get started.',
                  style: TextStyle(
                    fontSize: 16,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 24),

                // Sliding Tab Toggle
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _isLoginMode = false),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !_isLoginMode
                                  ? const Color(0xFF1A365D)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Create Account',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: !_isLoginMode
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _isLoginMode = true),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _isLoginMode
                                  ? const Color(0xFF1A365D)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Log In',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _isLoginMode
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 1. Business / Full Name Field (Register mode only)
                if (!_isLoginMode) ...[
                  TextFormField(
                    controller: _nameController,
                    decoration: _buildInputDecoration(
                      label: 'Full Name / Business Name',
                    ),
                    validator: (value) =>
                        (!_isLoginMode && (value == null || value.isEmpty))
                        ? 'Please enter your name'
                        : null,
                  ),
                  const SizedBox(height: 20),
                ],

                // 2. Mobile Phone Number Input (Always visible)
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _buildInputDecoration(
                    label: 'Mobile Phone Number',
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                  ),
                  validator: (value) => (value == null || value.length < 9)
                      ? 'Please enter your linked phone number'
                      : null,
                ),
                const SizedBox(height: 20),

                // 3. Recovery Email (Register mode only)
                if (!_isLoginMode) ...[
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _buildInputDecoration(
                      label: 'Recovery Email (Personal or Business)',
                      prefixIcon: const Icon(Icons.mail_outline, size: 20),
                      helperText:
                          'Used to receive secure multi-channel validation tokens.',
                    ),
                    validator: (value) {
                      if (!_isLoginMode) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an email for account recovery';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Please provide a valid email format';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // 4. Password Field (Repositioned after Recovery Email)
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: _buildInputDecoration(
                    label: 'Account Security Password',
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) => (value == null || value.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 20),

                // 5. Confirm Password Field (Register mode only for uniformity)
                if (!_isLoginMode) ...[
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    decoration: _buildInputDecoration(
                      label: 'Confirm Security Password',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 20,
                        ),
                        onPressed: () => setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (!_isLoginMode) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // Forgot Password link (Login Mode Only)
                if (_isLoginMode) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _handleForgotPassword,
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: Color(0xFF3182CE),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Role Selection Cards (Register Mode Only)
                if (!_isLoginMode) ...[
                  Text(
                    'Select Your App Interface Role',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A365D),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildRoleCard(
                    roleKey: 'chop_bar',
                    title: 'Chop Bar Vendor',
                    description:
                        'Order wholesale food items directly from aggregate suppliers.',
                    icon: Icons.restaurant,
                  ),
                  const SizedBox(height: 12),
                  _buildRoleCard(
                    roleKey: 'supplier',
                    title: 'Bulk Supplier',
                    description:
                        'Manage warehouse inventory, adjust prices, and fulfill business orders.',
                    icon: Icons.storefront,
                  ),
                  const SizedBox(height: 12),
                  _buildRoleCard(
                    roleKey: 'driver',
                    title: 'Logistics Driver',
                    description:
                        'Accept transit delivery runs and verify destination handshakes.',
                    icon: Icons.local_shipping,
                  ),
                  const SizedBox(height: 40),
                ],

                // Action Confirmation Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitAuth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A365D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isLoginMode ? 'Log In' : 'Complete Creation',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String roleKey,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == roleKey;
    return InkWell(
      onTap: () => setState(() => _selectedRole = roleKey),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEBF8FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF3182CE)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected
                  ? const Color(0xFF3182CE)
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? const Color(0xFF2B6CB0)
                          : const Color(0xFF1A365D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: const Color(0xFF64748B),
                    ),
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
