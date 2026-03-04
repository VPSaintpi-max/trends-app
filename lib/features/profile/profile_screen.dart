import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/providers/theme_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text('Profile',
            style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Avatar section
            _AvatarSection()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: -0.1),

            const SizedBox(height: 24),

            // Stats row
            _StatsRow()
                .animate()
                .fadeIn(delay: 100.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // Menu sections
            _MenuSection(
              title: 'Заказы',
              items: [
                _MenuItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Мои заказы',
                  trailing: _Badge('3'),
                  onTap: () => context.push('/orders'),
                ),
                _MenuItem(
                  icon: Icons.local_shipping_outlined,
                  label: 'Отследить доставку',
                  onTap: () => context.push('/orders'),
                ),
              ],
            ).animate().fadeIn(delay: 150.ms),

            _MenuSection(
              title: 'Аккаунт',
              items: [
                _MenuItem(
                  icon: Icons.person_outline,
                  label: 'Личные данные',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.location_on_outlined,
                  label: 'Адреса доставки',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.credit_card_outlined,
                  label: 'Способы оплаты',
                  onTap: () {},
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),

            _MenuSection(
              title: 'Настройки',
              items: [
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  label: 'Уведомления',
                  trailing: _Toggle(),
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.language_outlined,
                  label: 'Язык',
                  trailingText: 'Русский',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.dark_mode_outlined,
                  label: 'Тёмная тема',
                  trailing: _ThemeToggle(ref: ref),
                  onTap: () => ref.read(themeProvider.notifier).toggle(),
                ),
              ],
            ).animate().fadeIn(delay: 250.ms),

            _MenuSection(
              title: 'Поддержка',
              items: [
                _MenuItem(
                  icon: Icons.help_outline,
                  label: 'Центр помощи',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.info_outline,
                  label: 'О приложении Trends',
                  trailingText: 'v1.0.0',
                  onTap: () {},
                ),
              ],
            ).animate().fadeIn(delay: 300.ms),

            // Sign out
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: OutlinedButton.icon(
                onPressed: () => _showSignOutDialog(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF3B5C),
                  side:
                      const BorderSide(color: Color(0xFFFF3B5C), width: 1.5),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Выйти',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ).animate().fadeIn(delay: 350.ms),
          ],
        ),
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Выйти из аккаунта?'),
        content: const Text('Вы будете выключены из своего аккаунта.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) context.go('/');
            },
            child: const Text('Выйти',
                style: TextStyle(
                    color: Color(0xFFFF3B5C),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── Avatar section ────────────────────────────────────────────────────────

class _AvatarSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'user@trends.app';
    final initial = email[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF3B5C), Color(0xFFFF8C42)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A1A1A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit,
                      color: Colors.white70, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            user?.userMetadata?['full_name'] as String? ?? 'Trends User',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: const TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ─── Stats row ─────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Stat(label: 'Orders', value: '3'),
            _Divider(),
            _Stat(label: 'Delivered', value: '1'),
            _Divider(),
            _Stat(label: 'Saved', value: '\$24'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Color(0xFFFF3B5C),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: const Color(0xFF2A2A2A));
  }
}

// ─── Menu section ──────────────────────────────────────────────────────────

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: List.generate(items.length, (i) {
                final isLast = i == items.length - 1;
                return Column(
                  children: [
                    items[i],
                    if (!isLast)
                      const Divider(
                        height: 1,
                        indent: 56,
                        color: Color(0xFF2A2A2A),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final String? trailingText;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white70, size: 18),
      ),
      title: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 14)),
      trailing: trailing ??
          (trailingText != null
              ? Text(trailingText!,
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 13))
              : const Icon(Icons.chevron_right,
                  color: Colors.white24, size: 20)),
    );
  }
}

// ─── Small widgets ─────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String count;
  const _Badge(this.count);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B5C),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(count,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold)),
    );
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  const _Toggle({this.value = false});

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: (_) {},
      activeThumbColor: const Color(0xFFFF3B5C),
      activeTrackColor: const Color(0xFFFF3B5C).withValues(alpha: 0.4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _ThemeToggle extends ConsumerWidget {
  final WidgetRef ref;
  const _ThemeToggle({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef r) {
    final isDark = r.watch(themeProvider) == ThemeMode.dark;
    return Switch(
      value: isDark,
      onChanged: (_) => r.read(themeProvider.notifier).toggle(),
      activeThumbColor: const Color(0xFFFF3B5C),
      activeTrackColor: const Color(0xFFFF3B5C).withValues(alpha: 0.4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
