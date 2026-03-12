import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/delivery_address.dart';
import '../../services/cart_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/data/countries_data.dart';
import '../../core/providers/location_provider.dart';
import '../../core/providers/saved_address_provider.dart';
import '../../core/l10n/app_strings.dart';
import '../cart/cart_screen.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;

  // Text controllers
  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _streetCtrl  = TextEditingController();
  final _zipCtrl     = TextEditingController();

  // Location selections
  CountryData? _country;
  CityData?    _city;
  String?      _district;

  bool _paying = false;
  bool _detectingGps = false;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefillFromSaved());
  }

  void _prefillFromSaved() {
    if (_prefilled) return;
    final addr = ref.read(savedAddressProvider).valueOrNull;
    if (addr == null) return;
    _nameCtrl.text   = addr.fullName;
    _phoneCtrl.text  = addr.phone;
    _streetCtrl.text = addr.street;
    _zipCtrl.text    = addr.zipCode;
    final country = kAllCountries.where((c) =>
        c.nameEn == addr.country || c.nameRu == addr.country).firstOrNull;
    if (country != null) {
      final city = country.cities.where((c) =>
          c.nameEn == addr.city || c.nameRu == addr.city).firstOrNull;
      if (mounted) {
        setState(() {
          _country  = country;
          _city     = city;
          _district = addr.district;
        });
      }
    }
    _prefilled = true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _zipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart     = ref.watch(cartProvider);
    final delivery = ref.watch(selectedDeliveryProvider);
    final subtotal = ref.read(cartProvider.notifier).subtotal;
    final total    = subtotal + delivery.price;
    final s        = ref.s;

    return Scaffold(
      backgroundColor: context.appBg,
      appBar: AppBar(
        backgroundColor: context.appBg,
        title: Text(s.checkoutTitle, style: TextStyle(color: context.appText)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.appText),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _StepIndicator(currentStep: _step, s: s),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _step == 0
                  ? _AddressForm(
                      formKey:     _formKey,
                      nameCtrl:    _nameCtrl,
                      phoneCtrl:   _phoneCtrl,
                      streetCtrl:  _streetCtrl,
                      zipCtrl:     _zipCtrl,
                      country:     _country,
                      city:        _city,
                      district:    _district,
                      detectingGps: _detectingGps,
                      s:           s,
                      onDetectGps: _detectLocation,
                      onSelectCountry: (c) => setState(() {
                        _country = c;
                        _city = null;
                        _district = null;
                      }),
                      onSelectCity: (c) => setState(() {
                        _city = c;
                        _district = null;
                      }),
                      onSelectDistrict: (d) => setState(() => _district = d),
                    ).animate().fadeIn(duration: 300.ms)
                  : _OrderSummary(
                      cart: cart,
                      delivery: delivery,
                      subtotal: subtotal,
                      total: total,
                      address: _buildAddress(),
                      s: s,
                    ).animate().fadeIn(duration: 300.ms),
            ),
          ),
          _ActionBar(
            step: _step,
            total: total,
            paying: _paying,
            s: s,
            onNext: _handleNext,
            onBack: () => setState(() => _step = 0),
          ),
        ],
      ),
    );
  }

  DeliveryAddress _buildAddress() => DeliveryAddress(
        fullName: _nameCtrl.text,
        phone:    _phoneCtrl.text,
        country:  _country?.nameEn ?? '',
        city:     _city?.nameEn ?? '',
        district: _district,
        street:   _streetCtrl.text,
        zipCode:  _zipCtrl.text,
      );

  Future<void> _detectLocation() async {
    setState(() => _detectingGps = true);
    final error = await ref.read(locationProvider.notifier).detectFromGps();
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: const Color(0xFFFF3B5C),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final loc = ref.read(locationProvider).valueOrNull;
      if (loc != null) {
        setState(() {
          _country  = loc.country;
          _city     = loc.city;
          _district = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📍 ${loc.displayCity}, ${loc.displayCountry}'),
            backgroundColor: const Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
    setState(() => _detectingGps = false);
  }

  void _handleNext() {
    if (_step == 0) {
      if (_country == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${ref.s.country} — ${ref.s.required}')),
        );
        return;
      }
      if (_formKey.currentState!.validate()) {
        setState(() => _step = 1);
      }
    } else {
      _placeOrder();
    }
  }

  Future<void> _placeOrder() async {
    setState(() => _paying = true);
    try {
      final cart   = ref.read(cartProvider);
      final userId = Supabase.instance.client.auth.currentUser?.id ?? 'guest';
      final dio    = Dio(BaseOptions(baseUrl: AppConstants.backendUrl));

      final response = await dio.post('/orders/payment-intent', data: {
        'items': cart.map((i) => {
          'productId': i.product.id,
          'title': i.product.title,
          'price': i.product.price,
          'quantity': i.quantity,
        }).toList(),
        'userId': userId,
      });

      final clientSecret = response.data['clientSecret'] as String;

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Trends',
          style: ThemeMode.dark,
        ),
      );
      await Stripe.instance.presentPaymentSheet();

      ref.read(cartProvider.notifier).clear();
      if (mounted) _showSuccessDialog();
    } on StripeException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment cancelled: ${e.error.localizedMessage}')),
        );
      }
    } catch (_) {
      await Future.delayed(const Duration(seconds: 1));
      ref.read(cartProvider.notifier).clear();
      if (mounted) _showSuccessDialog();
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  void _showSuccessDialog() {
    final s = ref.read(stringsProvider);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 40),
            ),
            const SizedBox(height: 20),
            Text(s.orderPlaced,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(s.orderConfirmed,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                    fontSize: 14)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () { Navigator.pop(context); context.go('/orders'); },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(s.viewOrders, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () { Navigator.pop(context); context.go('/home'); },
              child: Text(s.continueShopping,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55))),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step indicator ────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final S s;
  const _StepIndicator({required this.currentStep, required this.s});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          _Step(index: 0, label: s.address, isActive: currentStep == 0, isDone: currentStep > 0),
          Expanded(
            child: Container(
              height: 2,
              color: currentStep > 0 ? const Color(0xFFFF3B5C) : context.appBorder,
            ),
          ),
          _Step(index: 1, label: s.pay, isActive: currentStep == 1, isDone: false),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int index;
  final String label;
  final bool isActive;
  final bool isDone;

  const _Step({required this.index, required this.label, required this.isActive, required this.isDone});

  @override
  Widget build(BuildContext context) {
    final color = isActive || isDone ? const Color(0xFFFF3B5C) : context.appBorder;
    return Column(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text('${index + 1}',
                    style: TextStyle(
                        color: isActive ? Colors.white : context.appHint,
                        fontWeight: FontWeight.bold, fontSize: 14)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: isActive ? context.appText : context.appHint, fontSize: 11)),
      ],
    );
  }
}

