import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme.dart';
import '../services/supabase_service.dart';

/// Forgot Password Screen with OTP Flow
///
/// 3-Step Process:
/// 1. Enter email → OTP sent to email
/// 2. Enter 6-digit OTP code
/// 3. Set new password
class ForgotPasswordOTPScreen extends StatefulWidget {
  const ForgotPasswordOTPScreen({super.key});

  @override
  State<ForgotPasswordOTPScreen> createState() => _ForgotPasswordOTPScreenState();
}

class _ForgotPasswordOTPScreenState extends State<ForgotPasswordOTPScreen> {
  // Step control: 1 = email, 2 = OTP, 3 = new password
  int _step = 1;

  // Controllers
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Form keys
  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  // State
  bool _isLoading = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _notify(String message, {bool isError = false}) {
    setState(() {
      if (isError) {
        _error = message;
        _success = null;
      } else {
        _success = message;
        _error = null;
      }
    });
  }

  // ── Step 1: Send OTP ─────────────────────────────────────────
  Future<void> _sendOTP() async {
    if (!_emailFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });

    try {
      await SupabaseService.sendPasswordResetOTP(_emailController.text.trim());
      setState(() {
        _step = 2;
        _success = '✅ Check your email for the verification code';
      });
    } on AuthException catch (e) {
      // Check if it's the OTP disabled error
      if (e.message.contains('otp') && e.message.contains('disabled')) {
        _notify(
          '⚠️ Email OTP is not enabled. Please check your email for a password reset link instead.',
          isError: true,
        );
      } else {
        _notify(_friendlyError(e.message), isError: true);
      }
    } catch (e) {
      _notify('Failed to send code. Please try again.', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ── Step 2: Verify OTP ───────────────────────────────────────
  Future<void> _verifyOTP() async {
    final otpLength = _otpController.text.trim().length;
    if (otpLength < 6 || otpLength > 8) {
      _notify('Please enter the complete code', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });

    try {
      await SupabaseService.verifyOTP(
        _emailController.text.trim(),
        _otpController.text.trim(),
      );
      setState(() {
        _step = 3;
        _success = '✅ Code verified! Set your new password';
      });
    } on AuthException catch (e) {
      _notify(_friendlyError(e.message), isError: true);
    } catch (e) {
      _notify('Invalid or expired code. Please try again.', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ── Step 3: Update Password ──────────────────────────────────
  Future<void> _updatePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await SupabaseService.updatePassword(_newPasswordController.text.trim());
      
      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Password updated! Please sign in with your new password.'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 3),
        ),
      );
      
      // Navigate back to login
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      _notify(_friendlyError(e.message), isError: true);
    } catch (e) {
      _notify('Failed to update password. Please try again.', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _friendlyError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('rate limit') || lower.contains('too many')) {
      return '⏳ Too many attempts. Please wait a few minutes.';
    }
    if (lower.contains('invalid') || lower.contains('expired')) {
      return '❌ Invalid or expired code. Please try again.';
    }
    if (lower.contains('user not found')) {
      return '❌ No account found with this email.';
    }
    return raw;
  }

  // ── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.getBgGradient(context)),
        child: Stack(
          children: [
            Positioned(
              top: -120, right: -120,
              child: _glow(AppColors.primary, 360),
            ),
            Positioned(
              bottom: -160, left: -100,
              child: _glow(AppColors.primaryDeep, 420),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_rounded, color: AppColors.getTextPrimary(context)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Container(
                            padding: const EdgeInsets.all(36),
                            decoration: BoxDecoration(
                              color: AppColors.getSurface(context).withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.getDivider(context)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.4),
                                  blurRadius: 40,
                                  offset: const Offset(0, 20),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Step indicator
                                _buildStepIndicator(),
                                const SizedBox(height: 28),

                                // Icon
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [AppColors.primary, AppColors.primaryDeep],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(alpha: 0.5),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Icon(_stepIcon(), color: Colors.white, size: 30),
                                ),
                                const SizedBox(height: 20),

                                // Title
                                Text(
                                  _stepTitle(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.getTextPrimary(context),
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Subtitle
                                Text(
                                  _stepSubtitle(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.getTextMuted(context),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 28),

                                // Step content
                                if (_step == 1) _buildEmailStep(),
                                if (_step == 2) _buildOTPStep(),
                                if (_step == 3) _buildPasswordStep(),

                                // Messages
                                if (_error != null) ...[
                                  const SizedBox(height: 16),
                                  _buildMessage(_error!, isError: true),
                                ],
                                if (_success != null && _error == null) ...[
                                  const SizedBox(height: 16),
                                  _buildMessage(_success!, isError: false),
                                ],

                                const SizedBox(height: 24),

                                // Action button
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _stepAction(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      disabledBackgroundColor:
                                          AppColors.primary.withValues(alpha: 0.5),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                            ),
                                          )
                                        : Text(
                                            _stepButtonLabel(),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),

                                // Resend OTP (step 2 only)
                                if (_step == 2) ...[
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: _isLoading ? null : _sendOTP,
                                    child: const Text(
                                      "Didn't receive code? Resend",
                                      style: TextStyle(color: AppColors.primarySoft),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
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

  // ── Step Widgets ─────────────────────────────────────────────

  Widget _buildEmailStep() {
    return Form(
      key: _emailFormKey,
      child: TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        style: TextStyle(color: AppColors.getTextPrimary(context)),
        decoration: InputDecoration(
          labelText: 'Email Address',
          hintText: 'Enter your registered email',
          prefixIcon: const Icon(Icons.email_outlined),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Enter your email';
          if (!v.contains('@')) return 'Enter a valid email';
          return null;
        },
      ),
    );
  }

  Widget _buildOTPStep() {
    // Use 6 digits for better UI fit (Supabase supports both 6 and 8)
    const otpLength = 6;
    
    return Column(
      children: [
        // OTP boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(otpLength, (i) => _OTPBox(
            index: i,
            controller: _otpController,
            onChanged: (val) => setState(() {}),
            totalBoxes: otpLength,
          )),
        ),
        const SizedBox(height: 12),
        Text(
          'Code sent to ${_emailController.text}',
          style: TextStyle(
            color: AppColors.getTextMuted(context),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStep() {
    return Form(
      key: _passwordFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _newPasswordController,
            obscureText: _obscureNew,
            style: TextStyle(color: AppColors.getTextPrimary(context)),
            decoration: InputDecoration(
              labelText: 'New Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Enter new password';
              if (v.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirm,
            style: TextStyle(color: AppColors.getTextPrimary(context)),
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Confirm your password';
              if (v != _newPasswordController.text) return 'Passwords do not match';
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────

  IconData _stepIcon() => [
    Icons.email_outlined,
    Icons.pin_outlined,
    Icons.lock_reset_outlined,
  ][_step - 1];

  String _stepTitle() => [
    'Find Your Account',
    'Enter Verification Code',
    'Reset Password',
  ][_step - 1];

  String _stepSubtitle() => [
    'Enter your email and we\'ll send a 6-digit code',
    'Enter the 6-digit code sent to your email',
    'Create a strong new password for your account',
  ][_step - 1];

  String _stepButtonLabel() => [
    'Send Code',
    'Verify Code',
    'Update Password',
  ][_step - 1];

  VoidCallback _stepAction() => [_sendOTP, _verifyOTP, _updatePassword][_step - 1];

  Widget _buildStepIndicator() {
    return Row(
      children: List.generate(3, (i) {
        final active = i + 1 <= _step;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.getDivider(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMessage(String msg, {required bool isError}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isError ? Colors.red.shade200 : Colors.green.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? Colors.red : Colors.green,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(
                color: isError ? Colors.red : Colors.green,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.35), Colors.transparent],
          ),
        ),
      ),
    );
  }
}

// ── Individual OTP Box ───────────────────────────────────────────
class _OTPBox extends StatelessWidget {
  final int index;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int totalBoxes;

  const _OTPBox({
    required this.index,
    required this.controller,
    required this.onChanged,
    this.totalBoxes = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 56,
      child: TextField(
        maxLength: 1,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.getTextPrimary(context),
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppColors.getSurfaceAlt(context),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.getDivider(context)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
        onChanged: (val) {
          // Build full OTP string
          final currentText = controller.text;
          final newText = currentText.padRight(totalBoxes, ' ').split('');
          newText[index] = val.isEmpty ? ' ' : val;
          controller.text = newText.join('').trim();

          // Move focus
          if (val.isNotEmpty && index < totalBoxes - 1) {
            FocusScope.of(context).nextFocus();
          } else if (val.isEmpty && index > 0) {
            FocusScope.of(context).previousFocus();
          }
          
          onChanged(val);
        },
      ),
    );
  }
}
