import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/providers/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  /// Куда вернуться после входа
  final String? returnTo;

  const AuthScreen({super.key, this.returnTo});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _loading = false;

  Future<void> _signIn(Future<void> Function() method) async {
    setState(() => _loading = true);
    try {
      await method();
      // Supabase откроет браузер — ждём callback через deep link
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign in failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    // Если уже вошёл — сразу редиректим
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(isLoggedInProvider)) {
        context.go(widget.returnTo ?? '/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Следим за входом — как только вошёл, уходим с экрана
    ref.listen(authStateProvider, (_, next) {
      next.whenData((state) {
        if (state.event == AuthChangeEvent.signedIn && mounted) {
          context.go(widget.returnTo ?? '/home');
        }
      });
    });

    final auth = ref.read(authServiceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Logo
              Text(
                'TRENDS',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 10,
                  foreground: Paint()
                    ..shader = const LinearGradient(
                      colors: [Color(0xFFFF3B5C), Color(0xFFFF8C42)],
                    ).createShader(const Rect.fromLTWH(0, 0, 280, 60)),
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 0.3, duration: 600.ms, curve: Curves.easeOut),

              const SizedBox(height: 12),

              Text(
                'Discover what\'s trending before everyone else',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 14,
                  height: 1.5,
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 500.ms),

              const Spacer(flex: 2),

              // Buttons
              if (_loading)
                const CircularProgressIndicator(color: Color(0xFFFF3B5C))
              else ...[
                _SocialButton(
                  label: 'Continue with Google',
                  icon: _GoogleIcon(),
                  backgroundColor: Colors.white,
                  textColor: Colors.black87,
                  onTap: () => _signIn(auth.signInWithGoogle),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),

                const SizedBox(height: 12),

                _SocialButton(
                  label: 'Continue with Apple',
                  icon: const Icon(Icons.apple, color: Colors.white, size: 22),
                  backgroundColor: const Color(0xFF1C1C1E),
                  textColor: Colors.white,
                  border: Border.all(color: Colors.white24),
                  onTap: () => _signIn(auth.signInWithApple),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),

                const SizedBox(height: 12),

                _SocialButton(
                  label: 'Continue with Facebook',
                  icon: const Icon(Icons.facebook, color: Colors.white, size: 22),
                  backgroundColor: const Color(0xFF1877F2),
                  textColor: Colors.white,
                  onTap: () => _signIn(auth.signInWithFacebook),
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
              ],

              const SizedBox(height: 24),

              // Guest mode
              GestureDetector(
                onTap: () => context.go('/home'),
                child: Text(
                  'Continue as guest',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white30,
                  ),
                ),
              ).animate().fadeIn(delay: 800.ms),

              const Spacer(),

              Text(
                'By continuing you agree to our Terms & Privacy Policy',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.25),
                  fontSize: 11,
                ),
              ).animate().fadeIn(delay: 900.ms),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final Color backgroundColor;
  final Color textColor;
  final BoxBorder? border;
  final VoidCallback onTap;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: border,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 24, height: 24, child: icon),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF4285F4),
      ),
      textAlign: TextAlign.center,
    );
  }
}