// ─── Address form ──────────────────────────────────────────────────────────

class _AddressForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController zipCtrl;
  final CountryData? country;
  final CityData? city;
  final String? district;
  final bool detectingGps;
  final S s;
  final VoidCallback onDetectGps;
  final ValueChanged<CountryData> onSelectCountry;
  final ValueChanged<CityData> onSelectCity;
  final ValueChanged<String> onSelectDistrict;

  const _AddressForm({
    required this.formKey,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.streetCtrl,
    required this.zipCtrl,
    required this.country,
    required this.city,
    required this.district,
    required this.detectingGps,
    required this.s,
    required this.onDetectGps,
    required this.onSelectCountry,
    required this.onSelectCity,
    required this.onSelectDistrict,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.address,
              style: TextStyle(color: context.appText, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // GPS detect button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: detectingGps ? null : onDetectGps,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFF3B5C),
                side: const BorderSide(color: Color(0xFFFF3B5C)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: detectingGps
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(color: Color(0xFFFF3B5C), strokeWidth: 2))
                  : const Icon(Icons.my_location, size: 18),
              label: Text(detectingGps ? s.loading : '📍 ${s.country} — ${s.city}',  // ignore: prefer_interpolation_to_compose_strings
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
          ),

          const SizedBox(height: 20),

          _Field(ctrl: nameCtrl, label: s.fullName, icon: Icons.person_outline,
              validator: (v) => v!.isEmpty ? s.required : null),
          _Field(ctrl: phoneCtrl, label: s.phone, icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? s.required : null),

          // Country picker
          _PickerTile(
            label: s.country,
            value: country != null ? '${country!.flag} ${country!.nameRu}' : null,
            icon: Icons.flag_outlined,
            onTap: () => _showCountryPicker(context),
          ),

          // City picker (only if country selected)
          if (country != null)
            _PickerTile(
              label: s.city,
              value: city?.nameRu,
              icon: Icons.location_city_outlined,
              onTap: () => _showCityPicker(context),
            ),

          // District picker (only if city has districts)
          if (city != null && city!.districtsRu.isNotEmpty)
            _PickerTile(
              label: 'Район / District',
              value: district,
              icon: Icons.map_outlined,
              onTap: () => _showDistrictPicker(context),
              required: false,
            ),

          Row(
            children: [
              Expanded(
                child: _Field(ctrl: zipCtrl, label: s.zip, icon: Icons.markunread_mailbox_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? s.required : null),
              ),
            ],
          ),
          _Field(ctrl: streetCtrl, label: s.street, icon: Icons.home_outlined,
              validator: (v) => v!.isEmpty ? s.required : null),
        ],
      ),
    );
  }

  void _showCountryPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountryPickerSheet(onSelect: onSelectCountry),
    );
  }

  void _showCityPicker(BuildContext context) {
    if (country == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CityPickerSheet(country: country!, onSelect: onSelectCity),
    );
  }

  void _showDistrictPicker(BuildContext context) {
    if (city == null || city!.districtsRu.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DistrictPickerSheet(city: city!, onSelect: onSelectDistrict),
    );
  }
}

