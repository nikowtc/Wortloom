import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/services/firebase_service.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Editorial minimal Sign In / Sign Up & Guest entry screen.
///
/// Navigation to [HomeScreen] is driven reactively by [AppProvider.hasSession]
/// in [WortloomApp] so the navigator stack never becomes stale on sign-out.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _isSignUp = false;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _setMode(bool signUp) {
    if (_isSignUp == signUp || _loading) return;
    setState(() {
      _isSignUp = signUp;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final s = AppStrings.read(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = s.errEmptyCredentials);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _error = s.errInvalidEmailFormat);
      return;
    }

    if (_isSignUp) {
      if (password.length < 6) {
        setState(() => _error = s.errPasswordTooShort);
        return;
      }
      if (_confirmController.text != password) {
        setState(() => _error = s.errPasswordMismatch);
        return;
      }
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final provider = appProviderOf(context);
      if (_isSignUp) {
        await provider.signUp(email, password);
      } else {
        await provider.signIn(email, password);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = FirebaseService.formatAuthError(e, AppStrings.read(context)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmGuestMode() async {
    final c = WortloomColors.of(context);
    final s = AppStrings.read(context);

    final confirmed = await showWortloomDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.devices_outlined, size: 19, color: c.accent),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                s.guestDialogTitle,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: c.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          s.guestDialogBody,
          style: TextStyle(
            fontSize: 14,
            color: c.textSecondary,
            height: 1.55,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.continueAsGuest),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await appProviderOf(context).enterGuestMode();
    }
  }

  Future<void> _openForgotPasswordDialog() async {
    final s = AppStrings.read(context);
    final sent = await showWortloomDialog<bool>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        initialEmail: _emailController.text.trim(),
      ),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.resetEmailSent),
          duration: const Duration(milliseconds: 3000),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final provider = appProviderOf(context);

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            // Top-right quiet UI locale toggle (TR ↔ EN)
            Positioned(
              top: 14,
              right: 18,
              child: Tooltip(
                message: s.switchUiLanguageTooltip,
                child: HoverInteractive(
                  onTap: provider.toggleUiLocale,
                  builder: (context, hovered, pressed) => AnimatedContainer(
                    duration: AppMotion.fast,
                    curve: AppMotion.curve,
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: hovered ? c.surfaceHover : c.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: hovered ? c.borderStrong : c.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.translate_rounded, size: 14, color: c.textMuted),
                        const SizedBox(width: 5),
                        Text(
                          s.isTr ? 'TR' : 'EN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Brand mark
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'Wortloom',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -1.0,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: c.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.appTagline,
                        style: TextStyle(
                          fontSize: 14,
                          color: c.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Auth card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.border, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Segmented Sign In / Sign Up switch
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: c.surfaceSubtle,
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(color: c.border, width: 1),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _AuthModeTab(
                                      label: s.signIn,
                                      active: !_isSignUp,
                                      onTap: () => _setMode(false),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: _AuthModeTab(
                                      label: s.signUp,
                                      active: _isSignUp,
                                      onTap: () => _setMode(true),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Email
                            Text(
                              s.emailLabel,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _emailController,
                              style: TextStyle(fontSize: 14.5, color: c.textPrimary),
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              onChanged: (_) {
                                if (_error != null) setState(() => _error = null);
                              },
                              onSubmitted: (_) => _passwordFocus.requestFocus(),
                              decoration: InputDecoration(
                                hintText: s.emailHint,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Password
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  s.passwordLabel,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const Spacer(),
                                if (!_isSignUp)
                                  HoverInteractive(
                                    onTap: _loading ? null : _openForgotPasswordDialog,
                                    builder: (context, hovered, _) => Text(
                                      s.forgotPassword,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: hovered
                                            ? c.accent
                                            : c.accent.withValues(alpha: 0.85),
                                        decoration: hovered
                                            ? TextDecoration.underline
                                            : TextDecoration.none,
                                        decorationColor: c.accent,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              style: TextStyle(fontSize: 14.5, color: c.textPrimary),
                              obscureText: _obscurePassword,
                              textInputAction: _isSignUp
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              autofillHints: [
                                _isSignUp
                                    ? AutofillHints.newPassword
                                    : AutofillHints.password,
                              ],
                              onChanged: (_) {
                                if (_error != null) setState(() => _error = null);
                              },
                              onSubmitted: (_) {
                                if (_isSignUp) {
                                  _confirmFocus.requestFocus();
                                } else if (!_loading) {
                                  _submit();
                                }
                              },
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 18,
                                    color: c.textMuted,
                                  ),
                                  tooltip: _obscurePassword
                                      ? s.showPassword
                                      : s.hidePassword,
                                ),
                              ),
                            ),

                            // Confirm password (only in Sign Up mode, smoothly revealed)
                            AnimatedSize(
                              duration: AppMotion.normal,
                              curve: AppMotion.curve,
                              alignment: Alignment.topCenter,
                              child: _isSignUp
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        const SizedBox(height: 14),
                                        Text(
                                          s.confirmPasswordLabel,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: c.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        TextField(
                                          controller: _confirmController,
                                          focusNode: _confirmFocus,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            color: c.textPrimary,
                                          ),
                                          obscureText: _obscureConfirm,
                                          textInputAction: TextInputAction.done,
                                          autofillHints: const [
                                            AutofillHints.newPassword,
                                          ],
                                          onChanged: (_) {
                                            if (_error != null) {
                                              setState(() => _error = null);
                                            }
                                          },
                                          onSubmitted: (_) {
                                            if (!_loading) _submit();
                                          },
                                          decoration: InputDecoration(
                                            hintText: '••••••••',
                                            suffixIcon: IconButton(
                                              onPressed: () => setState(
                                                () =>
                                                    _obscureConfirm = !_obscureConfirm,
                                              ),
                                              icon: Icon(
                                                _obscureConfirm
                                                    ? Icons.visibility_outlined
                                                    : Icons.visibility_off_outlined,
                                                size: 18,
                                                color: c.textMuted,
                                              ),
                                              tooltip: _obscureConfirm
                                                  ? s.showPassword
                                                  : s.hidePassword,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            // Error banner
                            AnimatedSize(
                              duration: AppMotion.fast,
                              curve: AppMotion.curve,
                              alignment: Alignment.topCenter,
                              child: _error != null
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 14),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: c.destructiveSoft,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: c.destructive.withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          _error!,
                                          style: TextStyle(
                                            color: c.destructive,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            const SizedBox(height: 18),

                            // Primary Submit CTA
                            SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: _loading ? null : _submit,
                                child: _loading
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: c.accentOnSolid,
                                        ),
                                      )
                                    : Text(_isSignUp ? s.createAccount : s.signIn),
                              ),
                            ),

                            // Subtle divider + Guest button ("Misafir" / "Guest")
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(child: Container(height: 1, color: c.divider)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    s.orDivider,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textMuted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(child: Container(height: 1, color: c.divider)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 42,
                              child: OutlinedButton.icon(
                                onPressed: _loading ? null : _confirmGuestMode,
                                icon: Icon(
                                  Icons.person_outline_rounded,
                                  size: 18,
                                  color: c.textSecondary,
                                ),
                                label: Text(s.guestButton),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AuthModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return HoverInteractive(
      onTap: onTap,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? c.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? c.border : Colors.transparent,
            width: 1,
          ),
        ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active
                  ? c.textPrimary
                  : (hovered ? c.textSecondary : c.textMuted),
            ),
          ),
        ),
      );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;

  const _ForgotPasswordDialog({required this.initialEmail});

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final s = AppStrings.read(context);
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      setState(() => _error = s.errInvalidEmailFormat);
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await appProviderOf(context).sendPasswordResetEmail(email);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = FirebaseService.formatAuthError(e, AppStrings.read(context));
          _sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.lock_reset_rounded, size: 20, color: c.accent),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              s.forgotPasswordTitle,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.forgotPasswordBody,
              style: TextStyle(
                fontSize: 13.5,
                color: c.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailController,
              autofocus: widget.initialEmail.isEmpty,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              style: TextStyle(fontSize: 14, color: c.textPrimary),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: s.emailHint,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: c.destructiveSoft,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: c.destructive.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: c.destructive,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _submit,
          child: _sending
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.accentOnSolid,
                  ),
                )
              : Text(s.sendResetLink),
        ),
      ],
    );
  }
}
