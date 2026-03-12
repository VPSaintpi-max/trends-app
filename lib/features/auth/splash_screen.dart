import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/product_service.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/l10n/app_strings.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String? _statusKey; // 'scanning' | 'found' | null

  String _resolveStatus(S s) {
    if (_statusKey == 'scanning') return s.splashScanning;
    if (_statusKey == 'found') return s.splashFound;
    return s.splashTagline;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() => _statusKey = 'scanning');

    try {
      await ref.read(trendingProductsProvider.future);
      if (!mounted) return;
      setState(() => _statusKey = 'found');
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Text(
              'TRENDS',
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w900,
                letterSpacing: 10,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [Color(0xFFFF3B5C), Color(0xFFFF8C42)],
                  ).createShader(
                    const Rect.fromLTWH(0, 0, 300, 60),
                  ),
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.3, duration: 600.ms, curve: Curves.easeOut),

            const SizedBox(height: 8),

            // Tagline
            Text(
              ref.s.splashTagline,
              style: TextStyle(
                color: context.appSubtext,
                fontSize: 14,
                letterSpacing: 1.5,
              ),
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 500.ms),

            const SizedBox(height: 60),

            // Loading dots
            _LoadingDots()
                .animate()
                .fadeIn(delay: 600.ms),

            const SizedBox(height: 20),

            // Status text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Text(
                _resolveStatus(ref.s),
                key: ValueKey(_statusKey),
                style: TextStyle(
                  color: context.appSubtext,
                  fontSize: 13,
                ),
              ),
            ).animate().fadeIn(delay: 700.ms),

          ],
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i / 3;
            final opacity = ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
            final scale = 0.5 + opacity * 0.5;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8 * scale,
              height: 8 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF3B5C).withValues(alpha: opacity.clamp(0.2, 1.0)),
              ),
            );
          }),
        );
      },
    );
  }
}

class _SourceBadge extends StatelessWidget {
  final String emoji;
  final String name;

  const _SourceBadge(this.emoji, this.name);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: context.appBorder.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$emoji $name',
        style: TextStyle(color: context.appHint, fontSize: 12),
      ),
    );
  }
}