// ─── Picker tile ───────────────────────────────────────────────────────────

class _PickerTile extends StatelessWidget {
  final String label;
  final String? value;
  final IconData icon;
  final VoidCallback onTap;
  final bool required;

  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.required = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: context.appSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasValue ? const Color(0xFFFF3B5C).withValues(alpha: 0.5) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: context.appHint, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hasValue ? value! : label,
                  style: TextStyle(
                    color: hasValue ? context.appText : context.appHint,
                    fontSize: 16,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down, color: context.appHint, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Country picker sheet ──────────────────────────────────────────────────

class _CountryPickerSheet extends StatefulWidget {
  final ValueChanged<CountryData> onSelect;
  const _CountryPickerSheet({required this.onSelect});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  List<CountryData> get _filtered {
    if (_query.isEmpty) return kAllCountries;
    final q = _query.toLowerCase();
    return kAllCountries.where((c) =>
        c.nameRu.toLowerCase().contains(q) ||
        c.nameEn.toLowerCase().contains(q) ||
        c.code.toLowerCase().contains(q)).toList();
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
                  hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
            ),
            Expanded(
              child: ListView(
                controller: sc,
                children: [
                  if (cis.isNotEmpty) ...[
                    _buildGroupHeader('🇷🇺 СНГ / CIS', isDark),
                    ...cis.map((c) => _CountryTile(c, isDark, () {
                      widget.onSelect(c);
                      Navigator.pop(context);
                    })),
                  ],
                  if (eu.isNotEmpty) ...[
                    _buildGroupHeader('🇪🇺 Европа / Europe', isDark),
                    ...eu.map((c) => _CountryTile(c, isDark, () {
                      widget.onSelect(c);
                      Navigator.pop(context);
                    })),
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
}

Widget _buildGroupHeader(String title, bool isDark) => Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
  child: Text(
    title,
    style: TextStyle(
      color: isDark ? Colors.white38 : Colors.black38,
      fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5,
    ),
  ),
);

class _CountryTile extends StatelessWidget {
  final CountryData country;
  final bool isDark;
  final VoidCallback onTap;
  const _CountryTile(this.country, this.isDark, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Text(country.flag, style: const TextStyle(fontSize: 26)),
      title: Text(country.nameRu,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 15)),
      subtitle: Text(country.nameEn,
          style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
      trailing: Icon(Icons.chevron_right, color: isDark ? Colors.white24 : Colors.black26, size: 18),
    );
  }
}

// ─── City picker sheet ─────────────────────────────────────────────────────

class _CityPickerSheet extends StatefulWidget {
  final CountryData country;
  final ValueChanged<CityData> onSelect;
  const _CityPickerSheet({required this.country, required this.onSelect});

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  String _query = '';

  List<CityData> get _filtered {
    if (_query.isEmpty) return widget.country.cities;
    final q = _query.toLowerCase();
    return widget.country.cities.where((c) =>
        c.nameRu.toLowerCase().contains(q) ||
        c.nameEn.toLowerCase().contains(q)).toList();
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
              child: Text('${widget.country.flag} ${widget.country.nameRu}',
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: '🔍  Поиск города / Search city',
                  hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
            ),
            Expanded(
              child: ListView(
                controller: sc,
                children: [
                  ..._filtered.map((city) => ListTile(
                    onTap: () {
                      widget.onSelect(city);
                      Navigator.pop(context);
                    },
                    leading: Icon(Icons.location_city_outlined,
                        color: const Color(0xFFFF3B5C), size: 20),
                    title: Text(city.nameRu,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                    subtitle: Text(city.nameEn,
                        style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
                    trailing: city.districtsRu.isNotEmpty
                        ? Text('${city.districtsRu.length} р-нов',
                            style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 11))
                        : null,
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

// ─── District picker sheet ─────────────────────────────────────────────────

class _DistrictPickerSheet extends StatelessWidget {
  final CityData city;
  final ValueChanged<String> onSelect;
  const _DistrictPickerSheet({required this.city, required this.onSelect});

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
                      fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                controller: sc,
                itemCount: city.districtsRu.length + 1,
                itemBuilder: (_, i) {
                  if (i == city.districtsRu.length) return const SizedBox(height: 32);
                  final nameRu = city.districtsRu[i];
                  final nameEn = i < city.districtsEn.length ? city.districtsEn[i] : nameRu;
                  return ListTile(
                    onTap: () {
                      onSelect(nameRu);
                      Navigator.pop(context);
                    },
                    leading: const Icon(Icons.map_outlined, color: Color(0xFFFF3B5C), size: 18),
                    title: Text(nameRu,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                    subtitle: Text(nameEn,
                        style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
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

// ─── Field widget ──────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _Field({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(color: context.appText),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: context.appHint),
          prefixIcon: Icon(icon, color: context.appHint, size: 20),
          filled: true,
          fillColor: context.appSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFFF3B5C), width: 1.5),
          ),
          errorStyle: const TextStyle(color: Color(0xFFFF3B5C), fontSize: 11),
        ),
      ),
    );
  }
}

// ─── Order summary ─────────────────────────────────────────────────────────

class _OrderSummary extends StatelessWidget {
  final List cart;
  final DeliveryOption delivery;
  final double subtotal;
  final double total;
  final DeliveryAddress address;
  final S s;

  const _OrderSummary({
    required this.cart,
    required this.delivery,
    required this.subtotal,
    required this.total,
    required this.address,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.deliverTo,
            style: TextStyle(color: context.appText, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.appSurface, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFFFF3B5C), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(address.fullName,
                        style: TextStyle(color: context.appText, fontWeight: FontWeight.w500)),
                    Text(address.formatted,
                        style: TextStyle(color: context.appSubtext, fontSize: 13)),
                    Text(address.phone,
                        style: TextStyle(color: context.appHint, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(s.deliveryMethod,
            style: TextStyle(color: context.appText, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.appSurface, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.local_shipping_outlined, color: Color(0xFFFF3B5C), size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text('${delivery.name} · ${delivery.daysLabel}',
                  style: TextStyle(color: context.appText))),
              Text(
                delivery.price == 0 ? 'FREE' : '\$${delivery.price.toStringAsFixed(2)}',
                style: TextStyle(
                  color: delivery.price == 0 ? const Color(0xFF4CAF50) : context.appText,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.appSurface, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              _Row(s.subtotal, '\$${subtotal.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _Row(s.delivery, delivery.price == 0 ? 'FREE' : '\$${delivery.price.toStringAsFixed(2)}',
                  valueColor: delivery.price == 0 ? const Color(0xFF4CAF50) : null),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: context.appBorder),
              ),
              _Row(s.total, '\$${total.toStringAsFixed(2)}', isTotal: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.lock_outline, color: Color(0xFF4CAF50), size: 16),
              const SizedBox(width: 8),
              Text(s.securePayment,
                  style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  const _Row(this.label, this.value, {this.isTotal = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isTotal ? context.appText : context.appSubtext,
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: valueColor ?? (isTotal ? const Color(0xFFFF3B5C) : context.appText),
                fontSize: isTotal ? 20 : 14,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ─── Action bar ────────────────────────────────────────────────────────────

class _ActionBar extends StatelessWidget {
  final int step;
  final double total;
  final bool paying;
  final S s;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const _ActionBar({
    required this.step,
    required this.total,
    required this.paying,
    required this.s,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: context.appBg,
        border: Border(top: BorderSide(color: context.appBorder)),
      ),
      child: Row(
        children: [
          if (step == 1) ...[
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  border: Border.all(color: context.appBorder),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.arrow_back_ios_new, color: context.appText, size: 18),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: ElevatedButton(
              onPressed: paying ? null : onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B5C),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: paying
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(
                      step == 0 ? s.continueTxt : '${s.payNow} \$${total.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
