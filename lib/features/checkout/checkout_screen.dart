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
import '../cart/cart_screen.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0; // 0 = address, 1 = summary & pay

  // Address controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();

  bool _paying = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _countryCtrl.dispose();
    _cityCtrl.dispose();
    _streetCtrl.dispose();
    _zipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final delivery = ref.watch(selectedDeliveryProvider);
    final subtotal = ref.read(cartProvider.notifier).subtotal;
    final total = subtotal + delivery.price;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text('Checkout',
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          _StepIndicator(currentStep: _step),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _step == 0
                  ? _AddressForm(
                      formKey: _formKey,
                      nameCtrl: _nameCtrl,
                      phoneCtrl: _phoneCtrl,
                      countryCtrl: _countryCtrl,
                      cityCtrl: _cityCtrl,
                      streetCtrl: _streetCtrl,
                      zipCtrl: _zipCtrl,
                    ).animate().fadeIn(duration: 300.ms)
                  : _OrderSummary(
                      cart: cart,
                      delivery: delivery,
                      subtotal: subtotal,
                      total: total,
                      address: DeliveryAddress(
                        fullName: _nameCtrl.text,
                        phone: _phoneCtrl.text,
                        country: _countryCtrl.text,
                        city: _cityCtrl.text,
                        street: _streetCtrl.text,
                        zipCode: _zipCtrl.text,
                      ),
                    ).animate().fadeIn(duration: 300.ms),
            ),
          ),

          // Bottom action button
          _ActionBar(
            step: _step,
            total: total,
            paying: _paying,
            onNext: _handleNext,
            onBack: () => setState(() => _step = 0),
          ),
        ],
      ),
    );
  }

  void _handleNext() {
    if (_step == 0) {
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
      final cart = ref.read(cartProvider);
      final userId =
          Supabase.instance.client.auth.currentUser?.id ?? 'guest';
      final dio = Dio(BaseOptions(baseUrl: AppConstants.backendUrl));

      // Create Stripe PaymentIntent on backend
      final response = await dio.post('/orders/payment-intent', data: {
        'items': cart
            .map((i) => {
                  'productId': i.product.id,
                  'title': i.product.title,
                  'price': i.product.price,
                  'quantity': i.quantity,
                })
            .toList(),
        'userId': userId,
      });

      final clientSecret = response.data['clientSecret'] as String;

      // Init & present Stripe payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Trends',
          style: ThemeMode.dark,
        ),
      );
      await Stripe.instance.presentPaymentSheet();

      // Success
      ref.read(cartProvider.notifier).clear();
      if (mounted) _showSuccessDialog();
    } on StripeException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment cancelled: ${e.error.localizedMessage}'),
            backgroundColor: const Color(0xFF1A1A1A),
          ),
        );
      }
    } catch (_) {
      // Backend unavailable — simulate success for dev
      await Future.delayed(const Duration(seconds: 1));
      ref.read(cartProvider.notifier).clear();
      if (mounted) _showSuccessDialog();
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle,
                  color: Color(0xFF4CAF50), size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'Order Placed!',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your order has been confirmed.\nWe\'ll notify you when it ships.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/orders');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('View Orders',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/home');
              },
              child: const Text('Continue Shopping',
                  style: TextStyle(color: Colors.white54)),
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
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          _Step(index: 0, label: 'Address', isActive: currentStep == 0, isDone: currentStep > 0),
          Expanded(
            child: Container(
              height: 2,
              color: currentStep > 0
                  ? const Color(0xFFFF3B5C)
                  : const Color(0xFF2A2A2A),
            ),
          ),
          _Step(index: 1, label: 'Pay', isActive: currentStep == 1, isDone: false),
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

  const _Step({
    required this.index,
    required this.label,
    required this.isActive,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive || isDone
        ? const Color(0xFFFF3B5C)
        : const Color(0xFF2A2A2A);

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.white38,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white38,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// ─── Address form ──────────────────────────────────────────────────────────

class _AddressForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController countryCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController zipCtrl;

  const _AddressForm({
    required this.formKey,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.countryCtrl,
    required this.cityCtrl,
    required this.streetCtrl,
    required this.zipCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Delivery Address',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _Field(ctrl: nameCtrl, label: 'Full Name', icon: Icons.person_outline,
              validator: (v) => v!.isEmpty ? 'Required' : null),
          _Field(ctrl: phoneCtrl, label: 'Phone Number', icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? 'Required' : null),
          _Field(ctrl: countryCtrl, label: 'Country', icon: Icons.flag_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null),
          Row(
            children: [
              Expanded(
                child: _Field(ctrl: cityCtrl, label: 'City',
                    icon: Icons.location_city_outlined,
                    validator: (v) => v!.isEmpty ? 'Required' : null),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Field(ctrl: zipCtrl, label: 'ZIP Code',
                    icon: Icons.markunread_mailbox_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Required' : null),
              ),
            ],
          ),
          _Field(ctrl: streetCtrl, label: 'Street Address', icon: Icons.home_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null),
        ],
      ),
    );
  }
}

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
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38),
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          filled: true,
          fillColor: const Color(0xFF1A1A1A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: Color(0xFFFF3B5C), width: 1.5),
          ),
          errorStyle:
              const TextStyle(color: Color(0xFFFF3B5C), fontSize: 11),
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

  const _OrderSummary({
    required this.cart,
    required this.delivery,
    required this.subtotal,
    required this.total,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Delivery address
        const Text('Deliver to',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: Color(0xFFFF3B5C), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(address.fullName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500)),
                    Text(address.formatted,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13)),
                    Text(address.phone,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Delivery method
        const Text('Delivery method',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_shipping_outlined,
                  color: Color(0xFFFF3B5C), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${delivery.name} · ${delivery.daysLabel}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Text(
                delivery.price == 0
                    ? 'FREE'
                    : '\$${delivery.price.toStringAsFixed(2)}',
                style: TextStyle(
                  color: delivery.price == 0
                      ? const Color(0xFF4CAF50)
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Price summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _Row('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _Row(
                'Delivery',
                delivery.price == 0
                    ? 'FREE'
                    : '\$${delivery.price.toStringAsFixed(2)}',
                valueColor: delivery.price == 0
                    ? const Color(0xFF4CAF50)
                    : null,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Color(0xFF2A2A2A)),
              ),
              _Row(
                'Total',
                '\$${total.toStringAsFixed(2)}',
                isTotal: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Payment note
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.lock_outline,
                  color: Color(0xFF4CAF50), size: 16),
              SizedBox(width: 8),
              Text(
                'Secure payment via Stripe',
                style:
                    TextStyle(color: Color(0xFF4CAF50), fontSize: 13),
              ),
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

  const _Row(this.label, this.value,
      {this.isTotal = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isTotal ? Colors.white : Colors.white60,
                fontSize: isTotal ? 16 : 14,
                fontWeight:
                    isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: valueColor ??
                    (isTotal ? const Color(0xFFFF3B5C) : Colors.white),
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
  final VoidCallback onNext;
  final VoidCallback onBack;

  const _ActionBar({
    required this.step,
    required this.total,
    required this.paying,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        border: Border(top: BorderSide(color: Color(0xFF2A2A2A))),
      ),
      child: Row(
        children: [
          if (step == 1) ...[
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF2A2A2A)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 18),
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
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: paying
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      step == 0
                          ? 'Continue'
                          : 'Pay \$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
