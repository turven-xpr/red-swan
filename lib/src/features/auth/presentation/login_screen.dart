import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/onboarding_pref.dart';
import '../../../core/providers.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/i18n/translations.dart';
import '../../streak/data/streak_provider.dart';
import '../../study/data/lesson_progress_provider.dart';
import '../application/auth_service.dart';
import '../../../core/widgets/animations/premium_animations.dart';

/// Post-onboarding sign-up / sign-in screen to save learner progress.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _busyGoogle = false;
  String? _error;

  Future<void> _signIn(Future<AuthUser?> Function() fn, void Function(bool) busy) async {
    setState(() {
      _error = null;
    });
    busy(true);
    try {
      final user = await fn();
      if (!mounted) return;
      if (user == null) {
        setState(() => _error = 'Sign in was canceled.');
      } else {
        // Persist onboarding choices to cloud and pull any existing progress.
        try {
          final auth = ref.read(authServiceProvider);
          final onboarding = ref.read(onboardingPrefsProvider);
          await auth.syncProfile(
            nativeLanguage: onboarding.nativeLanguage,
            reason: onboarding.reason.name,
            targetLevel: (onboarding.startLevel ?? StartLevel.a0)
                .name
                .toUpperCase(),
            dailyGoalMinutes: onboarding.dailyGoalMinutes,
          );
          await ref.read(lessonProgressProvider.notifier).syncFromCloud();
          await ref.read(streakProvider.notifier).syncFromCloud();
        } catch (_) {}
        if (!mounted) return;
        ref.invalidate(currentUserProvider);
        context.go('/');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) busy(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  StaggerCascade(
                    children: [
                      Center(
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: const Image(
                              image: AssetImage('assets/brand/logo_nav.png'),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Jervey',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign up with Google to save your learning progress.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  StaggerCascade(
                    children: [
                      // Primary action — M3 idiom: FilledButton (high emphasis).
                      SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          icon: Image.asset(
                            'assets/brand/google_logo.png',
                            width: 22,
                            height: 22,
                          ),
                          label: Text(_busyGoogle
                              ? t(context, Str.loginOpening)
                              : t(context, Str.loginWithGoogle)),
                          onPressed: _busyGoogle
                              ? null
                              : () => _signIn(
                                    () => ref.read(authServiceProvider).signInWithGoogle(),
                                    (b) => setState(() => _busyGoogle = b),
                                  ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        t(context, Str.loginAccept),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
