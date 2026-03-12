import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/providers/saved_address_provider.dart';
import '../../core/data/countries_data.dart';
import '../../models/delivery_address.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/theme_extensions.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.s;
    return Scaffold(
      backgroundColor: context.appBg,
      appBar: AppBar(
        title: Text(s.profile, style: TextStyle(color: context.appText)),
        backgroundColor: context.appBg,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _AvatarSection()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: -0.1),

            const SizedBox(height: 24),

            _StatsRow(s: s)
                .animate()
                .fadeIn(delay: 100.ms, duration: 400.ms),

            const SizedBox(height: 24),

            _MenuSection(
              title: s.orders,
              items: [
                _MenuItem(
                  icon: Icons.receipt_long_outlined,
                  label: s.myOrders,
                  trailing: _Badge('3'),
                  onTap: () => context.push('/orders'),
                ),
                _MenuItem(
                  icon: Icons.local_shipping_outlined,
                  label: s.trackDelivery,
                  onTap: () => context.push('/orders'),
                ),
              ],
            ).animate().fadeIn(delay: 150.ms),

            _MenuSection(
              title: s.account,
              items: [
                _MenuItem(
                  icon: Icons.person_outline,
                  label: s.personalInfo,
                  onTap: () => _showPersonalInfoSheet(context, ref, s),
                ),
                _SavedAddressTile(s: s, ref: ref, onTap: () => _showSavedAddressSheet(context, ref, s)),
                _MenuItem(
                  icon: Icons.credit_card_outlined,
                  label: s.paymentMethods,
                  onTap: () => _showPaymentMethodsSheet(context, s),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),

            _MenuSection(
              title: s.settings,
              items: [
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  label: s.notifications,
                  trailing: _Toggle(),
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.language_outlined,
                  label: s.language,
                  trailingText: s.currentLang,
                  onTap: () => _showLanguageSheet(context, ref, s),
                ),
                _MenuItem(
                  icon: Icons.dark_mode_outlined,
                  label: s.darkMode,
                  trailing: _ThemeToggle(ref: ref),
                  onTap: () => ref.read(themeProvider.notifier).toggle(),
                ),
              ],
            ).animate().fadeIn(delay: 250.ms),

            _MenuSection(
              title: s.support,
              items: [
                _MenuItem(
                  icon: Icons.help_outline,
                  label: s.helpCenter,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.info_outline,
                  label: s.about,
                  trailingText: 'v1.0.0',
                  onTap: () {},
                ),
              ],
            ).animate().fadeIn(delay: 300.ms),

            // Sign out
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: OutlinedButton.icon(
                onPressed: () => _showSignOutDialog(context, ref, s),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF3B5C),
                  side: const BorderSide(color: Color(0xFFFF3B5C), width: 1.5),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.logout, size: 18),
                label: Text(s.signOut,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ).animate().fadeIn(delay: 350.ms),
          ],
        ),
      ),
    );
  }

  void _showSavedAddressSheet(BuildContext context, WidgetRef ref, S s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _SavedAddressSheet(s: s),
    );
  }

  void _showPaymentMethodsSheet(BuildContext context, S s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PaymentMethodsSheet(s: s),
    );
  }

  void _showPersonalInfoSheet(BuildContext context, WidgetRef ref, S s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PersonalInfoSheet(s: s),
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref, S s) {
    final locale = ref.read(localeProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _LanguageSheet(currentCode: locale.languageCode, ref: ref, s: s),
    );
  }

  void _showSignOutDialog(BuildContext context, WidgetRef ref, S s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.signOutQ),
        content: Text(s.signOutMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) context.go('/');
            },
            child: Text(s.signOut,
                style: const TextStyle(
                    color: Color(0xFFFF3B5C),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── Language bottom sheet ─────────────────────────────────────────────────

class _LanguageSheet extends ConsumerWidget {
  final String currentCode;
  final WidgetRef ref;
  final S s;

  const _LanguageSheet({
    required this.currentCode,
    required this.ref,
    required this.s,
  });

  @override
  Widget build(BuildContext context, WidgetRef r) {
    final bg = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1A1A1A)
        : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            s.language,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          _LangOption(
            flag: '🇷🇺',
            name: 'Русский',
            code: 'ru',
            isSelected: currentCode == 'ru',
            onTap: () {
              ref.read(localeProvider.notifier).setLocale(const Locale('ru'));
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 12),
          _LangOption(
            flag: '🇺🇸',
            name: 'English',
            code: 'en',
            isSelected: currentCode == 'en',
            onTap: () {
              ref.read(localeProvider.notifier).setLocale(const Locale('en'));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  final String flag;
  final String name;
  final String code;
  final bool isSelected;
  final VoidCallback onTap;

  const _LangOption({
    required this.flag,
    required this.name,
    required this.code,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFF3B5C).withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFF3B5C)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 14),
            Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? const Color(0xFFFF3B5C)
                    : (isDark ? Colors.white : Colors.black87),
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFFFF3B5C), size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Avatar section ────────────────────────────────────────────────────────

class _AvatarSection extends StatefulWidget {
  @override
  State<_AvatarSection> createState() => _AvatarSectionState();
}

class _AvatarSectionState extends State<_AvatarSection> {
  String? _displayName;
  String? _avatarUrl;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    final user = Supabase.instance.client.auth.currentUser;
    _displayName = user?.userMetadata?['full_name'] as String?;
    _avatarUrl   = user?.userMetadata?['avatar_url'] as String?;
    _loadLocalName();
  }

  Future<void> _loadLocalName() async {
    if (_displayName != null) return;
    final prefs = await SharedPreferences.getInstance();
    final local = prefs.getString('profile_display_name');
    if (local != null && mounted) setState(() => _displayName = local);
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final ext  = picked.path.split('.').last;
      final path = 'avatars/${user.id}.$ext';
      final file = File(picked.path);

      await Supabase.instance.client.storage
          .from('profiles')
          .upload(path, file, fileOptions: const FileOptions(upsert: true));

      final url = Supabase.instance.client.storage
          .from('profiles')
          .getPublicUrl(path);

      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'avatar_url': url}),
      );

      setState(() => _avatarUrl = url);
    } catch (_) {
      // Supabase Storage не настроен — просто показываем локальный файл
      setState(() => _avatarUrl = null);
    } finally {
      setState(() => _uploading = false);
    }
  }

  void _editName(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ctrl = TextEditingController(text: _displayName ?? '');
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Изменить имя',
            style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Введите имя',
            hintStyle: TextStyle(
                color: isDark ? Colors.white38 : Colors.black38),
            filled: true,
            fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFF3B5C), width: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Отмена',
                style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black45)),
          ),
          TextButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              // Сохраняем локально всегда
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('profile_display_name', name);
              // Пробуем синхронизировать с Supabase
              try {
                await Supabase.instance.client.auth.updateUser(
                  UserAttributes(data: {'full_name': name}),
                );
              } catch (_) {}
              setState(() => _displayName = name);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Сохранить',
                style: TextStyle(
                    color: Color(0xFFFF3B5C),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'user@trends.app';
    final name = _displayName ?? 'Trends User';
    final initial = name[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Stack(
            children: [
              // Avatar circle
              GestureDetector(
                onTap: _pickAvatar,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: _uploading
                      ? const CircularProgressIndicator(
                          color: Color(0xFFFF3B5C), strokeWidth: 3)
                      : ClipOval(
                          child: _avatarUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: _avatarUrl!,
                                  fit: BoxFit.cover,
                                  width: 90,
                                  height: 90,
                                  placeholder: (context, url) => _InitialAvatar(initial: initial),
                                  errorWidget: (context, url, error) => _InitialAvatar(initial: initial),
                                )
                              : _InitialAvatar(initial: initial),
                        ),
                ),
              ),
              // Edit button
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF3B5C),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => _editName(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.edit, size: 14, color: Color(0xFFFF3B5C)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white38
                    : Colors.black38,
                fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String initial;
  const _InitialAvatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 90,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF3B5C), Color(0xFFFF8C42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(initial,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ─── Stats row ─────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final S s;
  const _StatsRow({required this.s});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Stat(label: s.orders, value: '3'),
            _Divider(),
            _Stat(label: s.trackDelivery.split(' ').first, value: '1'),
            _Divider(),
            _Stat(label: s.saved, value: '\$24'),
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
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white38
                    : Colors.black38,
                fontSize: 12)),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
        width: 1,
        height: 36,
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2A2A2A)
            : const Color(0xFFE0E0E0));
  }
}

