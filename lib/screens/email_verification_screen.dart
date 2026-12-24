import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/services/firebase_service.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:provider/provider.dart';

/// Localized (TR/EN) verification gate shown to signed-in users whose email
/// address is not yet verified. Guest mode bypasses this screen completely.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  static const int _resendCooldownSeconds = 60;

  bool _checking = false;
  bool _resending = false;
  int _cooldown = 0;
  Timer? _cooldownTimer;

  String? _noticeText;
  bool _noticeIsError = false;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _checkVerified() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _noticeText = null;
    });

    try {
      final verified = await appProviderOf(context).checkEmailVerified();
      if (!mounted) return;
      if (!verified) {
        final s = AppStrings.read(context);
        setState(() {
          _noticeText = s.verifyEmailNotYet;
          _noticeIsError = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final s = AppStrings.read(context);
      setState(() {
        _noticeText = FirebaseService.formatAuthError(e, s);
        _noticeIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _checking = false);
      }
    }
  }

  Future<void> _resendEmail() async {
    if (_resending || _cooldown > 0) return;
    setState(() {
      _resending = true;
      _noticeText = null;
    });

    try {
      await appProviderOf(context).sendVerificationEmail();
      if (!mounted) return;
      final s = AppStrings.read(context);
      _startCooldown();
      setState(() {
        _noticeText = s.verifyEmailResent;
        _noticeIsError = false;
      });
    } catch (e) {
      if (!mounted) return;
      final s = AppStrings.read(context);
      setState(() {
        _noticeText = FirebaseService.formatAuthError(e, s);
        _noticeIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _resending = false);
      }
    }
  }

  Future<void> _signOut() async {
    final s = AppStrings.read(context);
    try {
      await appProviderOf(context).signOut();
    } catch (_) {
      if (mounted) {
        setState(() {
          _noticeText = s.signOutError;
          _noticeIsError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final provider = appProviderOf(context);
    final email = context.select<AppProvider, String?>((p) => p.userEmail) ?? '';

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            // Top-right UI locale toggle (TR ↔ EN)
            Positioned(
              top: 14,
              right: 18,
              child: Tooltip(
                message: s.switchUiLanguageTooltip,
                child: HoverInteractive(
                  onTap: provider.toggleUiLocale,
                  builder: (context, hovered, _) => AnimatedContainer(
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
                  constraints: const BoxConstraints(maxWidth: 410),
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
                              fontSize: 30,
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
                      const SizedBox(height: 20),

                      // Verification card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.border, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: c.accentSoft,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: c.accent.withValues(alpha: 0.25),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.mark_email_unread_outlined,
                                  size: 22,
                                  color: c.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.verifyEmailTitle,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.verifyEmailBody,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: c.textSecondary,
                                height: 1.55,
                              ),
                            ),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: c.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: c.border, width: 1),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.alternate_email_rounded,
                                      size: 16,
                                      color: c.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Inline feedback banner
                            AnimatedSize(
                              duration: AppMotion.fast,
                              curve: AppMotion.curve,
                              alignment: Alignment.topCenter,
                              child: _noticeText != null
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 14),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _noticeIsError
                                              ? c.destructiveSoft
                                              : c.accentSoft,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: (_noticeIsError
                                                    ? c.destructive
                                                    : c.accent)
                                                .withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          _noticeText!,
                                          style: TextStyle(
                                            color: _noticeIsError
                                                ? c.destructive
                                                : c.accent,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            const SizedBox(height: 18),

                            // Primary CTA: "Doğruladım, devam et" / "I verified, continue"
                            SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: _checking ? null : _checkVerified,
                                child: _checking
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: c.accentOnSolid,
                                        ),
                                      )
                                    : Text(s.verifyEmailContinue),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Secondary CTA: "Tekrar gönder" / "Resend email" (60s cooldown)
                            SizedBox(
                              height: 42,
                              child: OutlinedButton(
                                onPressed: (_resending || _cooldown > 0)
                                    ? null
                                    : _resendEmail,
                                child: _resending
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: c.textSecondary,
                                        ),
                                      )
                                    : Text(
                                        _cooldown > 0
                                            ? s.verifyEmailResendWait(_cooldown)
                                            : s.verifyEmailResend,
                                      ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Sign out
                            TextButton.icon(
                              onPressed: _checking ? null : _signOut,
                              icon: Icon(
                                Icons.logout_rounded,
                                size: 16,
                                color: c.textMuted,
                              ),
                              label: Text(
                                s.signOutConfirm,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: c.textSecondary,
                                ),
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