// ─── Menu section ──────────────────────────────────────────────────────────

class _MenuSection extends StatelessWidget {
  final String title;
  final List<Widget> items;

  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                color: isDark ? Colors.white38 : Colors.black38,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: List.generate(items.length, (i) {
                final isLast = i == items.length - 1;
                return Column(
                  children: [
                    items[i],
                    if (!isLast)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? const Color(0xFF2A2A2A)
                            : const Color(0xFFE0E0E0),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon,
            color: isDark ? Colors.white70 : Colors.black54, size: 18),
      ),
      title: Text(label,
          style: TextStyle(
              color: isDark ? Colors.white : Colors.black87, fontSize: 14)),
      trailing: trailing ??
          (trailingText != null
              ? Text(trailingText!,
                  style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                      fontSize: 13))
              : Icon(Icons.chevron_right,
                  color: isDark ? Colors.white24 : Colors.black26, size: 20)),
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

class _Toggle extends StatefulWidget {
  const _Toggle();

  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  bool _value = false;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: _value,
      onChanged: (v) => setState(() => _value = v),
      activeThumbColor: const Color(0xFFFF3B5C),
      activeTrackColor: const Color(0xFFFF3B5C).withValues(alpha: 0.4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

// ─── Saved address tile ────────────────────────────────────────────────────

class _SavedAddressTile extends StatelessWidget {
  final S s;
  final WidgetRef ref;
  final VoidCallback onTap;
  const _SavedAddressTile({required this.s, required this.ref, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final addressAsync = ref.watch(savedAddressProvider);

    final subtitle = addressAsync.when(
      data: (addr) {
        if (addr == null) return null;
        final parts = [addr.city, addr.country].where((p) => p.isNotEmpty).join(', ');
        return '📍 $parts';
      },
      loading: () => null,
      error: (_, __) => null,
    );

    final hasAddress = addressAsync.valueOrNull != null;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.location_on_outlined,
            color: hasAddress ? const Color(0xFFFF3B5C) : (isDark ? Colors.white70 : Colors.black54),
            size: 18),
      ),
      title: Text(s.savedAddress,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14)),
      subtitle: Text(
        subtitle ?? s.noSavedAddress,
        style: TextStyle(
          color: hasAddress
              ? (isDark ? const Color(0xFFFF3B5C) : const Color(0xFFFF3B5C)).withValues(alpha: 0.8)
              : (isDark ? Colors.white38 : Colors.black38),
          fontSize: 12,
        ),
      ),
      trailing: Icon(Icons.chevron_right,
          color: isDark ? Colors.white24 : Colors.black26, size: 20),
    );
  }
}

// ─── Payment Methods Sheet ─────────────────────────────────────────────────

class _SavedCard {
  final String id;
  final String brand;
  final String last4;
  final String expiry;
  final String holder;
  bool isDefault;

  _SavedCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    required this.holder,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'brand': brand, 'last4': last4,
    'expiry': expiry, 'holder': holder, 'isDefault': isDefault,
  };

  factory _SavedCard.fromJson(Map<String, dynamic> j) => _SavedCard(
    id: j['id'] as String,
    brand: j['brand'] as String,
    last4: j['last4'] as String,
    expiry: j['expiry'] as String,
    holder: j['holder'] as String,
    isDefault: j['isDefault'] as bool? ?? false,
  );
}

class _PaymentMethodsSheet extends StatefulWidget {
  final S s;
  const _PaymentMethodsSheet({required this.s});

  @override
  State<_PaymentMethodsSheet> createState() => _PaymentMethodsSheetState();
}

class _PaymentMethodsSheetState extends State<_PaymentMethodsSheet> {
  static const _prefsKey = 'saved_cards';
  static const _googlePayKey = 'google_pay_enabled';

  List<_SavedCard> _cards = [];
  bool _googlePayEnabled = false;
  bool _showAddForm = false;
  bool _loaded = false;

  final _cardNumberCtrl = TextEditingController();
  final _holderCtrl     = TextEditingController();
  final _expiryCtrl     = TextEditingController();
  final _cvvCtrl        = TextEditingController();
  final _formKey        = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    final gpay = prefs.getBool(_googlePayKey) ?? false;
    if (!mounted) return;
    setState(() {
      _googlePayEnabled = gpay;
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _cards = list.map((e) => _SavedCard.fromJson(e as Map<String, dynamic>)).toList();
      }
      _loaded = true;
    });
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_cards.map((c) => c.toJson()).toList()));
    await prefs.setBool(_googlePayKey, _googlePayEnabled);
  }

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _holderCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  void _addCard() {
    if (!_formKey.currentState!.validate()) return;
    final raw = _cardNumberCtrl.text.replaceAll(' ', '');
    final brand = raw.startsWith('4') ? 'visa'
        : raw.startsWith('5') ? 'mastercard' : 'other';
    setState(() {
      _cards.add(_SavedCard(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        brand: brand,
        last4: raw.length >= 4 ? raw.substring(raw.length - 4) : '****',
        expiry: _expiryCtrl.text,
        holder: _holderCtrl.text.toUpperCase(),
      ));
      _showAddForm = false;
      _cardNumberCtrl.clear();
      _holderCtrl.clear();
      _expiryCtrl.clear();
      _cvvCtrl.clear();
    });
    _saveToPrefs();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(widget.s.cardAdded),
      backgroundColor: const Color(0xFFFF3B5C),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1A1A1A) : Colors.white;

    if (!_loaded) {
      return Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(48),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF3B5C)),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Header
            Row(
              children: [
                Text(s.paymentMethods,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    )),
                const Spacer(),
                if (!_showAddForm)
                  GestureDetector(
                    onTap: () => setState(() => _showAddForm = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3B5C).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        const Icon(Icons.add, color: Color(0xFFFF3B5C), size: 16),
                        const SizedBox(width: 4),
                        Text(s.addCard,
                            style: const TextStyle(
                                color: Color(0xFFFF3B5C),
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Google Pay tile
            _GooglePayTile(
              s: s,
              isDark: isDark,
              enabled: _googlePayEnabled,
              onToggle: (v) { setState(() => _googlePayEnabled = v); _saveToPrefs(); },
            ),
            const SizedBox(height: 16),

            // Saved cards
            if (_cards.isEmpty && !_showAddForm)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(s.noCards,
                    style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.black38,
                        fontSize: 14)),
              ),
            ..._cards.map((card) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CardTile(
                card: card,
                isDark: isDark,
                s: s,
                onSetDefault: () {
                  setState(() {
                    for (final c in _cards) { c.isDefault = false; }
                    card.isDefault = true;
                  });
                  _saveToPrefs();
                },
                onRemove: () {
                  setState(() => _cards.remove(card));
                  _saveToPrefs();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(s.cardRemoved),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ));
                },
              ),
            )),

            // Add card form
            if (_showAddForm) ...[
              const SizedBox(height: 4),
              _AddCardForm(
                s: s,
                isDark: isDark,
                formKey: _formKey,
                cardNumberCtrl: _cardNumberCtrl,
                holderCtrl: _holderCtrl,
                expiryCtrl: _expiryCtrl,
                cvvCtrl: _cvvCtrl,
                onSave: _addCard,
                onCancel: () => setState(() => _showAddForm = false),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GooglePayTile extends StatelessWidget {
  final S s;
  final bool isDark;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const _GooglePayTile({
    required this.s,
    required this.isDark,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
        border: enabled
            ? Border.all(color: const Color(0xFFFF3B5C), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          // Google Pay logo
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(text: 'G', style: TextStyle(color: Color(0xFF4285F4))),
                    TextSpan(text: 'Pay', style: TextStyle(color: Color(0xFF34A853))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.googlePay,
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(s.googlePaySub,
                    style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.black38,
                        fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onToggle,
            activeThumbColor: const Color(0xFFFF3B5C),
            activeTrackColor: const Color(0xFFFF3B5C).withValues(alpha: 0.4),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final _SavedCard card;
  final bool isDark;
  final S s;
  final VoidCallback onSetDefault;
  final VoidCallback onRemove;

  const _CardTile({
    required this.card,
    required this.isDark,
    required this.s,
    required this.onSetDefault,
    required this.onRemove,
  });

  Color get _brandColor {
    switch (card.brand) {
      case 'visa': return const Color(0xFF1A1F71);
      case 'mastercard': return const Color(0xFFEB001B);
      default: return Colors.grey;
    }
  }

  String get _brandName => card.brand == 'visa' ? 'VISA'
      : card.brand == 'mastercard' ? 'MC' : 'CARD';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
        border: card.isDefault
            ? Border.all(color: const Color(0xFFFF3B5C), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          // Brand badge
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _brandColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(_brandName,
                  style: TextStyle(
                      color: _brandColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('•••• ${card.last4}',
                        style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    if (card.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF3B5C).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(s.defaultCard,
                            style: const TextStyle(
                                color: Color(0xFFFF3B5C),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text('${card.holder} · ${card.expiry}',
                    style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.black38,
                        fontSize: 12)),
              ],
            ),
          ),
          // Context menu
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert,
                color: isDark ? Colors.white38 : Colors.black38, size: 20),
            color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            itemBuilder: (_) => [
              if (!card.isDefault)
                PopupMenuItem(
                  value: 'default',
                  child: Row(children: [
                    const Icon(Icons.star_outline,
                        size: 18, color: Color(0xFFFF3B5C)),
                    const SizedBox(width: 10),
                    Text(s.setDefault),
                  ]),
                ),
              PopupMenuItem(
                value: 'remove',
                child: Row(children: [
                  Icon(Icons.delete_outline,
                      size: 18,
                      color: isDark ? Colors.white54 : Colors.black45),
                  const SizedBox(width: 10),
                  Text(s.removeCard),
                ]),
              ),
            ],
            onSelected: (v) {
              if (v == 'default') onSetDefault();
              if (v == 'remove') onRemove();
            },
          ),
        ],
      ),
    );
  }
}

class _AddCardForm extends StatelessWidget {
  final S s;
  final bool isDark;
  final GlobalKey<FormState> formKey;
  final TextEditingController cardNumberCtrl;
  final TextEditingController holderCtrl;
  final TextEditingController expiryCtrl;
  final TextEditingController cvvCtrl;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const _AddCardForm({
    required this.s,
    required this.isDark,
    required this.formKey,
    required this.cardNumberCtrl,
    required this.holderCtrl,
    required this.expiryCtrl,
    required this.cvvCtrl,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final fill = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0);
    final textColor = isDark ? Colors.white : Colors.black87;
    final labelColor = isDark ? Colors.white54 : Colors.black45;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0)),
          const SizedBox(height: 12),
          _FieldLabel(label: s.cardNumber, color: labelColor),
          _InfoField(
            controller: cardNumberCtrl,
            hint: '0000 0000 0000 0000',
            fill: fill,
            textColor: textColor,
            keyboardType: TextInputType.number,
            validator: (v) {
              final d = v?.replaceAll(' ', '') ?? '';
              return d.length < 13 ? s.required : null;
            },
          ),
          const SizedBox(height: 12),
          _FieldLabel(label: s.cardHolder, color: labelColor),
          _InfoField(
            controller: holderCtrl,
            hint: 'IVAN IVANOV',
            fill: fill,
            textColor: textColor,
            keyboardType: TextInputType.name,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? s.required : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel(label: s.expiryDate, color: labelColor),
                    _InfoField(
                      controller: expiryCtrl,
                      hint: 'MM/YY',
                      fill: fill,
                      textColor: textColor,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v == null || v.length < 5) ? s.required : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel(label: s.cvv, color: labelColor),
                    _InfoField(
                      controller: cvvCtrl,
                      hint: '•••',
                      fill: fill,
                      textColor: textColor,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v == null || v.length < 3) ? s.required : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? Colors.white54 : Colors.black45,
                    side: BorderSide(
                        color: isDark
                            ? const Color(0xFF3A3A3A)
                            : const Color(0xFFDDDDDD)),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(s.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B5C),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: Text(s.save,
                      style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Personal Info Sheet ───────────────────────────────────────────────────

class _PersonalInfoSheet extends StatefulWidget {
  final S s;
  const _PersonalInfoSheet({required this.s});

  @override
  State<_PersonalInfoSheet> createState() => _PersonalInfoSheetState();
}

class _PersonalInfoSheetState extends State<_PersonalInfoSheet> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _dobCtrl    = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _aptCtrl    = TextEditingController();
  final _zipCtrl    = TextEditingController();
  String? _gender;

  CountryData? _country;
  CityData?    _city;
  String?      _district;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = Supabase.instance.client.auth.currentUser;
    final prefs = await SharedPreferences.getInstance();

    _nameCtrl.text    = user?.userMetadata?['full_name'] as String?
        ?? prefs.getString('pi_name') ?? '';
    _phoneCtrl.text   = user?.userMetadata?['phone'] as String?
        ?? prefs.getString('pi_phone') ?? '';
    _dobCtrl.text     = user?.userMetadata?['dob'] as String?
        ?? prefs.getString('pi_dob') ?? '';
    _gender           = user?.userMetadata?['gender'] as String?
        ?? prefs.getString('pi_gender');
    _regionCtrl.text  = prefs.getString('pi_region') ?? '';
    _streetCtrl.text  = prefs.getString('pi_street') ?? '';
    _aptCtrl.text     = prefs.getString('pi_apt') ?? '';
    _zipCtrl.text     = prefs.getString('pi_zip') ?? '';

    // Restore country/city/district pickers
    final savedCountry = prefs.getString('pi_country') ?? '';
    final savedCity    = prefs.getString('pi_city') ?? '';
    final savedDistrict= prefs.getString('pi_district');
    if (savedCountry.isNotEmpty) {
      final country = kAllCountries.where((c) =>
          c.nameEn == savedCountry || c.nameRu == savedCountry).firstOrNull;
      if (country != null) {
        final city = country.cities.where((c) =>
            c.nameEn == savedCity || c.nameRu == savedCity).firstOrNull;
        _country  = country;
        _city     = city;
        _district = savedDistrict;
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    _regionCtrl.dispose();
    _streetCtrl.dispose();
    _aptCtrl.dispose();
    _zipCtrl.dispose();
    super.dispose();
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressCountryPickerSheet(onSelect: (c) {
        setState(() { _country = c; _city = null; _district = null; });
      }),
    );
  }

  void _showCityPicker() {
    if (_country == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressCityPickerSheet(country: _country!, onSelect: (c) {
        setState(() { _city = c; _district = null; });
      }),
    );
  }

  void _showDistrictPicker() {
    if (_city == null || _city!.districtsRu.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressDistrictPickerSheet(city: _city!, onSelect: (d) {
        setState(() => _district = d);
      }),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 10),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary: const Color(0xFFFF3B5C),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')}.${picked.month.toString().padLeft(2, '0')}.${picked.year}';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pi_name',     _nameCtrl.text.trim());
    await prefs.setString('pi_phone',    _phoneCtrl.text.trim());
    await prefs.setString('pi_dob',      _dobCtrl.text.trim());
    await prefs.setString('pi_gender',   _gender ?? '');
    await prefs.setString('pi_country',  _country?.nameEn ?? '');
    await prefs.setString('pi_region',   _regionCtrl.text.trim());
    await prefs.setString('pi_city',     _city?.nameEn ?? '');
    await prefs.setString('pi_district', _district ?? '');
    await prefs.setString('pi_street',   _streetCtrl.text.trim());
    await prefs.setString('pi_apt',      _aptCtrl.text.trim());
    await prefs.setString('pi_zip',      _zipCtrl.text.trim());
    // Синхронизация с Supabase если сессия есть
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {
          'full_name': _nameCtrl.text.trim(),
          'phone':     _phoneCtrl.text.trim(),
          'dob':       _dobCtrl.text.trim(),
          'gender':    _gender,
        }),
      );
    } catch (_) {}
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.s.changesSaved),
          backgroundColor: const Color(0xFFFF3B5C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  bool get _isRu => widget.s.currentLang == 'Русский';

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final fieldFill = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5);
    final labelColor = isDark ? Colors.white54 : Colors.black45;
    final textColor = isDark ? Colors.white : Colors.black87;
    final user = Supabase.instance.client.auth.currentUser;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: scrollCtrl,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(s.editPersonalInfo,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  )),
              const SizedBox(height: 20),

              // Full name
              _FieldLabel(label: s.fullName, color: labelColor),
              _InfoField(
                controller: _nameCtrl,
                hint: 'Ivan Ivanov',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.name,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.required : null,
              ),
              const SizedBox(height: 16),

              // Email (read-only)
              _FieldLabel(label: s.emailLabel, color: labelColor),
              _InfoField(
                initialValue: user?.email ?? '',
                hint: user?.email ?? '',
                fill: fieldFill,
                textColor: isDark ? Colors.white38 : Colors.black38,
                readOnly: true,
                suffixText: s.emailReadOnly,
              ),
              const SizedBox(height: 16),

              // Phone
              _FieldLabel(label: s.phone, color: labelColor),
              _InfoField(
                controller: _phoneCtrl,
                hint: '+7 999 000 00 00',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Date of birth
              _FieldLabel(label: s.dateOfBirth, color: labelColor),
              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: _InfoField(
                    controller: _dobCtrl,
                    hint: 'DD.MM.YYYY',
                    fill: fieldFill,
                    textColor: textColor,
                    suffixIcon: Icons.calendar_today_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Gender
              _FieldLabel(label: s.gender, color: labelColor),
              Row(
                children: [
                  _GenderChip(
                    label: s.genderMale,
                    value: 'male',
                    selected: _gender == 'male',
                    isDark: isDark,
                    onTap: () => setState(() => _gender = 'male'),
                  ),
                  const SizedBox(width: 10),
                  _GenderChip(
                    label: s.genderFemale,
                    value: 'female',
                    selected: _gender == 'female',
                    isDark: isDark,
                    onTap: () => setState(() => _gender = 'female'),
                  ),
                  const SizedBox(width: 10),
                  _GenderChip(
                    label: s.genderOther,
                    value: 'other',
                    selected: _gender == 'other',
                    isDark: isDark,
                    onTap: () => setState(() => _gender = 'other'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Address section divider
              Row(children: [
                Expanded(child: Divider(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(s.addressSection,
                      style: TextStyle(
                          color: labelColor,
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600)),
                ),
                Expanded(child: Divider(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0))),
              ]),
              const SizedBox(height: 16),

              // Country picker
              _FieldLabel(label: s.country, color: labelColor),
              _PickerButton(
                isDark: isDark,
                value: _country != null ? '${_country!.flag} ${_country!.nameRu}' : null,
                hint: _isRu ? 'Выбрать страну' : 'Select country',
                icon: Icons.flag_outlined,
                onTap: _showCountryPicker,
              ),
              const SizedBox(height: 12),

              // City picker (only if country selected)
              if (_country != null) ...[
                _FieldLabel(label: s.city, color: labelColor),
                _PickerButton(
                  isDark: isDark,
                  value: _city?.nameRu,
                  hint: _isRu ? 'Выбрать город' : 'Select city',
                  icon: Icons.location_city_outlined,
                  onTap: _showCityPicker,
                ),
                const SizedBox(height: 12),
              ],

              // District picker (only if city has districts)
              if (_city != null && _city!.districtsRu.isNotEmpty) ...[
                _FieldLabel(label: s.district, color: labelColor),
                _PickerButton(
                  isDark: isDark,
                  value: _district,
                  hint: _isRu ? 'Выбрать район' : 'Select district',
                  icon: Icons.map_outlined,
                  onTap: _showDistrictPicker,
                  required: false,
                ),
                const SizedBox(height: 12),
              ],

              // Region (free text — область/штат)
              _FieldLabel(label: s.region, color: labelColor),
              _InfoField(
                controller: _regionCtrl,
                hint: _isRu ? 'Московская область' : 'California',
                fill: fieldFill,
                textColor: textColor,
              ),
              const SizedBox(height: 12),

              const SizedBox(height: 0),

              // Street
              _FieldLabel(label: s.street, color: labelColor),
              _InfoField(
                controller: _streetCtrl,
                hint: _isRu ? 'ул. Ленина, 10' : '123 Main St',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.streetAddress,
              ),
              const SizedBox(height: 12),

              // Apt + ZIP in a row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel(label: s.apartment, color: labelColor),
                        _InfoField(
                          controller: _aptCtrl,
                          hint: _isRu ? 'кв. 42' : 'Apt 4B',
                          fill: fieldFill,
                          textColor: textColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel(label: s.zip, color: labelColor),
                        _InfoField(
                          controller: _zipCtrl,
                          hint: _isRu ? '101000' : '90001',
                          fill: fieldFill,
                          textColor: textColor,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B5C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(s.save,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _FieldLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }
}

class _InfoField extends StatelessWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final String hint;
  final Color fill;
  final Color textColor;
  final bool readOnly;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? suffixText;
  final IconData? suffixIcon;

  const _InfoField({
    this.controller,
    this.initialValue,
    required this.hint,
    required this.fill,
    required this.textColor,
    this.readOnly = false,
    this.keyboardType,
    this.validator,
    this.suffixText,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: textColor, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 14),
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF3B5C), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF3B5C), width: 1.5),
        ),
        suffixText: suffixText,
        suffixStyle: const TextStyle(
            color: Color(0xFFFF3B5C), fontSize: 11, fontWeight: FontWeight.w500),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, size: 18, color: Colors.grey)
            : null,
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _GenderChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFFF3B5C).withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0)),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFFFF3B5C) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? const Color(0xFFFF3B5C)
                : (isDark ? Colors.white70 : Colors.black54),
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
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

// ─── Saved Address Sheet ───────────────────────────────────────────────────

class _SavedAddressSheet extends ConsumerStatefulWidget {
  final S s;
  const _SavedAddressSheet({required this.s});

  @override
  ConsumerState<_SavedAddressSheet> createState() => _SavedAddressSheetState();
}

class _SavedAddressSheetState extends ConsumerState<_SavedAddressSheet> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl= TextEditingController();
  final _zipCtrl   = TextEditingController();

  CountryData? _country;
  CityData?    _city;
  String?      _district;
  bool         _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSaved());
  }

  void _loadSaved() {
    final addr = ref.read(savedAddressProvider).valueOrNull;
    if (addr == null) return;
    _nameCtrl.text   = addr.fullName;
    _phoneCtrl.text  = addr.phone;
    _streetCtrl.text = addr.street;
    _zipCtrl.text    = addr.zipCode;
    // Try to match country/city by name
    final country = kAllCountries.where((c) =>
        c.nameEn == addr.country || c.nameRu == addr.country).firstOrNull;
    if (country != null) {
      _country = country;
      final city = country.cities.where((c) =>
          c.nameEn == addr.city || c.nameRu == addr.city).firstOrNull;
      _city = city;
      _district = addr.district;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _zipCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_country == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.s.country} — ${widget.s.required}')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final addr = DeliveryAddress(
      fullName: _nameCtrl.text.trim(),
      phone:    _phoneCtrl.text.trim(),
      country:  _country!.nameEn,
      city:     _city?.nameEn ?? '',
      district: _district,
      street:   _streetCtrl.text.trim(),
      zipCode:  _zipCtrl.text.trim(),
    );
    await ref.read(savedAddressProvider.notifier).save(addr);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.s.addressSaved),
        backgroundColor: const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _delete() async {
    await ref.read(savedAddressProvider.notifier).clear();
    if (!mounted) return;
    setState(() {
      _country = null; _city = null; _district = null;
      _nameCtrl.clear(); _phoneCtrl.clear();
      _streetCtrl.clear(); _zipCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.s.deleteAddress),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressCountryPickerSheet(onSelect: (c) {
        setState(() { _country = c; _city = null; _district = null; });
      }),
    );
  }

  void _showCityPicker() {
    if (_country == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressCityPickerSheet(country: _country!, onSelect: (c) {
        setState(() { _city = c; _district = null; });
      }),
    );
  }

  void _showDistrictPicker() {
    if (_city == null || _city!.districtsRu.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressDistrictPickerSheet(city: _city!, onSelect: (d) {
        setState(() => _district = d);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final fieldFill = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5);
    final labelColor = isDark ? Colors.white54 : Colors.black45;
    final textColor  = isDark ? Colors.white : Colors.black87;
    final hasAddress = ref.watch(savedAddressProvider).valueOrNull != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, sc) => Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: sc,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header
              Row(
                children: [
                  Text(s.editAddress,
                      style: TextStyle(
                          color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (hasAddress)
                    GestureDetector(
                      onTap: _delete,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF3B5C).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(s.deleteAddress,
                            style: const TextStyle(
                                color: Color(0xFFFF3B5C), fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(s.useForCheckout,
                  style: TextStyle(color: labelColor, fontSize: 12)),
              const SizedBox(height: 20),

              // Full name
              _FieldLabel(label: s.fullName, color: labelColor),
              _InfoField(
                controller: _nameCtrl,
                hint: 'Ivan Ivanov',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.name,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.required : null,
              ),
              const SizedBox(height: 14),

              // Phone
              _FieldLabel(label: s.phone, color: labelColor),
              _InfoField(
                controller: _phoneCtrl,
                hint: '+7 999 000 00 00',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.required : null,
              ),
              const SizedBox(height: 14),

              // Country picker
              _FieldLabel(label: s.country, color: labelColor),
              _PickerButton(
                isDark: isDark,
                value: _country != null ? '${_country!.flag} ${_country!.nameRu}' : null,
                hint: s.country,
                icon: Icons.flag_outlined,
                onTap: _showCountryPicker,
              ),
              const SizedBox(height: 14),

              // City picker
              if (_country != null) ...[
                _FieldLabel(label: s.city, color: labelColor),
                _PickerButton(
                  isDark: isDark,
                  value: _city?.nameRu,
                  hint: s.city,
                  icon: Icons.location_city_outlined,
                  onTap: _showCityPicker,
                ),
                const SizedBox(height: 14),
              ],

              // District picker
              if (_city != null && _city!.districtsRu.isNotEmpty) ...[
                _FieldLabel(label: s.district, color: labelColor),
                _PickerButton(
                  isDark: isDark,
                  value: _district,
                  hint: s.district,
                  icon: Icons.map_outlined,
                  onTap: _showDistrictPicker,
                  required: false,
                ),
                const SizedBox(height: 14),
              ],

              // ZIP
              _FieldLabel(label: s.zip, color: labelColor),
              _InfoField(
                controller: _zipCtrl,
                hint: '101000',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.required : null,
              ),
              const SizedBox(height: 14),

              // Street
              _FieldLabel(label: s.street, color: labelColor),
              _InfoField(
                controller: _streetCtrl,
                hint: 'ул. Ленина, 10',
                fill: fieldFill,
                textColor: textColor,
                keyboardType: TextInputType.streetAddress,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.required : null,
              ),
              const SizedBox(height: 28),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B5C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(s.save,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Picker button ─────────────────────────────────────────────────────────

class _PickerButton extends StatelessWidget {
  final bool isDark;
  final String? value;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;
  final bool required;

  const _PickerButton({
    required this.isDark,
    required this.value,
    required this.hint,
    required this.icon,
    required this.onTap,
    this.required = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue
                ? const Color(0xFFFF3B5C).withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: hasValue ? const Color(0xFFFF3B5C) : Colors.grey, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasValue ? value! : hint,
                style: TextStyle(
                  color: hasValue
                      ? (isDark ? Colors.white : Colors.black87)
                      : Colors.grey,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down,
                color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Country picker ────────────────────────────────────────────────────────

class _AddressCountryPickerSheet extends StatefulWidget {
  final ValueChanged<CountryData> onSelect;
  const _AddressCountryPickerSheet({required this.onSelect});

  @override
  State<_AddressCountryPickerSheet> createState() =>
      _AddressCountryPickerSheetState();
}

class _AddressCountryPickerSheetState
    extends State<_AddressCountryPickerSheet> {
  String _query = '';

  List<CountryData> get _filtered {
    if (_query.isEmpty) return kAllCountries;
    final q = _query.toLowerCase();
    return kAllCountries
        .where((c) =>
            c.nameRu.toLowerCase().contains(q) ||
            c.nameEn.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final cis = _filtered.where((c) => c.group == 'CIS').toList();
    final eu  = _filtered.where((c) => c.group == 'Europe').toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, sc) => Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: '🔍  Поиск страны / Search country',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFF0F0F0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
                style: TextStyle(
                    color: isDark ? Colors.white : Colors.black),
              ),
            ),
            Expanded(
              child: ListView(
                controller: sc,
                children: [
                  if (cis.isNotEmpty) ...[
                    _groupHeader('🇷🇺 СНГ / CIS', isDark),
                    ...cis.map((c) => ListTile(
                          leading:
                              Text(c.flag, style: const TextStyle(fontSize: 26)),
                          title: Text(c.nameRu,
                              style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 15)),
                          subtitle: Text(c.nameEn,
                              style: TextStyle(
                                  color: isDark ? Colors.white38 : Colors.black38,
                                  fontSize: 12)),
                          trailing: Icon(Icons.chevron_right,
                              color: isDark ? Colors.white24 : Colors.black26,
                              size: 18),
                          onTap: () {
                            widget.onSelect(c);
                            Navigator.pop(context);
                          },
                        )),
                  ],
                  if (eu.isNotEmpty) ...[
                    _groupHeader('🇪🇺 Европа / Europe', isDark),
                    ...eu.map((c) => ListTile(
                          leading:
                              Text(c.flag, style: const TextStyle(fontSize: 26)),
                          title: Text(c.nameRu,
                              style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 15)),
                          subtitle: Text(c.nameEn,
                              style: TextStyle(
                                  color: isDark ? Colors.white38 : Colors.black38,
                                  fontSize: 12)),
                          trailing: Icon(Icons.chevron_right,
                              color: isDark ? Colors.white24 : Colors.black26,
                              size: 18),
                          onTap: () {
                            widget.onSelect(c);
                            Navigator.pop(context);
                          },
                        )),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupHeader(String title, bool isDark) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(title,
            style: TextStyle(
                color: isDark ? Colors.white38 : Colors.black38,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5)),
      );
}

// ─── City picker ───────────────────────────────────────────────────────────

class _AddressCityPickerSheet extends StatefulWidget {
  final CountryData country;
  final ValueChanged<CityData> onSelect;
  const _AddressCityPickerSheet(
      {required this.country, required this.onSelect});

  @override
  State<_AddressCityPickerSheet> createState() =>
      _AddressCityPickerSheetState();
}

class _AddressCityPickerSheetState extends State<_AddressCityPickerSheet> {
  String _query = '';

  List<CityData> get _filtered {
    if (_query.isEmpty) return widget.country.cities;
    final q = _query.toLowerCase();
    return widget.country.cities
        .where((c) =>
            c.nameRu.toLowerCase().contains(q) ||
            c.nameEn.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1A1A1A) : Colors.white;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, sc) => Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                  '${widget.country.flag} ${widget.country.nameRu}',
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 17,
                      fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: '🔍  Поиск города / Search city',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFF0F0F0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
                style: TextStyle(
                    color: isDark ? Colors.white : Colors.black),
              ),
            ),
            Expanded(
              child: ListView(
                controller: sc,
                children: [
                  ..._filtered.map((city) => ListTile(
                        leading: Icon(Icons.location_city_outlined,
                            color: const Color(0xFFFF3B5C), size: 20),
                        title: Text(city.nameRu,
                            style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87)),
                        subtitle: Text(city.nameEn,
                            style: TextStyle(
                                color: isDark ? Colors.white38 : Colors.black38,
                                fontSize: 12)),
                        trailing: city.districtsRu.isNotEmpty
                            ? Text('${city.districtsRu.length} р-нов',
                                style: TextStyle(
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black38,
                                    fontSize: 11))
                            : null,
                        onTap: () {
                          widget.onSelect(city);
                          Navigator.pop(context);
                        },
                      )),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── District picker ───────────────────────────────────────────────────────

class _AddressDistrictPickerSheet extends StatelessWidget {
  final CityData city;
  final ValueChanged<String> onSelect;
  const _AddressDistrictPickerSheet(
      {required this.city, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1A1A1A) : Colors.white;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, sc) => Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('Район — ${city.nameRu}',
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 17,
                      fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                controller: sc,
                itemCount: city.districtsRu.length + 1,
                itemBuilder: (_, i) {
                  if (i == city.districtsRu.length) {
                    return const SizedBox(height: 32);
                  }
                  final nameRu = city.districtsRu[i];
                  final nameEn = i < city.districtsEn.length
                      ? city.districtsEn[i]
                      : nameRu;
                  return ListTile(
                    leading: const Icon(Icons.map_outlined,
                        color: Color(0xFFFF3B5C), size: 18),
                    title: Text(nameRu,
                        style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87)),
                    subtitle: Text(nameEn,
                        style: TextStyle(
                            color: isDark ? Colors.white38 : Colors.black38,
                            fontSize: 12)),
                    onTap: () {
                      onSelect(nameRu);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
